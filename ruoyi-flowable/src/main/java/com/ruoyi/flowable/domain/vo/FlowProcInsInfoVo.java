package com.ruoyi.flowable.domain.vo;

import io.swagger.annotations.ApiModel;
import io.swagger.annotations.ApiModelProperty;
import lombok.Data;

import java.util.Date;
import java.util.List;

/**
 * 流程实例头部信息
 * <p>
 * 用于发起页、审批页、详情页顶部「通用头部信息」展示：
 * 发起公司、发起部门、发起人、发起日期、流程名称与编号、当前状态等。
 *
 * @author ruoyi
 */
@Data
@ApiModel("流程实例头部信息")
public class FlowProcInsInfoVo {

    @ApiModelProperty("流程实例ID；发起页（尚未提交）时为空")
    private String procInsId;

    @ApiModelProperty("流程主题（流程实例名称）")
    private String procInstName;

    @ApiModelProperty("流程定义ID")
    private String procDefId;

    @ApiModelProperty("流程定义标识")
    private String procDefKey;

    @ApiModelProperty("流程名称")
    private String procDefName;

    @ApiModelProperty("流程分类")
    private String category;

    @ApiModelProperty("流程版本")
    private Integer version;

    @ApiModelProperty("部署ID")
    private String deployId;

    @ApiModelProperty("业务主键")
    private String businessKey;

    @ApiModelProperty("发起人用户ID")
    private String startUserId;

    @ApiModelProperty("发起人姓名")
    private String startUserName;

    @ApiModelProperty("发起人账号")
    private String startUserAccount;

    @ApiModelProperty("发起部门ID")
    private Long startDeptId;

    @ApiModelProperty("发起部门名称")
    private String startDeptName;

    @ApiModelProperty("发起公司（部门树的顶级节点）名称")
    private String startCompanyName;

    @ApiModelProperty("发起时确认的职位身份（公司-部门-职位）")
    private String startIdentity;

    @ApiModelProperty("发起时确认的职位名称")
    private String startPositionName;

    @ApiModelProperty("发起时间；发起页返回当前时间")
    private Date startTime;

    @ApiModelProperty("结束时间")
    private Date endTime;

    @ApiModelProperty("流转耗时，如“2小时30分钟”")
    private String durationText;

    @ApiModelProperty("状态：draft 待提交 / running 审批中 / completed 已结束 / terminated 已终止")
    private String status;

    @ApiModelProperty("状态描述")
    private String statusText;

    @ApiModelProperty("当前待办节点名称（运行中时）")
    private String currentTaskNames;

    @ApiModelProperty("当前待办任务，仅在运行中返回")
    private List<String> currentTasks;
}
