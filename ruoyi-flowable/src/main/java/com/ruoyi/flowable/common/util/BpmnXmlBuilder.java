package com.ruoyi.flowable.common.util;

import com.ruoyi.flowable.domain.dto.AiFlowResultVo;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;

/**
 * 把 AI 输出的「节点 + 连线」规格转换为可被 Flowable 部署、可被 bpmn-js 渲染的 bpmn20.xml。
 *
 * <p>说明：大模型直接产出带 BPMNDI（图形坐标）的 XML 很容易出错，因此这里由后端按
 * 分层布局算法自动计算坐标，保证导入设计器后图形是规整可读的。</p>
 *
 * @author ruoyi
 */
public class BpmnXmlBuilder {

    /** 第一层节点的中心 x 坐标 */
    private static final double CENTER_X0 = 220D;
    /** 层间距 */
    private static final double LAYER_GAP = 240D;
    /** 第一行节点的中心 y 坐标 */
    private static final double CENTER_Y0 = 160D;
    /** 同层节点行间距 */
    private static final double ROW_GAP = 140D;

    private BpmnXmlBuilder() {
    }

    /**
     * 生成 bpmn20.xml
     *
     * @param spec 流程规格（需已通过校验，节点 id 唯一、有且仅有一个开始节点）
     * @return xml 字符串
     */
    public static String build(AiFlowResultVo spec) {
        String processId = safeId(spec.getKey(), "flow_ai");
        String processName = escape(spec.getName() == null || spec.getName().isEmpty() ? "AI生成流程" : spec.getName());

        Map<String, AiFlowResultVo.Node> nodeMap = new LinkedHashMap<>();
        for (AiFlowResultVo.Node node : spec.getNodes()) {
            nodeMap.put(node.getId(), node);
        }

        List<AiFlowResultVo.Flow> flows = spec.getFlows();
        // 连线 id：Flow_1、Flow_2 ...
        Map<AiFlowResultVo.Flow, String> flowIds = new LinkedHashMap<>();
        Map<String, List<String>> outgoing = new HashMap<>();
        Map<String, List<String>> incoming = new HashMap<>();
        for (int i = 0; i < flows.size(); i++) {
            AiFlowResultVo.Flow flow = flows.get(i);
            String flowId = "Flow_" + (i + 1);
            flowIds.put(flow, flowId);
            outgoing.computeIfAbsent(flow.getFrom(), k -> new ArrayList<>()).add(flowId);
            incoming.computeIfAbsent(flow.getTo(), k -> new ArrayList<>()).add(flowId);
        }

        // ---------- 计算分层 ----------
        Map<String, Integer> layerMap = computeLayers(spec);
        int maxLayer = 0;
        for (Integer layer : layerMap.values()) {
            maxLayer = Math.max(maxLayer, layer);
        }
        // 同层顺序：按 nodes 声明顺序（AI 一般按流程顺序输出）
        Map<Integer, List<String>> layerNodes = new LinkedHashMap<>();
        for (AiFlowResultVo.Node node : spec.getNodes()) {
            Integer layer = layerMap.getOrDefault(node.getId(), maxLayer + 1);
            layerNodes.computeIfAbsent(layer, k -> new ArrayList<>()).add(node.getId());
        }

        // ---------- 计算坐标 ----------
        Map<String, Rect> rects = new HashMap<>();
        for (Map.Entry<Integer, List<String>> entry : layerNodes.entrySet()) {
            int layer = entry.getKey();
            List<String> ids = entry.getValue();
            double centerX = CENTER_X0 + layer * LAYER_GAP;
            // 同层节点以 y=0 为基准居中排布，让主链路尽量落在中轴线上
            double totalHeight = (ids.size() - 1) * ROW_GAP;
            for (int i = 0; i < ids.size(); i++) {
                AiFlowResultVo.Node node = nodeMap.get(ids.get(i));
                double[] size = sizeOf(node.getType());
                double centerY = CENTER_Y0 + i * ROW_GAP - totalHeight / 2D;
                rects.put(node.getId(), new Rect(centerX - size[0] / 2D, centerY - size[1] / 2D, size[0], size[1]));
            }
        }

        // ---------- 组装 XML ----------
        StringBuilder xml = new StringBuilder(4096);
        xml.append("<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n");
        xml.append("<definitions xmlns=\"http://www.omg.org/spec/BPMN/20100524/MODEL\"\n");
        xml.append("             xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n");
        xml.append("             xmlns:bpmndi=\"http://www.omg.org/spec/BPMN/20100524/DI\"\n");
        xml.append("             xmlns:omgdc=\"http://www.omg.org/spec/DD/20100524/DC\"\n");
        xml.append("             xmlns:omgdi=\"http://www.omg.org/spec/DD/20100524/DI\"\n");
        xml.append("             xmlns:flowable=\"http://flowable.org/bpmn\"\n");
        xml.append("             targetNamespace=\"http://www.flowable.org/processdef\">\n");
        xml.append("  <process id=\"").append(processId).append("\" name=\"").append(processName)
                .append("\" isExecutable=\"true\"");
        if (spec.getCategory() != null && !spec.getCategory().isEmpty()) {
            xml.append(" flowable:processCategory=\"").append(escape(spec.getCategory())).append("\"");
        }
        xml.append(">\n");

        for (AiFlowResultVo.Node node : spec.getNodes()) {
            appendNode(xml, node, flowIds, outgoing, incoming);
        }
        for (AiFlowResultVo.Flow flow : flows) {
            appendFlow(xml, flow, flowIds.get(flow), isDefaultFlow(flow, flows));
        }
        xml.append("  </process>\n");

        // ---------- BPMNDI ----------
        xml.append("  <bpmndi:BPMNDiagram id=\"BPMNDiagram_1\">\n");
        xml.append("    <bpmndi:BPMNPlane id=\"BPMNPlane_1\" bpmnElement=\"").append(processId).append("\">\n");
        for (AiFlowResultVo.Node node : spec.getNodes()) {
            Rect rect = rects.get(node.getId());
            xml.append("      <bpmndi:BPMNShape id=\"Shape_").append(node.getId()).append("\" bpmnElement=\"")
                    .append(node.getId()).append("\">\n");
            xml.append("        <omgdc:Bounds x=\"").append(fmt(rect.x)).append("\" y=\"").append(fmt(rect.y))
                    .append("\" width=\"").append(fmt(rect.w)).append("\" height=\"").append(fmt(rect.h)).append("\"/>\n");
            // 事件、网关的名称显示在图形外侧，需要给出标签坐标；用户任务的名称绘制在框内，无需标签
            if (isLabelExternal(node.getType()) && node.getName() != null) {
                double labelWidth = Math.max(42D, node.getName().length() * 13D);
                xml.append("        <bpmndi:BPMNLabel>\n");
                xml.append("          <omgdc:Bounds x=\"").append(fmt(rect.cx() - labelWidth / 2D)).append("\" y=\"")
                        .append(fmt(rect.y + rect.h + 4D)).append("\" width=\"").append(fmt(labelWidth))
                        .append("\" height=\"14\"/>\n");
                xml.append("        </bpmndi:BPMNLabel>\n");
            }
            xml.append("      </bpmndi:BPMNShape>\n");
        }

        // 跨层连线的走线通道：从图形上方（或下方）绕过，避免直线穿过中间节点
        double graphTop = Double.MAX_VALUE;
        double graphBottom = -Double.MAX_VALUE;
        for (Rect rect : rects.values()) {
            graphTop = Math.min(graphTop, rect.y);
            graphBottom = Math.max(graphBottom, rect.y + rect.h);
        }
        int aboveLane = 0;
        int belowLane = 0;

        for (AiFlowResultVo.Flow flow : flows) {
            Rect source = rects.get(flow.getFrom());
            Rect target = rects.get(flow.getTo());
            if (source == null || target == null) {
                continue;
            }
            int span = layerMap.getOrDefault(flow.getTo(), 0) - layerMap.getOrDefault(flow.getFrom(), 0);
            boolean forwardDetour = span > 1;
            boolean backwardDetour = span < 0;
            double laneY = 0;
            if (forwardDetour) {
                laneY = graphTop - 45D - 40D * (aboveLane++);
            } else if (backwardDetour) {
                laneY = graphBottom + 45D + 40D * (belowLane++);
            }
            List<double[]> points = waypoints(source, target, forwardDetour || backwardDetour, laneY);
            xml.append("      <bpmndi:BPMNEdge id=\"Edge_").append(flowIds.get(flow)).append("\" bpmnElement=\"")
                    .append(flowIds.get(flow)).append("\">\n");
            for (double[] point : points) {
                xml.append("        <omgdi:waypoint x=\"").append(fmt(point[0])).append("\" y=\"")
                        .append(fmt(point[1])).append("\"/>\n");
            }
            if (flow.getName() != null && !flow.getName().isEmpty()) {
                double[] label = labelAnchor(points, flow.getName());
                xml.append("        <bpmndi:BPMNLabel>\n");
                xml.append("          <omgdc:Bounds x=\"").append(fmt(label[0])).append("\" y=\"").append(fmt(label[1]))
                        .append("\" width=\"").append(fmt(label[2])).append("\" height=\"14\"/>\n");
                xml.append("        </bpmndi:BPMNLabel>\n");
            }
            xml.append("      </bpmndi:BPMNEdge>\n");
        }

        xml.append("    </bpmndi:BPMNPlane>\n");
        xml.append("  </bpmndi:BPMNDiagram>\n");
        xml.append("</definitions>\n");
        return xml.toString();
    }

    /**
     * 计算每个节点所在层级：取「从开始节点出发的最长路径」，这样结束节点会被排到最后，
     * 分支上的连线基本都朝右生长，图形更符合阅读习惯。存在环路时最多迭代节点数轮，避免死循环。
     */
    private static Map<String, Integer> computeLayers(AiFlowResultVo spec) {
        Map<String, Integer> layers = new HashMap<>();
        Set<String> startIds = new HashSet<>();
        for (AiFlowResultVo.Node node : spec.getNodes()) {
            if ("start".equals(node.getType())) {
                startIds.add(node.getId());
                layers.put(node.getId(), 0);
            } else {
                layers.put(node.getId(), -1);
            }
        }
        int count = spec.getNodes().size();
        boolean changed = true;
        int guard = 0;
        while (changed && guard++ <= count) {
            changed = false;
            for (AiFlowResultVo.Flow flow : spec.getFlows()) {
                // 环路回指开始节点时忽略，避免层级被无限抬高
                if (startIds.contains(flow.getTo())) {
                    continue;
                }
                Integer from = layers.get(flow.getFrom());
                Integer to = layers.get(flow.getTo());
                if (from == null || to == null || from < 0) {
                    continue;
                }
                if (to < from + 1) {
                    layers.put(flow.getTo(), from + 1);
                    changed = true;
                }
            }
        }
        int max = 0;
        for (Integer value : layers.values()) {
            max = Math.max(max, value);
        }
        for (AiFlowResultVo.Node node : spec.getNodes()) {
            Integer value = layers.get(node.getId());
            if (value == null || value < 0) {
                layers.put(node.getId(), max + 1);
            }
        }
        return layers;
    }

    private static void appendNode(StringBuilder xml, AiFlowResultVo.Node node,
                                   Map<AiFlowResultVo.Flow, String> flowIds, Map<String, List<String>> outgoing,
                                   Map<String, List<String>> incoming) {
        String type = node.getType();
        String name = escape(node.getName() == null ? "" : node.getName());
        List<String> in = incoming.getOrDefault(node.getId(), new ArrayList<>());
        List<String> out = outgoing.getOrDefault(node.getId(), new ArrayList<>());

        switch (type) {
            case "start":
                xml.append("    <startEvent id=\"").append(node.getId()).append("\" name=\"").append(name).append("\">");
                appendFlowRefs(xml, in, out);
                xml.append("</startEvent>\n");
                break;
            case "end":
                xml.append("    <endEvent id=\"").append(node.getId()).append("\" name=\"").append(name).append("\">");
                appendFlowRefs(xml, in, out);
                xml.append("</endEvent>\n");
                break;
            case "exclusiveGateway":
                String defaultFlow = firstDefaultFlow(node.getId(), flowIds);
                xml.append("    <exclusiveGateway id=\"").append(node.getId()).append("\" name=\"").append(name).append("\"");
                if (defaultFlow != null) {
                    xml.append(" default=\"").append(defaultFlow).append("\"");
                }
                xml.append(">");
                appendFlowRefs(xml, in, out);
                xml.append("</exclusiveGateway>\n");
                break;
            default:
                xml.append("    <userTask id=\"").append(node.getId()).append("\" name=\"").append(name).append("\"");
                xml.append(assigneeAttr(node));
                xml.append(">");
                appendFlowRefs(xml, in, out);
                xml.append("</userTask>\n");
                break;
        }
    }

    private static void appendFlowRefs(StringBuilder xml, List<String> in, List<String> out) {
        if (in.isEmpty() && out.isEmpty()) {
            return;
        }
        xml.append("\n");
        for (String flowId : in) {
            xml.append("      <incoming>").append(flowId).append("</incoming>\n");
        }
        for (String flowId : out) {
            xml.append("      <outgoing>").append(flowId).append("</outgoing>\n");
        }
        xml.append("    ");
    }

    private static void appendFlow(StringBuilder xml, AiFlowResultVo.Flow flow, String flowId, boolean isDefault) {
        String name = flow.getName() == null ? "" : flow.getName();
        xml.append("    <sequenceFlow id=\"").append(flowId).append("\" sourceRef=\"").append(flow.getFrom())
                .append("\" targetRef=\"").append(flow.getTo()).append("\"");
        if (!name.isEmpty()) {
            xml.append(" name=\"").append(escape(name)).append("\"");
        }
        String condition = flow.getCondition();
        boolean hasCondition = condition != null && !condition.trim().isEmpty() && !isDefault;
        if (!hasCondition) {
            xml.append("/>\n");
            return;
        }
        xml.append(">\n");
        xml.append("      <conditionExpression xsi:type=\"tFormalExpression\"><![CDATA[")
                .append(normalizeCondition(condition)).append("]]></conditionExpression>\n");
        xml.append("    </sequenceFlow>\n");
    }

    /**
     * 排他网关的默认分支：出边中 condition 为空的第一个
     */
    private static boolean isDefaultFlow(AiFlowResultVo.Flow flow, List<AiFlowResultVo.Flow> flows) {
        if (flow.getCondition() != null && !flow.getCondition().trim().isEmpty()) {
            return false;
        }
        for (AiFlowResultVo.Flow other : flows) {
            if (other == flow) {
                return true;
            }
            if (other.getFrom().equals(flow.getFrom())) {
                boolean otherEmpty = other.getCondition() == null || other.getCondition().trim().isEmpty();
                if (otherEmpty) {
                    // 同一网关已有更早的空条件出边，当前这条就不再作为默认分支
                    return false;
                }
            }
        }
        return true;
    }

    private static String firstDefaultFlow(String nodeId, Map<AiFlowResultVo.Flow, String> flowIds) {
        for (Map.Entry<AiFlowResultVo.Flow, String> entry : flowIds.entrySet()) {
            AiFlowResultVo.Flow flow = entry.getKey();
            if (!nodeId.equals(flow.getFrom())) {
                continue;
            }
            String condition = flow.getCondition();
            if (condition == null || condition.trim().isEmpty()) {
                return entry.getValue();
            }
        }
        return null;
    }

    private static String assigneeAttr(AiFlowResultVo.Node node) {
        String type = node.getAssigneeType();
        String value = node.getAssigneeValue();
        if (value == null) {
            value = "";
        }
        value = value.trim();
        if ("initiator".equals(type)) {
            return " flowable:assignee=\"${initiator}\"";
        }
        if ("role".equals(type) && !value.isEmpty()) {
            return " flowable:candidateGroups=\"" + escape(value) + "\"";
        }
        if ("user".equals(type) && !value.isEmpty()) {
            return " flowable:candidateUsers=\"" + escape(value) + "\"";
        }
        return "";
    }

    private static String normalizeCondition(String condition) {
        String value = condition.trim();
        if (value.startsWith("${") || value.startsWith("#{")) {
            return value.replace("]]>", "]] >");
        }
        return "${" + value.replace("]]>", "]] >") + "}";
    }

    private static boolean isLabelExternal(String type) {
        return "start".equals(type) || "end".equals(type) || "exclusiveGateway".equals(type);
    }

    private static double[] sizeOf(String type) {
        if ("exclusiveGateway".equals(type)) {
            return new double[]{50, 50};
        }
        if ("start".equals(type) || "end".equals(type)) {
            return new double[]{36, 36};
        }
        return new double[]{120, 80};
    }

    /**
     * 计算连线的折点：正向走右→左，同列走上→下，回环从左侧绕行
     */
    private static List<double[]> waypoints(Rect source, Rect target, boolean detour, double laneY) {
        List<double[]> points = new ArrayList<>();
        double scx = source.cx();
        double tcx = target.cx();

        if (detour && tcx > scx + 1) {
            // 正向跨层：从右侧引出，绕到上方通道后再进入目标左侧
            double[] p1 = {source.x + source.w, source.cy()};
            double[] p2 = {target.x, target.cy()};
            points.add(p1);
            points.add(new double[]{p1[0] + 24D, p1[1]});
            points.add(new double[]{p1[0] + 24D, laneY});
            points.add(new double[]{p2[0] - 24D, laneY});
            points.add(new double[]{p2[0] - 24D, p2[1]});
            points.add(p2);
            return points;
        }
        if (detour) {
            // 回环/逆向：从下方通道绕回
            double[] p1 = {source.x, source.cy()};
            double[] p2 = {target.x + target.w, target.cy()};
            points.add(p1);
            points.add(new double[]{p1[0] - 24D, p1[1]});
            points.add(new double[]{p1[0] - 24D, laneY});
            points.add(new double[]{p2[0] + 24D, laneY});
            points.add(new double[]{p2[0] + 24D, p2[1]});
            points.add(p2);
            return points;
        }

        if (tcx > scx + 1) {
            double[] p1 = {source.x + source.w, source.cy()};
            double[] p2 = {target.x, target.cy()};
            if (Math.abs(p1[1] - p2[1]) < 1) {
                points.add(p1);
                points.add(p2);
            } else {
                double midX = (p1[0] + p2[0]) / 2D;
                points.add(p1);
                points.add(new double[]{midX, p1[1]});
                points.add(new double[]{midX, p2[1]});
                points.add(p2);
            }
        } else if (Math.abs(tcx - scx) <= 1) {
            boolean downward = target.cy() >= source.cy();
            double[] p1 = {scx, downward ? source.y + source.h : source.y};
            double[] p2 = {tcx, downward ? target.y : target.y + target.h};
            points.add(p1);
            points.add(p2);
        } else {
            double[] p1 = {source.x, source.cy()};
            double[] p2 = {target.x + target.w, target.cy()};
            double bendX = Math.min(p1[0], p2[0]) - 40D;
            points.add(p1);
            points.add(new double[]{bendX, p1[1]});
            points.add(new double[]{bendX, p2[1]});
            points.add(p2);
        }
        return points;
    }

    private static double[] labelAnchor(List<double[]> points, String text) {
        double[] from = points.get(points.size() / 2 - 1);
        double[] to = points.get(points.size() / 2);
        double width = Math.max(40D, text.length() * 13D);
        double x = (from[0] + to[0]) / 2D - width / 2D;
        double y = (from[1] + to[1]) / 2D - 7D;
        return new double[]{x, y, width};
    }

    private static String safeId(String id, String fallback) {
        if (id == null || id.trim().isEmpty()) {
            return fallback;
        }
        String value = id.trim().replaceAll("[^A-Za-z0-9_\\-]", "_");
        if (!value.matches("^[A-Za-z_].*")) {
            value = "p_" + value;
        }
        return value;
    }

    private static String fmt(double value) {
        return String.valueOf(Math.round(value));
    }

    private static String escape(String value) {
        if (value == null) {
            return "";
        }
        return value.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
                .replace("\"", "&quot;").replace("'", "&apos;");
    }

    /** 简化矩形 */
    private static class Rect {
        private final double x;
        private final double y;
        private final double w;
        private final double h;

        private Rect(double x, double y, double w, double h) {
            this.x = x;
            this.y = y;
            this.w = w;
            this.h = h;
        }

        private double cx() {
            return x + w / 2D;
        }

        private double cy() {
            return y + h / 2D;
        }
    }
}
