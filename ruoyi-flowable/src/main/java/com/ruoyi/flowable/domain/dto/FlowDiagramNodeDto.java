package com.ruoyi.flowable.domain.dto;

import io.swagger.annotations.ApiModel;
import io.swagger.annotations.ApiModelProperty;
import lombok.Data;

import java.io.Serializable;

/**
 * 流程图节点（开始 / 审批 / 条件 / 结束，按流程图顺序返回）
 *
 * @author ruoyi
 */
@Data
@ApiModel("流程图节点")
public class FlowDiagramNodeDto implements Serializable {

    private static final long serialVersionUID = 1L;

    @ApiModelProperty("节点标识")
    private String nodeKey;

    @ApiModelProperty("节点名称")
    private String nodeName;

    @ApiModelProperty("BPMN 元素类型，如 startEvent / userTask / exclusiveGateway / endEvent")
    private String nodeType;

    @ApiModelProperty("节点类别：start 开始 / approval 审批 / condition 条件 / auto 自动 / end 结束")
    private String nodeCategory;

    @ApiModelProperty("节点类别文案")
    private String categoryLabel;

    @ApiModelProperty("在流程图中的顺序，从 1 开始")
    private Integer sort;

    @ApiModelProperty("是否可配置审批人")
    private boolean assignable;

    @ApiModelProperty("当前生效的审批人展示文案")
    private String assigneeText;

    @ApiModelProperty("是否使用了自定义审批人配置")
    private boolean configured;

    @ApiModelProperty("节点状态：completed 已完成 / active 处理中 / pending 待流转 / skipped 已跳过")
    private String status;

    @ApiModelProperty("节点状态文案")
    private String statusText;
}
