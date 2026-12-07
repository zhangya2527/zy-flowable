package com.ruoyi.flowable.service.impl;

import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.ruoyi.common.core.domain.AjaxResult;
import com.ruoyi.common.core.domain.entity.SysUser;
import com.ruoyi.common.exception.CustomException;
import com.ruoyi.common.utils.SecurityUtils;
import com.ruoyi.flowable.common.constant.ProcessConstants;
import com.ruoyi.flowable.common.enums.FlowComment;
import com.ruoyi.flowable.domain.dto.FlowDiagramNodeDto;
import com.ruoyi.flowable.domain.dto.FlowNodeDto;
import com.ruoyi.flowable.domain.dto.FlowTaskDto;
import com.ruoyi.flowable.domain.dto.OpsChangeAssigneeDto;
import com.ruoyi.flowable.domain.vo.FlowQueryVo;
import com.ruoyi.flowable.factory.FlowServiceFactory;
import com.ruoyi.flowable.service.IFlowNodeService;
import com.ruoyi.flowable.service.IFlowOpsService;
import com.ruoyi.flowable.service.IFlowTaskService;
import com.ruoyi.system.service.ISysUserService;
import lombok.extern.slf4j.Slf4j;
import org.apache.commons.lang3.StringUtils;
import org.flowable.bpmn.model.BpmnModel;
import org.flowable.bpmn.model.FlowElement;
import org.flowable.bpmn.model.UserTask;
import org.flowable.engine.history.HistoricActivityInstance;
import org.flowable.engine.history.HistoricProcessInstance;
import org.flowable.engine.history.HistoricProcessInstanceQuery;
import org.flowable.engine.repository.ProcessDefinition;
import org.flowable.engine.runtime.ProcessInstance;
import org.flowable.identitylink.api.IdentityLink;
import org.flowable.identitylink.api.IdentityLinkType;
import org.flowable.task.api.Task;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import jakarta.annotation.Resource;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Objects;

/**
 * 流程运维管理实现
 *
 * @author ruoyi
 */
@Slf4j
@Service
public class FlowOpsServiceImpl extends FlowServiceFactory implements IFlowOpsService {

    private static final String STATUS_COMPLETED = "completed";
    private static final String STATUS_ACTIVE = "active";
    private static final String STATUS_PENDING = "pending";
    private static final String STATUS_SKIPPED = "skipped";

    @Resource
    private ISysUserService sysUserService;

    @Resource
    private IFlowNodeService flowNodeService;

    @Resource
    private IFlowTaskService flowTaskService;

    @Override
    public AjaxResult instanceList(FlowQueryVo queryVo) {
        FlowQueryVo query = queryVo == null ? new FlowQueryVo() : queryVo;
        int pageNum = Objects.isNull(query.getPageNum()) || query.getPageNum() < 1 ? 1 : query.getPageNum();
        int pageSize = Objects.isNull(query.getPageSize()) || query.getPageSize() < 1 ? 10 : query.getPageSize();
        String keyword = StringUtils.trim(query.getName());
        String status = StringUtils.trim(query.getStatus());

        HistoricProcessInstanceQuery instanceQuery = historyService.createHistoricProcessInstanceQuery()
                .orderByProcessInstanceStartTime().desc();
        Page<FlowTaskDto> page = new Page<>();
        List<FlowTaskDto> records;
        // 无过滤时沿用数据库分页；按名称/状态过滤需要逐条判断活动任务，走内存分页
        boolean needFilter = StringUtils.isNotBlank(keyword)
                || (StringUtils.isNotBlank(status) && !"all".equalsIgnoreCase(status));
        if (!needFilter) {
            page.setTotal(instanceQuery.count());
            List<HistoricProcessInstance> instances = instanceQuery.listPage(pageSize * (pageNum - 1), pageSize);
            records = new ArrayList<>(instances.size());
            for (HistoricProcessInstance hisIns : instances) {
                records.add(flowTaskService.buildProcessItem(hisIns));
            }
        } else {
            records = new ArrayList<>();
            for (HistoricProcessInstance hisIns : instanceQuery.list()) {
                FlowTaskDto item = flowTaskService.buildProcessItem(hisIns);
                if (StringUtils.isNotBlank(keyword)
                        && !containsIgnoreCase(item.getProcDefName(), keyword)
                        && !containsIgnoreCase(item.getProcInstName(), keyword)) {
                    continue;
                }
                boolean running = Boolean.TRUE.equals(item.getActiveTask());
                if ("running".equalsIgnoreCase(status) && !running) {
                    continue;
                }
                if ("completed".equalsIgnoreCase(status) && running) {
                    continue;
                }
                records.add(item);
            }
            page.setTotal(records.size());
            int fromIndex = Math.min(pageSize * (pageNum - 1), records.size());
            int toIndex = Math.min(fromIndex + pageSize, records.size());
            records = new ArrayList<>(records.subList(fromIndex, toIndex));
        }
        page.setRecords(records);
        return AjaxResult.success(page);
    }

    @Override
    public List<FlowDiagramNodeDto> nodeList(String procInsId) {
        if (StringUtils.isBlank(procInsId)) {
            throw new CustomException("流程实例ID不能为空");
        }
        ProcessInstance running = runtimeService.createProcessInstanceQuery()
                .processInstanceId(procInsId).singleResult();
        String procDefId = resolveProcDefId(procInsId, running);
        ProcessDefinition definition = repositoryService.createProcessDefinitionQuery()
                .processDefinitionId(procDefId).singleResult();
        if (definition == null) {
            throw new CustomException("流程定义不存在或已被删除");
        }
        List<FlowDiagramNodeDto> nodes = flowNodeService.listDiagramNodes(definition.getId(), definition.getDeploymentId());

        Map<String, String> statusMap = new HashMap<>();
        for (HistoricActivityInstance activity : historyService.createHistoricActivityInstanceQuery()
                .processInstanceId(procInsId).list()) {
            if (activity == null || StringUtils.isBlank(activity.getActivityId())
                    || StringUtils.isNotBlank(activity.getDeleteReason())) {
                continue;
            }
            String nodeKey = activity.getActivityId();
            if (activity.getEndTime() == null) {
                statusMap.put(nodeKey, STATUS_ACTIVE);
            } else if (!STATUS_ACTIVE.equals(statusMap.get(nodeKey))) {
                statusMap.put(nodeKey, STATUS_COMPLETED);
            }
        }
        boolean processEnded = running == null;
        for (FlowDiagramNodeDto node : nodes) {
            String status = statusMap.get(node.getNodeKey());
            if (StringUtils.isBlank(status)) {
                status = processEnded ? STATUS_SKIPPED : STATUS_PENDING;
            }
            node.setStatus(status);
            node.setStatusText(statusText(status));
        }
        return nodes;
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public String changeAssignee(OpsChangeAssigneeDto dto) {
        log.info("运维换人开始, procInsId={}, nodeKey={}, newAssignee={}, reason={}",
                dto == null ? null : dto.getProcInsId(),
                dto == null ? null : dto.getNodeKey(),
                dto == null ? null : dto.getNewAssignee(),
                dto == null ? null : dto.getReason());
        // 1. 参数与新办理人校验
        if (dto == null || StringUtils.isBlank(dto.getProcInsId()) || StringUtils.isBlank(dto.getNodeKey())
                || Objects.isNull(dto.getNewAssignee()) || StringUtils.isBlank(dto.getReason())) {
            log.warn("运维换人失败, 参数不完整, procInsId={}, nodeKey={}, newAssignee={}, reason={}",
                    dto == null ? null : dto.getProcInsId(),
                    dto == null ? null : dto.getNodeKey(),
                    dto == null ? null : dto.getNewAssignee(),
                    dto == null ? null : dto.getReason());
            throw new CustomException("流程实例、节点、新办理人和变更原因均不能为空");
        }
        String procInsId = dto.getProcInsId();
        String nodeKey = dto.getNodeKey();
        Long newAssignee = dto.getNewAssignee();
        SysUser newUser = sysUserService.selectUserById(newAssignee);
        if (newUser == null || "2".equals(newUser.getDelFlag()) || !"0".equals(newUser.getStatus())) {
            log.warn("运维换人失败, 新办理人不存在或已停用, procInsId={}, nodeKey={}, newAssignee={}",
                    procInsId, nodeKey, newAssignee);
            throw new CustomException("新办理人不存在或已停用");
        }
        String newUserId = String.valueOf(newAssignee);
        String newUserName = formatUser(newUserId);
        log.info("运维换人操作对象, procInsId={}, nodeKey={}, newAssignee={}, newUserName={}",
                procInsId, nodeKey, newUserId, newUserName);

        // 2. 流程定义与节点校验：只允许 UserTask 节点换人
        ProcessInstance running = runtimeService.createProcessInstanceQuery()
                .processInstanceId(procInsId).singleResult();
        String procDefId = resolveProcDefId(procInsId, running);
        ProcessDefinition definition = repositoryService.createProcessDefinitionQuery()
                .processDefinitionId(procDefId).singleResult();
        if (definition == null) {
            log.warn("运维换人失败, 流程定义不存在或已被删除, procInsId={}, nodeKey={}, procDefId={}",
                    procInsId, nodeKey, procDefId);
            throw new CustomException("流程定义不存在或已被删除");
        }
        BpmnModel bpmnModel = repositoryService.getBpmnModel(definition.getId());
        if (bpmnModel == null || bpmnModel.getMainProcess() == null) {
            log.warn("运维换人失败, 流程定义模型不存在, procInsId={}, nodeKey={}, procDefId={}",
                    procInsId, nodeKey, procDefId);
            throw new CustomException("流程定义模型不存在，请检查流程是否部署完整");
        }
        FlowElement element = bpmnModel.getMainProcess().getFlowElement(nodeKey, true);
        if (!(element instanceof UserTask)) {
            log.warn("运维换人失败, 节点不是 UserTask, procInsId={}, nodeKey={}, procDefId={}",
                    procInsId, nodeKey, procDefId);
            throw new CustomException("该节点不可换人");
        }
        String nodeName = StringUtils.defaultIfBlank(StringUtils.trim(((UserTask) element).getName()), nodeKey);
        log.info("运维换人节点校验通过, procInsId={}, procDefId={}, nodeKey={}, nodeName={}",
                procInsId, procDefId, nodeKey, nodeName);

        // 3. 节点状态判断与换人
        List<Task> activeTasks = taskService.createTaskQuery()
                .processInstanceId(procInsId).taskDefinitionKey(nodeKey).list();
        List<HistoricActivityInstance> finishedActivities = historyService.createHistoricActivityInstanceQuery()
                .processInstanceId(procInsId).activityId(nodeKey).finished().list();

        String variableKey = ProcessConstants.OPS_ASSIGNEE_PREFIX + nodeKey;
        String oldAssigneeText;
        String message;
        if (activeTasks != null && !activeTasks.isEmpty()) {
            oldAssigneeText = resolveActiveAssignee(activeTasks);
            for (Task task : activeTasks) {
                clearCandidates(task.getId());
                taskService.setAssignee(task.getId(), newUserId);
            }
            // 同步写变量：后续若流程退回该节点，仍按运维指定的人办理
            runtimeService.setVariable(procInsId, variableKey, newUserId);
            message = activeTasks.size() > 1
                    ? "多实例节点已批量设置换人成功，共 " + activeTasks.size() + " 个任务"
                    : "换人成功";
            writeComment(activeTasks.get(0).getId(), procInsId, nodeName, oldAssigneeText, newUserName, dto.getReason());
            log.info("运维换人结果, procInsId={}, nodeKey={}, nodeName={}, target=active, taskCount={}, oldAssignee={}, newAssignee={}, variableKey={}, message={}",
                    procInsId, nodeKey, nodeName, activeTasks.size(), oldAssigneeText, newUserName, variableKey, message);
        } else if (finishedActivities != null && !finishedActivities.isEmpty()) {
            log.warn("运维换人失败, 节点已完成或已跳过, procInsId={}, nodeKey={}, nodeName={}, newAssignee={}",
                    procInsId, nodeKey, nodeName, newUserId);
            throw new CustomException("该节点已完成或已跳过，不可换人");
        } else if (running == null) {
            log.warn("运维换人失败, 流程已结束, procInsId={}, nodeKey={}, nodeName={}, newAssignee={}",
                    procInsId, nodeKey, nodeName, newUserId);
            throw new CustomException("流程已结束，不可换人");
        } else {
            // 未来节点：任务尚未生成，只写变量，节点到达时由 applyToActiveTasks 优先应用
            oldAssigneeText = resolvePresetAssignee(definition.getId(), procInsId, nodeKey);
            runtimeService.setVariable(procInsId, variableKey, newUserId);
            message = "已设置，节点到达时生效";
            writeComment(null, procInsId, nodeName, oldAssigneeText, newUserName, dto.getReason());
            log.info("运维换人结果, procInsId={}, nodeKey={}, nodeName={}, target=future, oldAssignee={}, newAssignee={}, variableKey={}, message={}",
                    procInsId, nodeKey, nodeName, oldAssigneeText, newUserName, variableKey, message);
        }
        return message;
    }

    /* ------------------------------ 内部实现 ------------------------------ */

    private String resolveProcDefId(String procInsId, ProcessInstance running) {
        if (running != null) {
            return running.getProcessDefinitionId();
        }
        HistoricProcessInstance historic = historyService.createHistoricProcessInstanceQuery()
                .processInstanceId(procInsId).singleResult();
        if (historic == null) {
            log.warn("流程实例不存在, procInsId={}", procInsId);
            throw new CustomException("流程实例不存在");
        }
        return historic.getProcessDefinitionId();
    }

    private String resolveActiveAssignee(List<Task> tasks) {
        for (Task task : tasks) {
            if (StringUtils.isNotBlank(task.getAssignee())) {
                return formatUser(task.getAssignee());
            }
        }
        return "待认领";
    }

    private String resolvePresetAssignee(String procDefId, String procInsId, String nodeKey) {
        try {
            for (FlowNodeDto node : flowNodeService.listNodes(procDefId, null, procInsId)) {
                if (node != null && nodeKey.equals(node.getNodeKey())) {
                    return StringUtils.defaultIfBlank(node.getAssigneeText(), "预设办理人");
                }
            }
        } catch (Exception e) {
            log.warn("读取节点 {} 预设办理人失败：{}", nodeKey, e.getMessage());
        }
        return "预设办理人";
    }

    /**
     * 留痕：运维换人意见写入流程意见，记录操作人、节点、前后办理人与原因
     */
    private void writeComment(String taskId, String procInsId, String nodeName,
                              String oldAssignee, String newAssignee, String reason) {
        String operator = formatUser(String.valueOf(SecurityUtils.getLoginUser().getUser().getUserId()));
        String message = "运维 " + operator + " 将节点 " + nodeName + " 办理人由 " + oldAssignee
                + " 改为 " + newAssignee + "，原因：" + reason;
        try {
            identityService.setAuthenticatedUserId(String.valueOf(SecurityUtils.getLoginUser().getUser().getUserId()));
            taskService.addComment(taskId, procInsId, FlowComment.OPS_CHANGE.getType(), message);
        } catch (Exception e) {
            log.error("运维换人意见写入失败, taskId={}, procInsId={}, nodeName={}, operator={}, oldAssignee={}, newAssignee={}, reason={}, message={}",
                    taskId, procInsId, nodeName, operator, oldAssignee, newAssignee, reason, message, e);
            throw new CustomException("运维换人留痕失败，请稍后重试");
        } finally {
            identityService.setAuthenticatedUserId(null);
        }
    }

    /**
     * 清掉流程图自带的候选人/候选组，避免运维指定人与原候选人双重审批权
     */
    private void clearCandidates(String taskId) {
        for (IdentityLink link : taskService.getIdentityLinksForTask(taskId)) {
            if (!IdentityLinkType.CANDIDATE.equals(link.getType())) {
                continue;
            }
            if (StringUtils.isNotBlank(link.getUserId())) {
                taskService.deleteCandidateUser(taskId, link.getUserId());
            } else if (StringUtils.isNotBlank(link.getGroupId())) {
                taskService.deleteCandidateGroup(taskId, link.getGroupId());
            }
        }
    }

    private String formatUser(String userId) {
        if (StringUtils.isBlank(userId)) {
            return "系统";
        }
        try {
            SysUser user = sysUserService.selectUserById(Long.valueOf(userId));
            if (user != null) {
                String account = StringUtils.isNotBlank(user.getUserName()) ? user.getUserName() : userId;
                return StringUtils.isNotBlank(user.getNickName())
                        ? user.getNickName() + "（" + account + "）"
                        : account;
            }
        } catch (NumberFormatException e) {
            log.warn("用户ID格式非法：{}", userId);
        }
        return userId;
    }

    private String statusText(String status) {
        if (STATUS_COMPLETED.equals(status)) {
            return "已完成";
        }
        if (STATUS_ACTIVE.equals(status)) {
            return "处理中";
        }
        if (STATUS_SKIPPED.equals(status)) {
            return "已跳过";
        }
        return "待流转";
    }

    private boolean containsIgnoreCase(String source, String keyword) {
        return source != null && source.toLowerCase().contains(keyword.toLowerCase());
    }
}
