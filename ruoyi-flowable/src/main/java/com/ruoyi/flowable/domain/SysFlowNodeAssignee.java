package com.ruoyi.flowable.domain;

import lombok.Data;

import java.io.Serializable;
import java.util.Date;

/**
 * 流程节点审批人配置
 *
 * @author ruoyi
 */
@Data
public class SysFlowNodeAssignee implements Serializable {

    private static final long serialVersionUID = 1L;

    /** 主键 */
    private Long id;

    /** 流程定义KEY（跨版本复用同一份配置） */
    private String procDefKey;

    /** 最近一次配置的流程定义ID */
    private String procDefId;

    /** 节点标识 */
    private String nodeKey;

    /** 节点名称 */
    private String nodeName;

    /** 审批人类型：initiator 发起人 / user 指定人员 / role 候选角色 */
    private String assigneeType;

    /** 审批人取值：用户ID或角色KEY，多个逗号分隔 */
    private String assigneeValue;

    /** 创建者 */
    private String createBy;

    /** 创建时间 */
    private Date createTime;

    /** 更新者 */
    private String updateBy;

    /** 更新时间 */
    private Date updateTime;
}
