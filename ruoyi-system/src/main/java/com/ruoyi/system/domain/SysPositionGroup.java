package com.ruoyi.system.domain;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import org.apache.commons.lang3.builder.ToStringBuilder;
import org.apache.commons.lang3.builder.ToStringStyle;
import com.ruoyi.common.annotation.Excel;
import com.ruoyi.common.core.domain.BaseEntity;

/**
 * 岗位组信息表 sys_position_group
 *
 * @author ruoyi
 */
public class SysPositionGroup extends BaseEntity
{
    private static final long serialVersionUID = 1L;

    /** 岗位组ID */
    private Long groupId;

    /** 岗位组名称 */
    @Excel(name = "岗位组名称")
    private String groupName;

    /** 排序 */
    @Excel(name = "排序")
    private Integer orderNum;

    /** 等级 */
    @Excel(name = "等级")
    private Integer level;

    /** 已配置的职位ID数组 */
    private Long[] positionIds;

    /** 已配置的职位名（查询展示，逗号分隔） */
    private String positionNames;

    public Long getGroupId()
    {
        return groupId;
    }

    public void setGroupId(Long groupId)
    {
        this.groupId = groupId;
    }

    @NotBlank(message = "岗位组名称不能为空")
    @Size(min = 0, max = 100, message = "岗位组名称长度不能超过100个字符")
    public String getGroupName()
    {
        return groupName;
    }

    public void setGroupName(String groupName)
    {
        this.groupName = groupName;
    }

    public Integer getOrderNum()
    {
        return orderNum;
    }

    public void setOrderNum(Integer orderNum)
    {
        this.orderNum = orderNum;
    }

    public Integer getLevel()
    {
        return level;
    }

    public void setLevel(Integer level)
    {
        this.level = level;
    }

    public Long[] getPositionIds()
    {
        return positionIds;
    }

    public void setPositionIds(Long[] positionIds)
    {
        this.positionIds = positionIds;
    }

    public String getPositionNames()
    {
        return positionNames;
    }

    public void setPositionNames(String positionNames)
    {
        this.positionNames = positionNames;
    }

    @Override
    public String toString()
    {
        return new ToStringBuilder(this, ToStringStyle.MULTI_LINE_STYLE)
            .append("groupId", getGroupId())
            .append("groupName", getGroupName())
            .append("orderNum", getOrderNum())
            .append("level", getLevel())
            .append("createBy", getCreateBy())
            .append("createTime", getCreateTime())
            .append("updateBy", getUpdateBy())
            .append("updateTime", getUpdateTime())
            .append("remark", getRemark())
            .toString();
    }
}
