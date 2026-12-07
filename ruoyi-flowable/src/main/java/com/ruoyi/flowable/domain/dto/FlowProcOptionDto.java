package com.ruoyi.flowable.domain.dto;

import io.swagger.annotations.ApiModel;
import io.swagger.annotations.ApiModelProperty;
import lombok.Data;

import java.io.Serializable;
import java.util.Date;

/**
 * 可绑定的流程定义选项（取每个 KEY 的最新版本）
 *
 * @author ruoyi
 */
@Data
@ApiModel("流程定义选项")
public class FlowProcOptionDto implements Serializable {

    private static final long serialVersionUID = 1L;

    @ApiModelProperty("流程定义ID（最新版本）")
    private String procDefId;

    @ApiModelProperty("流程定义KEY")
    private String procDefKey;

    @ApiModelProperty("流程名称")
    private String procDefName;

    @ApiModelProperty("版本号")
    private Integer version;

    @ApiModelProperty("分类")
    private String category;

    @ApiModelProperty("状态：1 激活 2 挂起")
    private Integer suspensionState;

    @ApiModelProperty("部署时间")
    private Date deploymentTime;
}
