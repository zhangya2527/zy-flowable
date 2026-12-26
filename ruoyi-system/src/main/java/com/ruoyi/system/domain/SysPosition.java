package com.ruoyi.system.domain;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import org.apache.commons.lang3.builder.ToStringBuilder;
import org.apache.commons.lang3.builder.ToStringStyle;
import com.ruoyi.common.annotation.Excel;
import com.ruoyi.common.core.domain.BaseEntity;

/**
 * 职位信息表 sys_position
 *
 * @author ruoyi
 */
public class SysPosition extends BaseEntity
{
    private static final long serialVersionUID = 1L;

    /** 职位ID */
    private Long positionId;

    /** 职位名 */
    @Excel(name = "职位名")
    private String positionName;

    /** 上级职位ID */
    private Long parentId;

    /** 上级职位名称（查询展示） */
    @Excel(name = "上级职位")
    private String parentName;

    /** 所属部门ID */
    private Long deptId;

    /** 部门名称（查询展示） */
    @Excel(name = "部门名称")
    private String deptName;

    /** 所属公司ID（组织树公司级节点） */
    private Long companyId;

    /** 公司名称（查询展示） */
    @Excel(name = "公司名称")
    private String companyName;

    /** 对应员工（查询展示，逗号分隔姓名） */
    @Excel(name = "对应员工")
    private String employeeNames;

    /** 是否为虚拟（0否 1是） */
    @Excel(name = "是否为虚拟", readConverterExp = "0=否,1=是")
    private String isVirtual;

    /** 显示顺序 */
    private Integer orderNum;

    /** 状态（0正常 1停用） */
    private String status;

    /** 配置的人员ID数组 */
    private Long[] userIds;

    /** 上级职位名称快照（源系统） */
    private String parentNameSnapshot;

    /** 对应员工名称快照（源系统） */
    private String employeeNamesSnapshot;

    public Long getPositionId()
    {
        return positionId;
    }

    public void setPositionId(Long positionId)
    {
        this.positionId = positionId;
    }

    @NotBlank(message = "职位名不能为空")
    @Size(min = 0, max = 100, message = "职位名长度不能超过100个字符")
    public String getPositionName()
    {
        return positionName;
    }

    public void setPositionName(String positionName)
    {
        this.positionName = positionName;
    }

    public Long getParentId()
    {
        return parentId;
    }

    public void setParentId(Long parentId)
    {
        this.parentId = parentId;
    }

    public String getParentName()
    {
        return parentName;
    }

    public void setParentName(String parentName)
    {
        this.parentName = parentName;
    }

    public Long getDeptId()
    {
        return deptId;
    }

    public void setDeptId(Long deptId)
    {
        this.deptId = deptId;
    }

    public String getDeptName()
    {
        return deptName;
    }

    public void setDeptName(String deptName)
    {
        this.deptName = deptName;
    }

    public Long getCompanyId()
    {
        return companyId;
    }

    public void setCompanyId(Long companyId)
    {
        this.companyId = companyId;
    }

    public String getCompanyName()
    {
        return companyName;
    }

    public void setCompanyName(String companyName)
    {
        this.companyName = companyName;
    }

    public String getEmployeeNames()
    {
        return employeeNames;
    }

    public void setEmployeeNames(String employeeNames)
    {
        this.employeeNames = employeeNames;
    }

    public String getIsVirtual()
    {
        return isVirtual;
    }

    public void setIsVirtual(String isVirtual)
    {
        this.isVirtual = isVirtual;
    }

    public Integer getOrderNum()
    {
        return orderNum;
    }

    public void setOrderNum(Integer orderNum)
    {
        this.orderNum = orderNum;
    }

    public String getStatus()
    {
        return status;
    }

    public void setStatus(String status)
    {
        this.status = status;
    }

    public Long[] getUserIds()
    {
        return userIds;
    }

    public void setUserIds(Long[] userIds)
    {
        this.userIds = userIds;
    }

    public String getParentNameSnapshot()
    {
        return parentNameSnapshot;
    }

    public void setParentNameSnapshot(String parentNameSnapshot)
    {
        this.parentNameSnapshot = parentNameSnapshot;
    }

    public String getEmployeeNamesSnapshot()
    {
        return employeeNamesSnapshot;
    }

    public void setEmployeeNamesSnapshot(String employeeNamesSnapshot)
    {
        this.employeeNamesSnapshot = employeeNamesSnapshot;
    }

    @Override
    public String toString()
    {
        return new ToStringBuilder(this, ToStringStyle.MULTI_LINE_STYLE)
            .append("positionId", getPositionId())
            .append("positionName", getPositionName())
            .append("parentId", getParentId())
            .append("deptId", getDeptId())
            .append("companyId", getCompanyId())
            .append("isVirtual", getIsVirtual())
            .append("orderNum", getOrderNum())
            .append("status", getStatus())
            .append("createBy", getCreateBy())
            .append("createTime", getCreateTime())
            .append("updateBy", getUpdateBy())
            .append("updateTime", getUpdateTime())
            .append("remark", getRemark())
            .toString();
    }
}
