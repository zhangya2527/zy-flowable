package com.ruoyi.flowable.domain.dto;

import com.fasterxml.jackson.annotation.JsonFormat;
import com.ruoyi.common.core.domain.entity.SysUser;
import io.swagger.annotations.ApiModel;
import io.swagger.annotations.ApiModelProperty;
import lombok.Getter;
import lombok.Setter;

import java.io.Serializable;
import java.util.Date;
import java.util.List;
import java.util.Map;

/**
 * <p>工作流任务<p>
 *
 * @author Tony
 * @date 2021-04-03
 */
@Getter
@Setter
@ApiModel("工作流任务相关-返回参数")
public class FlowTaskDto implements Serializable {

    @ApiModelProperty("任务编号")
    private String taskId;

    @ApiModelProperty("任务执行编号")
    private String executionId;

    @ApiModelProperty("任务名称")
    private String taskName;

    @ApiModelProperty("任务Key")
    private String taskDefKey;

    @ApiModelProperty("任务执行人Id")
    private Long assigneeId;

    @ApiModelProperty("部门名称")
    private String deptName;

    @ApiModelProperty("流程发起人部门名称")
    private String startDeptName;

    @ApiModelProperty("任务执行人名称")
    private String assigneeName;
    @ApiModelProperty("任务执行人部门")
    private String assigneeDeptName;;

    @ApiModelProperty("流程发起人Id")
    private String startUserId;

    @ApiModelProperty("流程发起人名称")
    private String startUserName;

    @ApiModelProperty("申请者公司（部门树顶级节点）名称")
    private String startCompanyName;

    @ApiModelProperty("发起时确认的职位身份（公司-部门-职位）")
    private String startIdentity;

    @ApiModelProperty("发起时确认的职位名称")
    private String startPositionName;

    @ApiModelProperty("申请日期（流程发起时间）")
    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    private Date applyTime;

    @ApiModelProperty("当前任务接收时间")
    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    private Date taskCreateTime;

    @ApiModelProperty("当前节点滞留时长，如“2小时30分钟”")
    private String stayText;

    @ApiModelProperty("流程类型")
    private String category;

    @ApiModelProperty("流程变量信息")
    private Object variables;

    @ApiModelProperty("局部变量信息")
    private Object taskLocalVars;

    @ApiModelProperty("流程部署编号")
    private String deployId;

    @ApiModelProperty("流程ID")
    private String procDefId;

    @ApiModelProperty("流程key")
    private String procDefKey;

    @ApiModelProperty("流程定义名称")
    private String procDefName;

    @ApiModelProperty("流程实例名称（即发起时填写的流程主题）")
    private String procInstName;

    @ApiModelProperty("流程定义内置使用版本")
    private int procDefVersion;

    @ApiModelProperty("流程实例ID")
    private String procInsId;

    @ApiModelProperty("历史流程实例ID")
    private String hisProcInsId;

    @ApiModelProperty("任务耗时")
    private String duration;

    @ApiModelProperty("任务意见")
    private FlowCommentDto comment;

    @ApiModelProperty("候选执行人")
    private String candidate;

    @ApiModelProperty("任务创建时间")
    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    private Date createTime;

    @ApiModelProperty("任务完成时间")
    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    private Date finishTime;

    @ApiModelProperty("是否存在活动任务（当前办理人/候选人尚未处理完毕）")
    private Boolean activeTask;

    @ApiModelProperty("是否由当前用户发起")
    private Boolean startedByMe;

    @ApiModelProperty("当前用户是否参与过审批（含转办、加签）")
    private Boolean approvedByMe;

    @ApiModelProperty("当前用户在该流程中最近一次处理的节点名称")
    private String myTaskName;

    @ApiModelProperty("当前用户在该流程中最近一次处理的时间")
    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    private Date myFinishTime;

    @ApiModelProperty("是否为代办授权任务（代理人代授权人办理）")
    private Boolean delegated;

    @ApiModelProperty("代办来源：授权人名称")
    private String delegatedFromName;

}
