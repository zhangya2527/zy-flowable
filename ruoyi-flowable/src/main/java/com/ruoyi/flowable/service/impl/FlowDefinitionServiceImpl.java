package com.ruoyi.flowable.service.impl;

import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.github.pagehelper.PageHelper;
import com.github.pagehelper.PageInfo;
import com.ruoyi.flowable.common.constant.ProcessConstants;
import com.ruoyi.common.constant.HttpStatus;
import com.ruoyi.common.core.domain.AjaxResult;
import com.ruoyi.common.core.domain.entity.SysUser;
import com.ruoyi.common.exception.ServiceException;
import com.ruoyi.common.utils.SecurityUtils;
import com.alibaba.fastjson2.JSON;
import com.alibaba.fastjson2.JSONArray;
import com.alibaba.fastjson2.JSONObject;
import com.ruoyi.flowable.common.enums.FlowComment;
import com.ruoyi.flowable.domain.vo.FlowDiagramVo;
import com.ruoyi.flowable.domain.vo.FlowStartIdentity;
import com.ruoyi.system.domain.FlowProcDefDto;
import com.ruoyi.system.domain.SysPosition;
import com.ruoyi.flowable.factory.FlowServiceFactory;
import com.ruoyi.flowable.service.IFlowDefinitionService;
import com.ruoyi.flowable.service.IFlowNodeService;
import com.ruoyi.flowable.service.ISysDeployFormService;
import com.ruoyi.system.domain.SysForm;
import com.ruoyi.system.mapper.FlowDeployMapper;
import com.ruoyi.system.service.ISysDeptService;
import com.ruoyi.system.service.ISysPostService;
import com.ruoyi.system.service.ISysPositionService;
import com.ruoyi.system.service.ISysUserService;
import lombok.extern.slf4j.Slf4j;
import org.apache.commons.io.IOUtils;
import org.apache.commons.lang3.StringUtils;
import org.flowable.bpmn.model.BpmnModel;
import org.flowable.bpmn.model.FlowElement;
import org.flowable.bpmn.model.SequenceFlow;
import org.flowable.bpmn.model.UserTask;
import org.flowable.engine.repository.Deployment;
import org.flowable.engine.repository.ProcessDefinition;
import org.flowable.engine.repository.ProcessDefinitionQuery;
import org.flowable.engine.runtime.ProcessInstance;
import org.flowable.image.impl.DefaultProcessDiagramGenerator;
import org.flowable.task.api.Task;
import org.springframework.beans.BeanUtils;
import org.springframework.stereotype.Service;

import jakarta.annotation.Resource;
import java.io.IOException;
import java.io.InputStream;
import java.math.BigDecimal;
import java.nio.charset.StandardCharsets;
import java.util.*;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/**
 * 流程定义
 *
 * @author Tony
 * @date 2021-04-03
 */
@Service
@Slf4j
public class FlowDefinitionServiceImpl extends FlowServiceFactory implements IFlowDefinitionService {

    /** 流程主题在发起载荷中的保留键，由前端弹窗写入 */
    private static final String PROCESS_SUBJECT_KEY = "__processSubject";
    /** 发起身份在发起载荷中的保留键，值为所选身份的 positionId */
    private static final String START_IDENTITY_KEY = "__startIdentity";

    @Resource
    private ISysDeployFormService sysDeployFormService;

    @Resource
    private ISysUserService sysUserService;

    @Resource
    private ISysDeptService sysDeptService;

    @Resource
    private FlowDeployMapper flowDeployMapper;

    @Resource
    private IFlowNodeService flowNodeService;

    @Resource
    private FlowStartVariableProvider flowStartVariableProvider;

    @Resource
    private ISysPositionService sysPositionService;

    private static final String BPMN_FILE_SUFFIX = ".bpmn";

    @Override
    public boolean exist(String processDefinitionKey) {
        ProcessDefinitionQuery processDefinitionQuery
                = repositoryService.createProcessDefinitionQuery().processDefinitionKey(processDefinitionKey);
        long count = processDefinitionQuery.count();
        return count > 0 ? true : false;
    }


    /**
     * 流程定义列表
     *
     * @param pageNum  当前页码
     * @param pageSize 每页条数
     * @return 流程定义分页列表数据
     */
    @Override
    public Page<FlowProcDefDto> list(String name, Integer pageNum, Integer pageSize) {
        Page<FlowProcDefDto> page = new Page<>();
//        // 流程定义列表数据查询
//        final ProcessDefinitionQuery processDefinitionQuery = repositoryService.createProcessDefinitionQuery();
//        if (StringUtils.isNotEmpty(name)) {
//            processDefinitionQuery.processDefinitionNameLike(name);
//        }
////        processDefinitionQuery.orderByProcessDefinitionKey().asc();
//        page.setTotal(processDefinitionQuery.count());
//        List<ProcessDefinition> processDefinitionList = processDefinitionQuery.listPage(pageSize * (pageNum - 1), pageSize);
//
//        List<FlowProcDefDto> dataList = new ArrayList<>();
//        for (ProcessDefinition processDefinition : processDefinitionList) {
//            String deploymentId = processDefinition.getDeploymentId();
//            Deployment deployment = repositoryService.createDeploymentQuery().deploymentId(deploymentId).singleResult();
//            FlowProcDefDto reProcDef = new FlowProcDefDto();
//            BeanUtils.copyProperties(processDefinition, reProcDef);
//            SysForm sysForm = sysDeployFormService.selectSysDeployFormByDeployId(deploymentId);
//            if (Objects.nonNull(sysForm)) {
//                reProcDef.setFormName(sysForm.getFormName());
//                reProcDef.setFormId(sysForm.getFormId());
//            }
//            // 流程定义时间
//            reProcDef.setDeploymentTime(deployment.getDeploymentTime());
//            dataList.add(reProcDef);
//        }
        PageHelper.startPage(pageNum, pageSize);
        final List<FlowProcDefDto> dataList = flowDeployMapper.selectDeployList(name);
        // 加载挂表单
        for (FlowProcDefDto procDef : dataList) {
            SysForm sysForm = sysDeployFormService.selectSysDeployFormByDeployId(procDef.getDeploymentId());
            if (Objects.nonNull(sysForm)) {
                procDef.setFormName(sysForm.getFormName());
                procDef.setFormId(sysForm.getFormId());
            }
        }
        page.setTotal(new PageInfo(dataList).getTotal());
        page.setRecords(dataList);
        return page;
    }


    /**
     * 导入流程文件
     *
     * 当每个key的流程第一次部署时，指定版本为1。对其后所有使用相同key的流程定义，
     * 部署时版本会在该key当前已部署的最高版本号基础上加1。key参数用于区分流程定义
     * @param name
     * @param category
     * @param in
     */
    @Override
    public void importFile(String name, String category, InputStream in) {
        Deployment deploy = repositoryService.createDeployment().addInputStream(name + BPMN_FILE_SUFFIX, in).name(name).category(category).deploy();
        ProcessDefinition definition = repositoryService.createProcessDefinitionQuery().deploymentId(deploy.getId()).singleResult();
        repositoryService.setProcessDefinitionCategory(definition.getId(), category);

    }

    /**
     * 读取xml
     *
     * @param deployId
     * @return
     */
    @Override
    public AjaxResult readXml(String deployId) throws IOException {
        ProcessDefinition definition = repositoryService.createProcessDefinitionQuery().deploymentId(deployId).singleResult();
        InputStream inputStream = repositoryService.getResourceAsStream(definition.getDeploymentId(), definition.getResourceName());
        String result = IOUtils.toString(inputStream, StandardCharsets.UTF_8.name());
        return AjaxResult.success("", result);
    }

    /**
     * 获取流程图
     *
     * @param definitionKey 流程定义标识：流程标识（KEY，取最新版本）或流程定义ID（key:version:deploymentId）
     * @param version       流程版本号，仅在传流程标识时生效，为空取最新版本
     * @return 流程图信息，含流程图 XML
     */
    @Override
    public AjaxResult getDiagram(String definitionKey, Integer version) {
        String key = StringUtils.trimToNull(definitionKey);
        if (Objects.isNull(key)) {
            return AjaxResult.error(HttpStatus.BAD_REQUEST, "流程定义标识不能为空");
        }
        if (Objects.nonNull(version) && version <= 0) {
            return AjaxResult.error(HttpStatus.BAD_REQUEST, "流程版本号必须大于 0");
        }
        ProcessDefinitionQuery query = repositoryService.createProcessDefinitionQuery();
        if (key.contains(":")) {
            // 传入的是流程定义ID（key:version:deploymentId），按ID精确查询
            query.processDefinitionId(key);
        } else if (Objects.nonNull(version)) {
            query.processDefinitionKey(key).processDefinitionVersion(version);
        } else {
            query.processDefinitionKey(key).latestVersion();
        }
        ProcessDefinition definition = query.singleResult();
        if (Objects.isNull(definition)) {
            String displayKey = (!key.contains(":") && Objects.nonNull(version))
                    ? key + "（版本 " + version + "）" : key;
            return AjaxResult.error(HttpStatus.NOT_FOUND, "流程定义不存在：" + displayKey);
        }
        String resourceName = definition.getResourceName();
        InputStream inputStream = null;
        try {
            if (StringUtils.isNotBlank(resourceName)) {
                inputStream = repositoryService.getResourceAsStream(definition.getDeploymentId(), resourceName);
            }
            if (Objects.isNull(inputStream)) {
                // 兜底：资源名异常时遍历部署资源，取第一个 bpmn 文件
                for (String name : repositoryService.getDeploymentResourceNames(definition.getDeploymentId())) {
                    String lower = name.toLowerCase();
                    if (lower.endsWith(".bpmn") || lower.endsWith(".bpmn20.xml")) {
                        resourceName = name;
                        inputStream = repositoryService.getResourceAsStream(definition.getDeploymentId(), name);
                        break;
                    }
                }
            }
            if (Objects.isNull(inputStream)) {
                return AjaxResult.error(HttpStatus.NOT_FOUND, "流程图不存在或已被删除：" + key);
            }
            String diagramXml;
            try (InputStream in = inputStream) {
                diagramXml = IOUtils.toString(in, StandardCharsets.UTF_8.name());
            }
            if (StringUtils.isBlank(diagramXml)) {
                return AjaxResult.error(HttpStatus.NOT_FOUND, "流程图内容为空：" + key);
            }
            FlowDiagramVo vo = new FlowDiagramVo();
            vo.setDefinitionId(definition.getId());
            vo.setDefinitionKey(definition.getKey());
            vo.setDefinitionName(definition.getName());
            vo.setCategory(definition.getCategory());
            vo.setVersion(definition.getVersion());
            vo.setDeploymentId(definition.getDeploymentId());
            vo.setSuspended(definition.isSuspended());
            vo.setResourceName(resourceName);
            vo.setFormat(resourceName.toLowerCase().endsWith(".bpmn") ? "bpmn" : "bpmn20.xml");
            vo.setDiagramXml(diagramXml);
            vo.setXmlLength(diagramXml.length());
            Deployment deployment = repositoryService.createDeploymentQuery()
                    .deploymentId(definition.getDeploymentId()).singleResult();
            if (Objects.nonNull(deployment)) {
                vo.setDeploymentTime(deployment.getDeploymentTime());
            }
            return AjaxResult.success("查询成功", vo);
        } catch (Exception e) {
            log.error("获取流程图失败，definitionKey={}", key, e);
            return AjaxResult.error("流程图获取失败：" + e.getMessage());
        }
    }

    /**
     * 读取xml
     *
     * @param deployId
     * @return
     */
    @Override
    public InputStream readImage(String deployId) {
        ProcessDefinition processDefinition = repositoryService.createProcessDefinitionQuery().deploymentId(deployId).singleResult();
        //获得图片流
        DefaultProcessDiagramGenerator diagramGenerator = new DefaultProcessDiagramGenerator();
        BpmnModel bpmnModel = repositoryService.getBpmnModel(processDefinition.getId());
        //输出为图片
        return diagramGenerator.generateDiagram(
                bpmnModel,
                "png",
                Collections.emptyList(),
                Collections.emptyList(),
                "宋体",
                "宋体",
                "宋体",
                null,
                1.0,
                false);

    }

    /**
     * 根据流程定义ID启动流程实例
     *
     * @param procDefId 流程模板ID
     * @param variables 流程变量
     * @return
     */
    @Override
    public AjaxResult startProcessInstanceById(String procDefId, Map<String, Object> variables) {
        try {
            ProcessDefinition processDefinition = repositoryService.createProcessDefinitionQuery().processDefinitionId(procDefId)
                    .latestVersion().singleResult();
            if (Objects.nonNull(processDefinition) && processDefinition.isSuspended()) {
                return AjaxResult.error("流程已被挂起,请先激活流程");
            }
            Map<String, Object> processVariables = Objects.isNull(variables) ? new HashMap<>() : new HashMap<>(variables);
            // 流程主题：从变量里取出并写入流程实例名称，不落成业务变量，避免污染流程数据
            String processSubject = extractProcessSubject(processVariables);
            // 发起身份：从保留键取出，服务端按当前登录人已配置职位校验，防伪造
            String requestedIdentity = extractStartIdentity(processVariables);

            // 设置流程发起人Id到流程中
            SysUser sysUser = SecurityUtils.getLoginUser().getUser();
            identityService.setAuthenticatedUserId(sysUser.getUserId().toString());
            processVariables.put(ProcessConstants.PROCESS_INITIATOR, sysUser.getUserId());
            // 兼容流程图中 ${initiator} 小写写法（如 AI 生成流程 / 设计器手填），UEL 表达式区分大小写
            processVariables.put("initiator", sysUser.getUserId().toString());
            FlowStartIdentity startIdentity = resolveStartIdentity(sysUser, requestedIdentity);
            // 后端自定义判断条件变量（如发起公司 company/companyId/companyName），覆盖前端同名字段，防伪造
            processVariables.putAll(flowStartVariableProvider.buildCustomVariables(sysUser, startIdentity));
            // 校验并规范化网关条件用到的数值变量（如发起表单传入的金额 ${amount > 5000}）
            normalizeConditionVariables(procDefId, processVariables);

            // 流程发起时 跳过发起人节点
            ProcessInstance processInstance = runtimeService.startProcessInstanceById(procDefId, processVariables);
            // 主题作为实例名称，便于「我的申请」「流程跟踪」区分同一流程的多次申请
            if (StringUtils.isNotBlank(processSubject)) {
                try {
                    runtimeService.setProcessInstanceName(processInstance.getProcessInstanceId(), processSubject);
                } catch (Exception e) {
                    log.warn("设置流程实例名称失败，实例 {}：{}", processInstance.getProcessInstanceId(), e.getMessage());
                }
            }
            // 给第一步申请人节点设置任务执行人和意见
            Task task = taskService.createTaskQuery().processInstanceId(processInstance.getProcessInstanceId()).singleResult();
            if (Objects.nonNull(task)) {
                taskService.addComment(task.getId(), processInstance.getProcessInstanceId(), FlowComment.NORMAL.getType(), sysUser.getNickName() + "发起流程申请");
                // 发起人任务节点设置表单key信息
                if (StringUtils.isBlank(task.getFormKey())) {
                    SysForm sysForm = sysDeployFormService.selectSysDeployFormByDeployId(processInstance.getDeploymentId());
                    if (Objects.nonNull(sysForm)) {
                        task.setFormKey(sysForm.getFormId().toString());
                        taskService.saveTask(task);
                    }
                }
                // 只有"发起人节点"才自动完成；给了具体审批人的业务节点必须停住等人处理
                if (shouldSkipFirstTask(processInstance, task)) {
                    taskService.complete(task.getId(), processVariables);
                } else {
                    log.info("流程 {} 首个节点 {} 未自动跳过，等待办理人处理",
                            processInstance.getProcessInstanceId(), task.getTaskDefinitionKey());
                }
            }
            // 首个审批节点若配置了审批人，发起后立即生效
            try {
                flowNodeService.applyToActiveTasks(processInstance.getProcessInstanceId());
            } catch (Exception e) {
                log.warn("应用节点审批人失败，流程实例 {}：{}", processInstance.getProcessInstanceId(), e.getMessage());
            }
            return AjaxResult.success("流程启动成功");
        } catch (ServiceException e) {
            throw e;
        } catch (Exception e) {
            e.printStackTrace();
            return AjaxResult.error("流程启动错误");
        }
    }

    @Override
    public Map<String, Object> getCustomVariables() {
        return getCustomVariables(null);
    }

    @Override
    public Map<String, Object> getCustomVariables(Long positionId) {
        SysUser sysUser = SecurityUtils.getLoginUser().getUser();
        FlowStartIdentity identity = resolveStartIdentity(sysUser, positionId == null ? null : String.valueOf(positionId));
        return flowStartVariableProvider.buildCustomVariables(sysUser, identity);
    }

    @Override
    public List<FlowStartIdentity> getStartIdentities() {
        return buildStartIdentities(SecurityUtils.getLoginUser().getUser());
    }

    /**
     * 按当前登录用户在「职位管理 → 配置人员」中的职位构建发起身份列表。
     * 文案格式与业务预期一致：公司-部门-职位；默认职位优先排在首位。
     */
    private List<FlowStartIdentity> buildStartIdentities(SysUser sysUser) {
        List<FlowStartIdentity> result = new ArrayList<>();
        if (sysUser == null || sysUser.getUserId() == null) {
            return result;
        }
        Long defaultPositionId = sysUser.getDefaultPositionId();
        List<SysPosition> positions = sysPositionService.selectConfiguredPositionOptions(sysUser.getUserId());
        if (positions == null) {
            return result;
        }
        for (SysPosition p : positions) {
            if (p == null || p.getPositionId() == null) {
                continue;
            }
            FlowStartIdentity identity = new FlowStartIdentity();
            identity.setPositionId(p.getPositionId());
            identity.setPositionName(p.getPositionName());
            identity.setCompanyId(p.getCompanyId());
            identity.setCompanyName(p.getCompanyName());
            identity.setDeptId(p.getDeptId());
            identity.setDeptName(p.getDeptName());
            identity.setIdentityLabel(StringUtils.defaultIfBlank(p.getCompanyName(), "") + "-"
                    + StringUtils.defaultIfBlank(p.getDeptName(), "") + "-"
                    + StringUtils.defaultIfBlank(p.getPositionName(), ""));
            identity.setDefaultIdentity(defaultPositionId != null && defaultPositionId.equals(p.getPositionId()));
            result.add(identity);
        }
        if (result.size() > 1 && defaultPositionId != null) {
            result.sort((a, b) -> Boolean.compare(b.isDefaultIdentity(), a.isDefaultIdentity()));
        }
        return result;
    }

    /** 从发起载荷中提取所选起草职位ID，并从业务变量中移除保留键 */
    private String extractStartIdentity(Map<String, Object> variables) {
        if (!variables.containsKey(START_IDENTITY_KEY)) {
            return null;
        }
        Object value = variables.remove(START_IDENTITY_KEY);
        return Objects.isNull(value) ? null : String.valueOf(value).trim();
    }

    /**
     * 校验并解析本次发起使用的身份：
     * <ul>
     *     <li>前端传入 positionId 时，必须是当前登录人已配置的职位，否则拒绝发起；</li>
     *     <li>未传入时，多身份用户取默认职位（或首个职位），保证所有发起入口口径一致；</li>
     *     <li>无职位身份配置时返回 null，沿用原有按用户部门解析的自定义变量逻辑。</li>
     * </ul>
     */
    private FlowStartIdentity resolveStartIdentity(SysUser sysUser, String requestedIdentity) {
        List<FlowStartIdentity> identities = buildStartIdentities(sysUser);
        if (StringUtils.isBlank(requestedIdentity)) {
            if (identities.isEmpty()) {
                return null;
            }
            for (FlowStartIdentity item : identities) {
                if (item.isDefaultIdentity()) {
                    return item;
                }
            }
            return identities.get(0);
        }
        Long positionId;
        try {
            positionId = Long.parseLong(requestedIdentity);
        } catch (NumberFormatException e) {
            throw new ServiceException("所选发起身份无效，请重新选择");
        }
        for (FlowStartIdentity item : identities) {
            if (positionId.equals(item.getPositionId())) {
                return item;
            }
        }
        throw new ServiceException("所选发起身份不属于当前登录人，请重新选择");
    }

    /** 匹配 UEL 表达式中与数值常量比较的变量，如 ${amount > 5000}、${days >= 3} */
    private static final Pattern NUMERIC_CONDITION_PATTERN =
            Pattern.compile("([A-Za-z_][A-Za-z0-9_]*)\\s*(>=|<=|>|<)\\s*(-?\\d+(?:\\.\\d+)?)");

    /**
     * 启动前校验并规范化流程图中数值条件引用的变量：
     * <ul>
     *     <li>从 BPMN 连线条件中提取与数字比较的变量名（如 amount、days）</li>
     *     <li>表单传入的字符串数字统一转成 BigDecimal，避免 UEL 数值比较报错</li>
     *     <li>缺失或非法时，结合表单字段中文名给出友好提示，而不是让引擎抛出 500</li>
     * </ul>
     */
    private void normalizeConditionVariables(String procDefId, Map<String, Object> variables) {
        Set<String> numericVars = new LinkedHashSet<>();
        try {
            BpmnModel model = repositoryService.getBpmnModel(procDefId);
            if (model == null || model.getMainProcess() == null) {
                return;
            }
            for (FlowElement element : model.getMainProcess().getFlowElements()) {
                if (!(element instanceof SequenceFlow)) {
                    continue;
                }
                String expression = ((SequenceFlow) element).getConditionExpression();
                if (StringUtils.isBlank(expression)) {
                    continue;
                }
                Matcher matcher = NUMERIC_CONDITION_PATTERN.matcher(expression);
                while (matcher.find()) {
                    numericVars.add(matcher.group(1));
                }
            }
        } catch (Exception e) {
            log.warn("读取流程 {} 条件表达式失败，跳过变量规范化：{}", procDefId, e.getMessage());
            return;
        }
        if (numericVars.isEmpty()) {
            return;
        }
        Map<String, String> fieldLabels = loadFormFieldLabels(variables.get("formJson"));
        for (String varName : numericVars) {
            Object raw = variables.get(varName);
            String label = fieldLabels.getOrDefault(varName, varName);
            if (raw == null || (raw instanceof String && StringUtils.isBlank((String) raw))) {
                throw new ServiceException("请填写「" + label + "」后再提交流程");
            }
            if (raw instanceof BigDecimal) {
                continue;
            }
            BigDecimal number;
            try {
                number = raw instanceof Number
                        ? new BigDecimal(raw.toString())
                        : new BigDecimal(raw.toString().trim());
            } catch (Exception e) {
                throw new ServiceException("「" + label + "」必须为数字，请修改后重新提交");
            }
            variables.put(varName, number);
        }
    }

    /** 从发起表单 JSON 中读取「字段名 → 中文标签」，用于拼装友好的校验提示 */
    private Map<String, String> loadFormFieldLabels(Object formJson) {
        Map<String, String> labels = new HashMap<>();
        if (formJson == null) {
            return labels;
        }
        try {
            JSONObject root = formJson instanceof String
                    ? JSON.parseObject((String) formJson)
                    : (JSONObject) JSON.toJSON(formJson);
            JSONArray widgets = root == null ? null : root.getJSONArray("widgetList");
            if (widgets == null) {
                return labels;
            }
            for (int i = 0; i < widgets.size(); i++) {
                JSONObject widget = widgets.getJSONObject(i);
                JSONObject options = widget == null ? null : widget.getJSONObject("options");
                if (options == null) {
                    continue;
                }
                String name = options.getString("name");
                String label = options.getString("label");
                if (StringUtils.isNotBlank(name) && StringUtils.isNotBlank(label)) {
                    labels.put(name, label);
                }
            }
        } catch (Exception e) {
            log.warn("解析表单字段标签失败，跳过：{}", e.getMessage());
        }
        return labels;
    }

    /**
     * 判断发起后的第一个任务是否应当自动完成（即"发起人节点"）。
     * <p>
     * 原实现无条件完成第一个用户任务，导致业务审批节点（如"部门负责人审批"）被跳过，
     * 节点审批人配置也不会生效。这里按以下规则判断：
     * <ul>
     *     <li>该节点设置了自定义审批人 → 必须停下，交给配置的人处理</li>
     *     <li>节点办理人是流程发起人（assignee/候选用户/候选组引用了 INITIATOR）→ 属于发起人节点，自动完成</li>
     *     <li>节点在流程图中完全没有办理人 → 保持旧行为自动完成，避免流程卡在无人可办的节点</li>
     *     <li>其它情况（配置了真实办理人）→ 保留任务</li>
     * </ul>
     */
    private boolean shouldSkipFirstTask(ProcessInstance processInstance, Task task) {
        ProcessDefinition definition = repositoryService.createProcessDefinitionQuery()
                .processDefinitionId(processInstance.getProcessDefinitionId()).singleResult();
        if (Objects.isNull(definition)) {
            return false;
        }
        String nodeKey = task.getTaskDefinitionKey();
        // 发起人办理节点（如「填写申请」）：表单在发起时已填写，发起后自动跳过，直接进入下一个审批节点；
        // 该节点仅在被驳回退回时才需要停在发起人处重新办理（驳回逻辑不经过本方法）
        if (flowNodeService.isInitiatorNode(definition.getKey(), nodeKey)) {
            return true;
        }
        // 用户显式给这个节点配了审批人，说明希望停在这个节点，不能自动完成
        if (flowNodeService.hasAssigneeConfig(definition.getKey(), nodeKey)) {
            return false;
        }
        BpmnModel model = repositoryService.getBpmnModel(processInstance.getProcessDefinitionId());
        if (Objects.isNull(model) || Objects.isNull(model.getFlowElement(nodeKey))) {
            return false;
        }
        if (!(model.getFlowElement(nodeKey) instanceof UserTask)) {
            // 非用户任务由引擎自行流转，这里不做干预
            return true;
        }
        UserTask userTask = (UserTask) model.getFlowElement(nodeKey);
        String assignee = StringUtils.trimToEmpty(userTask.getAssignee());
        List<String> candidateUsers = userTask.getCandidateUsers();
        List<String> candidateGroups = userTask.getCandidateGroups();
        if (StringUtils.containsIgnoreCase(assignee, ProcessConstants.PROCESS_INITIATOR)
                || containsInitiator(candidateUsers)
                || containsInitiator(candidateGroups)) {
            return true;
        }
        // 完全没配办理人：旧行为自动完成，否则流程会因为无人可办而卡死
        return StringUtils.isBlank(assignee)
                && (candidateUsers == null || candidateUsers.isEmpty())
                && (candidateGroups == null || candidateGroups.isEmpty());
    }

    private boolean containsInitiator(List<String> values) {
        if (values == null) {
            return false;
        }
        for (String value : values) {
            if (StringUtils.containsIgnoreCase(value, ProcessConstants.PROCESS_INITIATOR)) {
                return true;
            }
        }
        return false;
    }

    /**
     * 取出流程主题并归一化，未填写时返回 null
     */
    private String extractProcessSubject(Map<String, Object> variables) {
        if (!variables.containsKey(PROCESS_SUBJECT_KEY)) {
            return null;
        }
        Object value = variables.remove(PROCESS_SUBJECT_KEY);
        if (Objects.isNull(value)) {
            return null;
        }
        String subject = String.valueOf(value).trim();
        return subject.isEmpty() ? null : subject;
    }

    /**
     * 激活或挂起流程定义
     *
     * @param state    状态
     * @param deployId 流程部署ID
     */
    @Override
    public void updateState(Integer state, String deployId) {
        ProcessDefinition procDef = repositoryService.createProcessDefinitionQuery().deploymentId(deployId).singleResult();
        // 激活
        if (state == 1) {
            repositoryService.activateProcessDefinitionById(procDef.getId(), true, null);
        }
        // 挂起
        if (state == 2) {
            repositoryService.suspendProcessDefinitionById(procDef.getId(), true, null);
        }
    }


    /**
     * 删除流程定义
     *
     * @param deployId 流程部署ID act_ge_bytearray 表中 deployment_id值
     */
    @Override
    public void delete(String deployId) {
        // true 允许级联删除 ,不设置会导致数据库外键关联异常
        repositoryService.deleteDeployment(deployId, true);
    }


}
