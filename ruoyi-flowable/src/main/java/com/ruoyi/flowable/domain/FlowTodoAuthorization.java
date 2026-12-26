package com.ruoyi.flowable.domain;

import java.io.Serializable;
import java.util.Date;
import java.util.Map;
import java.util.HashMap;
import com.fasterxml.jackson.annotation.JsonFormat;
import io.swagger.annotations.ApiModel;
import io.swagger.annotations.ApiModelProperty;

/**
 * 代办授权 flow_todo_authorization
 *
 * 授权人把指定流程在指定时间范围内的待办，授权给代理人办理。
 *
 * @author ruoyi
 */
@ApiModel("代办授权")
public class FlowTodoAuthorization implements Serializable
{
    private static final long serialVersionUID = 1L;

    @ApiModelProperty("主键")
    private Long authId;

    @ApiModelProperty("授权人用户ID")
    private Long authorizerId;

    @ApiModelProperty("授权人名称")
    private String authorizerName;

    @ApiModelProperty("代理人用户ID")
    private Long proxyId;

    @ApiModelProperty("代理人名称")
    private String proxyName;

    @ApiModelProperty("授权流程KEY，多个用英文逗号分隔")
    private String procDefKeys;

    @ApiModelProperty("授权流程名称，多个用英文逗号分隔")
    private String procDefNames;

    @ApiModelProperty("生效开始时间")
    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    private Date startTime;

    @ApiModelProperty("生效结束时间")
    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    private Date endTime;

    @ApiModelProperty("备注")
    private String remark;

    @ApiModelProperty("是否启用：0停用 1启用")
    private String enabled;

    @ApiModelProperty("状态（计算）：VALID生效中 PENDING未开始 EXPIRED已过期 DISABLED已停用")
    private String status;

    @ApiModelProperty("状态文案")
    private String statusText;

    @ApiModelProperty("删除标志")
    private String delFlag;

    /** 查询参数（beginTime / endTime 等） */
    private Map<String, Object> params = new HashMap<>();

    public Map<String, Object> getParams()
    {
        return params;
    }

    public void setParams(Map<String, Object> params)
    {
        this.params = params;
    }

    private String createBy;

    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    private Date createTime;

    private String updateBy;

    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    private Date updateTime;

    public Long getAuthId()
    {
        return authId;
    }

    public void setAuthId(Long authId)
    {
        this.authId = authId;
    }

    public Long getAuthorizerId()
    {
        return authorizerId;
    }

    public void setAuthorizerId(Long authorizerId)
    {
        this.authorizerId = authorizerId;
    }

    public String getAuthorizerName()
    {
        return authorizerName;
    }

    public void setAuthorizerName(String authorizerName)
    {
        this.authorizerName = authorizerName;
    }

    public Long getProxyId()
    {
        return proxyId;
    }

    public void setProxyId(Long proxyId)
    {
        this.proxyId = proxyId;
    }

    public String getProxyName()
    {
        return proxyName;
    }

    public void setProxyName(String proxyName)
    {
        this.proxyName = proxyName;
    }

    public String getProcDefKeys()
    {
        return procDefKeys;
    }

    public void setProcDefKeys(String procDefKeys)
    {
        this.procDefKeys = procDefKeys;
    }

    public String getProcDefNames()
    {
        return procDefNames;
    }

    public void setProcDefNames(String procDefNames)
    {
        this.procDefNames = procDefNames;
    }

    public Date getStartTime()
    {
        return startTime;
    }

    public void setStartTime(Date startTime)
    {
        this.startTime = startTime;
    }

    public Date getEndTime()
    {
        return endTime;
    }

    public void setEndTime(Date endTime)
    {
        this.endTime = endTime;
    }

    public String getRemark()
    {
        return remark;
    }

    public void setRemark(String remark)
    {
        this.remark = remark;
    }

    public String getEnabled()
    {
        return enabled;
    }

    public void setEnabled(String enabled)
    {
        this.enabled = enabled;
    }

    public String getStatus()
    {
        return status;
    }

    public void setStatus(String status)
    {
        this.status = status;
    }

    public String getStatusText()
    {
        return statusText;
    }

    public void setStatusText(String statusText)
    {
        this.statusText = statusText;
    }

    public String getDelFlag()
    {
        return delFlag;
    }

    public void setDelFlag(String delFlag)
    {
        this.delFlag = delFlag;
    }

    public String getCreateBy()
    {
        return createBy;
    }

    public void setCreateBy(String createBy)
    {
        this.createBy = createBy;
    }

    public Date getCreateTime()
    {
        return createTime;
    }

    public void setCreateTime(Date createTime)
    {
        this.createTime = createTime;
    }

    public String getUpdateBy()
    {
        return updateBy;
    }

    public void setUpdateBy(String updateBy)
    {
        this.updateBy = updateBy;
    }

    public Date getUpdateTime()
    {
        return updateTime;
    }

    public void setUpdateTime(Date updateTime)
    {
        this.updateTime = updateTime;
    }
}
