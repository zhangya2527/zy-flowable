package com.ruoyi.flowable.domain.dto;

import io.swagger.annotations.ApiModel;
import io.swagger.annotations.ApiModelProperty;
import lombok.Data;

import java.io.Serializable;

/**
 * 运维换人请求参数
 *
 * @author ruoyi
 */
@Data
@ApiModel("运维换人请求参数")
public class OpsChangeAssigneeDto implements Serializable {

    private static final long serialVersionUID = 1L;

    @ApiModelProperty(value = "流程实例ID", required = true)
    private String procInsId;

    @ApiModelProperty(value = "节点标识（BPMN UserTask id）", required = true)
    private String nodeKey;

    @ApiModelProperty(value = "新办理人用户ID", required = true)
    private Long newAssignee;

    @ApiModelProperty(value = "变更原因", required = true)
    private String reason;
}
