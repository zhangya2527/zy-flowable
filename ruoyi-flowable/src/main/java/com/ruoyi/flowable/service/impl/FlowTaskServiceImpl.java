package com.ruoyi.flowable.service.impl;


import com.alibaba.fastjson2.JSON;
import com.alibaba.fastjson2.JSONObject;
import com.alibaba.fastjson2.TypeReference;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.ruoyi.flowable.common.constant.ProcessConstants;
import com.ruoyi.common.core.domain.AjaxResult;
import com.ruoyi.common.core.domain.entity.SysDept;
import com.ruoyi.common.core.domain.entity.SysRole;
import com.ruoyi.common.core.domain.entity.SysUser;
import com.ruoyi.flowable.common.enums.FlowComment;
import com.ruoyi.flowable.domain.FlowTodoAuthorization;
import com.ruoyi.common.exception.CustomException;
import com.ruoyi.common.utils.SecurityUtils;
import com.ruoyi.flowable.domain.dto.*;
import com.ruoyi.flowable.domain.vo.FlowProcInsInfoVo;
import com.ruoyi.flowable.domain.vo.FlowQueryVo;
import com.ruoyi.flowable.domain.vo.FlowTaskVo;
import com.ruoyi.flowable.factory.FlowServiceFactory;
import com.ruoyi.flowable.flow.CustomProcessDiagramGenerator;
import com.ruoyi.flowable.flow.FindNextNodeUtil;
import com.ruoyi.flowable.flow.FlowableUtils;
import com.ruoyi.flowable.service.IFlowNodeService;
import com.ruoyi.flowable.service.IFlowTaskService;
import com.ruoyi.flowable.service.IFlowTodoAuthService;
import com.ruoyi.flowable.service.ISysDeployFormService;
import com.ruoyi.flowable.service.ISysFormService;
import com.ruoyi.system.domain.SysForm;
import com.ruoyi.system.service.ISysDeptService;
import com.ruoyi.system.service.ISysRoleService;
import com.ruoyi.system.service.ISysUserService;
import lombok.extern.slf4j.Slf4j;
import org.apache.commons.collections4.CollectionUtils;
import org.apache.commons.io.IOUtils;
import org.apache.commons.lang3.StringUtils;
import org.flowable.bpmn.model.Process;
import org.flowable.bpmn.model.*;
import org.flowable.common.engine.api.FlowableException;
import org.flowable.common.engine.api.FlowableObjectNotFoundException;
import org.flowable.engine.ProcessEngineConfiguration;
import org.flowable.engine.history.HistoricActivityInstance;
import org.flowable.engine.history.HistoricProcessInstance;
import org.flowable.engine.history.HistoricProcessInstanceQuery;
import org.flowable.variable.api.history.HistoricVariableInstance;
import org.flowable.engine.repository.ProcessDefinition;
import org.flowable.engine.runtime.Execution;
import org.flowable.engine.runtime.ProcessInstance;
import org.flowable.engine.task.Comment;
import org.flowable.identitylink.api.IdentityLink;
import org.flowable.identitylink.api.history.HistoricIdentityLink;
import org.flowable.image.ProcessDiagramGenerator;
import org.flowable.task.api.DelegationState;
import org.flowable.task.api.Task;
import org.flowable.task.api.TaskQuery;
import org.flowable.task.api.history.HistoricTaskInstance;
import org.flowable.task.api.history.HistoricTaskInstanceQuery;
import org.flowable.engine.impl.cmd.AddMultiInstanceExecutionCmd;
import org.flowable.engine.impl.cmd.DeleteMultiInstanceExecutionCmd;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import jakarta.annotation.Resource;
import java.io.InputStream;
import java.lang.reflect.Field;
import java.nio.charset.StandardCharsets;
import java.util.*;
import java.util.concurrent.ConcurrentHashMap;
import java.util.function.Function;
import java.util.function.Predicate;
import java.util.stream.Collectors;

/**
 * @author Tony
 * @date 2021-04-03
 **/
@Service
@Slf4j
public class FlowTaskServiceImpl extends FlowServiceFactory implements IFlowTaskService {

    /** 中止流程写入历史实例的删除原因，同时作为幂等判定标记 */
    private static final String FLOW_ABORT_REASON = "流程已中止";

    @Resource
    private ISysUserService sysUserService;
    @Resource
    private ISysRoleService sysRoleService;
    @Resource
    private ISysDeptService sysDeptService;
    @Resource
    private ISysDeployFormService sysInstanceFormService;
    @Resource
    private ISysFormService sysFormService;
    @Resource
    private IFlowNodeService flowNodeService;
    @Resource
    private IFlowTodoAuthService flowTodoAuthService;

    /**
     * 判断当前登录人是否为该任务的「代办代理人」，返回命中的授权记录。
     * 命中条件：任务 assignee 为授权人、当前人为代理人、流程KEY在授权范围、授权在有效期内。
     *
     * @param task 任务
     * @return 命中的授权记录；否则返回 null
     */
    private FlowTodoAuthorization findAuthForTask(Task task) {
        if (task == null || StringUtils.isBlank(task.getAssignee())) {
            return null;
        }
        Long currentUserId = SecurityUtils.getUserId();
        // assignee 是当前人时不属于代办
        if (task.getAssignee().equals(String.valueOf(currentUserId))) {
            return null;
        }
        Long authorizerId;
        try {
            authorizerId = Long.valueOf(task.getAssignee());
        } catch (NumberFormatException e) {
            return null;
        }
        // 取当前流程定义KEY
        String procDefKey = null;
        try {
            ProcessDefinition pd = repositoryService.createProcessDefinitionQuery()
                    .processDefinitionId(task.getProcessDefinitionId()).singleResult();
            if (pd != null) {
                procDefKey = pd.getKey();
            }
        } catch (Exception e) {
            return null;
        }
        return flowTodoAuthService.matchEffective(currentUserId, authorizerId, procDefKey);
    }

    /**
     * 校验当前登录人是否有权办理该任务：任务办理人本人 / 有效代办授权代理人 / 无办理人的候选任务。
     * 代办代理人拥有与审批人一致的流程操作权限（审批、驳回、退回、转办、加签）。
     *
     * @param task   任务
     * @param action 操作名称，用于错误提示
     * @return 命中的代办授权记录；本人或候选任务办理时返回 null
     */
    private FlowTodoAuthorization assertCanHandleTask(Task task, String action) {
        if (task == null) {
            throw new CustomException("任务不存在或已处理，无法" + action);
        }
        String currentUserId = SecurityUtils.getLoginUser().getUser().getUserId().toString();
        if (StringUtils.isNotBlank(task.getAssignee()) && !task.getAssignee().equals(currentUserId)) {
            FlowTodoAuthorization proxyAuth = findAuthForTask(task);
            if (proxyAuth == null) {
                throw new CustomException("当前任务由 " + getUserName(task.getAssignee()) + " 办理，您无权" + action);
            }
            return proxyAuth;
        }
        return null;
    }

    /**
     * 代办留痕：记录代理人代授权人执行的操作（写入 AUTH_PROXY 类型意见，流转记录可见）。
     */
    private void addProxyTrace(Task task, FlowTodoAuthorization proxyAuth, String action) {
        if (proxyAuth == null) {
            return;
        }
        String currentUserId = SecurityUtils.getLoginUser().getUser().getUserId().toString();
        String proxyName = StringUtils.defaultIfBlank(proxyAuth.getProxyName(), getUserName(currentUserId));
        String authorizerName = StringUtils.defaultIfBlank(proxyAuth.getAuthorizerName(), getUserName(task.getAssignee()));
        String trace = "【代办授权】" + proxyName + " 代 " + authorizerName + " " + action;
        try {
            taskService.addComment(task.getId(), task.getProcessInstanceId(), FlowComment.AUTH_PROXY.getType(), trace);
        } catch (Exception e) {
            log.warn("代办留痕失败：{}", e.getMessage());
        }
    }

    /**
     * 完成任务
     *
     * @param taskVo 请求实体参数
     */
    @Transactional(rollbackFor = Exception.class)
    @Override
    public AjaxResult complete(FlowTaskVo taskVo) {
        Task task = taskService.createTaskQuery().taskId(taskVo.getTaskId()).singleResult();
        if (Objects.isNull(task)) {
            return AjaxResult.error("任务不存在");
        }
        String currentUserId = SecurityUtils.getLoginUser().getUser().getUserId().toString();
        // 代办授权：若当前人是该任务授权人的有效代理人，则放行办理，否则按原逻辑拦截
        FlowTodoAuthorization proxyAuth = findAuthForTask(task);
        boolean isProxy = proxyAuth != null;
        if (StringUtils.isNotBlank(task.getAssignee()) && !task.getAssignee().equals(currentUserId) && !isProxy) {
            return AjaxResult.error("当前任务由 " + getUserName(task.getAssignee()) + " 办理，您无权审批任务");
        }
        // 代办留痕必须在任务完成前写入：complete 后任务被删除，addComment 将无法挂到该任务上
        addProxyTrace(task, proxyAuth, "审批通过了任务");
        String procDefKey = resolveProcDefKey(task.getProcessDefinitionId());
        // 知会节点：无论前端传什么意见，统一写入「已知会」并标记独立意见类型，审批历史结果展示为「已知会」
        boolean notify = flowNodeService.isNotifyNode(procDefKey, task.getTaskDefinitionKey());
        // 驳回到起始/填写申请节点后的重新提交使用独立意见类型，审批历史结果展示为「重新提交」
        boolean resubmit = !notify && flowNodeService.isInitiatorNode(procDefKey, task.getTaskDefinitionKey());
        String commentType = notify ? FlowComment.NOTIFY.getType()
                : (resubmit ? FlowComment.RESUBMIT.getType() : FlowComment.NORMAL.getType());
        String commentText = notify ? "已知会"
                : (resubmit && StringUtils.isBlank(taskVo.getComment()) ? "申请人重新提交" : taskVo.getComment());
        if (DelegationState.PENDING.equals(task.getDelegationState())) {
            taskService.addComment(taskVo.getTaskId(), taskVo.getInstanceId(), FlowComment.DELEGATE.getType(), taskVo.getComment());
            taskService.resolveTask(taskVo.getTaskId(), taskVo.getVariables());
        } else {
            taskService.addComment(taskVo.getTaskId(), taskVo.getInstanceId(), commentType, commentText);
            Long userId = SecurityUtils.getLoginUser().getUser().getUserId();
            taskService.setAssignee(taskVo.getTaskId(), userId.toString());
            taskService.complete(taskVo.getTaskId(), taskVo.getVariables());
        }
        // 任务流转后，按节点审批人配置给新产生的任务指派办理人
        applyNodeAssignees(task.getProcessInstanceId());
        return AjaxResult.success();
    }

    /**
     * 把节点审批人配置应用到当前待办任务（失败不影响流程流转）
     */
    private void applyNodeAssignees(String processInstanceId) {
        try {
            flowNodeService.applyToActiveTasks(processInstanceId);
        } catch (Exception e) {
            log.warn("应用节点审批人失败，流程实例 {}：{}", processInstanceId, e.getMessage());
        }
    }

    /**
     * 驳回任务
     *
     * @param flowTaskVo
     */
    @Override
    public void taskReject(FlowTaskVo flowTaskVo) {
        if (taskService.createTaskQuery().taskId(flowTaskVo.getTaskId()).singleResult().isSuspended()) {
            throw new CustomException("任务处于挂起状态!");
        }
        // 当前任务 task
        Task task = taskService.createTaskQuery().taskId(flowTaskVo.getTaskId()).singleResult();
        // 权限校验：办理人本人 / 有效代办代理人放行；被加签邀请人只能发表意见
        FlowTodoAuthorization proxyAuth = assertCanHandleTask(task, "驳回流程");
        // 必填参数：驳回原因
        if (StringUtils.isBlank(flowTaskVo.getComment())) {
            throw new CustomException("驳回原因不能为空");
        }
        // 代办留痕
        addProxyTrace(task, proxyAuth, "驳回了任务");
        // 获取流程定义信息
        ProcessDefinition processDefinition = repositoryService.createProcessDefinitionQuery().processDefinitionId(task.getProcessDefinitionId()).singleResult();
        // 获取所有节点信息
        Process process = repositoryService.getBpmnModel(processDefinition.getId()).getProcesses().get(0);
        // 获取全部节点列表，包含子节点
        Collection<FlowElement> allElements = FlowableUtils.getAllElements(process.getFlowElements(), null);
        // 获取当前任务节点元素
        FlowElement source = null;
        if (allElements != null) {
            for (FlowElement flowElement : allElements) {
                // 类型为用户节点
                if (flowElement.getId().equals(task.getTaskDefinitionKey())) {
                    // 获取节点信息
                    source = flowElement;
                }
            }
        }

        // 目的获取所有跳转到的节点 targetIds
        // 获取当前节点的所有父级用户任务节点
        // 深度优先算法思想：延边迭代深入
        List<UserTask> parentUserTaskList = FlowableUtils.iteratorFindParentUserTasks(source, null, null);
        if (parentUserTaskList == null || parentUserTaskList.size() == 0) {
            // 首个用户任务节点（如「填写申请」）没有上游节点可退回：
            // 不终止流程，仅记录驳回意见，任务保留在当前节点，发起人可重新填写后再次提交，单号不变。
            // 重新指派办理人，确保驳回后任务仍落在发起人（INITIATOR 配置）名下。
            taskService.addComment(task.getId(), task.getProcessInstanceId(), FlowComment.REJECT.getType(),
                    flowTaskVo.getComment());
            applyNodeAssignees(task.getProcessInstanceId());
            return;
        }
        // 获取活动 ID 即节点 Key
        List<String> parentUserTaskKeyList = new ArrayList<>();
        parentUserTaskList.forEach(item -> parentUserTaskKeyList.add(item.getId()));
        // 获取全部历史节点活动实例，即已经走过的节点历史，数据采用开始时间升序
        List<HistoricTaskInstance> historicTaskInstanceList = historyService.createHistoricTaskInstanceQuery().processInstanceId(task.getProcessInstanceId()).orderByHistoricTaskInstanceStartTime().asc().list();
        // 数据清洗，将回滚导致的脏数据清洗掉
        List<String> lastHistoricTaskInstanceList = FlowableUtils.historicTaskInstanceClean(allElements, historicTaskInstanceList);
        // 此时历史任务实例为倒序，获取最后走的节点
        List<String> targetIds = new ArrayList<>();
        // 循环结束标识，遇到当前目标节点的次数
        int number = 0;
        StringBuilder parentHistoricTaskKey = new StringBuilder();
        for (String historicTaskInstanceKey : lastHistoricTaskInstanceList) {
            // 当会签时候会出现特殊的，连续都是同一个节点历史数据的情况，这种时候跳过
            if (parentHistoricTaskKey.toString().equals(historicTaskInstanceKey)) {
                continue;
            }
            parentHistoricTaskKey = new StringBuilder(historicTaskInstanceKey);
            if (historicTaskInstanceKey.equals(task.getTaskDefinitionKey())) {
                number++;
            }
            // 在数据清洗后，历史节点就是唯一一条从起始到当前节点的历史记录，理论上每个点只会出现一次
            // 在流程中如果出现循环，那么每次循环中间的点也只会出现一次，再出现就是下次循环
            // number == 1，第一次遇到当前节点
            // number == 2，第二次遇到，代表最后一次的循环范围
            if (number == 2) {
                break;
            }
            // 如果当前历史节点，属于父级的节点，说明最后一次经过了这个点，需要退回这个点
            if (parentUserTaskKeyList.contains(historicTaskInstanceKey)) {
                targetIds.add(historicTaskInstanceKey);
            }
        }


        // 目的获取所有需要被跳转的节点 currentIds
        // 取其中一个父级任务，因为后续要么存在公共网关，要么就是串行公共线路
        UserTask oneUserTask = parentUserTaskList.get(0);
        // 获取所有正常进行的任务节点 Key，这些任务不能直接使用，需要找出其中需要撤回的任务
        List<Task> runTaskList = taskService.createTaskQuery().processInstanceId(task.getProcessInstanceId()).list();
        List<String> runTaskKeyList = new ArrayList<>();
        runTaskList.forEach(item -> runTaskKeyList.add(item.getTaskDefinitionKey()));
        // 需驳回任务列表
        List<String> currentIds = new ArrayList<>();
        // 通过父级网关的出口连线，结合 runTaskList 比对，获取需要撤回的任务
        List<UserTask> currentUserTaskList = FlowableUtils.iteratorFindChildUserTasks(oneUserTask, runTaskKeyList, null, null);
        currentUserTaskList.forEach(item -> currentIds.add(item.getId()));


        // 规定：并行网关之前节点必须需存在唯一用户任务节点，如果出现多个任务节点，则并行网关节点默认为结束节点，原因为不考虑多对多情况
        if (targetIds.size() > 1 && currentIds.size() > 1) {
            throw new CustomException("任务出现多对多情况，无法撤回");
        }

        // 循环获取那些需要被撤回的节点的ID，用来设置驳回原因
        List<String> currentTaskIds = new ArrayList<>();
        currentIds.forEach(currentId -> runTaskList.forEach(runTask -> {
            if (currentId.equals(runTask.getTaskDefinitionKey())) {
                currentTaskIds.add(runTask.getId());
            }
        }));
        // 设置驳回意见
        currentTaskIds.forEach(item -> taskService.addComment(item, task.getProcessInstanceId(), FlowComment.REJECT.getType(), flowTaskVo.getComment()));

        try {
            // 如果父级任务多于 1 个，说明当前节点不是并行节点，原因为不考虑多对多情况
            if (targetIds.size() > 1) {
                // 1 对 多任务跳转，currentIds 当前节点(1)，targetIds 跳转到的节点(多)
                runtimeService.createChangeActivityStateBuilder()
                        .processInstanceId(task.getProcessInstanceId()).
                        moveSingleActivityIdToActivityIds(currentIds.get(0), targetIds).changeState();
            }
            // 如果父级任务只有一个，因此当前任务可能为网关中的任务
            if (targetIds.size() == 1) {
                // 1 对 1 或 多 对 1 情况，currentIds 当前要跳转的节点列表(1或多)，targetIds.get(0) 跳转到的节点(1)
                runtimeService.createChangeActivityStateBuilder()
                        .processInstanceId(task.getProcessInstanceId())
                        .moveActivityIdsToSingleActivityId(currentIds, targetIds.get(0)).changeState();
            }
        } catch (FlowableObjectNotFoundException e) {
            throw new CustomException("未找到流程实例，流程可能已发生变化");
        } catch (FlowableException e) {
            throw new CustomException("无法取消或开始活动");
        }
        applyNodeAssignees(task.getProcessInstanceId());
    }

    /**
     * 退回任务
     *
     * @param flowTaskVo 请求实体参数
     */
    @Transactional(rollbackFor = Exception.class)
    @Override
    public void taskReturn(FlowTaskVo flowTaskVo) {
        // 当前任务 task
        Task task = taskService.createTaskQuery().taskId(flowTaskVo.getTaskId()).singleResult();
        if (Objects.isNull(task)) {
            throw new CustomException("任务不存在或已处理，无法退回");
        }
        if (task.isSuspended()) {
            throw new CustomException("任务处于挂起状态");
        }
        // 权限校验：办理人本人 / 有效代办代理人放行；被加签邀请人只能发表意见
        FlowTodoAuthorization proxyAuth = assertCanHandleTask(task, "退回任务");
        // 必填参数：目标节点
        if (StringUtils.isBlank(flowTaskVo.getTargetKey())) {
            throw new CustomException("请选择要退回的节点");
        }
        // 代办留痕
        addProxyTrace(task, proxyAuth, "退回了任务");
        // 获取流程定义信息
        ProcessDefinition processDefinition = repositoryService.createProcessDefinitionQuery().processDefinitionId(task.getProcessDefinitionId()).singleResult();
        // 获取所有节点信息
        Process process = repositoryService.getBpmnModel(processDefinition.getId()).getProcesses().get(0);
        // 获取全部节点列表，包含子节点
        Collection<FlowElement> allElements = FlowableUtils.getAllElements(process.getFlowElements(), null);
        // 获取当前任务节点元素
        FlowElement source = null;
        // 获取跳转的节点元素
        FlowElement target = null;
        if (allElements != null) {
            for (FlowElement flowElement : allElements) {
                // 当前任务节点元素
                if (flowElement.getId().equals(task.getTaskDefinitionKey())) {
                    source = flowElement;
                }
                // 跳转的节点元素
                if (flowElement.getId().equals(flowTaskVo.getTargetKey())) {
                    target = flowElement;
                }
            }
        }

        // 从当前节点向前扫描
        // 如果存在路线上不存在目标节点，说明目标节点是在网关上或非同一路线上，不可跳转
        // 否则目标节点相对于当前节点，属于串行
        Boolean isSequential = FlowableUtils.iteratorCheckSequentialReferTarget(source, flowTaskVo.getTargetKey(), null, null);
        if (!isSequential) {
            throw new CustomException("当前节点相对于目标节点，不属于串行关系，无法回退");
        }


        // 获取所有正常进行的任务节点 Key，这些任务不能直接使用，需要找出其中需要撤回的任务
        List<Task> runTaskList = taskService.createTaskQuery().processInstanceId(task.getProcessInstanceId()).list();
        List<String> runTaskKeyList = new ArrayList<>();
        runTaskList.forEach(item -> runTaskKeyList.add(item.getTaskDefinitionKey()));
        // 需退回任务列表
        List<String> currentIds = new ArrayList<>();
        // 通过父级网关的出口连线，结合 runTaskList 比对，获取需要撤回的任务
        List<UserTask> currentUserTaskList = FlowableUtils.iteratorFindChildUserTasks(target, runTaskKeyList, null, null);
        currentUserTaskList.forEach(item -> currentIds.add(item.getId()));

        // 循环获取那些需要被撤回的节点的ID，用来设置驳回原因
        List<String> currentTaskIds = new ArrayList<>();
        currentIds.forEach(currentId -> runTaskList.forEach(runTask -> {
            if (currentId.equals(runTask.getTaskDefinitionKey())) {
                currentTaskIds.add(runTask.getId());
            }
        }));
        // 设置回退意见
        currentTaskIds.forEach(currentTaskId -> taskService.addComment(currentTaskId, task.getProcessInstanceId(), FlowComment.REBACK.getType(), flowTaskVo.getComment()));

        try {
            // 1 对 1 或 多 对 1 情况，currentIds 当前要跳转的节点列表(1或多)，targetKey 跳转到的节点(1)
            runtimeService.createChangeActivityStateBuilder()
                    .processInstanceId(task.getProcessInstanceId())
                    .moveActivityIdsToSingleActivityId(currentIds, flowTaskVo.getTargetKey()).changeState();
        } catch (FlowableObjectNotFoundException e) {
            throw new CustomException("未找到流程实例，流程可能已发生变化");
        } catch (FlowableException e) {
            throw new CustomException("无法取消或开始活动");
        }
        applyNodeAssignees(task.getProcessInstanceId());
    }


    /**
     * 获取所有可回退的节点
     *
     * @param flowTaskVo
     * @return
     */
    @Override
    public AjaxResult findReturnTaskList(FlowTaskVo flowTaskVo) {
        // 当前任务 task
        Task task = taskService.createTaskQuery().taskId(flowTaskVo.getTaskId()).singleResult();
        // 获取流程定义信息
        ProcessDefinition processDefinition = repositoryService.createProcessDefinitionQuery().processDefinitionId(task.getProcessDefinitionId()).singleResult();
        // 获取所有节点信息，暂不考虑子流程情况
        Process process = repositoryService.getBpmnModel(processDefinition.getId()).getProcesses().get(0);
        Collection<FlowElement> flowElements = process.getFlowElements();
        // 获取当前任务节点元素
        UserTask source = null;
        if (flowElements != null) {
            for (FlowElement flowElement : flowElements) {
                // 类型为用户节点
                if (flowElement.getId().equals(task.getTaskDefinitionKey())) {
                    source = (UserTask) flowElement;
                }
            }
        }
        // 获取节点的所有路线
        List<List<UserTask>> roads = FlowableUtils.findRoad(source, null, null, null);
        // 可回退的节点列表
        List<UserTask> userTaskList = new ArrayList<>();
        for (List<UserTask> road : roads) {
            if (userTaskList.size() == 0) {
                // 还没有可回退节点直接添加
                userTaskList = road;
            } else {
                // 如果已有回退节点，则比对取交集部分
                userTaskList.retainAll(road);
            }
        }
        return AjaxResult.success(userTaskList);
    }

    /**
     * 删除任务
     *
     * @param flowTaskVo 请求实体参数
     */
    @Override
    public void deleteTask(FlowTaskVo flowTaskVo) {
        // todo 待确认删除任务是物理删除任务 还是逻辑删除，让这个任务直接通过？
        taskService.deleteTask(flowTaskVo.getTaskId(), flowTaskVo.getComment());
    }

    /**
     * 认领/签收任务
     * 认领以后,这个用户就会成为任务的执行人,任务会从其他成员的任务列表中消失
     *
     * @param flowTaskVo 请求实体参数
     */
    @Override
    @Transactional(rollbackFor = Exception.class)
    public void claim(FlowTaskVo flowTaskVo) {
        taskService.claim(flowTaskVo.getTaskId(), flowTaskVo.getUserId());
    }

    /**
     * 取消认领/签收任务
     *
     * @param flowTaskVo 请求实体参数
     */
    @Override
    @Transactional(rollbackFor = Exception.class)
    public void unClaim(FlowTaskVo flowTaskVo) {
        taskService.unclaim(flowTaskVo.getTaskId());
    }

    /**
     * 委派任务
     * 任务委派只是委派人将当前的任务交给被委派人进行审批，处理任务后又重新回到委派人身上。
     *
     * @param flowTaskVo 请求实体参数
     */
    @Override
    @Transactional(rollbackFor = Exception.class)
    public void delegateTask(FlowTaskVo flowTaskVo) {
        taskService.delegateTask(flowTaskVo.getTaskId(), flowTaskVo.getAssignee());
    }

    /**
     * 任务归还
     * 被委派人完成任务之后，将任务归还委派人
     *
     * @param flowTaskVo 请求实体参数
     */
    @Override
    @Transactional(rollbackFor = Exception.class)
    public void resolveTask(FlowTaskVo flowTaskVo) {
        taskService.resolveTask(flowTaskVo.getTaskId());
    }


    /**
     * 转办任务
     * 直接将办理人换成别人，这时任务的拥有者不再是转办人
     *
     * @param flowTaskVo 请求实体参数
     */
    @Override
    @Transactional(rollbackFor = Exception.class)
    public void assignTask(FlowTaskVo flowTaskVo) {
        if (Objects.isNull(flowTaskVo) || StringUtils.isBlank(flowTaskVo.getTaskId())) {
            throw new CustomException("任务ID不能为空");
        }
        if (StringUtils.isBlank(flowTaskVo.getAssignee())) {
            throw new CustomException("请选择转办对象");
        }
        Task task = taskService.createTaskQuery().taskId(flowTaskVo.getTaskId()).singleResult();
        if (Objects.isNull(task)) {
            throw new CustomException("任务不存在");
        }
        String currentUserId = SecurityUtils.getLoginUser().getUser().getUserId().toString();
        // 权限校验：办理人本人 / 有效代办代理人放行；被加签邀请人只能发表意见
        FlowTodoAuthorization proxyAuth = assertCanHandleTask(task, "转办任务");
        // 转办接收人不能是自己
        if (flowTaskVo.getAssignee().equals(currentUserId)) {
            throw new CustomException("不能将任务转办给自己");
        }
        // 校验接收人必须存在且有效
        SysUser receiver = null;
        try {
            receiver = sysUserService.selectUserById(Long.valueOf(flowTaskVo.getAssignee()));
        } catch (NumberFormatException e) {
            throw new CustomException("转办对象ID格式不正确");
        }
        if (Objects.isNull(receiver)) {
            throw new CustomException("转办对象不存在，无法转办");
        }

        // 记录转办前办理人（即转办人）：优先取任务上的 assignee，无则取当前登录人
        String fromUserId = StringUtils.isNotBlank(task.getAssignee()) ? task.getAssignee() : currentUserId;
        String fromName = formatUser(fromUserId);
        // 代办场景：转办人展示为「代理人（代 授权人）」，明确代办身份
        if (proxyAuth != null) {
            String proxyName = StringUtils.defaultIfBlank(proxyAuth.getProxyName(), getUserName(currentUserId));
            String authorizerName = StringUtils.defaultIfBlank(proxyAuth.getAuthorizerName(), formatUser(fromUserId));
            fromName = proxyName + "（代 " + authorizerName + "）";
        }
        String toName = formatUser(flowTaskVo.getAssignee());

        // 直接转派就可以覆盖掉之前的
        taskService.setAssignee(flowTaskVo.getTaskId(), flowTaskVo.getAssignee());
//        // 删除指派人重新指派
//        taskService.deleteCandidateUser(flowTaskVo.getTaskId(),flowTaskVo.getAssignee());
//        taskService.addCandidateUser(flowTaskVo.getTaskId(),flowTaskVo.getAssignee());
//        // 如果要查询转给他人处理的任务，可以同时将OWNER进行设置：
//        taskService.setOwner(flowTaskVo.getTaskId(), flowTaskVo.getAssignee());

        // 写入转办意见(comment)：明确记录“由谁转办给谁”，作为独立历史记录展示
        String message = "由 " + fromName + " 转办给 " + toName;
        try {
            identityService.setAuthenticatedUserId(currentUserId);
            taskService.addComment(task.getId(), task.getProcessInstanceId(), FlowComment.ASSIGN.getType(), message);
        } catch (Exception e) {
            log.error("转办意见写入失败, taskId={}, procInsId={}", task.getId(), task.getProcessInstanceId(), e);
            throw new CustomException("转办意见保存失败，请稍后重试");
        } finally {
            identityService.setAuthenticatedUserId(null);
        }
    }

    /**
     * 格式化用户展示：姓名（账号），查询不到时回退为用户ID
     */
    private String formatUser(String userId) {
        if (StringUtils.isBlank(userId)) {
            return "系统";
        }
        try {
            SysUser user = sysUserService.selectUserById(Long.valueOf(userId));
            if (Objects.nonNull(user)) {
                String account = StringUtils.isNotBlank(user.getUserName()) ? user.getUserName() : userId;
                return StringUtils.isNotBlank(user.getNickName())
                        ? user.getNickName() + "（" + account + "）"
                        : account;
            }
        } catch (Exception e) {
            log.warn("格式化用户展示失败, userId={}", userId);
        }
        return userId;
    }

    /**
     * 多实例加签
     * act_ru_task、act_ru_identitylink各生成一条记录
     *
     * @param flowTaskVo
     */
    @Override
    public void addMultiInstanceExecution(FlowTaskVo flowTaskVo) {
        managementService.executeCommand(new AddMultiInstanceExecutionCmd(flowTaskVo.getDefId(), flowTaskVo.getInstanceId(), flowTaskVo.getVariables()));
    }

    /**
     * 多实例减签
     * act_ru_task减1、act_ru_identitylink不变
     *
     * @param flowTaskVo
     */
    @Override
    public void deleteMultiInstanceExecution(FlowTaskVo flowTaskVo) {
        managementService.executeCommand(new DeleteMultiInstanceExecutionCmd(flowTaskVo.getCurrentChildExecutionId(), flowTaskVo.getFlag()));
    }

    /**
     * 我发起的流程
     *
     * @param queryVo 请求参数
     * @return
     */
    @Override
    public AjaxResult myProcess(FlowQueryVo queryVo) {
        Page<FlowTaskDto> page = new Page<>();
        Long userId = SecurityUtils.getLoginUser().getUser().getUserId();
        int pageNum = Objects.isNull(queryVo.getPageNum()) || queryVo.getPageNum() < 1 ? 1 : queryVo.getPageNum();
        int pageSize = Objects.isNull(queryVo.getPageSize()) || queryVo.getPageSize() < 1 ? 10 : queryVo.getPageSize();
        String keyword = StringUtils.trim(queryVo.getName());
        String status = StringUtils.trim(queryVo.getStatus());
        HistoricProcessInstanceQuery historicProcessInstanceQuery = historyService.createHistoricProcessInstanceQuery()
                .startedBy(userId.toString())
                .orderByProcessInstanceStartTime()
                .desc();
        // 名称/状态过滤需要按“当前是否仍有活动任务”二次判断，先取全量再内存分页；
        // 无过滤条件时沿用原有数据库分页，保证“已发任务”页面行为与性能不变。
        boolean needFilter = StringUtils.isNotBlank(keyword)
                || (StringUtils.isNotBlank(status) && !"all".equalsIgnoreCase(status));
        List<FlowTaskDto> flowList = new ArrayList<>();
        if (!needFilter) {
            List<HistoricProcessInstance> historicProcessInstances = historicProcessInstanceQuery
                    .listPage(pageSize * (pageNum - 1), pageSize);
            page.setTotal(historicProcessInstanceQuery.count());
            for (HistoricProcessInstance hisIns : historicProcessInstances) {
                flowList.add(buildMyProcessItem(hisIns));
            }
        } else {
            List<FlowTaskDto> matched = new ArrayList<>();
            for (HistoricProcessInstance hisIns : historicProcessInstanceQuery.list()) {
                FlowTaskDto item = buildMyProcessItem(hisIns);
                if (StringUtils.isNotBlank(keyword)
                        && (StringUtils.isBlank(item.getProcDefName()) || !item.getProcDefName().contains(keyword))) {
                    continue;
                }
                boolean running = Boolean.TRUE.equals(item.getActiveTask());
                if ("running".equalsIgnoreCase(status) && !running) {
                    continue;
                }
                if ("completed".equalsIgnoreCase(status) && running) {
                    continue;
                }
                matched.add(item);
            }
            page.setTotal(matched.size());
            int fromIndex = Math.min(pageSize * (pageNum - 1), matched.size());
            int toIndex = Math.min(fromIndex + pageSize, matched.size());
            flowList = new ArrayList<>(matched.subList(fromIndex, toIndex));
        }
        page.setRecords(flowList);
        return AjaxResult.success(page);
    }

    @Override
    public FlowTaskDto buildProcessItem(HistoricProcessInstance hisIns) {
        return buildMyProcessItem(hisIns);
    }

    /**
     * 装配“我发起的流程”单条记录
     *
     * @param hisIns 历史流程实例
     * @return 流程任务展示对象
     */
    private FlowTaskDto buildMyProcessItem(HistoricProcessInstance hisIns) {
        FlowTaskDto flowTask = new FlowTaskDto();
        flowTask.setCreateTime(hisIns.getStartTime());
        flowTask.setApplyTime(hisIns.getStartTime());
        flowTask.setFinishTime(hisIns.getEndTime());
        flowTask.setProcInsId(hisIns.getId());
        // 发起时填写的流程主题，用于区分同一流程的多次申请
        flowTask.setProcInstName(resolveProcessSubject(hisIns.getName()));

        // 申请者与申请者公司
        String startUserId = hisIns.getStartUserId();
        if (StringUtils.isNotBlank(startUserId)) {
            try {
                SysUser startUser = sysUserService.selectUserById(Long.parseLong(startUserId));
                if (Objects.nonNull(startUser)) {
                    flowTask.setStartUserName(StringUtils.isNotBlank(startUser.getNickName())
                            ? startUser.getNickName() : startUser.getUserName());
                    if (Objects.nonNull(startUser.getDept())) {
                        flowTask.setStartCompanyName(resolveCompanyName(startUser.getDept()));
                    }
                }
            } catch (NumberFormatException e) {
                log.warn("流程实例 {} 发起人ID格式非法: {}", hisIns.getId(), startUserId);
            }
        }
        // 发起时确认的职位身份优先于用户默认部门解析
        applyStartIdentity(flowTask, hisIns.getId());

        // 当前是否仍有活动任务：状态不能只看历史实例的结束时间，必须同时确认没有待办任务
        List<Task> taskList = taskService.createTaskQuery().processInstanceId(hisIns.getId()).list();
        boolean hasActiveTask = CollectionUtils.isNotEmpty(taskList);
        flowTask.setActiveTask(hasActiveTask);
        if (hasActiveTask && Objects.nonNull(hisIns.getEndTime())) {
            log.warn("流程实例 {} 已写入结束时间但仍存在 {} 个活动任务，列表状态按进行中处理", hisIns.getId(), taskList.size());
        }

        // 计算耗时：存在活动任务时按当前时间计算，避免状态仍在进行中但耗时已停止
        Date effectiveFinishTime = hasActiveTask ? null : hisIns.getEndTime();
        if (Objects.nonNull(effectiveFinishTime)) {
            long time = effectiveFinishTime.getTime() - hisIns.getStartTime().getTime();
            flowTask.setDuration(getDate(time));
        } else {
            long time = System.currentTimeMillis() - hisIns.getStartTime().getTime();
            flowTask.setDuration(getDate(time));
        }
        // 流程定义信息
        ProcessDefinition pd = repositoryService.createProcessDefinitionQuery()
                .processDefinitionId(hisIns.getProcessDefinitionId())
                .singleResult();
        if (Objects.nonNull(pd)) {
            flowTask.setDeployId(pd.getDeploymentId());
            flowTask.setProcDefName(pd.getName());
            flowTask.setProcDefVersion(pd.getVersion());
            flowTask.setCategory(pd.getCategory());
        } else {
            log.warn("流程实例 {} 对应的流程定义不存在：{}", hisIns.getId(), hisIns.getProcessDefinitionId());
        }
        // 当前所处流程：办理人只取运行时任务；流程已办结时不再用历史办理人冒充“当前办理人”
        if (hasActiveTask) {
            Task currentTask = taskList.get(0);
            flowTask.setTaskId(currentTask.getId());
            flowTask.setTaskName(currentTask.getName());
            flowTask.setTaskCreateTime(currentTask.getCreateTime());
            if (Objects.nonNull(currentTask.getCreateTime())) {
                flowTask.setStayText(getDate(System.currentTimeMillis() - currentTask.getCreateTime().getTime()));
            }
            if (StringUtils.isNotBlank(currentTask.getAssignee())) {
                SysUser sysUser = sysUserService.selectUserById(Long.parseLong(currentTask.getAssignee()));
                if (Objects.nonNull(sysUser)) {
                    flowTask.setAssigneeId(sysUser.getUserId());
                    flowTask.setAssigneeName(sysUser.getNickName());
                    flowTask.setAssigneeDeptName(Objects.nonNull(sysUser.getDept()) ? sysUser.getDept().getDeptName() : "");
                }
            }
        } else {
            // 无活动任务：流程虽已结束（含首节点驳回终止），但列表仍展示“当前节点/接收日期/当前参与者”，
            // 因此回填最后一个历史任务的节点名、创建时间与办理人，避免出现“有节点、无参与者”的空缺。
            List<HistoricTaskInstance> historicTaskInstance = historyService.createHistoricTaskInstanceQuery()
                    .processInstanceId(hisIns.getId())
                    .orderByHistoricTaskInstanceEndTime()
                    .desc()
                    .list();
            if (CollectionUtils.isNotEmpty(historicTaskInstance)) {
                HistoricTaskInstance lastTask = historicTaskInstance.get(0);
                flowTask.setTaskId(lastTask.getId());
                flowTask.setTaskName(lastTask.getName());
                flowTask.setTaskCreateTime(lastTask.getCreateTime());
                if (StringUtils.isNotBlank(lastTask.getAssignee())) {
                    SysUser sysUser = sysUserService.selectUserById(Long.parseLong(lastTask.getAssignee()));
                    if (Objects.nonNull(sysUser)) {
                        flowTask.setAssigneeId(sysUser.getUserId());
                        flowTask.setAssigneeName(sysUser.getNickName());
                        flowTask.setAssigneeDeptName(Objects.nonNull(sysUser.getDept()) ? sysUser.getDept().getDeptName() : "");
                    }
                }
            }
        }
        return flowTask;
    }

    /**
     * 流程跟踪（合并列表）：我发起的流程 + 我参与审批的流程（含转办、加签），按流程实例去重
     *
     * @param queryVo 请求参数
     * @return 合并后的分页数据
     */
    @Override
    public AjaxResult traceList(FlowQueryVo queryVo) {
        Page<FlowTaskDto> page = new Page<>();
        SysUser loginUser = SecurityUtils.getLoginUser().getUser();
        String userId = String.valueOf(loginUser.getUserId());
        int pageNum = Objects.isNull(queryVo.getPageNum()) || queryVo.getPageNum() < 1 ? 1 : queryVo.getPageNum();
        int pageSize = Objects.isNull(queryVo.getPageSize()) || queryVo.getPageSize() < 1 ? 10 : queryVo.getPageSize();
        String keyword = StringUtils.trim(queryVo.getName());
        String status = StringUtils.trim(queryVo.getStatus());
        String relation = StringUtils.trim(queryVo.getRelation());

        // relation：started-只看我发起 approved-只看我审批 其它（含空）-两者合并
        Set<String> startedIds = new LinkedHashSet<>();
        Set<String> approvedIds = new LinkedHashSet<>();
        if (!"approved".equalsIgnoreCase(relation)) {
            for (HistoricProcessInstance hisIns : historyService.createHistoricProcessInstanceQuery()
                    .startedBy(userId).list()) {
                startedIds.add(hisIns.getId());
            }
        }
        if (!"started".equalsIgnoreCase(relation)) {
            approvedIds.addAll(collectApprovedInstanceIds(userId));
        }
        // 同一流程既由我发起、也被我审批过时只保留一条记录，用关系标记区分
        Set<String> allIds = new LinkedHashSet<>(startedIds);
        allIds.addAll(approvedIds);

        List<FlowTaskDto> matched = new ArrayList<>();
        if (CollectionUtils.isNotEmpty(allIds)) {
            List<HistoricProcessInstance> instances = historyService.createHistoricProcessInstanceQuery()
                    .processInstanceIds(allIds).list();
            // 按提交时间倒序，与我发起的列表保持一致的浏览习惯
            instances.sort((a, b) -> {
                if (Objects.isNull(a.getStartTime()) || Objects.isNull(b.getStartTime())) {
                    return 0;
                }
                return b.getStartTime().compareTo(a.getStartTime());
            });
            for (HistoricProcessInstance hisIns : instances) {
                FlowTaskDto item = buildMyProcessItem(hisIns);
                item.setStartedByMe(startedIds.contains(hisIns.getId()));
                item.setApprovedByMe(approvedIds.contains(hisIns.getId()));
                if (Boolean.TRUE.equals(item.getApprovedByMe())) {
                    fillMyApprovalInfo(item, hisIns.getId(), userId);
                }
                if (!matchTraceFilter(item, keyword, status)) {
                    continue;
                }
                matched.add(item);
            }
        }
        page.setTotal(matched.size());
        int fromIndex = Math.min(pageSize * (pageNum - 1), matched.size());
        int toIndex = Math.min(fromIndex + pageSize, matched.size());
        page.setRecords(new ArrayList<>(matched.subList(fromIndex, toIndex)));
        return AjaxResult.success(page);
    }

    /**
     * 收集“我参与审批”的流程实例：办理人/委托人是我（含转办），或我作为加签受邀人已发表意见
     *
     * @param userId 当前用户编号
     * @return 流程实例编号集合
     */
    private Set<String> collectApprovedInstanceIds(String userId) {
        Set<String> ids = new LinkedHashSet<>();
        List<HistoricTaskInstance> candidates = new ArrayList<>();
        // 1. 我办理过的任务（转办给我、加签后由我办结都会落在这里）
        candidates.addAll(historyService.createHistoricTaskInstanceQuery()
                .taskAssignee(userId).list());
        // 2. 委派场景：任务所有权在我（原办理人）
        candidates.addAll(historyService.createHistoricTaskInstanceQuery()
                .taskOwner(userId).list());
        // 3. 加签场景：我作为“候选用户”被邀请。
        //    这里只查候选用户、不查候选角色，避免同角色成员把整个流程都当成“我审批”。
        candidates.addAll(historyService.createHistoricTaskInstanceQuery()
                .taskCandidateUser(userId).list());

        for (HistoricTaskInstance task : candidates) {
            if (StringUtils.isBlank(task.getProcessInstanceId())
                    || ids.contains(task.getProcessInstanceId())) {
                continue;
            }
            // 已办结，或我确实提交过意见，才计为“我审批过”；
            // 仅指派给我但尚未处理的任务属于待办，不进入流程跟踪的审批记录
            if (Objects.nonNull(task.getEndTime()) || hasMyComment(task.getId(), userId)) {
                ids.add(task.getProcessInstanceId());
            }
        }
        return ids;
    }

    /**
     * 判断任务下是否存在当前用户提交的意见
     *
     * @param taskId 任务编号
     * @param userId 当前用户编号
     * @return 是否存在
     */
    private boolean hasMyComment(String taskId, String userId) {
        try {
            List<Comment> comments = taskService.getTaskComments(taskId);
            if (CollectionUtils.isEmpty(comments)) {
                return false;
            }
            for (Comment comment : comments) {
                if (userId.equals(comment.getUserId())) {
                    return true;
                }
            }
        } catch (Exception e) {
            log.warn("读取任务 {} 的意见失败：{}", taskId, e.getMessage());
        }
        return false;
    }

    /**
     * 填充当前用户在该流程中最近一次处理的节点与时间（仅用于合并列表展示）
     *
     * @param item     列表记录
     * @param procInsId 流程实例编号
     * @param userId   当前用户编号
     */
    private void fillMyApprovalInfo(FlowTaskDto item, String procInsId, String userId) {
        List<HistoricTaskInstance> myTasks = historyService.createHistoricTaskInstanceQuery()
                .processInstanceId(procInsId)
                .taskAssignee(userId)
                .orderByHistoricTaskInstanceEndTime()
                .desc()
                .list();
        if (CollectionUtils.isEmpty(myTasks)) {
            return;
        }
        for (HistoricTaskInstance task : myTasks) {
            if (Objects.nonNull(task.getEndTime())) {
                item.setMyTaskName(task.getName());
                item.setMyFinishTime(task.getEndTime());
                return;
            }
        }
        // 尚未办结：退化为最近一次待办节点
        item.setMyTaskName(myTasks.get(0).getName());
    }

    /**
     * 合并列表的过滤条件：流程名称（含发起时填写的主题）与运行状态
     *
     * @param item    列表记录
     * @param keyword 名称关键字
     * @param status  运行状态
     * @return 是否命中
     */
    private boolean matchTraceFilter(FlowTaskDto item, String keyword, String status) {
        if (StringUtils.isNotBlank(keyword)) {
            boolean nameMatched = (StringUtils.isNotBlank(item.getProcDefName()) && item.getProcDefName().contains(keyword))
                    || (StringUtils.isNotBlank(item.getProcInstName()) && item.getProcInstName().contains(keyword));
            if (!nameMatched) {
                return false;
            }
        }
        boolean running = Boolean.TRUE.equals(item.getActiveTask());
        if ("running".equalsIgnoreCase(status)) {
            return running;
        }
        if ("completed".equalsIgnoreCase(status)) {
            return !running;
        }
        return true;
    }

    /**
     * 取消申请
     * 目前实现方式: 直接将当前流程变更为已完成
     *
     * @param flowTaskVo
     * @return
     */
    @Override
    public AjaxResult stopProcess(FlowTaskVo flowTaskVo) {
        List<Task> task = taskService.createTaskQuery().processInstanceId(flowTaskVo.getInstanceId()).list();
        if (CollectionUtils.isEmpty(task)) {
            throw new CustomException("流程未启动或已执行完成，取消申请失败");
        }
        // 获取当前流程实例
        ProcessInstance processInstance = runtimeService.createProcessInstanceQuery()
                .processInstanceId(flowTaskVo.getInstanceId())
                .singleResult();
        BpmnModel bpmnModel = repositoryService.getBpmnModel(processInstance.getProcessDefinitionId());
        if (Objects.nonNull(bpmnModel)) {
            Process process = bpmnModel.getMainProcess();
            List<EndEvent> endNodes = process.findFlowElementsOfType(EndEvent.class, false);
            if (CollectionUtils.isNotEmpty(endNodes)) {
                // TODO 取消流程为什么要设置流程发起人?
//                SysUser loginUser = SecurityUtils.getLoginUser().getUser();
//                Authentication.setAuthenticatedUserId(loginUser.getUserId().toString());

//                taskService.addComment(task.getId(), processInstance.getProcessInstanceId(), FlowComment.STOP.getType(),
//                        StringUtils.isBlank(flowTaskVo.getComment()) ? "取消申请" : flowTaskVo.getComment());
                // 获取当前流程最后一个节点
                String endId = endNodes.get(0).getId();
                List<Execution> executions = runtimeService.createExecutionQuery()
                        .parentId(processInstance.getProcessInstanceId()).list();
                List<String> executionIds = new ArrayList<>();
                executions.forEach(execution -> executionIds.add(execution.getId()));
                // 变更流程为已结束状态
                runtimeService.createChangeActivityStateBuilder()
                        .moveExecutionsToSingleActivityId(executionIds, endId).changeState();
            }
        }

        return AjaxResult.success();
    }

    /**
     * 中止流程：仅在流程被驳回到起始（填写申请）节点时允许。
     * 立即删除运行实例，终止所有活动节点与后续步骤；重复触发幂等返回，不抛异常。
     */
    @Transactional(rollbackFor = Exception.class)
    @Override
    public AjaxResult abortProcess(FlowTaskVo flowTaskVo) {
        String procInsId = flowTaskVo == null ? null : flowTaskVo.getInstanceId();
        if (StringUtils.isBlank(procInsId)) {
            throw new CustomException("流程实例ID不能为空");
        }
        ProcessInstance running = runtimeService.createProcessInstanceQuery()
                .processInstanceId(procInsId).singleResult();
        if (running == null) {
            HistoricProcessInstance hisIns = historyService.createHistoricProcessInstanceQuery()
                    .processInstanceId(procInsId).singleResult();
            if (hisIns != null && FLOW_ABORT_REASON.equals(hisIns.getDeleteReason())) {
                return AjaxResult.success(FLOW_ABORT_REASON);
            }
            return AjaxResult.error("流程未运行或已中止，无需重复操作");
        }
        List<Task> activeTasks = taskService.createTaskQuery().processInstanceId(procInsId).list();
        if (CollectionUtils.isEmpty(activeTasks)) {
            return AjaxResult.error("流程未运行或已中止，无需重复操作");
        }
        // 仅当当前停留在起始/填写申请节点时（正常发起会自动跳过，停留该节点说明被驳回）允许中止
        Task applyTask = null;
        for (Task activeTask : activeTasks) {
            String procDefKey = resolveProcDefKey(activeTask.getProcessDefinitionId());
            if (flowNodeService.isInitiatorNode(procDefKey, activeTask.getTaskDefinitionKey())) {
                applyTask = activeTask;
                break;
            }
        }
        if (applyTask == null) {
            throw new CustomException("仅在流程被驳回到起始节点时允许中止流程");
        }
        // 权限校验：办理人本人 / 有效代办代理人
        FlowTodoAuthorization proxyAuth = assertCanHandleTask(applyTask, "中止流程");
        // 中止留痕需在删除运行实例前写入，否则任务已被清除
        String abortComment = StringUtils.isBlank(flowTaskVo.getComment()) ? FLOW_ABORT_REASON : flowTaskVo.getComment();
        taskService.addComment(applyTask.getId(), procInsId, FlowComment.STOP.getType(), abortComment);
        addProxyTrace(applyTask, proxyAuth, "中止了流程");
        runtimeService.deleteProcessInstance(procInsId, FLOW_ABORT_REASON);
        return AjaxResult.success(FLOW_ABORT_REASON);
    }

    /**
     * 撤回流程  目前存在错误
     *
     * @param flowTaskVo
     * @return
     */
    @Override
    public AjaxResult revokeProcess(FlowTaskVo flowTaskVo) {
        Task task = taskService.createTaskQuery()
                .processInstanceId(flowTaskVo.getInstanceId())
                .singleResult();
        if (task == null) {
            throw new CustomException("流程未启动或已执行完成，无法撤回");
        }

        SysUser loginUser = SecurityUtils.getLoginUser().getUser();
        List<HistoricTaskInstance> htiList = historyService.createHistoricTaskInstanceQuery()
                .processInstanceId(task.getProcessInstanceId())
                .orderByTaskCreateTime()
                .asc()
                .list();
        String myTaskId = null;
        for (HistoricTaskInstance hti : htiList) {
            if (loginUser.getUserId().toString().equals(hti.getAssignee())) {
                myTaskId = hti.getId();
                break;
            }
        }
        if (null == myTaskId) {
            throw new CustomException("该任务非当前用户提交，无法撤回");
        }
        List<HistoricTaskInstance> historicTaskInstanceList = historyService
                .createHistoricTaskInstanceQuery()
                .processInstanceId(task.getProcessInstanceId())
                .orderByHistoricTaskInstanceStartTime()
                .asc()
                .list();
        Iterator<HistoricTaskInstance> it = historicTaskInstanceList.iterator();
        //循环节点，获取当前节点的上一节点的key
        String tarKey = "";
        while (it.hasNext()) {
            HistoricTaskInstance his = it.next();
            if (!task.getTaskDefinitionKey().equals(his.getTaskDefinitionKey())) {
                tarKey = his.getTaskDefinitionKey();
            }
        }
        // 跳转节点
        runtimeService.createChangeActivityStateBuilder()
                .processInstanceId(flowTaskVo.getInstanceId())
                .moveActivityIdTo(task.getTaskDefinitionKey(), tarKey)
                .changeState();
        applyNodeAssignees(flowTaskVo.getInstanceId());

        return AjaxResult.success();
    }

    /**
     * 代办任务列表
     *
     * @param queryVo 请求参数
     * @return
     */
    @Override
    public AjaxResult todoList(FlowQueryVo queryVo) {
        Page<FlowTaskDto> page = new Page<>();
        SysUser sysUser = SecurityUtils.getLoginUser().getUser();
        String userId = sysUser.getUserId().toString();
        List<String> roleIds = sysUser.getRoles().stream()
                .map(role -> role.getRoleId().toString())
                .collect(Collectors.toList());

        // ① 我自己的待办（办理人 + 候选角色 + 候选用户/加签邀请人）
        // 说明：Flowable 中每个 or()...endOr() 是独立的 OR 分组，分组之间用 AND 连接，
        // taskCandidateOrAssigned 内部生成 (ASSIGNEE_ = userId OR 候选用户/候选组命中)；
        // ignoreAssigneeValue() 放开候选分支对 ASSIGNEE_ is null 的限制，
        // 使加签征询期间任务仍留在原办理人身上时，受邀候选人也能在待办中看到。
        TaskQuery myQuery = taskService.createTaskQuery()
                .active()
                .includeProcessVariables()
                .taskCandidateGroupIn(roleIds)
                .taskCandidateOrAssigned(userId)
                .ignoreAssigneeValue();
        if (StringUtils.isNotBlank(queryVo.getName())) {
            myQuery.processDefinitionNameLike(queryVo.getName());
        }
        List<Task> allTasks = new ArrayList<>(myQuery.orderByTaskCreateTime().desc().list());

        // ② 代办授权：当前人作为代理人，把授权人（指定流程、有效期内）的待办也纳入
        List<FlowTodoAuthorization> effectiveAuths = flowTodoAuthService.listEffectiveForProxy(sysUser.getUserId());
        if (!effectiveAuths.isEmpty()) {
            // 按流程KEY分组：procDefKey -> 授权人ID集合
            Map<String, Set<String>> authorizersByProcDef = new HashMap<>();
            for (FlowTodoAuthorization auth : effectiveAuths) {
                if (auth.getAuthorizerId() == null || StringUtils.isBlank(auth.getProcDefKeys())) {
                    continue;
                }
                for (String key : auth.getProcDefKeys().split(",")) {
                    String k = key.trim();
                    if (StringUtils.isBlank(k)) {
                        continue;
                    }
                    authorizersByProcDef.computeIfAbsent(k, s -> new HashSet<>())
                            .add(String.valueOf(auth.getAuthorizerId()));
                }
            }
            if (!authorizersByProcDef.isEmpty()) {
                // 按 assignee 批量查这些授权人的活动任务
                Set<String> allAuthorizerIds = new HashSet<>();
                authorizersByProcDef.values().forEach(allAuthorizerIds::addAll);
                List<Task> authorizedTasks = taskService.createTaskQuery()
                        .active()
                        .includeProcessVariables()
                        .taskAssigneeIds(new ArrayList<>(allAuthorizerIds))
                        .orderByTaskCreateTime().desc().list();
                // 过滤：任务流程KEY需在该授权人被授权的KEY范围内，且不与已有任务重复
                Set<String> existingIds = new HashSet<>();
                for (Task t : allTasks) {
                    existingIds.add(t.getId());
                }
                for (Task t : authorizedTasks) {
                    if (existingIds.contains(t.getId())) {
                        continue;
                    }
                    String procDefKey = resolveProcDefKey(t.getProcessDefinitionId());
                    Set<String> keys = authorizersByProcDef.get(procDefKey);
                    if (keys != null && keys.contains(t.getAssignee())) {
                        allTasks.add(t);
                        existingIds.add(t.getId());
                    }
                }
            }
        }

        // 按创建时间统一排序
        allTasks.sort((a, b) -> {
            if (a.getCreateTime() == null && b.getCreateTime() == null) {
                return 0;
            }
            if (a.getCreateTime() == null) {
                return 1;
            }
            if (b.getCreateTime() == null) {
                return -1;
            }
            return b.getCreateTime().compareTo(a.getCreateTime());
        });

        // 统一分页
        int total = allTasks.size();
        int pageNum = Objects.isNull(queryVo.getPageNum()) || queryVo.getPageNum() < 1 ? 1 : queryVo.getPageNum();
        int pageSize = Objects.isNull(queryVo.getPageSize()) || queryVo.getPageSize() < 1 ? 10 : queryVo.getPageSize();
        int fromIndex = Math.min(pageSize * (pageNum - 1), total);
        int toIndex = Math.min(fromIndex + pageSize, total);
        List<Task> pageTasks = fromIndex >= toIndex ? new ArrayList<>() : allTasks.subList(fromIndex, toIndex);

        List<FlowTaskDto> flowList = new ArrayList<>();
        for (Task task : pageTasks) {
            FlowTaskDto flowTask = buildFlowTaskDto(task);
            // 标记代办来源
            FlowTodoAuthorization proxyAuth = findAuthForTask(task);
            if (proxyAuth != null) {
                flowTask.setDelegated(true);
                flowTask.setDelegatedFromName(StringUtils.defaultIfBlank(
                        proxyAuth.getAuthorizerName(), getUserName(proxyAuth.getAuthorizerId() == null ? null : String.valueOf(proxyAuth.getAuthorizerId()))));
            }
            flowList.add(flowTask);
        }

        page.setTotal(total);
        page.setRecords(flowList);
        return AjaxResult.success(page);
    }

    /** 取流程定义KEY */
    private String resolveProcDefKey(String procDefId) {
        if (StringUtils.isBlank(procDefId)) {
            return null;
        }
        ProcessDefinition pd = repositoryService.createProcessDefinitionQuery()
                .processDefinitionId(procDefId).singleResult();
        return pd == null ? null : pd.getKey();
    }

    /**
     * 解析流程主题展示值：
     * - 发起时填写了主题（如「测试v4差旅1222」）→ 原样展示；
     * - 系统默认名（「流程名 - 若依 - yyyy-MM-dd HH:mm」）→ 回退为流程中文名，
     *   避免把系统生成的「若依 - 时间」尾缀误当作主题展示。
     */
    private String resolveProcessSubject(String instName) {
        if (StringUtils.isBlank(instName)) {
            return "";
        }
        // 系统默认名格式「流程名 - 若依 - 时间」表示发起时未填写主题，返回空，由前端显示「—」
        String[] parts = instName.split(" - 若依 - ");
        if (parts.length == 2 && StringUtils.isNotBlank(parts[0])
                && parts[1].matches("\\d{4}-\\d{2}-\\d{2} \\d{2}:\\d{2}")) {
            return "";
        }
        return instName;
    }

    /** 组装待办 DTO（原 todoList 的单条组装逻辑） */
    private FlowTaskDto buildFlowTaskDto(Task task) {
        FlowTaskDto flowTask = new FlowTaskDto();
        flowTask.setTaskId(task.getId());
        flowTask.setTaskDefKey(task.getTaskDefinitionKey());
        flowTask.setCreateTime(task.getCreateTime());
        flowTask.setProcDefId(task.getProcessDefinitionId());
        flowTask.setExecutionId(task.getExecutionId());
        flowTask.setTaskName(task.getName());
        // 当前参与者：办理人优先，未签收的候选任务回退到候选用户/候选组
        flowTask.setAssigneeName(resolveTaskAssigneeName(task));
        ProcessDefinition pd = repositoryService.createProcessDefinitionQuery()
                .processDefinitionId(task.getProcessDefinitionId()).singleResult();
        if (pd != null) {
            flowTask.setDeployId(pd.getDeploymentId());
            flowTask.setProcDefName(pd.getName());
            flowTask.setProcDefKey(pd.getKey());
            flowTask.setProcDefVersion(pd.getVersion());
        }
        flowTask.setProcInsId(task.getProcessInstanceId());
        HistoricProcessInstance historicProcessInstance = historyService.createHistoricProcessInstanceQuery()
                .processInstanceId(task.getProcessInstanceId()).singleResult();
        if (historicProcessInstance != null && StringUtils.isNotBlank(historicProcessInstance.getStartUserId())) {
            SysUser startUser = sysUserService.selectUserById(Long.parseLong(historicProcessInstance.getStartUserId()));
            if (startUser != null) {
                flowTask.setStartUserId(startUser.getUserId().toString());
                flowTask.setStartUserName(startUser.getNickName());
                flowTask.setStartDeptName(Objects.nonNull(startUser.getDept()) ? startUser.getDept().getDeptName() : "");
                flowTask.setStartCompanyName(Objects.nonNull(startUser.getDept()) ? resolveCompanyName(startUser.getDept()) : "");
            }
            flowTask.setProcInstName(resolveProcessSubject(historicProcessInstance.getName()));
            flowTask.setApplyTime(historicProcessInstance.getStartTime());
        }
        applyStartIdentity(flowTask, task.getProcessInstanceId());
        flowTask.setTaskCreateTime(task.getCreateTime());
        if (Objects.nonNull(task.getCreateTime())) {
            flowTask.setStayText(getDate(System.currentTimeMillis() - task.getCreateTime().getTime()));
        }
        return flowTask;
    }

    /**
     * 解析任务的当前参与者展示名：
     * 1) 已签收任务取办理人（assignee）姓名；
     * 2) 未签收的候选任务回退到候选用户/候选组名称，多个用"、"拼接。
     */
    private String resolveTaskAssigneeName(Task task) {
        if (Objects.isNull(task)) {
            return "";
        }
        if (StringUtils.isNotBlank(task.getAssignee())) {
            return resolveUserDisplayName(task.getAssignee());
        }
        // 候选用户/候选组：任务尚未签收时也能展示可办理的人
        List<String> names = new ArrayList<>();
        try {
            List<IdentityLink> links = taskService.getIdentityLinksForTask(task.getId());
            if (CollectionUtils.isNotEmpty(links)) {
                for (IdentityLink link : links) {
                    if (!"candidate".equals(link.getType())) {
                        continue;
                    }
                    if (StringUtils.isNotBlank(link.getUserId())) {
                        names.add(resolveUserDisplayName(link.getUserId()));
                    }
                    if (StringUtils.isNotBlank(link.getGroupId())) {
                        names.add(resolveGroupDisplayName(link.getGroupId()));
                    }
                }
            }
        } catch (Exception e) {
            log.warn("解析任务 {} 候选参与者失败", task.getId(), e);
        }
        return String.join("、", names);
    }


    /**
     * 已办任务列表
     *
     * @param queryVo 请求参数
     * @return
     */
    @Override
    public AjaxResult finishedList(FlowQueryVo queryVo) {
        Page<FlowTaskDto> page = new Page<>();
        Long userId = SecurityUtils.getLoginUser().getUser().getUserId();
        int pageNum = Objects.isNull(queryVo.getPageNum()) || queryVo.getPageNum() < 1 ? 1 : queryVo.getPageNum();
        int pageSize = Objects.isNull(queryVo.getPageSize()) || queryVo.getPageSize() < 1 ? 10 : queryVo.getPageSize();
        HistoricTaskInstanceQuery taskInstanceQuery = historyService.createHistoricTaskInstanceQuery()
                .includeProcessVariables()
                .finished()
                .taskAssignee(userId.toString())
                .orderByHistoricTaskInstanceEndTime()
                .desc();
        // 支持按流程名称模糊检索（“流程跟踪-我审批”页面的搜索条件）
        if (StringUtils.isNotBlank(queryVo.getName())) {
            taskInstanceQuery.processDefinitionNameLike("%" + StringUtils.trim(queryVo.getName()) + "%");
        }
        List<HistoricTaskInstance> historicTaskInstanceList = taskInstanceQuery.listPage(pageSize * (pageNum - 1), pageSize);
        List<FlowTaskDto> hisTaskList = new ArrayList<>();
        for (HistoricTaskInstance histTask : historicTaskInstanceList) {
            FlowTaskDto flowTask = new FlowTaskDto();
            // 当前流程信息
            flowTask.setTaskId(histTask.getId());
            // 审批人员信息
            flowTask.setCreateTime(histTask.getCreateTime());
            flowTask.setFinishTime(histTask.getEndTime());
            flowTask.setDuration(getDate(histTask.getDurationInMillis()));
            flowTask.setProcDefId(histTask.getProcessDefinitionId());
            flowTask.setTaskDefKey(histTask.getTaskDefinitionKey());
            flowTask.setTaskName(histTask.getName());
            // 当前参与者：已办任务取办理人姓名
            if (StringUtils.isNotBlank(histTask.getAssignee())) {
                flowTask.setAssigneeName(resolveUserDisplayName(histTask.getAssignee()));
            }

            // 流程定义信息
            ProcessDefinition pd = repositoryService.createProcessDefinitionQuery()
                    .processDefinitionId(histTask.getProcessDefinitionId())
                    .singleResult();
            if (Objects.nonNull(pd)) {
                flowTask.setDeployId(pd.getDeploymentId());
                flowTask.setProcDefName(pd.getName());
                flowTask.setProcDefVersion(pd.getVersion());
                flowTask.setCategory(pd.getCategory());
            }
            flowTask.setProcInsId(histTask.getProcessInstanceId());
            flowTask.setHisProcInsId(histTask.getProcessInstanceId());

            // 流程发起人信息
            HistoricProcessInstance historicProcessInstance = historyService.createHistoricProcessInstanceQuery()
                    .processInstanceId(histTask.getProcessInstanceId())
                    .singleResult();
            flowTask.setTaskCreateTime(histTask.getCreateTime());
            if (Objects.nonNull(histTask.getDurationInMillis())) {
                flowTask.setStayText(getDate(histTask.getDurationInMillis()));
            }
            if (Objects.nonNull(historicProcessInstance)) {
                flowTask.setProcInstName(resolveProcessSubject(historicProcessInstance.getName()));
                flowTask.setApplyTime(historicProcessInstance.getStartTime());
                if (StringUtils.isNotBlank(historicProcessInstance.getStartUserId())) {
                    SysUser startUser = sysUserService.selectUserById(Long.parseLong(historicProcessInstance.getStartUserId()));
                    if (Objects.nonNull(startUser)) {
                        flowTask.setStartUserId(startUser.getNickName());
                        flowTask.setStartUserName(startUser.getNickName());
                        flowTask.setStartDeptName(Objects.nonNull(startUser.getDept()) ? startUser.getDept().getDeptName() : "");
                        flowTask.setStartCompanyName(Objects.nonNull(startUser.getDept()) ? resolveCompanyName(startUser.getDept()) : "");
                    }
                }
                applyStartIdentity(flowTask, historicProcessInstance.getId());
            }
            hisTaskList.add(flowTask);
        }
        page.setTotal(taskInstanceQuery.count());
        page.setRecords(hisTaskList);
        return AjaxResult.success(page);
    }

    private static <T> Predicate<T> distinctByKey(Function<? super T, ?> keyExtractor) {
        Set<Object> seen = ConcurrentHashMap.newKeySet();
        return t -> seen.add(keyExtractor.apply(t));
    }

    /**
     * 流程历史流转记录
     *
     * @param procInsId 流程实例Id
     * @return
     */
    @Override
    public AjaxResult flowRecord(String procInsId, String deployId) {
        Map<String, Object> map = new HashMap<String, Object>();
        if (StringUtils.isNotBlank(procInsId)) {
            // 流程发起人：发起节点（如「填写申请」）无 assignee 时用它回填操作人
            SysUser startUser = null;
            HistoricProcessInstance recordProcIns = historyService.createHistoricProcessInstanceQuery()
                    .processInstanceId(procInsId).singleResult();
            if (Objects.nonNull(recordProcIns) && StringUtils.isNotBlank(recordProcIns.getStartUserId())
                    && StringUtils.isNumeric(recordProcIns.getStartUserId())) {
                startUser = sysUserService.selectUserById(Long.valueOf(recordProcIns.getStartUserId()));
            }
            List<HistoricActivityInstance> list = historyService
                    .createHistoricActivityInstanceQuery()
                    .processInstanceId(procInsId)
                    .orderByHistoricActivityInstanceStartTime()
                    .desc().list();
            // 一次性读取流程全部评论，避免循环内重复查询；加签意见(type=8)单独作为历史记录展示
            List<Comment> allComments = taskService.getProcessInstanceComments(procInsId);
            // 任务ID -> 审批节点名称，用于给独立的加签记录标注所属审批节点
            Map<String, String> taskActivityName = new HashMap<>();
            for (HistoricActivityInstance activity : list) {
                if (StringUtils.isNotBlank(activity.getTaskId())
                        && StringUtils.isNotBlank(activity.getActivityName())) {
                    taskActivityName.put(activity.getTaskId(), activity.getActivityName());
                }
            }
            List<FlowTaskDto> hisFlowList = new ArrayList<>();
            for (HistoricActivityInstance histIns : list) {
                // 展示开始节点
//                if ("startEvent".equals(histIns.getActivityType())) {
//                    FlowTaskDto flowTask = new FlowTaskDto();
//                    // 流程发起人信息
//                    HistoricProcessInstance historicProcessInstance = historyService.createHistoricProcessInstanceQuery()
//                            .processInstanceId(histIns.getProcessInstanceId())
//                            .singleResult();
//                    SysUser startUser = sysUserService.selectUserById(Long.parseLong(historicProcessInstance.getStartUserId()));
//                    flowTask.setTaskName(startUser.getNickName() + "(" + startUser.getDept().getDeptName() + ")发起申请");
//                    flowTask.setFinishTime(histIns.getEndTime());
//                    hisFlowList.add(flowTask);
//                } else if ("endEvent".equals(histIns.getActivityType())) {
//                    FlowTaskDto flowTask = new FlowTaskDto();
//                    flowTask.setTaskName(StringUtils.isNotBlank(histIns.getActivityName()) ? histIns.getActivityName() : "结束");
//                    flowTask.setFinishTime(histIns.getEndTime());
//                    hisFlowList.add(flowTask);
//                } else
                if (StringUtils.isNotBlank(histIns.getTaskId())) {
                    FlowTaskDto flowTask = new FlowTaskDto();
                    flowTask.setTaskId(histIns.getTaskId());
                    flowTask.setTaskName(histIns.getActivityName());
                    flowTask.setCreateTime(histIns.getStartTime());
                    flowTask.setFinishTime(histIns.getEndTime());
                    if (StringUtils.isNotBlank(histIns.getAssignee())) {
                        SysUser sysUser = sysUserService.selectUserById(Long.parseLong(histIns.getAssignee()));
                        flowTask.setAssigneeId(sysUser.getUserId());
                        flowTask.setAssigneeName(sysUser.getNickName());
                        flowTask.setDeptName(Objects.nonNull(sysUser.getDept()) ? sysUser.getDept().getDeptName() : "");
                    }
                    // 展示审批人员
                    List<HistoricIdentityLink> linksForTask = historyService.getHistoricIdentityLinksForTask(histIns.getTaskId());
                    StringBuilder stringBuilder = new StringBuilder();
                    for (HistoricIdentityLink identityLink : linksForTask) {
                        // 获选人,候选组/角色(多个)
                        if ("candidate".equals(identityLink.getType())) {
                            if (StringUtils.isNotBlank(identityLink.getUserId())) {
                                stringBuilder.append(resolveUserDisplayName(identityLink.getUserId())).append(",");
                            }
                            if (StringUtils.isNotBlank(identityLink.getGroupId())) {
                                stringBuilder.append(resolveGroupDisplayName(identityLink.getGroupId())).append(",");
                            }
                        }
                    }
                    if (StringUtils.isNotBlank(stringBuilder)) {
                        flowTask.setCandidate(stringBuilder.substring(0, stringBuilder.length() - 1));
                    }

                    flowTask.setDuration(histIns.getDurationInMillis() == null || histIns.getDurationInMillis() == 0 ? null : getDate(histIns.getDurationInMillis()));
                    // 获取该任务对应的审批意见评论（取最新一条）。加签(type=8)与转办(type=5)不并入历史任务行，
                    // 否则会出现"加签/转办意见配任务办理人/任务结论/任务时间"的错乱，且多条评论会相互覆盖；
                    // 这两类评论改为独立历史记录展示，与真正的审批意见互不干扰。
                    String recordCommentType = null;
                    if (CollectionUtils.isNotEmpty(allComments)) {
                        for (Comment comment : allComments) {
                            if (histIns.getTaskId().equals(comment.getTaskId())
                                    && !FlowComment.ADDSIGN.getType().equals(comment.getType())
                                    && !FlowComment.ASSIGN.getType().equals(comment.getType())) {
                                flowTask.setComment(FlowCommentDto.builder().type(comment.getType()).comment(comment.getFullMessage()).build());
                                recordCommentType = comment.getType();
                                break;
                            }
                        }
                    }
                    // 发起节点（如「填写申请」）由发起人办理，任务无 assignee，
                    // 但留下了 type=1 的发起意见。此时操作人应显示发起人，而不是候选组的原始 key。
                    if (StringUtils.isBlank(flowTask.getAssigneeName())
                            && Objects.nonNull(startUser)
                            && (FlowComment.NORMAL.getType().equals(recordCommentType)
                                || FlowComment.RESUBMIT.getType().equals(recordCommentType)
                                || FlowComment.NOTIFY.getType().equals(recordCommentType))) {
                        flowTask.setAssigneeName(StringUtils.defaultIfBlank(startUser.getNickName(), startUser.getUserName()));
                        flowTask.setDeptName(Objects.nonNull(startUser.getDept()) ? startUser.getDept().getDeptName() : "");
                    }
                    hisFlowList.add(flowTask);
                }
            }
            // 将加签(type=8)与转办(type=5)作为独立历史记录加入，字段取自评论本身：
            // 操作人、时间、意见内容、关联节点、流程实例。两类操作的“由谁转办给谁/邀请了谁”已在意见文本中明确。
            if (CollectionUtils.isNotEmpty(allComments)) {
                for (Comment comment : allComments) {
                    boolean isAddSign = FlowComment.ADDSIGN.getType().equals(comment.getType());
                    boolean isAssign = FlowComment.ASSIGN.getType().equals(comment.getType());
                    if ((!isAddSign && !isAssign) || StringUtils.isBlank(comment.getTaskId())) {
                        continue;
                    }
                    FlowTaskDto opTask = new FlowTaskDto();
                    opTask.setTaskId(comment.getTaskId());
                    opTask.setProcInsId(comment.getProcessInstanceId());
                    opTask.setTaskName(taskActivityName.get(comment.getTaskId()));
                    opTask.setComment(FlowCommentDto.builder()
                            .type(comment.getType()).comment(comment.getFullMessage()).build());
                    opTask.setFinishTime(comment.getTime());
                    // 操作人（转办人/加签人）：评论的 USER_ID_ 即实际操作人
                    if (StringUtils.isNotBlank(comment.getUserId())) {
                        try {
                            SysUser opUser = sysUserService.selectUserById(Long.parseLong(comment.getUserId()));
                            if (Objects.nonNull(opUser)) {
                                opTask.setAssigneeId(opUser.getUserId());
                                opTask.setAssigneeName(opUser.getNickName());
                                opTask.setDeptName(Objects.nonNull(opUser.getDept()) ? opUser.getDept().getDeptName() : "");
                            }
                        } catch (NumberFormatException e) {
                            log.warn("加签/转办记录用户ID格式非法: {}", comment.getUserId());
                        }
                    }
                    hisFlowList.add(opTask);
                }
            }
            // 按时间倒序统一排序：加签/转办记录与历史任务记录混排，保证审批时间线顺序正确
            hisFlowList.sort((a, b) -> {
                Date ta = Objects.nonNull(a.getFinishTime()) ? a.getFinishTime() : a.getCreateTime();
                Date tb = Objects.nonNull(b.getFinishTime()) ? b.getFinishTime() : b.getCreateTime();
                if (Objects.isNull(ta) && Objects.isNull(tb)) {
                    return 0;
                }
                if (Objects.isNull(ta)) {
                    return 1;
                }
                if (Objects.isNull(tb)) {
                    return -1;
                }
                return tb.compareTo(ta);
            });
            map.put("flowList", hisFlowList);
        }
        // 初始化表单为「可选附加」数据：详情页的流转记录/流程图不依赖它，
        // 未挂载主表单（或表单内容异常）时不应阻断整个详情的加载。
        // 前端详情页的表单回显走流程变量中的 formJson，本字段目前无消费方。
        if (StringUtils.isNotBlank(deployId)) {
            SysForm sysForm = sysInstanceFormService.selectSysDeployFormByDeployId(deployId);
            if (Objects.nonNull(sysForm) && StringUtils.isNotBlank(sysForm.getFormContent())) {
                try {
                    map.put("formData", JSONObject.parseObject(sysForm.getFormContent()));
                } catch (Exception e) {
                    log.warn("流程部署 {} 挂载的表单内容解析失败，已忽略表单数据：{}", deployId, e.getMessage());
                }
            } else {
                log.debug("流程部署 {} 未挂载主表单，详情按无表单数据处理", deployId);
            }
        }
        return AjaxResult.success(map);
    }

    /**
     * 流程实例头部信息：发起公司、发起部门、发起人、发起日期、流程名称与编号、当前状态。
     * <p>
     * 详情页按 procInsId 取真实发起信息；发起页（尚未产生实例）按 deployId 取流程定义信息，
     * 发起人取当前登录用户、发起日期取当前时间，状态为“待提交”。
     *
     * @param procInsId 流程实例Id
     * @param deployId  部署Id
     * @return 流程实例头部信息
     */
    @Override
    public AjaxResult procInsInfo(String procInsId, String deployId) {
        if (StringUtils.isBlank(procInsId) && StringUtils.isBlank(deployId)) {
            return AjaxResult.error("流程实例ID与部署ID不能同时为空");
        }
        FlowProcInsInfoVo vo = new FlowProcInsInfoVo();
        if (StringUtils.isNotBlank(procInsId)) {
            HistoricProcessInstance hisIns = historyService.createHistoricProcessInstanceQuery()
                    .processInstanceId(procInsId)
                    .singleResult();
            if (Objects.isNull(hisIns)) {
                return AjaxResult.error("流程实例不存在或已被删除");
            }
            vo.setProcInsId(hisIns.getId());
            // 流程主题即流程实例名称，统一由公共头部展示
            vo.setProcInstName(resolveProcessSubject(hisIns.getName()));
            vo.setProcDefId(hisIns.getProcessDefinitionId());
            vo.setBusinessKey(hisIns.getBusinessKey());
            vo.setStartTime(hisIns.getStartTime());
            vo.setEndTime(hisIns.getEndTime());
            vo.setDeployId(hisIns.getDeploymentId());
            if (Objects.nonNull(hisIns.getDurationInMillis())) {
                vo.setDurationText(getDate(hisIns.getDurationInMillis()));
            }
            // 流程定义信息（定义可能已被删除，取不到时不影响头部展示）
            ProcessDefinition pd = repositoryService.createProcessDefinitionQuery()
                    .processDefinitionId(hisIns.getProcessDefinitionId())
                    .singleResult();
            if (Objects.nonNull(pd)) {
                vo.setProcDefKey(pd.getKey());
                vo.setProcDefName(pd.getName());
                vo.setCategory(pd.getCategory());
                vo.setVersion(pd.getVersion());
                if (StringUtils.isBlank(vo.getDeployId())) {
                    vo.setDeployId(pd.getDeploymentId());
                }
            }
            // 发起人信息（含发起时确认的职位身份）
            fillStartUser(vo, hisIns.getStartUserId(), hisIns.getId());
            // 状态与当前节点
            if (Objects.nonNull(hisIns.getEndTime())) {
                boolean terminated = Objects.nonNull(hisIns.getDeleteReason()) && StringUtils.isNotBlank(hisIns.getDeleteReason());
                vo.setStatus(terminated ? "terminated" : "completed");
                vo.setStatusText(terminated ? "已终止" : "已结束");
            } else {
                vo.setStatus("running");
                vo.setStatusText("审批中");
                List<Task> currentTasks = taskService.createTaskQuery().processInstanceId(procInsId).active().list();
                if (CollectionUtils.isNotEmpty(currentTasks)) {
                    List<String> names = currentTasks.stream()
                            .map(task -> StringUtils.isNotBlank(task.getName()) ? task.getName() : task.getTaskDefinitionKey())
                            .distinct()
                            .collect(Collectors.toList());
                    vo.setCurrentTasks(names);
                    vo.setCurrentTaskNames(String.join("、", names));
                }
            }
            return AjaxResult.success(vo);
        }
        // 发起页：只有部署ID，尚无流程实例
        ProcessDefinition pd = repositoryService.createProcessDefinitionQuery()
                .deploymentId(deployId)
                .singleResult();
        if (Objects.isNull(pd)) {
            return AjaxResult.error("流程定义不存在或已删除，请重新进入发起页面");
        }
        vo.setDeployId(pd.getDeploymentId());
        vo.setProcDefId(pd.getId());
        vo.setProcDefKey(pd.getKey());
        vo.setProcDefName(pd.getName());
        vo.setCategory(pd.getCategory());
        vo.setVersion(pd.getVersion());
        vo.setStartTime(new Date());
        vo.setStatus("draft");
        vo.setStatusText("待提交");
        SysUser loginUser = SecurityUtils.getLoginUser().getUser();
        fillStartUser(vo, Objects.nonNull(loginUser) ? loginUser.getUserId().toString() : null);
        return AjaxResult.success(vo);
    }

    /**
     * 填充发起人/发起部门/发起公司信息
     *
     * @param vo          头部信息
     * @param startUserId 发起人用户ID，可能为空（历史数据缺失）
     */
    private void fillStartUser(FlowProcInsInfoVo vo, String startUserId) {
        fillStartUser(vo, startUserId, null);
    }

    private void fillStartUser(FlowProcInsInfoVo vo, String startUserId, String procInsId) {
        if (StringUtils.isBlank(startUserId)) {
            return;
        }
        try {
            SysUser startUser = sysUserService.selectUserById(Long.parseLong(startUserId));
            if (Objects.isNull(startUser)) {
                return;
            }
            vo.setStartUserId(startUser.getUserId().toString());
            vo.setStartUserName(StringUtils.isNotBlank(startUser.getNickName()) ? startUser.getNickName() : startUser.getUserName());
            vo.setStartUserAccount(startUser.getUserName());
            SysDept dept = startUser.getDept();
            if (Objects.nonNull(dept)) {
                vo.setStartDeptId(dept.getDeptId());
                vo.setStartDeptName(dept.getDeptName());
                vo.setStartCompanyName(resolveCompanyName(dept));
            }
        } catch (NumberFormatException e) {
            log.warn("流程发起人ID格式非法: {}", startUserId);
        }
        applyStartIdentity(vo, procInsId);
    }

    /** 读取历史流程变量，把发起时确认的职位身份同步回显到发起记录与详情头部 */
    private Map<String, Object> resolveStartIdentityVars(String procInsId) {
        Map<String, Object> vars = new HashMap<>();
        if (StringUtils.isBlank(procInsId)) {
            return vars;
        }
        try {
            List<HistoricVariableInstance> list = historyService.createHistoricVariableInstanceQuery()
                    .processInstanceId(procInsId).list();
            if (CollectionUtils.isNotEmpty(list)) {
                for (HistoricVariableInstance item : list) {
                    if (item != null && StringUtils.isNotBlank(item.getVariableName())) {
                        vars.put(item.getVariableName(), item.getValue());
                    }
                }
            }
        } catch (Exception e) {
            log.warn("读取流程实例 {} 发起身份变量失败：{}", procInsId, e.getMessage());
        }
        return vars;
    }

    private void applyStartIdentity(FlowTaskDto dto, String procInsId) {
        Map<String, Object> vars = resolveStartIdentityVars(procInsId);
        Object identity = vars.get(FlowStartVariableProvider.VAR_START_IDENTITY);
        if (identity == null) {
            return;
        }
        dto.setStartIdentity(String.valueOf(identity));
        dto.setStartPositionName(Objects.toString(vars.get(FlowStartVariableProvider.VAR_START_POSITION_NAME), ""));
        Object company = vars.get(FlowStartVariableProvider.VAR_START_COMPANY_NAME);
        if (company != null) {
            dto.setStartCompanyName(String.valueOf(company));
        }
        Object dept = vars.get(FlowStartVariableProvider.VAR_START_DEPT_NAME);
        if (dept != null) {
            dto.setStartDeptName(String.valueOf(dept));
        }
    }

    private void applyStartIdentity(FlowProcInsInfoVo vo, String procInsId) {
        Map<String, Object> vars = resolveStartIdentityVars(procInsId);
        Object identity = vars.get(FlowStartVariableProvider.VAR_START_IDENTITY);
        if (identity == null) {
            return;
        }
        vo.setStartIdentity(String.valueOf(identity));
        vo.setStartPositionName(Objects.toString(vars.get(FlowStartVariableProvider.VAR_START_POSITION_NAME), ""));
        Object company = vars.get(FlowStartVariableProvider.VAR_START_COMPANY_NAME);
        if (company != null) {
            vo.setStartCompanyName(String.valueOf(company));
        }
        Object dept = vars.get(FlowStartVariableProvider.VAR_START_DEPT_NAME);
        if (dept != null) {
            vo.setStartDeptName(String.valueOf(dept));
        }
    }

    /**
     * 取部门树顶级节点作为“发起公司”，取不到时退回当前部门名称
     *
     * @param dept 用户所属部门
     * @return 公司名称
     */
    private String resolveCompanyName(SysDept dept) {
        if (Objects.isNull(dept)) {
            return "";
        }
        String ancestors = dept.getAncestors();
        if (StringUtils.isNotBlank(ancestors)) {
            for (String id : ancestors.split(",")) {
                if (StringUtils.isBlank(id) || "0".equals(id.trim())) {
                    continue;
                }
                try {
                    SysDept root = sysDeptService.selectDeptById(Long.parseLong(id.trim()));
                    if (Objects.nonNull(root) && StringUtils.isNotBlank(root.getDeptName())) {
                        return root.getDeptName();
                    }
                } catch (NumberFormatException e) {
                    log.warn("部门祖级列表ID格式非法: {}", ancestors);
                    break;
                }
            }
        }
        return StringUtils.isNotBlank(dept.getDeptName()) ? dept.getDeptName() : "";
    }

    /**
     * 根据任务ID查询挂载的表单信息
     *
     * @param taskId 任务Id
     * @return
     */
    @Override
    public AjaxResult getTaskForm(String taskId) {        Task task = taskService.createTaskQuery().taskId(taskId).singleResult();
        SysForm sysForm = sysFormService.selectSysFormById(Long.parseLong(task.getFormKey()));
        return AjaxResult.success(sysForm.getFormContent());
    }

    /**
     * 获取流程过程图
     *
     * @param processId
     * @return
     */
    @Override
    public InputStream diagram(String processId) {
        String processDefinitionId;
        // 获取当前的流程实例
        ProcessInstance processInstance = runtimeService.createProcessInstanceQuery().processInstanceId(processId).singleResult();
        // 如果流程已经结束，则得到结束节点
        if (Objects.isNull(processInstance)) {
            HistoricProcessInstance pi = historyService.createHistoricProcessInstanceQuery().processInstanceId(processId).singleResult();

            processDefinitionId = pi.getProcessDefinitionId();
        } else {// 如果流程没有结束，则取当前活动节点
            // 根据流程实例ID获得当前处于活动状态的ActivityId合集
            ProcessInstance pi = runtimeService.createProcessInstanceQuery().processInstanceId(processId).singleResult();
            processDefinitionId = pi.getProcessDefinitionId();
        }

        // 获得活动的节点
        List<HistoricActivityInstance> highLightedFlowList = historyService.createHistoricActivityInstanceQuery().processInstanceId(processId).orderByHistoricActivityInstanceStartTime().asc().list();

        List<String> highLightedFlows = new ArrayList<>();
        List<String> highLightedNodes = new ArrayList<>();
        //高亮线
        for (HistoricActivityInstance tempActivity : highLightedFlowList) {
            if ("sequenceFlow".equals(tempActivity.getActivityType())) {
                //高亮线
                highLightedFlows.add(tempActivity.getActivityId());
            } else {
                //高亮节点
                highLightedNodes.add(tempActivity.getActivityId());
            }
        }

        //获取流程图
        BpmnModel bpmnModel = repositoryService.getBpmnModel(processDefinitionId);
        ProcessEngineConfiguration configuration = processEngine.getProcessEngineConfiguration();
        //获取自定义图片生成器
        ProcessDiagramGenerator diagramGenerator = new CustomProcessDiagramGenerator();
        InputStream in = diagramGenerator.generateDiagram(bpmnModel, "png", highLightedNodes, highLightedFlows, configuration.getActivityFontName(),
                configuration.getLabelFontName(), configuration.getAnnotationFontName(), configuration.getClassLoader(), 1.0, true);
        return in;

    }

    /**
     * 获取流程执行节点
     *
     * @param procInsId 流程实例id
     * @return
     */
    @Override
    public AjaxResult getFlowViewer(String procInsId, String executionId) {
        List<FlowViewerDto> flowViewerList = new ArrayList<>();
        FlowViewerDto flowViewerDto;
        // 获取任务开始节点(临时处理方式)
        List<HistoricActivityInstance> startNodeList = historyService.createHistoricActivityInstanceQuery()
                .processInstanceId(procInsId)
                .orderByHistoricActivityInstanceStartTime()
                .asc().listPage(0, 3);
        for (HistoricActivityInstance startInstance : startNodeList) {
            if (!"sequenceFlow".equals(startInstance.getActivityType())) {
                flowViewerDto = new FlowViewerDto();
                if (!"sequenceFlow".equals(startInstance.getActivityType())) {
                    flowViewerDto.setKey(startInstance.getActivityId());
                    // 根据流程节点处理时间校验改节点是否已完成
                    flowViewerDto.setCompleted(!Objects.isNull(startInstance.getEndTime()));
                    flowViewerList.add(flowViewerDto);
                }
            }
        }
        // 历史节点
        List<HistoricActivityInstance> hisActIns = historyService.createHistoricActivityInstanceQuery()
                .executionId(executionId)
                .orderByHistoricActivityInstanceStartTime()
                .asc().list();
        for (HistoricActivityInstance activityInstance : hisActIns) {
            if (!"sequenceFlow".equals(activityInstance.getActivityType())) {
                flowViewerDto = new FlowViewerDto();
                flowViewerDto.setKey(activityInstance.getActivityId());
                // 根据流程节点处理时间校验改节点是否已完成
                flowViewerDto.setCompleted(!Objects.isNull(activityInstance.getEndTime()));
                flowViewerList.add(flowViewerDto);
            }
        }
        return AjaxResult.success(flowViewerList);
    }

    /**
     * 获取流程变量
     *
     * @param taskId
     * @return
     */
    @Override
    public AjaxResult processVariables(String taskId) {
        // 流程变量
        HistoricTaskInstance historicTaskInstance = historyService.createHistoricTaskInstanceQuery().includeProcessVariables().finished().taskId(taskId).singleResult();
        if (Objects.nonNull(historicTaskInstance)) {
            return AjaxResult.success(historicTaskInstance.getProcessVariables());
        } else {
            Map<String, Object> variables = taskService.getVariables(taskId);
            return AjaxResult.success(variables);
        }
    }

    /**
     * 审批任务获取下一节点
     *
     * @param flowTaskVo 任务
     * @return
     */
    @Override
    public AjaxResult getNextFlowNode(FlowTaskVo flowTaskVo) {
        // Step 1. 获取当前节点并找到下一步节点
        Task task = taskService.createTaskQuery().taskId(flowTaskVo.getTaskId()).singleResult();
        if (Objects.isNull(task)) {
            return AjaxResult.error("任务不存在或已被审批!");
        }
        // Step 2. 获取当前流程所有流程变量(网关节点时需要校验表达式)
        Map<String, Object> variables = taskService.getVariables(task.getId());
        List<UserTask> nextUserTask = FindNextNodeUtil.getNextUserTasks(repositoryService, task, variables);
        if (CollectionUtils.isEmpty(nextUserTask)) {
            return AjaxResult.success("流程已完结!", null);
        }
        return getFlowAttribute(nextUserTask);
    }

    /**
     * 发起流程获取下一节点
     *
     * @param flowTaskVo 任务
     * @return
     */
    @Override
    public AjaxResult getNextFlowNodeByStart(FlowTaskVo flowTaskVo) {
        // Step 1. 查找流程定义信息
        ProcessDefinition processDefinition = repositoryService.createProcessDefinitionQuery().deploymentId(flowTaskVo.getDeploymentId()).singleResult();
        if (Objects.isNull(processDefinition)) {
            return AjaxResult.error("流程信息不存在!");
        }
        // Step 2. 获取下一任务节点(网关节点时需要校验表达式)
        List<UserTask> nextUserTask = FindNextNodeUtil.getNextUserTasksByStart(repositoryService, processDefinition, flowTaskVo.getVariables());
        if (CollectionUtils.isEmpty(nextUserTask)) {
            return AjaxResult.error("暂未查找到下一任务,请检查流程设计是否正确!");
        }
        return getFlowAttribute(nextUserTask);
    }


    /**
     * 获取任务节点属性,包含自定义属性等
     *
     * @param nextUserTask
     */
    private AjaxResult getFlowAttribute(List<UserTask> nextUserTask) {
        FlowNextDto flowNextDto = new FlowNextDto();
        for (UserTask userTask : nextUserTask) {
            MultiInstanceLoopCharacteristics multiInstance = userTask.getLoopCharacteristics();
            // 会签节点
            if (Objects.nonNull(multiInstance)) {
                flowNextDto.setVars(multiInstance.getInputDataItem());
                flowNextDto.setType(ProcessConstants.PROCESS_MULTI_INSTANCE);
                flowNextDto.setDataType(ProcessConstants.DYNAMIC);
            } else {
                // 读取自定义节点属性 判断是否是否需要动态指定任务接收人员、组
                String dataType = userTask.getAttributeValue(ProcessConstants.NAMASPASE, ProcessConstants.PROCESS_CUSTOM_DATA_TYPE);
                String userType = userTask.getAttributeValue(ProcessConstants.NAMASPASE, ProcessConstants.PROCESS_CUSTOM_USER_TYPE);
                flowNextDto.setVars(ProcessConstants.PROCESS_APPROVAL);
                flowNextDto.setType(userType);
                flowNextDto.setDataType(dataType);
            }
        }
        return AjaxResult.success(flowNextDto);
    }

    /**
     * 流程初始化表单
     *
     * @param deployId
     * @return
     */
    @Override
    public AjaxResult flowFormData(String deployId) {
        // 第一次申请获取初始化表单
        if (StringUtils.isNotBlank(deployId)) {
            SysForm sysForm = sysInstanceFormService.selectSysDeployFormByDeployId(deployId);
            if (Objects.isNull(sysForm)) {
                return AjaxResult.error("请先配置流程表单!");
            }
            return AjaxResult.success(JSONObject.parseObject(sysForm.getFormContent()));
        } else {
            return AjaxResult.error("参数错误!");
        }
    }

    /**
     * 流程节点信息
     *
     * @param procInsId
     * @return
     */
    @Override
    public AjaxResult flowXmlAndNode(String procInsId, String deployId) {
        try {
            List<FlowViewerDto> flowViewerList = new ArrayList<>();
            // 获取已经完成的节点
            List<HistoricActivityInstance> listFinished = historyService.createHistoricActivityInstanceQuery()
                    .processInstanceId(procInsId)
                    .finished()
                    .list();

            // 保存已经完成的流程节点编号
            listFinished.forEach(s -> {
                FlowViewerDto flowViewerDto = new FlowViewerDto();
                flowViewerDto.setKey(s.getActivityId());
                flowViewerDto.setCompleted(true);
                // 退回节点不进行展示
                if (StringUtils.isBlank(s.getDeleteReason())) {
                    flowViewerList.add(flowViewerDto);
                }
            });

            // 获取代办节点
            List<HistoricActivityInstance> listUnFinished = historyService.createHistoricActivityInstanceQuery()
                    .processInstanceId(procInsId)
                    .unfinished()
                    .list();

            // 保存需要代办的节点编号
            listUnFinished.forEach(s -> {
                // 删除已退回节点
                flowViewerList.removeIf(task -> task.getKey().equals(s.getActivityId()));
                FlowViewerDto flowViewerDto = new FlowViewerDto();
                flowViewerDto.setKey(s.getActivityId());
                flowViewerDto.setCompleted(false);
                flowViewerList.add(flowViewerDto);
            });
            Map<String, Object> result = new HashMap();
            // xmlData 数据：deployId 可能为空或指向已删除的部署，此时回退按流程实例的流程定义取
            ProcessDefinition definition = StringUtils.isBlank(deployId) ? null
                    : repositoryService.createProcessDefinitionQuery().deploymentId(deployId).singleResult();
            if (Objects.isNull(definition) && StringUtils.isNotBlank(procInsId)) {
                HistoricProcessInstance hisIns = historyService.createHistoricProcessInstanceQuery()
                        .processInstanceId(procInsId).singleResult();
                if (Objects.nonNull(hisIns) && StringUtils.isNotBlank(hisIns.getProcessDefinitionId())) {
                    definition = repositoryService.createProcessDefinitionQuery()
                            .processDefinitionId(hisIns.getProcessDefinitionId()).singleResult();
                }
            }
            if (Objects.isNull(definition)) {
                log.warn("流程图加载失败：流程实例 {} 的部署 {} 不存在", procInsId, deployId);
                result.put("nodeData", flowViewerList);
                result.put("xmlData", null);
                result.put("assigneeMap", Collections.emptyMap());
                return AjaxResult.success(result);
            }
            // 预设审批人文本：仅来自配置/BPMN，不含运行期加签/转办；失败仅告警，不影响流程图返回
            Map<String, String> presetTexts = Collections.emptyMap();
            try {
                Map<String, String> loaded = flowNodeService.getPresetAssigneeTexts(definition.getId(), procInsId);
                if (loaded != null) {
                    presetTexts = loaded;
                    for (FlowViewerDto dto : flowViewerList) {
                        dto.setAssigneeText(presetTexts.get(dto.getKey()));
                    }
                }
            } catch (Exception e) {
                log.warn("加载节点预设审批人失败，流程实例 {}：{}", procInsId, e.getMessage());
            }
            // 完整预设审批人映射：含未来节点，key 为 BPMN UserTask id
            result.put("assigneeMap", presetTexts);
            InputStream inputStream = repositoryService.getResourceAsStream(definition.getDeploymentId(), definition.getResourceName());
            String xmlData = IOUtils.toString(inputStream, StandardCharsets.UTF_8);
            result.put("nodeData", flowViewerList);
            result.put("xmlData", xmlData);
            return AjaxResult.success(result);
        } catch (Exception e) {
            return AjaxResult.error("高亮历史任务失败");
        }
    }

    /**
     * 流程节点表单
     *
     * @param taskId 流程任务编号
     * @return
     */
    @Override
    public AjaxResult flowTaskForm(String taskId) throws Exception {
        Task task = taskService.createTaskQuery().taskId(taskId).singleResult();
        // 流程变量
        Map<String, Object> parameters = new HashMap<>();
        HistoricTaskInstance historicTaskInstance = historyService.createHistoricTaskInstanceQuery().includeProcessVariables().finished().taskId(taskId).singleResult();
        if (Objects.nonNull(historicTaskInstance)) {
            parameters = historicTaskInstance.getProcessVariables();
        } else {
            parameters = taskService.getVariables(taskId);
        }
        // 流程变量里可能没有 formJson（例如通过「流程定义-发起」按 BPMN 表单属性发起，
        // 或历史数据从未写过表单 JSON），此时按空表单处理，不能让待办页整体不可用。
        Object formJsonVar = parameters.get("formJson");
        JSONObject oldVariables = Objects.isNull(formJsonVar)
                ? new JSONObject()
                : JSONObject.parseObject(JSON.toJSONString(formJsonVar));
        List<JSONObject> oldFields = new ArrayList<>();
        Object oldWidgetList = Objects.isNull(oldVariables) ? null : oldVariables.get("widgetList");
        if (Objects.nonNull(oldWidgetList)) {
            oldFields = JSON.parseObject(JSON.toJSONString(oldWidgetList), new TypeReference<List<JSONObject>>() {
            });
        }
        if (Objects.isNull(oldFields)) {
            oldFields = new ArrayList<>();
        }
        // 设置已填写的表单为禁用状态
        for (JSONObject oldField : oldFields) {
            JSONObject options = oldField.getJSONObject("options");
            if (Objects.nonNull(options)) {
                options.put("disabled", true);
            }
        }
        // TODO 暂时只处理用户任务上的表单
        if (StringUtils.isNotBlank(task.getFormKey())) {
            SysForm sysForm = sysFormService.selectSysFormById(Long.parseLong(task.getFormKey()));
            if (Objects.nonNull(sysForm) && StringUtils.isNotBlank(sysForm.getFormContent())) {
                JSONObject data = JSONObject.parseObject(sysForm.getFormContent());
                List<JSONObject> newFields = JSON.parseObject(JSON.toJSONString(data.get("widgetList")), new TypeReference<List<JSONObject>>() {
                });
                // 表单回显时 加入子表单信息到流程变量中
                if (Objects.nonNull(newFields)) {
                    for (JSONObject newField : newFields) {
                        String key = newField.getString("id");
                        // 仅在流程变量中不存在该字段时补默认值，避免把发起时已提交的表单值覆盖成 null
                        // （历史数据中 formJson 常为 NULL，但真实字段值已写入流程变量）
                        if (!parameters.containsKey(key)) {
                            // 处理图片上传组件回显问题
                            if ("picture-upload".equals(newField.getString("type"))) {
                                parameters.put(key, new ArrayList<>());
                            } else {
                                parameters.put(key, null);
                            }
                        }
                    }
                    oldFields.addAll(newFields);
                }
            }
        }
        if (Objects.isNull(oldVariables)) {
            oldVariables = new JSONObject();
        }
        oldVariables.put("widgetList", oldFields);
        parameters.put("formJson", oldVariables);
        return AjaxResult.success(parameters);
    }

    /**
     * 流程节点信息
     *
     * @param procInsId
     * @param elementId
     * @return
     */
    @Override
    public AjaxResult flowTaskInfo(String procInsId, String elementId) {
        List<HistoricActivityInstance> list = historyService.createHistoricActivityInstanceQuery()
                .processInstanceId(procInsId)
                .activityId(elementId)
                .list();
        // 退回任务后有多条数据 只取待办任务进行展示
        list.removeIf(task -> StringUtils.isNotBlank(task.getDeleteReason()));
        if (CollectionUtils.isEmpty(list)) {
            return AjaxResult.success();
        }
        if (list.size() > 1) {
            list.removeIf(task -> Objects.nonNull(task.getEndTime()));
        }
        HistoricActivityInstance histIns = list.get(0);
        FlowTaskDto flowTask = new FlowTaskDto();
        flowTask.setTaskId(histIns.getTaskId());
        flowTask.setTaskName(histIns.getActivityName());
        flowTask.setCreateTime(histIns.getStartTime());
        flowTask.setFinishTime(histIns.getEndTime());
        if (StringUtils.isNotBlank(histIns.getAssignee())) {
            SysUser sysUser = sysUserService.selectUserById(Long.parseLong(histIns.getAssignee()));
            flowTask.setAssigneeId(sysUser.getUserId());
            flowTask.setAssigneeName(sysUser.getNickName());
            flowTask.setDeptName(Objects.nonNull(sysUser.getDept()) ? sysUser.getDept().getDeptName() : "");

        }
        // 流程变量信息
//        HistoricTaskInstance historicTaskInstance = historyService.createHistoricTaskInstanceQuery()
//                .includeProcessVariables().finished().taskId(histIns.getTaskId()).singleResult();
//        flowTask.setVariables(historicTaskInstance.getProcessVariables());

        // 展示审批人员
        List<HistoricIdentityLink> linksForTask = historyService.getHistoricIdentityLinksForTask(histIns.getTaskId());
        StringBuilder stringBuilder = new StringBuilder();
        for (HistoricIdentityLink identityLink : linksForTask) {
            // 获选人,候选组/角色(多个)
            if ("candidate".equals(identityLink.getType())) {
                if (StringUtils.isNotBlank(identityLink.getUserId())) {
                    stringBuilder.append(resolveUserDisplayName(identityLink.getUserId())).append(",");
                }
                if (StringUtils.isNotBlank(identityLink.getGroupId())) {
                    stringBuilder.append(resolveGroupDisplayName(identityLink.getGroupId())).append(",");
                }
            }
        }
        if (StringUtils.isNotBlank(stringBuilder)) {
            flowTask.setCandidate(stringBuilder.substring(0, stringBuilder.length() - 1));
        }

        flowTask.setDuration(histIns.getDurationInMillis() == null || histIns.getDurationInMillis() == 0 ? null : getDate(histIns.getDurationInMillis()));
        // 获取意见评论内容
        List<Comment> commentList = taskService.getProcessInstanceComments(histIns.getProcessInstanceId());
        commentList.forEach(comment -> {
            if (histIns.getTaskId().equals(comment.getTaskId())) {
                flowTask.setComment(FlowCommentDto.builder().type(comment.getType()).comment(comment.getFullMessage()).build());
            }
        });
        return AjaxResult.success(flowTask);
    }

    /**
     * 将Object类型的数据转化成Map<String,Object>
     *
     * @param obj
     * @return
     * @throws Exception
     */
    public Map<String, Object> obj2Map(Object obj) throws Exception {
        Map<String, Object> map = new HashMap<String, Object>();
        Field[] fields = obj.getClass().getDeclaredFields();
        for (Field field : fields) {
            field.setAccessible(true);
            map.put(field.getName(), field.get(obj));
        }
        return map;
    }

    /**
     * 候选组显示的办理人名称。
     * <p>
     * 节点审批人配置的候选角色存的是角色 key（如 admin），而历史数据里也可能是角色 ID，
     * 直接 Long.parseLong 会抛 NumberFormatException 让整个流程记录接口报错，这里做兼容解析。
     */
    private String resolveGroupDisplayName(String groupId) {
        if (StringUtils.isBlank(groupId)) {
            return "";
        }
        SysRole role = null;
        if (StringUtils.isNumeric(groupId)) {
            role = sysRoleService.selectRoleById(Long.valueOf(groupId));
        }
        if (Objects.isNull(role)) {
            for (SysRole item : sysRoleService.selectRoleList(new SysRole())) {
                if (Objects.nonNull(item) && groupId.equals(item.getRoleKey())) {
                    role = item;
                    break;
                }
            }
        }
        return Objects.isNull(role) ? groupId : StringUtils.defaultIfBlank(role.getRoleName(), groupId);
    }

    /**
     * 候选用户显示的姓名，兼容非数字的历史脏数据
     */
    private String resolveUserDisplayName(String userId) {
        if (StringUtils.isBlank(userId)) {
            return "";
        }
        if (!StringUtils.isNumeric(userId)) {
            return userId;
        }
        SysUser user = sysUserService.selectUserById(Long.valueOf(userId));
        return Objects.isNull(user) ? userId : StringUtils.defaultIfBlank(user.getNickName(), user.getUserName());
    }

    /**
     * 流程完成时间处理
     *
     * @param ms
     * @return
     */
    private String getDate(long ms) {

        long day = ms / (24 * 60 * 60 * 1000);
        long hour = (ms / (60 * 60 * 1000) - day * 24);
        long minute = ((ms / (60 * 1000)) - day * 24 * 60 - hour * 60);
        long second = (ms / 1000 - day * 24 * 60 * 60 - hour * 60 * 60 - minute * 60);

        if (day > 0) {
            return day + "天" + hour + "小时" + minute + "分钟";
        }
        if (hour > 0) {
            return hour + "小时" + minute + "分钟";
        }
        if (minute > 0) {
            return minute + "分钟";
        }
        if (second > 0) {
            return second + "秒";
        } else {
            return 0 + "秒";
        }
    }

    /**
     * 保存沟通记录
     */
    @Override
    @Transactional(rollbackFor = Exception.class)
    public AjaxResult saveCommunication(FlowTaskVo flowTaskVo) {
        Task task = taskService.createTaskQuery().taskId(flowTaskVo.getTaskId()).singleResult();
        if (Objects.isNull(task)) {
            throw new CustomException("任务不存在或已处理，无法保存沟通记录");
        }
        if (StringUtils.isBlank(flowTaskVo.getComment())) {
            throw new CustomException("沟通内容不能为空");
        }
        Long userId = SecurityUtils.getLoginUser().getUser().getUserId();
        try {
            identityService.setAuthenticatedUserId(userId.toString());
            taskService.addComment(task.getId(), task.getProcessInstanceId(), FlowComment.COMMUNICATE.getType(), flowTaskVo.getComment());
        } finally {
            identityService.setAuthenticatedUserId(null);
        }
        return AjaxResult.success("沟通记录已保存");
    }

    /**
     * 查询流程的沟通记录
     */
    @Override
    public AjaxResult communicationList(String procInsId) {
        List<Map<String, Object>> result = new ArrayList<>();
        if (StringUtils.isBlank(procInsId)) {
            return AjaxResult.success(result);
        }
        List<Comment> commentList = taskService.getProcessInstanceComments(procInsId);
        if (CollectionUtils.isNotEmpty(commentList)) {
            for (Comment comment : commentList) {
                if (!FlowComment.COMMUNICATE.getType().equals(comment.getType())) {
                    continue;
                }
                Map<String, Object> item = new HashMap<>();
                item.put("userId", comment.getUserId());
                item.put("userName", getUserName(comment.getUserId()));
                item.put("content", comment.getFullMessage());
                item.put("createTime", comment.getTime());
                item.put("taskId", comment.getTaskId());
                result.add(item);
            }
        }
        return AjaxResult.success(result);
    }

    /**
     * 加签：邀请用户作为当前任务候选人，受邀人可在待办中打开任务填写意见
     */
    @Override
    @Transactional(rollbackFor = Exception.class)
    public AjaxResult addSign(FlowTaskVo flowTaskVo) {
        if (Objects.isNull(flowTaskVo)) {
            throw new CustomException("加签参数不能为空");
        }
        if (StringUtils.isBlank(flowTaskVo.getTaskId())) {
            throw new CustomException("任务ID不能为空");
        }
        String commentText = flowTaskVo.getComment();
        if (StringUtils.isBlank(commentText)) {
            throw new CustomException("加签意见不能为空");
        }
        if (commentText.length() > 500) {
            throw new CustomException("加签意见不能超过500个字符");
        }

        Task task = taskService.createTaskQuery().taskId(flowTaskVo.getTaskId()).singleResult();
        if (Objects.isNull(task)) {
            throw new CustomException("任务不存在或已处理，无法加签");
        }
        // 流程实例一致性校验：前端传了 instanceId 时须与任务实际流程实例一致，防止跨流程写入意见
        if (StringUtils.isNotBlank(flowTaskVo.getInstanceId())
                && !flowTaskVo.getInstanceId().equals(task.getProcessInstanceId())) {
            throw new CustomException("流程实例与任务不匹配，无法加签");
        }

        Long userId = SecurityUtils.getLoginUser().getUser().getUserId();
        String userIdStr = userId.toString();
        // 防重复写入：同一办理人针对同一任务、相同意见内容已提交过则直接返回，不重复落库
        List<Comment> existingComments = taskService.getTaskComments(task.getId(), FlowComment.ADDSIGN.getType());
        if (CollectionUtils.isNotEmpty(existingComments)) {
            String pureComment = commentText.trim();
            for (Comment c : existingComments) {
                if (userIdStr.equals(c.getUserId()) && StringUtils.isNotBlank(c.getFullMessage())
                        && c.getFullMessage().endsWith("。意见：" + pureComment)) {
                    return AjaxResult.success("该加签意见已提交，未重复写入");
                }
            }
        }

        boolean hasInvitees = CollectionUtils.isNotEmpty(flowTaskVo.getCandidateUsers());
        List<String> invited = new ArrayList<>();
        // 邀请他人加签属于办理权限：仅办理人本人 / 有效代办代理人可邀请，被加签邀请人只能发表意见
        FlowTodoAuthorization proxyAuth = hasInvitees ? assertCanHandleTask(task, "邀请他人加签") : null;
        if (hasInvitees) {
            // 代办留痕
            addProxyTrace(task, proxyAuth, "发起了加签邀请");
            Set<String> existingCandidates = new HashSet<>();
            for (IdentityLink link : taskService.getIdentityLinksForTask(task.getId())) {
                if ("candidate".equals(link.getType()) && StringUtils.isNotBlank(link.getUserId())) {
                    existingCandidates.add(link.getUserId());
                }
            }
            // 加签=征询意见：任务始终保留在原办理人身上，不清空 assignee、不把原办理人降级为候选人
            for (String invitee : flowTaskVo.getCandidateUsers()) {
                if (StringUtils.isBlank(invitee) || invitee.equals(task.getAssignee()) || existingCandidates.contains(invitee)) {
                    continue;
                }
                taskService.addUserIdentityLink(task.getId(), invitee, "candidate");
                invited.add(invitee);
            }
        }

        StringBuilder message = new StringBuilder(hasInvitees ? "【加签邀请】" : "【加签意见】");
        if (hasInvitees) {
            if (CollectionUtils.isNotEmpty(invited)) {
                message.append("已邀请：");
                for (int i = 0; i < invited.size(); i++) {
                    if (i > 0) {
                        message.append("、");
                    }
                    message.append(getUserName(invited.get(i)));
                }
            } else {
                message.append("所邀请人员已在当前任务中，未重复添加；");
            }
        }
        message.append("。意见：").append(commentText);
        try {
            identityService.setAuthenticatedUserId(userIdStr);
            taskService.addComment(task.getId(), task.getProcessInstanceId(), FlowComment.ADDSIGN.getType(), message.toString());
        } catch (Exception e) {
            log.error("加签意见写入失败, taskId={}, procInsId={}", task.getId(), task.getProcessInstanceId(), e);
            throw new CustomException("加签意见保存失败，请稍后重试");
        } finally {
            identityService.setAuthenticatedUserId(null);
        }
        return AjaxResult.success(hasInvitees
                ? "加签成功，已邀请 " + invited.size() + " 人"
                : "加签意见已保存");
    }

    /**
     * 查询流程的加签记录
     */
    @Override
    public AjaxResult addSignList(String procInsId) {
        List<Map<String, Object>> result = new ArrayList<>();
        if (StringUtils.isBlank(procInsId)) {
            return AjaxResult.success(result);
        }
        List<Comment> commentList = taskService.getProcessInstanceComments(procInsId);
        if (CollectionUtils.isNotEmpty(commentList)) {
            for (Comment comment : commentList) {
                if (!FlowComment.ADDSIGN.getType().equals(comment.getType())) {
                    continue;
                }
                Map<String, Object> item = new HashMap<>();
                item.put("userId", comment.getUserId());
                item.put("userName", getUserName(comment.getUserId()));
                item.put("content", comment.getFullMessage());
                item.put("createTime", comment.getTime());
                item.put("taskId", comment.getTaskId());
                result.add(item);
            }
        }
        return AjaxResult.success(result);
    }

    /**
     * 根据 userId 获取用户姓名
     */
    private String getUserName(String userId) {
        if (StringUtils.isBlank(userId)) {
            return "系统";
        }
        try {
            SysUser user = sysUserService.selectUserById(Long.valueOf(userId));
            return user == null ? userId : user.getNickName();
        } catch (Exception e) {
            return userId;
        }
    }

    /**
     * 查询任务当前状态
     */
    @Override
    public AjaxResult taskStatus(String taskId) {
        Map<String, Object> result = new HashMap<>();
        Task task = taskService.createTaskQuery().taskId(taskId).singleResult();
        if (Objects.isNull(task)) {
            HistoricTaskInstance hisTask = historyService.createHistoricTaskInstanceQuery().taskId(taskId).singleResult();
            String procInsId = hisTask == null ? null : hisTask.getProcessInstanceId();
            boolean running = StringUtils.isNotBlank(procInsId)
                    && runtimeService.createProcessInstanceQuery().processInstanceId(procInsId).count() > 0;
            HistoricProcessInstance hisIns = StringUtils.isBlank(procInsId) ? null
                    : historyService.createHistoricProcessInstanceQuery().processInstanceId(procInsId).singleResult();
            boolean aborted = hisIns != null && FLOW_ABORT_REASON.equals(hisIns.getDeleteReason());
            boolean notifyNode = hisTask != null && flowNodeService.isNotifyNode(
                    resolveProcDefKey(hisTask.getProcessDefinitionId()), hisTask.getTaskDefinitionKey());
            result.put("exists", false);
            result.put("available", false);
            result.put("isNotifyNode", notifyNode);
            result.put("processRunning", running);
            result.put("aborted", aborted);
            result.put("reason", aborted ? FLOW_ABORT_REASON : "任务不存在或已处理");
            return AjaxResult.success(result);
        }
        result.put("exists", true);
        result.put("processRunning", true);
        result.put("aborted", false);
        result.put("suspended", task.isSuspended());
        result.put("available", !task.isSuspended());
        result.put("assignee", task.getAssignee());
        result.put("taskName", task.getName());
        // 是否为发起/填写申请节点（正常发起会自动跳过，停留在该节点说明是被驳回后重新填写）
        String procDefKey = resolveProcDefKey(task.getProcessDefinitionId());
        boolean isApplyNode = flowNodeService.isInitiatorNode(procDefKey, task.getTaskDefinitionKey());
        result.put("isApplyNode", isApplyNode);
        // 知会节点判定来源：流程节点配置中的「节点类别 = 知会节点」
        result.put("isNotifyNode", flowNodeService.isNotifyNode(procDefKey, task.getTaskDefinitionKey()));
        String currentUserId = SecurityUtils.getLoginUser().getUser().getUserId().toString();
        // 办理人本人、有效代办授权代理人、无办理人的候选任务均可执行完整审批操作（审批/驳回/退回/转办/加签）。
        // 被加签邀请人（候选人）只能发表意见，不能办理；代办代理人拥有与审批人一致的权限。
        FlowTodoAuthorization proxyAuth = findAuthForTask(task);
        boolean canApprove = StringUtils.isBlank(task.getAssignee())
                || Objects.equals(task.getAssignee(), currentUserId)
                || proxyAuth != null;
        result.put("canApprove", canApprove);
        // 是否代办办理：前端据此展示「代办」身份提示
        result.put("isProxy", proxyAuth != null);
        if (proxyAuth != null) {
            result.put("proxyFromName", StringUtils.defaultIfBlank(proxyAuth.getAuthorizerName(),
                    getUserName(proxyAuth.getAuthorizerId() == null ? null : String.valueOf(proxyAuth.getAuthorizerId()))));
        }
        return AjaxResult.success(result);
    }
}
