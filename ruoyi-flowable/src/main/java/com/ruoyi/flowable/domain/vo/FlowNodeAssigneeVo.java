package com.ruoyi.flowable.domain.vo;

import lombok.Data;

import java.io.Serializable;

/**
 * 节点审批人保存入参
 *
 * @author ruoyi
 */
@Data
public class FlowNodeAssigneeVo implements Serializable {

    private static final long serialVersionUID = 1L;

    /** 流程定义ID（与 deployId 二选一） */
    private String procDefId;

    /** 流程部署ID（与 procDefId 二选一） */
    private String deployId;

    /** 节点标识 */
    private String nodeKey;

    /** 审批人类型：initiator / user / role */
    private String assigneeType;

    /** 审批人取值：用户ID或角色KEY，多个逗号分隔 */
    private String assigneeValue;
}
