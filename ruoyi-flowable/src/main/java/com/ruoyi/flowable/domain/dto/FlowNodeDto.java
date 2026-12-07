package com.ruoyi.flowable.domain.dto;

import lombok.Data;

import java.io.Serializable;
import java.util.Date;

/**
 * 流程节点信息（读取自当前部署的 BPMN 模型，并合并已保存的审批人配置）
 *
 * @author ruoyi
 */
@Data
public class FlowNodeDto implements Serializable {

    private static final long serialVersionUID = 1L;

    /** 流程定义ID */
    private String procDefId;

    /** 流程定义KEY */
    private String procDefKey;

    /** 节点标识 */
    private String nodeKey;

    /** 节点名称 */
    private String nodeName;

    /** 节点类型（userTask 等） */
    private String nodeType;

    /** 是否可设置审批人（只有用户任务可以） */
    private boolean assignable;

    /** 节点说明 */
    private String documentation;

    /** 节点表单标识 */
    private String formKey;

    /** 节点状态：completed 已通过 / active 处理中 / pending 待流转 */
    private String status;

    /** 节点状态文案 */
    private String statusText;

    /** 流程图中原有的办理人描述 */
    private String modelAssignee;

    /** 当前生效的审批人类型：initiator / user / role，未配置时为空 */
    private String assigneeType;

    /** 当前生效的审批人取值 */
    private String assigneeValue;

    /** 当前生效的审批人展示文案 */
    private String assigneeText;

    /** 是否使用了自定义（已保存）的审批人配置 */
    private boolean configured;

    /** 配置更新时间 */
    private Date updateTime;
}
