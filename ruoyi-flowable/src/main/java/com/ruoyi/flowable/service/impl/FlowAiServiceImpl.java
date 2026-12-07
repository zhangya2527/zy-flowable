package com.ruoyi.flowable.service.impl;

import com.alibaba.fastjson2.JSON;
import com.alibaba.fastjson2.JSONArray;
import com.alibaba.fastjson2.JSONObject;
import com.ruoyi.common.core.domain.entity.SysRole;
import com.ruoyi.common.exception.ServiceException;
import com.ruoyi.common.utils.StringUtils;
import com.ruoyi.flowable.common.util.BpmnXmlBuilder;
import com.ruoyi.flowable.domain.dto.AiFlowGenerateVo;
import com.ruoyi.flowable.domain.dto.AiFlowResultVo;
import com.ruoyi.flowable.service.IFlowAiService;
import com.ruoyi.system.domain.SysAiModelConfig;
import com.ruoyi.system.service.ISysAiModelConfigService;
import com.ruoyi.system.service.ISysRoleService;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.charset.StandardCharsets;
import java.time.Duration;
import java.util.ArrayDeque;
import java.util.ArrayList;
import java.util.Deque;
import java.util.HashMap;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;
import java.util.UUID;

/**
 * AI 流程图生成：调用 DeepSeek 把自然语言描述转成流程规格，再由 {@link BpmnXmlBuilder} 生成 bpmn20.xml。
 *
 * @author ruoyi
 */
@Slf4j
@Service
public class FlowAiServiceImpl implements IFlowAiService {

    /** 系统提示词：约定输出结构、BPMN 约束与追问策略 */
    private static final String SYSTEM_PROMPT = String.join("\n",
            "你是资深 BPMN 2.0 流程建模专家，为一个基于 Flowable 的中文审批系统服务。",
            "任务：把用户的中文业务描述转换成「结构化流程图规格」，系统会据此自动生成可部署的 BPMN 流程图。",
            "",
            "【输出格式】只输出一个 JSON 对象，禁止输出 markdown 代码块、注释或任何解释性文字。",
            "{",
            "  \"sufficient\": true,",
            "  \"questions\": [],",
            "  \"summary\": \"一句话概括你理解的流程\",",
            "  \"process\": {",
            "    \"key\": \"flow_8f3a1c2d\",",
            "    \"name\": \"员工请假审批\",",
            "    \"category\": \"leave\",",
            "    \"nodes\": [",
            "      {\"id\":\"start_1\",\"type\":\"start\",\"name\":\"提交申请\",\"assigneeType\":\"none\",\"assigneeValue\":\"\"},",
            "      {\"id\":\"task_1\",\"type\":\"userTask\",\"name\":\"部门主管审批\",\"assigneeType\":\"role\",\"assigneeValue\":\"manager\"},",
            "      {\"id\":\"gw_1\",\"type\":\"exclusiveGateway\",\"name\":\"请假天数是否大于3天\",\"assigneeType\":\"none\",\"assigneeValue\":\"\"},",
            "      {\"id\":\"end_1\",\"type\":\"end\",\"name\":\"流程结束\",\"assigneeType\":\"none\",\"assigneeValue\":\"\"}",
            "    ],",
            "    \"flows\": [",
            "      {\"from\":\"start_1\",\"to\":\"task_1\",\"name\":\"\",\"condition\":\"\"},",
            "      {\"from\":\"task_1\",\"to\":\"gw_1\",\"name\":\"\",\"condition\":\"\"},",
            "      {\"from\":\"gw_1\",\"to\":\"end_1\",\"name\":\"3天以内\",\"condition\":\"\"},",
            "      {\"from\":\"gw_1\",\"to\":\"task_1\",\"name\":\"大于3天\",\"condition\":\"${days > 3}\"}",
            "    ]",
            "  }",
            "}",
            "",
            "【硬性规则】",
            "1. nodes 的 type 只能是 start、userTask、exclusiveGateway、end 四种；必须有且仅有 1 个 start，至少 1 个 end。",
            "2. 判断与分支必须使用 exclusiveGateway，不能用 userTask 表达判断；网关出边至少 2 条，其中恰好 1 条 condition 为空（作为默认分支），其余每条都必须有非空 condition。",
            "3. condition 使用 Flowable UEL 表达式，形如 ${days > 3}、${amount >= 5000}、${result == 'agree'}，变量名用小驼峰英文；条件里用到的变量要在 summary 里说明含义。",
            "4. 节点 id 全局唯一，小写英文加下划线，按类型前缀命名：start_ / task_ / gw_ / end_。",
            "5. 节点 name 用中文动宾短语，不超过 12 个字；flows 的 name 描述分支条件，不超过 10 个字，无分支时留空。",
            "6. 所有节点必须从 start 可达，不允许孤立节点；不要生成并行网关、子流程、定时器、消息、边界事件等复杂元素。",
            "7. userTask 的 assigneeType 取值：role（按角色，assigneeValue 填角色英文标识，如 manager/hr/finance）、user（指定人员，assigneeValue 填人员标识）、initiator（发起人本人）、none（未提及则留空）。",
            "8. category 用简短英文标识，候选：leave（请假）、expense（报销）、purchase（采购）、hr（人事）、seal（用印）、travel（出差）、other（其他）。",
            "9. key 以 flow_ 开头，后接 8 位小写字母或数字。",
            "",
            "【何时追问】",
            "如果用户描述缺少「谁发起、经过哪些审批环节、判断条件及其分支去向」等关键信息，导致无法画出可直接运行的完整流程，则：",
            "sufficient 设为 false，process 设为 null，questions 给出 1~3 个最关键、最具体的中文追问（每个不超过 30 字），例如“超过3天由谁审批？”；",
            "严禁臆造业务规则，也不要输出半成品流程。",
            "只有信息足够时才 sufficient=true 并给出完整 process。");

    /** 用于校验 AI 给出的角色标识是否真实存在，缺失时只是不校验 */
    @Autowired(required = false)
    private ISysRoleService sysRoleService;

    /** 大模型密钥配置服务：优先取页面维护的默认配置，取不到再回落到 application.yml */
    @Autowired(required = false)
    private ISysAiModelConfigService aiModelConfigService;

    @Value("${ai.deepseek.api-key:}")
    private String apiKey;

    @Value("${ai.deepseek.base-url:https://api.deepseek.com}")
    private String baseUrl;

    @Value("${ai.deepseek.model:deepseek-chat}")
    private String model;

    @Value("${ai.deepseek.timeout:120}")
    private int timeoutSeconds;

    @Override
    public AiFlowResultVo generate(AiFlowGenerateVo vo) {
        if (vo == null || vo.getText() == null || vo.getText().trim().isEmpty()) {
            throw new ServiceException("请先输入流程描述");
        }
        RuntimeConfig runtime = resolveConfig();
        if (StringUtils.isEmpty(runtime.apiKey)) {
            throw new ServiceException("未配置大模型 API Key，请前往「系统管理 → 大模型配置」新增配置并设为默认后重试");
        }

        List<Map<String, String>> messages = buildMessages(vo);
        String content = requestChat(messages, runtime);
        JSONObject root = parseJson(content);
        if (root == null) {
            throw new ServiceException("AI 返回内容无法解析，请重试或调整描述");
        }

        AiFlowResultVo result = new AiFlowResultVo();
        String summary = root.getString("summary");
        result.setSummary(summary);

        Boolean sufficient = root.getBoolean("sufficient");
        JSONObject process = root.getJSONObject("process");
        boolean enough = sufficient != null ? sufficient : process != null;
        if (!enough || process == null) {
            result.setSufficient(false);
            List<String> questions = new ArrayList<>();
            JSONArray array = root.getJSONArray("questions");
            if (array != null) {
                for (int i = 0; i < array.size() && questions.size() < 3; i++) {
                    String question = array.getString(i);
                    if (question != null && !question.trim().isEmpty()) {
                        questions.add(question.trim());
                    }
                }
            }
            if (questions.isEmpty()) {
                questions.add("请补充：谁发起该流程、需要经过哪些审批环节？");
                questions.add("是否存在需要判断的分支条件（如金额、天数）及各自去向？");
            }
            result.setQuestions(questions);
            return result;
        }

        result.setSufficient(true);
        parseProcess(process, vo, result);
        return result;
    }

    /**
     * 组装对话消息：系统提示 + 历史 + 本次输入
     */
    private List<Map<String, String>> buildMessages(AiFlowGenerateVo vo) {
        List<Map<String, String>> messages = new ArrayList<>();
        messages.add(message("system", SYSTEM_PROMPT));
        if (vo.getHistory() != null) {
            // 只保留最近 8 条，避免上下文过长
            int from = Math.max(0, vo.getHistory().size() - 8);
            for (int i = from; i < vo.getHistory().size(); i++) {
                AiFlowGenerateVo.Message item = vo.getHistory().get(i);
                if (item == null || item.getContent() == null || item.getContent().trim().isEmpty()) {
                    continue;
                }
                String role = "assistant".equals(item.getRole()) ? "assistant" : "user";
                messages.add(message(role, item.getContent()));
            }
        }
        String text = vo.getText().trim();
        if (vo.getCategory() != null && !vo.getCategory().trim().isEmpty()) {
            text = text + "\n（流程分类建议：" + vo.getCategory().trim() + "）";
        }
        messages.add(message("user", text));
        return messages;
    }

    private Map<String, String> message(String role, String content) {
        Map<String, String> map = new LinkedHashMap<>();
        map.put("role", role);
        map.put("content", content);
        return map;
    }

    /**
     * 调用 DeepSeek Chat Completions（JSON 模式）
     */
    private String requestChat(List<Map<String, String>> messages, RuntimeConfig runtime) {
        JSONObject body = new JSONObject();
        body.put("model", runtime.model);
        body.put("messages", messages);
        body.put("temperature", 0.2D);
        body.put("max_tokens", 4000);
        body.put("stream", false);
        JSONObject format = new JSONObject();
        format.put("type", "json_object");
        body.put("response_format", format);

        String url = trimEnd(runtime.baseUrl) + "/chat/completions";
        try {
            HttpClient client = HttpClient.newBuilder()
                    .connectTimeout(Duration.ofSeconds(15))
                    .build();
            HttpRequest request = HttpRequest.newBuilder(URI.create(url))
                    .timeout(Duration.ofSeconds(Math.max(30, runtime.timeout)))
                    .header("Content-Type", "application/json")
                    .header("Authorization", "Bearer " + runtime.apiKey.trim())
                    .POST(HttpRequest.BodyPublishers.ofString(body.toJSONString(), StandardCharsets.UTF_8))
                    .build();
            HttpResponse<String> response = client.send(request, HttpResponse.BodyHandlers.ofString(StandardCharsets.UTF_8));
            if (response.statusCode() != 200) {
                log.warn("DeepSeek 调用失败，状态码：{}，响应：{}", response.statusCode(), response.body());
                throw new ServiceException("AI 服务调用失败（HTTP " + response.statusCode() + "），请检查 API Key 或稍后重试");
            }
            JSONObject json = JSON.parseObject(response.body());
            JSONArray choices = json == null ? null : json.getJSONArray("choices");
            if (choices == null || choices.isEmpty()) {
                throw new ServiceException("AI 服务未返回有效结果，请稍后重试");
            }
            JSONObject message = choices.getJSONObject(0).getJSONObject("message");
            String content = message == null ? null : message.getString("content");
            if (content == null || content.trim().isEmpty()) {
                throw new ServiceException("AI 未返回内容，请调整描述后重试");
            }
            return content.trim();
        } catch (ServiceException e) {
            throw e;
        } catch (java.net.http.HttpTimeoutException e) {
            throw new ServiceException("AI 服务响应超时，请稍后重试或简化流程描述");
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
            throw new ServiceException("AI 服务调用被中断，请重试");
        } catch (Exception e) {
            log.error("调用 DeepSeek 失败", e);
            throw new ServiceException("AI 服务调用异常：" + e.getMessage());
        }
    }

    @Override
    public Map<String, Object> status() {
        RuntimeConfig runtime = resolveConfig();
        Map<String, Object> data = new HashMap<>(8);
        data.put("configured", !StringUtils.isEmpty(runtime.apiKey));
        data.put("model", runtime.model);
        data.put("source", runtime.source);
        data.put("configName", runtime.configName);
        return data;
    }

    /**
     * 解析实际使用的模型配置：页面维护的默认配置优先，未配置时回落到 application.yml 的 ai.deepseek.*
     */
    private RuntimeConfig resolveConfig() {
        if (aiModelConfigService != null) {
            try {
                SysAiModelConfig config = aiModelConfigService.selectDefaultConfigForUse();
                if (config != null && !StringUtils.isEmpty(config.getApiKey())) {
                    return new RuntimeConfig(config.getApiKey(),
                            defaultIfEmpty(config.getBaseUrl(), baseUrl),
                            defaultIfEmpty(config.getModel(), model),
                            config.getTimeout() == null ? timeoutSeconds : Math.max(10, config.getTimeout()),
                            config.getConfigName(), "database");
                }
            } catch (Exception e) {
                log.warn("读取大模型密钥配置失败，回落到 application.yml：{}", e.getMessage());
            }
        }
        return new RuntimeConfig(apiKey, baseUrl, model, timeoutSeconds, null, "config");
    }

    private String defaultIfEmpty(String value, String fallback) {
        return StringUtils.isEmpty(value) ? fallback : value.trim();
    }

    /**
     * 一次调用实际使用的模型参数
     */
    private static class RuntimeConfig {
        private final String apiKey;
        private final String baseUrl;
        private final String model;
        private final int timeout;
        private final String configName;
        private final String source;

        RuntimeConfig(String apiKey, String baseUrl, String model, int timeout, String configName, String source) {
            this.apiKey = apiKey;
            this.baseUrl = baseUrl;
            this.model = model;
            this.timeout = timeout;
            this.configName = configName;
            this.source = source;
        }
    }

    /**
     * 解析 AI 返回的 JSON，容忍 ```json 包裹与前后多余文字
     */
    private JSONObject parseJson(String content) {
        String text = content.trim();
        if (text.startsWith("```")) {
            text = text.replaceAll("^```[a-zA-Z]*\\s*", "").replaceAll("```\\s*$", "").trim();
        }
        try {
            return JSON.parseObject(text);
        } catch (Exception ignored) {
            int start = text.indexOf('{');
            int end = text.lastIndexOf('}');
            if (start >= 0 && end > start) {
                try {
                    return JSON.parseObject(text.substring(start, end + 1));
                } catch (Exception e) {
                    log.warn("AI 返回内容解析失败：{}", text);
                }
            }
            return null;
        }
    }

    /**
     * 解析并修正 AI 给出的流程规格，随后生成 XML
     */
    private void parseProcess(JSONObject process, AiFlowGenerateVo vo, AiFlowResultVo result) {
        String key = process.getString("key");
        if (key == null || key.trim().isEmpty()) {
            key = "flow_" + UUID.randomUUID().toString().replace("-", "").substring(0, 8);
        }
        String name = process.getString("name");
        if (name == null || name.trim().isEmpty()) {
            name = "AI生成流程";
        }
        String category = process.getString("category");
        if (category == null || category.trim().isEmpty()) {
            category = vo.getCategory();
        }
        if (category == null || category.trim().isEmpty()) {
            category = "other";
        }
        result.setKey(key.trim());
        result.setName(name.trim());
        result.setCategory(category.trim());

        Map<String, AiFlowResultVo.Node> nodes = new LinkedHashMap<>();
        JSONArray nodeArray = process.getJSONArray("nodes");
        if (nodeArray != null) {
            for (int i = 0; i < nodeArray.size(); i++) {
                JSONObject item = nodeArray.getJSONObject(i);
                if (item == null) {
                    continue;
                }
                AiFlowResultVo.Node node = new AiFlowResultVo.Node();
                String id = trimToNull(item.getString("id"));
                node.setId(id == null ? "node_" + (i + 1) : id);
                node.setType(normalizeType(item.getString("type")));
                node.setName(trimToNull(item.getString("name")));
                node.setAssigneeType(normalizeAssigneeType(item.getString("assigneeType")));
                node.setAssigneeValue(trimToNull(item.getString("assigneeValue")));
                if (node.getName() == null) {
                    node.setName(defaultName(node.getType()));
                }
                if (nodes.containsKey(node.getId())) {
                    result.getWarnings().add("节点 id 重复（" + node.getId() + "），已自动改名");
                    node.setId(node.getId() + "_" + (i + 1));
                }
                nodes.put(node.getId(), node);
            }
        }
        if (nodes.isEmpty()) {
            throw new ServiceException("AI 未生成任何流程节点，请补充描述后重试");
        }

        // 开始节点：必须且仅有一个
        List<AiFlowResultVo.Node> starts = new ArrayList<>();
        for (AiFlowResultVo.Node node : nodes.values()) {
            if ("start".equals(node.getType())) {
                starts.add(node);
            }
        }
        AiFlowResultVo.Node autoStart = null;
        if (starts.isEmpty()) {
            AiFlowResultVo.Node start = new AiFlowResultVo.Node();
            start.setId(uniqueId(nodes, "start_1"));
            start.setType("start");
            start.setName("发起申请");
            nodes.put(start.getId(), start);
            autoStart = start;
            result.getWarnings().add("AI 未输出开始节点，已自动补上「发起申请」");
        } else if (starts.size() > 1) {
            for (int i = 1; i < starts.size(); i++) {
                starts.get(i).setType("userTask");
                result.getWarnings().add("存在多个开始节点，「" + starts.get(i).getName() + "」已改为普通审批节点");
            }
        }

        // 连线
        List<AiFlowResultVo.Flow> flows = new ArrayList<>();
        Set<String> flowKeys = new HashSet<>();
        JSONArray flowArray = process.getJSONArray("flows");
        if (flowArray != null) {
            for (int i = 0; i < flowArray.size(); i++) {
                JSONObject item = flowArray.getJSONObject(i);
                if (item == null) {
                    continue;
                }
                String from = trimToNull(item.getString("from"));
                String to = trimToNull(item.getString("to"));
                if (from == null || to == null || !nodes.containsKey(from) || !nodes.containsKey(to) || from.equals(to)) {
                    continue;
                }
                String flowKey = from + "->" + to;
                if (!flowKeys.add(flowKey)) {
                    continue;
                }
                AiFlowResultVo.Flow flow = new AiFlowResultVo.Flow();
                flow.setFrom(from);
                flow.setTo(to);
                flow.setName(trimToNull(item.getString("name")));
                String condition = trimToNull(item.getString("condition"));
                if (condition != null && ("无".equals(condition) || "-".equals(condition) || "null".equalsIgnoreCase(condition))) {
                    condition = null;
                }
                flow.setCondition(condition);
                flows.add(flow);
            }
        }
        if (flows.isEmpty()) {
            throw new ServiceException("AI 未生成流程连线，请补充描述后重试");
        }

        // 自动补齐的开始节点需要连到所有没有入边的节点上，保证流程连通
        if (autoStart != null) {
            Set<String> toIds = new HashSet<>();
            for (AiFlowResultVo.Flow flow : flows) {
                toIds.add(flow.getTo());
            }
            boolean connected = false;
            for (AiFlowResultVo.Node node : new ArrayList<>(nodes.values())) {
                if (node == autoStart || "start".equals(node.getType()) || toIds.contains(node.getId())) {
                    continue;
                }
                AiFlowResultVo.Flow flow = new AiFlowResultVo.Flow();
                flow.setFrom(autoStart.getId());
                flow.setTo(node.getId());
                flows.add(flow);
                connected = true;
            }
            if (!connected) {
                throw new ServiceException("AI 生成的流程缺少开始环节，请补充描述后重试");
            }
        }

        // 结束节点：没有就补一个，接到所有没有出边的节点上
        boolean hasEnd = nodes.values().stream().anyMatch(node -> "end".equals(node.getType()));
        if (!hasEnd) {
            AiFlowResultVo.Node end = new AiFlowResultVo.Node();
            end.setId(uniqueId(nodes, "end_1"));
            end.setType("end");
            end.setName("流程结束");
            nodes.put(end.getId(), end);
            Set<String> fromIds = new HashSet<>();
            for (AiFlowResultVo.Flow flow : flows) {
                fromIds.add(flow.getFrom());
            }
            for (AiFlowResultVo.Node node : new ArrayList<>(nodes.values())) {
                if (node == end) {
                    continue;
                }
                if (!"end".equals(node.getType()) && !fromIds.contains(node.getId())) {
                    AiFlowResultVo.Flow flow = new AiFlowResultVo.Flow();
                    flow.setFrom(node.getId());
                    flow.setTo(end.getId());
                    flows.add(flow);
                }
            }
            result.getWarnings().add("AI 未输出结束节点，已自动补充连接");
        }

        // 取得所有出边，用于判断分支
        Map<String, List<AiFlowResultVo.Flow>> outgoing = new HashMap<>();
        for (AiFlowResultVo.Flow flow : flows) {
            outgoing.computeIfAbsent(flow.getFrom(), k -> new ArrayList<>()).add(flow);
        }

        // 判断节点必须至少两条出边
        for (AiFlowResultVo.Node node : nodes.values()) {
            if (!"exclusiveGateway".equals(node.getType())) {
                continue;
            }
            List<AiFlowResultVo.Flow> out = outgoing.getOrDefault(node.getId(), new ArrayList<>());
            if (out.size() < 2) {
                result.getWarnings().add("判断节点「" + node.getName() + "」只有一条出边，建议补充分支");
            } else {
                int emptyCount = 0;
                for (AiFlowResultVo.Flow flow : out) {
                    if (flow.getCondition() == null || flow.getCondition().trim().isEmpty()) {
                        emptyCount++;
                    }
                }
                if (emptyCount == 0) {
                    result.getWarnings().add("判断节点「" + node.getName() + "」缺少默认分支（无条件出边），可能无法流转");
                } else if (emptyCount > 1) {
                    result.getWarnings().add("判断节点「" + node.getName() + "」有多个无条件出边，仅第一条作为默认分支");
                }
            }
        }

        // 可达性检查
        Set<String> reachable = reachableFromStart(nodes, flows);
        for (AiFlowResultVo.Node node : nodes.values()) {
            if (!reachable.contains(node.getId())) {
                result.getWarnings().add("节点「" + node.getName() + "」与主流程不连通，请在设计器中补充连线");
            }
        }

        // 办理人缺失 / 角色不存在的提示
        Set<String> roleKeys = loadRoleKeys();
        for (AiFlowResultVo.Node node : nodes.values()) {
            if ("userTask".equals(node.getType())
                    && (node.getAssigneeType() == null || "none".equals(node.getAssigneeType())
                    || node.getAssigneeValue() == null || node.getAssigneeValue().trim().isEmpty())
                    && !"initiator".equals(node.getAssigneeType())) {
                result.getWarnings().add("节点「" + node.getName() + "」未指定办理人，需在设计器中配置");
            }
            if ("role".equals(node.getAssigneeType()) && node.getAssigneeValue() != null
                    && !roleKeys.isEmpty() && !roleKeys.contains(node.getAssigneeValue())) {
                result.getWarnings().add("角色「" + node.getAssigneeValue() + "」在系统中不存在，请在设计器中改选办理角色");
            }
        }

        result.setNodes(new ArrayList<>(nodes.values()));
        result.setFlows(flows);
        result.setBpmnXml(BpmnXmlBuilder.build(result));
    }

    /**
     * 从开始节点做可达性遍历
     */
    private Set<String> reachableFromStart(Map<String, AiFlowResultVo.Node> nodes, List<AiFlowResultVo.Flow> flows) {
        Map<String, List<String>> next = new HashMap<>();
        for (AiFlowResultVo.Flow flow : flows) {
            next.computeIfAbsent(flow.getFrom(), k -> new ArrayList<>()).add(flow.getTo());
        }
        Set<String> visited = new HashSet<>();
        Deque<String> queue = new ArrayDeque<>();
        for (AiFlowResultVo.Node node : nodes.values()) {
            if ("start".equals(node.getType())) {
                queue.add(node.getId());
                visited.add(node.getId());
                break;
            }
        }
        while (!queue.isEmpty()) {
            String id = queue.poll();
            for (String to : next.getOrDefault(id, new ArrayList<>())) {
                if (visited.add(to)) {
                    queue.add(to);
                }
            }
        }
        return visited;
    }

    /**
     * 归一化办理人类型，兼容模型输出中文或其它写法
     */
    private String normalizeAssigneeType(String type) {
        if (type == null || type.trim().isEmpty()) {
            return "none";
        }
        String value = type.trim().toLowerCase(Locale.ROOT);
        if (value.contains("initiator") || value.contains("发起")) {
            return "initiator";
        }
        if (value.contains("role") || value.contains("group") || value.contains("角色")) {
            return "role";
        }
        if (value.contains("user") || value.contains("人员")) {
            return "user";
        }
        return "none";
    }

    /**
     * 读取系统角色标识，用于校验 AI 推断的角色；异常时返回空集合（不阻断流程）
     */
    private Set<String> loadRoleKeys() {
        Set<String> keys = new HashSet<>();
        if (sysRoleService == null) {
            return keys;
        }
        try {
            List<SysRole> roles = sysRoleService.selectRoleAll();
            for (SysRole role : roles) {
                if (role.getRoleKey() != null) {
                    keys.add(role.getRoleKey());
                }
            }
        } catch (Exception e) {
            log.warn("读取角色列表失败，跳过角色校验：{}", e.getMessage());
        }
        return keys;
    }

    private String normalizeType(String type) {
        if (type == null) {
            return "userTask";
        }
        String value = type.trim().toLowerCase(Locale.ROOT).replace("bpmn:", "").replace("_", "");
        switch (value) {
            case "start":
            case "startevent":
                return "start";
            case "end":
            case "endevent":
                return "end";
            case "exclusivegateway":
            case "gateway":
            case "decision":
            case "xor":
                return "exclusiveGateway";
            default:
                return "userTask";
        }
    }

    private String defaultName(String type) {
        switch (type) {
            case "start":
                return "发起申请";
            case "end":
                return "流程结束";
            case "exclusiveGateway":
                return "条件判断";
            default:
                return "审批";
        }
    }

    private String uniqueId(Map<String, AiFlowResultVo.Node> nodes, String base) {
        String id = base;
        int index = 1;
        while (nodes.containsKey(id)) {
            id = base + "_" + (++index);
        }
        return id;
    }

    private String trimToNull(String value) {
        if (value == null) {
            return null;
        }
        String text = value.trim();
        return text.isEmpty() ? null : text;
    }

    private String trimEnd(String value) {
        if (value == null) {
            return "";
        }
        String text = value.trim();
        while (text.endsWith("/")) {
            text = text.substring(0, text.length() - 1);
        }
        return text;
    }
}
