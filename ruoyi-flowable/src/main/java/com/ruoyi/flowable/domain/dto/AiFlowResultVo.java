package com.ruoyi.flowable.domain.dto;

import lombok.Data;

import java.io.Serializable;
import java.util.ArrayList;
import java.util.List;

/**
 * AI 生成流程图的结果
 *
 * @author ruoyi
 */
@Data
public class AiFlowResultVo implements Serializable {

    private static final long serialVersionUID = 1L;

    /** 信息是否足够生成流程；false 时 questions 给出追问 */
    private boolean sufficient;

    /** 追问列表（信息不足时返回，最多 3 条） */
    private List<String> questions = new ArrayList<>();

    /** AI 对需求的一句话概括 */
    private String summary;

    /** 流程标识（key），也是 process id */
    private String key;

    /** 流程名称 */
    private String name;

    /** 流程分类 */
    private String category;

    /** 节点列表 */
    private List<Node> nodes = new ArrayList<>();

    /** 连线列表 */
    private List<Flow> flows = new ArrayList<>();

    /** 生成的 bpmn20.xml，信息不足时为空 */
    private String bpmnXml;

    /** 生成过程中的提示（如办理人未指定、分支条件缺失等），前端可展示 */
    private List<String> warnings = new ArrayList<>();

    /** 节点 */
    @Data
    public static class Node implements Serializable {

        private static final long serialVersionUID = 1L;

        /** 节点 id，全局唯一 */
        private String id;

        /** 节点类型：start / userTask / exclusiveGateway / end */
        private String type;

        /** 节点名称 */
        private String name;

        /** 办理人类型：role / user / initiator / none */
        private String assigneeType;

        /** 办理人取值 */
        private String assigneeValue;
    }

    /** 连线 */
    @Data
    public static class Flow implements Serializable {

        private static final long serialVersionUID = 1L;

        /** 源节点 id */
        private String from;

        /** 目标节点 id */
        private String to;

        /** 连线名称（分支描述） */
        private String name;

        /** 分支条件，Flowable UEL，例如 ${days > 3} */
        private String condition;
    }
}
