package com.ruoyi.flowable.service.impl;

import com.ruoyi.common.core.domain.entity.SysRole;
import com.ruoyi.common.core.domain.entity.SysUser;
import com.ruoyi.common.exception.CustomException;
import com.ruoyi.common.utils.SecurityUtils;
import com.ruoyi.flowable.common.constant.ProcessConstants;
import com.ruoyi.flowable.domain.FlowCustomNodeConfig;
import com.ruoyi.flowable.domain.SysFlowNodeAssignee;
import com.ruoyi.flowable.domain.dto.FlowDiagramNodeDto;
import com.ruoyi.flowable.domain.dto.FlowNodeDto;
import com.ruoyi.flowable.domain.dto.FlowRoleOptionDto;
import com.ruoyi.flowable.domain.dto.FlowUserOptionDto;
import com.ruoyi.flowable.domain.vo.FlowNodeAssigneeVo;
import com.ruoyi.flowable.factory.FlowServiceFactory;
import com.ruoyi.flowable.mapper.FlowCustomNodeConfigMapper;
import com.ruoyi.flowable.mapper.SysFlowNodeAssigneeMapper;
import com.ruoyi.flowable.service.IFlowNodeService;
import com.ruoyi.system.service.ISysRoleService;
import com.ruoyi.system.service.ISysUserService;
import lombok.extern.slf4j.Slf4j;
import org.apache.commons.lang3.StringUtils;
import org.flowable.bpmn.model.CallActivity;
import org.flowable.bpmn.model.EndEvent;
import org.flowable.bpmn.model.Gateway;
import org.flowable.bpmn.model.ScriptTask;
import org.flowable.bpmn.model.ServiceTask;
import org.flowable.bpmn.model.BpmnModel;
import org.flowable.bpmn.model.FlowElement;
import org.flowable.bpmn.model.FlowNode;
import org.flowable.bpmn.model.Process;
import org.flowable.bpmn.model.SequenceFlow;
import org.flowable.bpmn.model.StartEvent;
import org.flowable.bpmn.model.SubProcess;
import org.flowable.bpmn.model.UserTask;
import org.flowable.engine.history.HistoricActivityInstance;
import org.flowable.engine.history.HistoricProcessInstance;
import org.flowable.engine.repository.ProcessDefinition;
import org.flowable.engine.runtime.ProcessInstance;
import org.flowable.identitylink.api.IdentityLink;
import org.flowable.identitylink.api.IdentityLinkType;
import org.flowable.task.api.Task;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import jakarta.annotation.Resource;
import java.util.ArrayDeque;
import java.util.ArrayList;
import java.util.Deque;
import java.util.HashMap;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Objects;
import java.util.Set;

/**
 * 流程节点与节点审批人
 *
 * @author ruoyi
 */
@Slf4j
@Service
public class FlowNodeServiceImpl extends FlowServiceFactory implements IFlowNodeService {

    /** 发起人办理 */
    private static final String TYPE_INITIATOR = "initiator";
    /** 指定人员办理 */
    private static final String TYPE_USER = "user";
    /** 候选角色办理 */
    private static final String TYPE_ROLE = "role";

    private static final String STATUS_COMPLETED = "completed";
    private static final String STATUS_ACTIVE = "active";
    private static final String STATUS_PENDING = "pending";

    /** 一次遍历的最大节点数，避免异常流程导致死循环 */
    private static final int MAX_TRAVERSE = 2000;

    /** 审批人候选项最多返回条数 */
    private static final int MAX_OPTION_SIZE = 50;

    private static final int MAX_ASSIGNEE_LENGTH = 500;

    @Resource
    private SysFlowNodeAssigneeMapper nodeAssigneeMapper;

    @Resource
    private FlowCustomNodeConfigMapper nodeConfigMapper;

    @Resource
    private ISysUserService sysUserService;

    @Resource
    private ISysRoleService sysRoleService;

    @Override
    public List<FlowNodeDto> listNodes(String procDefId, String deployId, String procInsId) {
        ProcessDefinition definition = resolveDefinition(procDefId, deployId);
        BpmnModel bpmnModel = repositoryService.getBpmnModel(definition.getId());
        if (bpmnModel == null || bpmnModel.getMainProcess() == null) {
            throw new CustomException("流程定义模型不存在，请检查流程是否部署完整");
        }
        List<UserTask> userTasks = collectUserTasks(bpmnModel.getMainProcess());
        Map<String, SysFlowNodeAssignee> configs = loadConfigs(definition.getKey());
        Map<String, String> statusMap = loadActivityStatus(procInsId);
        Map<Long, String> userNames = new HashMap<>();

        List<FlowNodeDto> nodes = new ArrayList<>(userTasks.size());
        for (UserTask userTask : userTasks) {
            nodes.add(buildNode(definition, userTask, configs.get(userTask.getId()),
                    statusMap.get(userTask.getId()), userNames));
        }
        return nodes;
    }

    @Override
    public List<FlowDiagramNodeDto> listDiagramNodes(String procDefId, String deployId) {
        ProcessDefinition definition = resolveDefinition(procDefId, deployId);
        BpmnModel bpmnModel = repositoryService.getBpmnModel(definition.getId());
        if (bpmnModel == null || bpmnModel.getMainProcess() == null) {
            throw new CustomException("流程定义模型不存在，请检查流程是否部署完整");
        }
        Process process = bpmnModel.getMainProcess();
        Map<String, SysFlowNodeAssignee> configs = loadConfigs(definition.getKey());
        Map<Long, String> userNames = new HashMap<>();

        List<FlowDiagramNodeDto> nodes = new ArrayList<>();
        Set<String> visited = new HashSet<>();
        Deque<String> queue = new ArrayDeque<>();
        FlowElement start = null;
        for (FlowElement element : process.getFlowElements()) {
            if (element instanceof StartEvent) {
                start = element;
                break;
            }
        }
        if (start != null) {
            queue.add(start.getId());
        }
        while (!queue.isEmpty() && visited.size() < MAX_TRAVERSE) {
            String elementId = queue.poll();
            if (elementId == null || !visited.add(elementId)) {
                continue;
            }
            FlowElement element = process.getFlowElement(elementId, true);
            if (element == null) {
                continue;
            }
            FlowDiagramNodeDto node = toDiagramNode(definition, element, configs, userNames);
            if (node != null) {
                node.setSort(nodes.size() + 1);
                nodes.add(node);
            }
            if (element instanceof FlowNode) {
                for (SequenceFlow flow : ((FlowNode) element).getOutgoingFlows()) {
                    if (StringUtils.isNotBlank(flow.getTargetRef())) {
                        queue.add(flow.getTargetRef());
                    }
                }
            }
        }
        return nodes;
    }

    @Override
    public Map<String, String> getPresetAssigneeTexts(String procDefId, String procInsId) {
        Map<String, String> result = new HashMap<>();
        if (StringUtils.isBlank(procDefId)) {
            return result;
        }
        try {
            ProcessDefinition definition = repositoryService.createProcessDefinitionQuery()
                    .processDefinitionId(procDefId).singleResult();
            if (definition == null) {
                return result;
            }
            BpmnModel bpmnModel = repositoryService.getBpmnModel(definition.getId());
            if (bpmnModel == null || bpmnModel.getMainProcess() == null) {
                return result;
            }
            Map<String, SysFlowNodeAssignee> configs = loadConfigs(definition.getKey());
            Map<Long, String> userNameCache = new HashMap<>();
            String initiatorName = resolveInitiatorName(procInsId, userNameCache);
            // 运维换人变量一次取回：未传流程实例时无变量无历史，全部走预设（与原行为一致）
            Map<String, Object> variables = StringUtils.isBlank(procInsId) ? null
                    : runtimeService.getVariables(procInsId);
            // 节点运行状态：仍在办理中的节点不走"已办实际审批人"优先级
            Map<String, String> statusMap = StringUtils.isBlank(procInsId) ? new HashMap<>()
                    : loadActivityStatus(procInsId);
            List<UserTask> userTasks = collectUserTasks(bpmnModel.getMainProcess());
            for (UserTask userTask : userTasks) {
                if (userTask == null || StringUtils.isBlank(userTask.getId())) {
                    continue;
                }
                String nodeKey = userTask.getId();

                // 优先级 1：运维换人变量（写入的是 userId，必须转姓名，严禁透出用户 ID）
                if (variables != null) {
                    Object opsAssignee = variables.get(ProcessConstants.OPS_ASSIGNEE_PREFIX + nodeKey);
                    if (opsAssignee != null && StringUtils.isNotBlank(String.valueOf(opsAssignee))) {
                        String names = resolveUserNames(String.valueOf(opsAssignee), userNameCache);
                        // 查不到用户时返回"用户#xxx"占位，视为失败并降级到后续优先级
                        if (StringUtils.isNotBlank(names) && !names.contains("用户#")) {
                            result.put(nodeKey, names);
                            continue;
                        }
                    }
                }

                // 优先级 2：已办节点的实际审批人；活跃节点（未完成）不走本优先级
                if (StringUtils.isNotBlank(procInsId) && !STATUS_ACTIVE.equals(statusMap.get(nodeKey))) {
                    List<HistoricActivityInstance> finished = historyService.createHistoricActivityInstanceQuery()
                            .processInstanceId(procInsId).activityId(nodeKey).finished().list();
                    if (finished != null && !finished.isEmpty()) {
                        List<String> names = new ArrayList<>();
                        for (HistoricActivityInstance activity : finished) {
                            if (activity == null || StringUtils.isBlank(activity.getAssignee())) {
                                continue;
                            }
                            String name = resolveUserNames(activity.getAssignee(), userNameCache);
                            if (StringUtils.isNotBlank(name) && !name.contains("用户#") && !names.contains(name)) {
                                names.add(name);
                            }
                        }
                        if (names.isEmpty()) {
                            // 发起节点被自动跳过时没有实际 assignee，仍需展示起草人：
                            // 仅对 initiator 节点放行到优先级3（用最新起草人姓名兜底），
                            // 其余被跳过节点保持"不展示标签"，避免误读为"他已审批"
                            SysFlowNodeAssignee currentCfg = configs.get(nodeKey);
                            boolean initiatorNode = (currentCfg != null && TYPE_INITIATOR.equals(currentCfg.getAssigneeType()))
                                    || isInitiatorExpression(userTask.getAssignee());
                            if (!initiatorNode) {
                                continue;
                            }
                        } else {
                            result.put(nodeKey, String.join("、", names));
                            continue;
                        }
                    }
                }

                // 优先级 3：现有配置 / BPMN 预设（兜底，保持原逻辑不变）
                SysFlowNodeAssignee config = configs.get(nodeKey);
                String names;
                if (config != null && StringUtils.isNotBlank(config.getAssigneeType())) {
                    names = resolveConfigNamesOnly(config.getAssigneeType(), config.getAssigneeValue(), initiatorName, userNameCache);
                } else {
                    names = resolveModelNamesOnly(userTask, initiatorName, userNameCache);
                }
                result.put(nodeKey, names);
            }
        } catch (Exception e) {
            // 预设审批人仅用于流程图展示，任何异常都不能影响流程图加载
            log.warn("读取节点预设审批人失败，流程定义 {}：{}", procDefId, e.getMessage());
        }
        return result;
    }

    /**
     * 只取审批人姓名（用于流程图标签，不带"指定人员/候选角色"等描述前缀）
     */
    private String resolveConfigNamesOnly(String type, String value, String initiatorName, Map<Long, String> cache) {
        List<String> names = new ArrayList<>();
        if (TYPE_INITIATOR.equals(type)) {
            if (StringUtils.isNotBlank(initiatorName)) {
                names.add(initiatorName);
            }
        } else if (TYPE_USER.equals(type)) {
            String n = resolveUserNames(value, cache);
            if (StringUtils.isNotBlank(n)) {
                names.add(n);
            }
        } else if (TYPE_ROLE.equals(type)) {
            List<SysUser> users = nodeAssigneeMapper.selectUsersByRoleKeys(splitValues(value));
            addUserNames(users, names);
        }
        return String.join("、", names);
    }

    /**
     * BPMN 默认办理人只取姓名（用于流程图标签）
     */
    private String resolveModelNamesOnly(UserTask userTask, String initiatorName, Map<Long, String> cache) {
        List<String> names = new ArrayList<>();
        String assignee = StringUtils.trimToEmpty(userTask.getAssignee());
        if (StringUtils.isNotBlank(assignee)) {
            if (isInitiatorExpression(assignee)) {
                if (StringUtils.isNotBlank(initiatorName)) {
                    names.add(initiatorName);
                }
            } else if (!assignee.startsWith("${")) {
                String n = resolveUserNames(assignee, cache);
                if (StringUtils.isNotBlank(n)) {
                    names.add(n);
                }
            }
        }
        if (userTask.getCandidateUsers() != null && !userTask.getCandidateUsers().isEmpty()) {
            String n = resolveUserNames(String.join(",", userTask.getCandidateUsers()), cache);
            if (StringUtils.isNotBlank(n)) {
                names.add(n);
            }
        }
        if (userTask.getCandidateGroups() != null && !userTask.getCandidateGroups().isEmpty()) {
            addUserNames(nodeAssigneeMapper.selectUsersByRoleKeys(new ArrayList<>(userTask.getCandidateGroups())), names);
        }
        return String.join("、", names);
    }

    private void addUserNames(List<SysUser> users, List<String> names) {
        if (users == null) {
            return;
        }
        for (SysUser u : users) {
            String n = u == null ? "" : StringUtils.defaultIfBlank(u.getNickName(), u.getUserName());
            if (StringUtils.isNotBlank(n) && !names.contains(n)) {
                names.add(n);
            }
        }
    }

    /**
     * 从流程实例读取发起人姓名（INITIATOR 为发起时写入，非运行期加签/转办变更）
     */
    private String resolveInitiatorName(String procInsId, Map<Long, String> cache) {
        if (StringUtils.isBlank(procInsId)) {
            return "";
        }
        try {
            Object initiator = runtimeService.getVariable(procInsId, ProcessConstants.PROCESS_INITIATOR);
            if (initiator == null) {
                HistoricProcessInstance hisIns = historyService.createHistoricProcessInstanceQuery()
                        .processInstanceId(procInsId).includeProcessVariables().singleResult();
                if (hisIns != null) {
                    initiator = hisIns.getProcessVariables() == null ? null
                            : hisIns.getProcessVariables().get(ProcessConstants.PROCESS_INITIATOR);
                }
            }
            return initiator == null ? "" : resolveUserNames(String.valueOf(initiator), cache);
        } catch (Exception e) {
            log.warn("读取流程发起人姓名失败，流程实例 {}：{}", procInsId, e.getMessage());
            return "";
        }
    }

    /**
     * 把 BPMN 元素转换为节点目录条目，返回 null 表示该元素不在目录中展示
     */
    private FlowDiagramNodeDto toDiagramNode(ProcessDefinition definition, FlowElement element,
                                             Map<String, SysFlowNodeAssignee> configs,
                                             Map<Long, String> userNames) {
        FlowDiagramNodeDto node = new FlowDiagramNodeDto();
        node.setNodeKey(element.getId());
        node.setNodeType(element.getClass().getSimpleName());
        String name = StringUtils.trim(element.getName());

        if (element instanceof StartEvent) {
            node.setNodeCategory("start");
            node.setCategoryLabel("开始");
            node.setNodeName(StringUtils.defaultIfBlank(name, "开始"));
        } else if (element instanceof EndEvent) {
            node.setNodeCategory("end");
            node.setCategoryLabel("结束");
            node.setNodeName(StringUtils.defaultIfBlank(name, "结束"));
        } else if (element instanceof UserTask) {
            UserTask userTask = (UserTask) element;
            node.setNodeCategory("approval");
            node.setCategoryLabel("审批");
            node.setNodeName(StringUtils.defaultIfBlank(name, userTask.getId()));
            node.setAssignable(true);
            FlowNodeDto detail = buildNode(definition, userTask, configs.get(userTask.getId()), null, userNames);
            node.setAssigneeText(detail.getAssigneeText());
            node.setConfigured(detail.isConfigured());
        } else if (element instanceof Gateway) {
            // 无名称的网关只是连线中转，展示出来是噪音
            if (StringUtils.isBlank(name)) {
                return null;
            }
            node.setNodeCategory("condition");
            node.setCategoryLabel("条件");
            node.setNodeName(name);
        } else if (element instanceof ServiceTask || element instanceof ScriptTask
                || element instanceof CallActivity) {
            if (StringUtils.isBlank(name)) {
                return null;
            }
            node.setNodeCategory("auto");
            node.setCategoryLabel("自动");
            node.setNodeName(name);
        } else {
            return null;
        }
        return node;
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public FlowNodeDto saveAssignee(FlowNodeAssigneeVo vo) {
        ProcessDefinition definition = resolveDefinition(vo.getProcDefId(), vo.getDeployId());
        UserTask userTask = findUserTask(definition, vo.getNodeKey());
        String type = normalizeType(vo.getAssigneeType());
        String value = normalizeValue(type, vo.getAssigneeValue());

        SysFlowNodeAssignee record = new SysFlowNodeAssignee();
        record.setProcDefKey(definition.getKey());
        record.setProcDefId(definition.getId());
        record.setNodeKey(userTask.getId());
        record.setNodeName(StringUtils.defaultIfBlank(userTask.getName(), userTask.getId()));
        record.setAssigneeType(type);
        record.setAssigneeValue(value);
        record.setUpdateBy(currentUserName());
        nodeAssigneeMapper.upsert(record);

        SysFlowNodeAssignee saved = nodeAssigneeMapper.selectByNode(definition.getKey(), userTask.getId());
        return buildNode(definition, userTask, saved, null, new HashMap<>());
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void resetAssignee(String procDefId, String deployId, String nodeKey) {
        ProcessDefinition definition = resolveDefinition(procDefId, deployId);
        UserTask userTask = findUserTask(definition, nodeKey);
        nodeAssigneeMapper.deleteByNode(definition.getKey(), userTask.getId());
    }

    @Override
    public void applyToActiveTasks(String processInstanceId) {
        if (StringUtils.isBlank(processInstanceId)) {
            return;
        }
        try {
            ProcessInstance instance = runtimeService.createProcessInstanceQuery()
                    .processInstanceId(processInstanceId).singleResult();
            if (instance == null) {
                // 流程已结束，没有需要指派的待办任务
                return;
            }
            List<Task> tasks = taskService.createTaskQuery().processInstanceId(processInstanceId).list();
            if (tasks == null || tasks.isEmpty()) {
                return;
            }
            // 运维换人变量一次取回：未来节点生成时优先级最高，不受是否配置节点审批人影响
            Map<String, Object> variables = runtimeService.getVariables(processInstanceId);
            Map<String, SysFlowNodeAssignee> configMap = new HashMap<>();
            ProcessDefinition definition = repositoryService.createProcessDefinitionQuery()
                    .processDefinitionId(instance.getProcessDefinitionId()).singleResult();
            if (definition != null) {
                List<SysFlowNodeAssignee> configs = nodeAssigneeMapper.selectByProcDefKey(definition.getKey());
                if (configs != null) {
                    for (SysFlowNodeAssignee config : configs) {
                        if (config != null && StringUtils.isNotBlank(config.getNodeKey())) {
                            configMap.put(config.getNodeKey(), config);
                        }
                    }
                }
            }
            for (Task task : tasks) {
                String nodeKey = task.getTaskDefinitionKey();
                Object opsAssignee = variables == null ? null
                        : variables.get(ProcessConstants.OPS_ASSIGNEE_PREFIX + nodeKey);
                if (opsAssignee != null && StringUtils.isNotBlank(String.valueOf(opsAssignee))) {
                    try {
                        clearCandidates(task.getId());
                        taskService.setAssignee(task.getId(), String.valueOf(opsAssignee));
                    } catch (Exception e) {
                        log.warn("节点 {} 应用运维换人失败：{}", nodeKey, e.getMessage());
                    }
                    // 运维换人优先级最高，跳过节点审批人配置的常规指派
                    continue;
                }
                SysFlowNodeAssignee config = configMap.get(nodeKey);
                if (config == null) {
                    continue;
                }
                applyToTask(task, config, processInstanceId);
            }
        } catch (Exception e) {
            // 审批人配置属于增强能力，任何异常都不能影响流程流转本身
            log.warn("应用节点审批人失败，流程实例 {}：{}", processInstanceId, e.getMessage());
        }
    }

    @Override
    public List<FlowUserOptionDto> listUserOptions(String keyword) {
        List<FlowUserOptionDto> options = new ArrayList<>();
        List<SysUser> users = sysUserService.selectUserList(new SysUser());
        String key = StringUtils.trimToEmpty(keyword).toLowerCase();
        for (SysUser user : users) {
            if (user == null || user.getUserId() == null) {
                continue;
            }
            if (!"0".equals(user.getStatus())) {
                continue;
            }
            String nickName = StringUtils.defaultIfBlank(user.getNickName(), user.getUserName());
            if (StringUtils.isNotBlank(key)
                    && !containsIgnoreCase(user.getUserName(), key)
                    && !containsIgnoreCase(user.getNickName(), key)) {
                continue;
            }
            options.add(new FlowUserOptionDto(user.getUserId(), user.getUserName(), nickName));
            if (options.size() >= MAX_OPTION_SIZE) {
                break;
            }
        }
        return options;
    }

    @Override
    public List<FlowRoleOptionDto> listRoleOptions() {
        List<SysRole> roles = sysRoleService.selectRoleList(new SysRole());
        List<FlowRoleOptionDto> options = new ArrayList<>();
        for (SysRole role : roles) {
            if (role == null || StringUtils.isBlank(role.getRoleKey()) || !"0".equals(role.getStatus())) {
                continue;
            }
            options.add(new FlowRoleOptionDto(role.getRoleKey(), role.getRoleName()));
        }
        return options;
    }

    /* ------------------------------ 内部实现 ------------------------------ */

    private ProcessDefinition resolveDefinition(String procDefId, String deployId) {
        ProcessDefinition definition;
        if (StringUtils.isNotBlank(procDefId)) {
            definition = repositoryService.createProcessDefinitionQuery()
                    .processDefinitionId(procDefId).singleResult();
        } else if (StringUtils.isNotBlank(deployId)) {
            definition = repositoryService.createProcessDefinitionQuery()
                    .deploymentId(deployId).singleResult();
        } else {
            throw new CustomException("缺少流程定义信息");
        }
        if (definition == null) {
            throw new CustomException("流程定义不存在或已被删除，请刷新列表后重试");
        }
        return definition;
    }

    /**
     * 按流程走向收集用户任务节点，保证节点顺序与流程图一致
     */
    private List<UserTask> collectUserTasks(Process process) {
        List<UserTask> ordered = new ArrayList<>();
        Set<String> visited = new HashSet<>();
        Deque<String> queue = new ArrayDeque<>();

        FlowElement start = null;
        for (FlowElement element : process.getFlowElements()) {
            if (element instanceof StartEvent) {
                start = element;
                break;
            }
        }
        if (start != null) {
            queue.add(start.getId());
        }
        while (!queue.isEmpty() && visited.size() < MAX_TRAVERSE) {
            String elementId = queue.poll();
            if (elementId == null || !visited.add(elementId)) {
                continue;
            }
            FlowElement element = process.getFlowElement(elementId, true);
            if (element == null) {
                continue;
            }
            if (element instanceof UserTask) {
                ordered.add((UserTask) element);
            }
            if (element instanceof FlowNode) {
                for (SequenceFlow flow : ((FlowNode) element).getOutgoingFlows()) {
                    if (StringUtils.isNotBlank(flow.getTargetRef())) {
                        queue.add(flow.getTargetRef());
                    }
                }
            }
        }

        // 兜底：补上未从起点遍历到的用户任务（子流程等）
        List<UserTask> all = new ArrayList<>();
        collectAllUserTasks(process.getFlowElements(), all);
        for (UserTask userTask : all) {
            if (!containsNode(ordered, userTask.getId())) {
                ordered.add(userTask);
            }
        }
        return ordered;
    }

    private void collectAllUserTasks(Iterable<FlowElement> elements, List<UserTask> target) {
        if (elements == null) {
            return;
        }
        for (FlowElement element : elements) {
            if (element instanceof UserTask) {
                target.add((UserTask) element);
            } else if (element instanceof SubProcess) {
                collectAllUserTasks(((SubProcess) element).getFlowElements(), target);
            }
        }
    }

    private boolean containsNode(List<UserTask> nodes, String nodeKey) {
        for (UserTask node : nodes) {
            if (StringUtils.equals(node.getId(), nodeKey)) {
                return true;
            }
        }
        return false;
    }

    private UserTask findUserTask(ProcessDefinition definition, String nodeKey) {
        if (StringUtils.isBlank(nodeKey)) {
            throw new CustomException("请选择要设置审批人的节点");
        }
        BpmnModel bpmnModel = repositoryService.getBpmnModel(definition.getId());
        if (bpmnModel == null || bpmnModel.getMainProcess() == null) {
            throw new CustomException("流程定义模型不存在，请检查流程是否部署完整");
        }
        FlowElement element = bpmnModel.getMainProcess().getFlowElement(nodeKey, true);
        if (!(element instanceof UserTask)) {
            throw new CustomException("节点不存在或不是审批节点：" + nodeKey);
        }
        return (UserTask) element;
    }

    private Map<String, SysFlowNodeAssignee> loadConfigs(String procDefKey) {
        Map<String, SysFlowNodeAssignee> configs = new LinkedHashMap<>();
        if (StringUtils.isBlank(procDefKey)) {
            return configs;
        }
        List<SysFlowNodeAssignee> list = nodeAssigneeMapper.selectByProcDefKey(procDefKey);
        if (list == null) {
            return configs;
        }
        for (SysFlowNodeAssignee config : list) {
            if (config != null && StringUtils.isNotBlank(config.getNodeKey())) {
                configs.put(config.getNodeKey(), config);
            }
        }
        return configs;
    }

    /**
     * 节点运行状态：处理中 > 已通过 > 待流转
     */
    private Map<String, String> loadActivityStatus(String procInsId) {
        Map<String, String> statusMap = new HashMap<>();
        if (StringUtils.isBlank(procInsId)) {
            return statusMap;
        }
        List<HistoricActivityInstance> activities = historyService.createHistoricActivityInstanceQuery()
                .processInstanceId(procInsId).list();
        for (HistoricActivityInstance activity : activities) {
            if (activity == null || StringUtils.isBlank(activity.getActivityId())) {
                continue;
            }
            // 退回产生的历史记录需要忽略
            if (StringUtils.isNotBlank(activity.getDeleteReason())) {
                continue;
            }
            String nodeKey = activity.getActivityId();
            if (activity.getEndTime() == null) {
                statusMap.put(nodeKey, STATUS_ACTIVE);
            } else if (!STATUS_ACTIVE.equals(statusMap.get(nodeKey))) {
                statusMap.put(nodeKey, STATUS_COMPLETED);
            }
        }
        return statusMap;
    }

    private FlowNodeDto buildNode(ProcessDefinition definition, UserTask userTask,
                                  SysFlowNodeAssignee config, String status,
                                  Map<Long, String> userNameCache) {
        FlowNodeDto node = new FlowNodeDto();
        node.setProcDefId(definition.getId());
        node.setProcDefKey(definition.getKey());
        node.setNodeKey(userTask.getId());
        node.setNodeName(StringUtils.defaultIfBlank(userTask.getName(), userTask.getId()));
        node.setNodeType("userTask");
        node.setAssignable(true);
        node.setDocumentation(userTask.getDocumentation());
        node.setFormKey(userTask.getFormKey());

        String modelAssignee = describeModelAssignee(userTask, userNameCache);
        node.setModelAssignee(modelAssignee);

        if (config != null && StringUtils.isNotBlank(config.getAssigneeType())) {
            node.setConfigured(true);
            node.setAssigneeType(config.getAssigneeType());
            node.setAssigneeValue(config.getAssigneeValue());
            node.setAssigneeText(describeConfigAssignee(config.getAssigneeType(), config.getAssigneeValue(), userNameCache));
            node.setUpdateTime(config.getUpdateTime());
        } else {
            node.setConfigured(false);
            node.setAssigneeText(modelAssignee);
        }

        String nodeStatus = StringUtils.defaultIfBlank(status, STATUS_PENDING);
        node.setStatus(nodeStatus);
        node.setStatusText(statusText(nodeStatus));
        return node;
    }

    private String statusText(String status) {
        if (STATUS_COMPLETED.equals(status)) {
            return "已通过";
        }
        if (STATUS_ACTIVE.equals(status)) {
            return "处理中";
        }
        return "待流转";
    }

    /**
     * 流程图里原有办理人的可读描述
     */
    private String describeModelAssignee(UserTask userTask, Map<Long, String> userNameCache) {
        List<String> parts = new ArrayList<>();
        String assignee = StringUtils.trimToEmpty(userTask.getAssignee());
        if (StringUtils.isNotBlank(assignee)) {
            if (isInitiatorExpression(assignee)) {
                parts.add("发起人");
            } else if (assignee.startsWith("${")) {
                parts.add("动态办理人：" + assignee);
            } else {
                parts.add("指定人员：" + resolveUserNames(assignee, userNameCache));
            }
        }
        if (userTask.getCandidateUsers() != null && !userTask.getCandidateUsers().isEmpty()) {
            parts.add("候选用户：" + resolveUserNames(String.join(",", userTask.getCandidateUsers()), userNameCache));
        }
        if (userTask.getCandidateGroups() != null && !userTask.getCandidateGroups().isEmpty()) {
            parts.add("候选角色：" + resolveRoleNames(String.join(",", userTask.getCandidateGroups())));
        }
        return String.join("；", parts);
    }

    private String describeConfigAssignee(String type, String value, Map<Long, String> userNameCache) {
        if (TYPE_INITIATOR.equals(type)) {
            return "发起人（提交人）";
        }
        if (TYPE_USER.equals(type)) {
            String names = resolveUserNames(value, userNameCache);
            return StringUtils.isBlank(names) ? "" : "指定人员：" + names;
        }
        if (TYPE_ROLE.equals(type)) {
            String names = resolveRoleNames(value);
            if (StringUtils.isBlank(names)) {
                return "";
            }
            List<String> roleKeys = splitValues(value);
            SysUser soleUser = findSoleRoleUser(roleKeys);
            if (Objects.nonNull(soleUser)) {
                String soleName = StringUtils.defaultIfBlank(soleUser.getNickName(), soleUser.getUserName());
                return "候选角色：" + names + "（自动指派给 " + soleName + "）";
            }
            return "候选角色：" + names + "（角色成员认领）";
        }
        return "";
    }

    private String resolveUserNames(String value, Map<Long, String> cache) {
        List<String> names = new ArrayList<>();
        for (String item : splitValues(value)) {
            if (StringUtils.isNumeric(item)) {
                Long userId = Long.valueOf(item);
                String name = cache.get(userId);
                if (name == null) {
                    SysUser user = sysUserService.selectUserById(userId);
                    name = (user == null || "2".equals(user.getDelFlag()))
                            ? "用户#" + userId
                            : StringUtils.defaultIfBlank(user.getNickName(), user.getUserName());
                    cache.put(userId, name);
                }
                names.add(name);
            } else {
                names.add(item);
            }
        }
        return String.join("、", names);
    }

    private String resolveRoleNames(String value) {
        Map<String, String> roleMap = new HashMap<>();
        List<SysRole> roles = sysRoleService.selectRoleList(new SysRole());
        for (SysRole role : roles) {
            if (role != null && StringUtils.isNotBlank(role.getRoleKey())) {
                roleMap.put(role.getRoleKey(), StringUtils.defaultIfBlank(role.getRoleName(), role.getRoleKey()));
            }
        }
        List<String> names = new ArrayList<>();
        for (String item : splitValues(value)) {
            names.add(roleMap.getOrDefault(item, item));
        }
        return String.join("、", names);
    }

    private String normalizeType(String type) {
        String value = StringUtils.trimToEmpty(type).toLowerCase();
        if (!TYPE_INITIATOR.equals(value) && !TYPE_USER.equals(value) && !TYPE_ROLE.equals(value)) {
            throw new CustomException("请选择审批人类型：发起人、指定人员或候选角色");
        }
        return value;
    }

    /**
     * 校验并归一化审批人取值：为空的审批人不允许保存
     */
    private String normalizeValue(String type, String rawValue) {
        if (TYPE_INITIATOR.equals(type)) {
            return "";
        }
        List<String> values = splitValues(rawValue);
        if (values.isEmpty()) {
            throw new CustomException(TYPE_USER.equals(type) ? "请选择审批人，审批人不能为空" : "请选择候选角色，候选角色不能为空");
        }

        if (TYPE_USER.equals(type)) {
            for (String item : values) {
                if (!StringUtils.isNumeric(item)) {
                    throw new CustomException("审批人参数不合法：" + item);
                }
                SysUser user = sysUserService.selectUserById(Long.valueOf(item));
                if (user == null || "2".equals(user.getDelFlag())) {
                    throw new CustomException("审批人不存在或已删除：" + item);
                }
            }
        } else {
            Set<String> roleKeys = new HashSet<>();
            for (SysRole role : sysRoleService.selectRoleList(new SysRole())) {
                if (role != null && StringUtils.isNotBlank(role.getRoleKey())) {
                    roleKeys.add(role.getRoleKey());
                }
            }
            for (String item : values) {
                if (!roleKeys.contains(item)) {
                    throw new CustomException("候选角色不存在：" + item);
                }
            }
        }

        String value = String.join(",", values);
        if (value.length() > MAX_ASSIGNEE_LENGTH) {
            throw new CustomException("审批人数量过多，请减少后重试");
        }
        return value;
    }

    private List<String> splitValues(String rawValue) {
        List<String> values = new ArrayList<>();
        if (StringUtils.isBlank(rawValue)) {
            return values;
        }
        for (String item : rawValue.split(",")) {
            String value = StringUtils.trimToEmpty(item);
            if (StringUtils.isNotBlank(value) && !values.contains(value)) {
                values.add(value);
            }
        }
        return values;
    }

    private boolean isInitiatorExpression(String assignee) {
        return assignee != null && assignee.replace(" ", "").matches("^\\$\\{\\s*[iI]nitiator\\s*\\}$");
    }

    private boolean containsIgnoreCase(String source, String keyword) {
        return source != null && source.toLowerCase().contains(keyword);
    }

    private String currentUserName() {
        try {
            return SecurityUtils.getUsername();
        } catch (Exception e) {
            return "system";
        }
    }

    /**
     * 把配置的审批人应用到任务：先清掉流程图里的候选组，避免出现“配置的人 + 原候选人”双重审批权
     */
    private void applyToTask(Task task, SysFlowNodeAssignee config, String processInstanceId) {
        try {
            String type = config.getAssigneeType();
            List<String> values = splitValues(config.getAssigneeValue());
            if (TYPE_INITIATOR.equals(type)) {
                Object initiator = runtimeService.getVariable(processInstanceId, ProcessConstants.PROCESS_INITIATOR);
                if (initiator != null) {
                    clearCandidates(task.getId());
                    taskService.setAssignee(task.getId(), String.valueOf(initiator));
                }
                return;
            }
            if (values.isEmpty()) {
                return;
            }
            if (TYPE_USER.equals(type)) {
                clearCandidates(task.getId());
                if (values.size() == 1) {
                    taskService.setAssignee(task.getId(), values.get(0));
                } else {
                    taskService.setAssignee(task.getId(), null);
                    for (String userId : values) {
                        taskService.addCandidateUser(task.getId(), userId);
                    }
                }
                return;
            }
            if (TYPE_ROLE.equals(type)) {
                clearCandidates(task.getId());
                taskService.setAssignee(task.getId(), null);
                for (String roleKey : values) {
                    taskService.addCandidateGroup(task.getId(), roleKey);
                }
                // 角色下只有一名启用成员时直接指派：否则任务会一直停在"待认领"，
                // 使用者配置了审批人却看不到具体办理人，和"某个人负责这个节点"的预期不符
                SysUser soleUser = findSoleRoleUser(values);
                if (soleUser != null) {
                    clearCandidates(task.getId());
                    taskService.setAssignee(task.getId(), String.valueOf(soleUser.getUserId()));
                }
            }
        } catch (Exception e) {
            log.warn("节点 {} 应用审批人失败：{}", task.getTaskDefinitionKey(), e.getMessage());
        }
    }

    /**
     * 判断节点是否设置了自定义审批人。
     * 发起流程时用它区分「用户明确要求停在此节点」与「流程图自带的发起人节点」
     */
    @Override
    public boolean hasAssigneeConfig(String procDefKey, String nodeKey) {
        if (StringUtils.isBlank(procDefKey) || StringUtils.isBlank(nodeKey)) {
            return false;
        }
        return nodeAssigneeMapper.selectByNode(procDefKey, nodeKey) != null;
    }

    @Override
    public boolean isInitiatorNode(String procDefKey, String nodeKey) {
        if (StringUtils.isBlank(procDefKey) || StringUtils.isBlank(nodeKey)) {
            return false;
        }
        SysFlowNodeAssignee config = nodeAssigneeMapper.selectByNode(procDefKey, nodeKey);
        if (config != null) {
            return TYPE_INITIATOR.equalsIgnoreCase(config.getAssigneeType());
        }
        // 未配置节点审批人时，兼容 BPMN 中直接声明的 ${initiator}（如 AI 生成的「填写申请」节点），
        // 使驳回后同样进入「填写申请 / 重新提交 / 中止流程」界面
        try {
            ProcessDefinition definition = repositoryService.createProcessDefinitionQuery()
                    .processDefinitionKey(procDefKey).latestVersion().singleResult();
            if (definition == null) {
                return false;
            }
            BpmnModel model = repositoryService.getBpmnModel(definition.getId());
            FlowElement element = model == null ? null : model.getFlowElement(nodeKey);
            if (!(element instanceof UserTask)) {
                return false;
            }
            UserTask userTask = (UserTask) element;
            if (isInitiatorExpression(userTask.getAssignee())) {
                return true;
            }
            if (userTask.getCandidateUsers() != null) {
                for (String candidate : userTask.getCandidateUsers()) {
                    if (isInitiatorExpression(candidate)) {
                        return true;
                    }
                }
            }
            if (userTask.getCandidateGroups() != null) {
                for (String candidate : userTask.getCandidateGroups()) {
                    if (isInitiatorExpression(candidate)) {
                        return true;
                    }
                }
            }
        } catch (Exception e) {
            log.warn("读取 BPMN 发起者节点失败，流程 {} 节点 {}：{}", procDefKey, nodeKey, e.getMessage());
        }
        return false;
    }

    @Override
    public boolean isNotifyNode(String procDefKey, String nodeKey) {
        if (StringUtils.isBlank(procDefKey) || StringUtils.isBlank(nodeKey)) {
            return false;
        }
        try {
            FlowCustomNodeConfig config = nodeConfigMapper.selectEffectiveByProcDefKeyAndNodeKey(procDefKey, nodeKey);
            if (config == null) {
                return false;
            }
            String category = StringUtils.trimToEmpty(config.getNodeCategory()).toLowerCase();
            return "notify".equals(category) || "inform".equals(category) || "cc".equals(category)
                    || "知会".equals(category) || "知会节点".equals(category);
        } catch (Exception e) {
            log.warn("读取节点类别失败，流程 {} 节点 {}：{}", procDefKey, nodeKey, e.getMessage());
            return false;
        }
    }

    /**
     * 角色成员恰好只有一人时返回该成员，否则返回 null（多人时保持"候选人认领"语义）
     */
    private SysUser findSoleRoleUser(List<String> roleKeys) {
        if (roleKeys == null || roleKeys.isEmpty()) {
            return null;
        }
        List<SysUser> users = nodeAssigneeMapper.selectUsersByRoleKeys(roleKeys);
        if (users == null || users.size() != 1) {
            return null;
        }
        return users.get(0);
    }

    private void clearCandidates(String taskId) {        List<IdentityLink> links = taskService.getIdentityLinksForTask(taskId);
        for (IdentityLink link : links) {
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
}
