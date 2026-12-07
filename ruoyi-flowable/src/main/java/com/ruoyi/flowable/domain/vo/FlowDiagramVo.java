package com.ruoyi.flowable.domain.vo;

import com.fasterxml.jackson.annotation.JsonFormat;
import io.swagger.annotations.ApiModel;
import io.swagger.annotations.ApiModelProperty;
import lombok.Data;

import java.io.Serializable;
import java.util.Date;

/**
 * 流程图查询结果
 *
 * @author ruoyi
 */
@Data
@ApiModel("流程图")
public class FlowDiagramVo implements Serializable {

    private static final long serialVersionUID = 1L;

    @ApiModelProperty("流程定义ID，形如 flow_xxx:1:25004")
    private String definitionId;

    @ApiModelProperty("流程标识（流程定义KEY）")
    private String definitionKey;

    @ApiModelProperty("流程名称")
    private String definitionName;

    @ApiModelProperty("流程分类")
    private String category;

    @ApiModelProperty("流程版本号")
    private Integer version;

    @ApiModelProperty("流程部署ID")
    private String deploymentId;

    @ApiModelProperty("部署时间")
    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    private Date deploymentTime;

    @ApiModelProperty("是否挂起：false-激活，true-挂起")
    private Boolean suspended;

    @ApiModelProperty("流程图资源文件名")
    private String resourceName;

    @ApiModelProperty("流程图格式：bpmn20.xml / bpmn")
    private String format;

    @ApiModelProperty("流程图 XML 内容")
    private String diagramXml;

    @ApiModelProperty("流程图 XML 字符长度")
    private Integer xmlLength;
}
