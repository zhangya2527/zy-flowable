package com.ruoyi.flowable.domain;

import com.ruoyi.common.annotation.Excel;
import com.ruoyi.common.core.domain.BaseEntity;

/**
 * 组织管理-部门对象 org_department
 *
 * 复刻源 PBS 系统「部门管理」，保留源系统ID、名称、英文名、上级部门路径与所属公司关联。
 */
public class OrgDepartment extends BaseEntity
{
    private static final long serialVersionUID = 1L;

    /** 源系统部门ID */
    private Long id;

    /** 部门名称 */
    @Excel(name = "部门名称")
    private String deptName;

    /** 部门英文名称 */
    @Excel(name = "部门英文名称")
    private String deptNameEn;

    /** 上级部门（源系统完整路径：公司简称_部门名） */
    @Excel(name = "上级部门")
    private String pdeptName;

    /** 所属公司ID */
    @Excel(name = "所属公司ID")
    private Long companyId;

    /** 公司名称 */
    @Excel(name = "公司名称")
    private String companyName;

    /** 部门等级 */
    @Excel(name = "部门等级")
    private Integer grade;

    /** 排序号 */
    @Excel(name = "排序号")
    private Integer morder;

    /** 部门代码 */
    @Excel(name = "部门代码")
    private String deptCode;

    /** 部门全称 */
    @Excel(name = "部门全称")
    private String fullName;

    /** 负责人 */
    @Excel(name = "负责人")
    private String leader;

    public Long getId()
    {
        return id;
    }

    public void setId(Long id)
    {
        this.id = id;
    }

    public String getDeptName()
    {
        return deptName;
    }

    public void setDeptName(String deptName)
    {
        this.deptName = deptName;
    }

    public String getDeptNameEn()
    {
        return deptNameEn;
    }

    public void setDeptNameEn(String deptNameEn)
    {
        this.deptNameEn = deptNameEn;
    }

    public String getPdeptName()
    {
        return pdeptName;
    }

    public void setPdeptName(String pdeptName)
    {
        this.pdeptName = pdeptName;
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

    public Integer getGrade()
    {
        return grade;
    }

    public void setGrade(Integer grade)
    {
        this.grade = grade;
    }

    public Integer getMorder()
    {
        return morder;
    }

    public void setMorder(Integer morder)
    {
        this.morder = morder;
    }

    public String getDeptCode()
    {
        return deptCode;
    }

    public void setDeptCode(String deptCode)
    {
        this.deptCode = deptCode;
    }

    public String getFullName()
    {
        return fullName;
    }

    public void setFullName(String fullName)
    {
        this.fullName = fullName;
    }

    public String getLeader()
    {
        return leader;
    }

    public void setLeader(String leader)
    {
        this.leader = leader;
    }
}
