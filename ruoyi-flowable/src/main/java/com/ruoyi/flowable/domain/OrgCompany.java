package com.ruoyi.flowable.domain;

import java.util.ArrayList;
import java.util.List;
import com.ruoyi.common.annotation.Excel;
import com.ruoyi.common.core.domain.BaseEntity;

/**
 * 组织管理-公司对象 org_company
 *
 * 复刻源 PBS 系统「公司管理」，保留源系统ID、名称、上级公司及层级关系。
 */
public class OrgCompany extends BaseEntity
{
    private static final long serialVersionUID = 1L;

    /** 源系统公司ID */
    private Long id;

    /** 公司名称 */
    @Excel(name = "公司名称")
    private String compName;

    /** 上级公司ID，0为顶级 */
    @Excel(name = "上级公司ID")
    private Long parentId;

    /** 上级公司名称 */
    @Excel(name = "上级公司")
    private String parentName;

    /** 祖级列表 */
    private String ancestors;

    /** 公司等级 */
    @Excel(name = "公司等级")
    private Integer grade;

    /** 隶属行业 */
    @Excel(name = "隶属行业")
    private String companyTypeName;

    /** 公司代码 */
    @Excel(name = "公司代码")
    private String compCode;

    /** 地区名 */
    @Excel(name = "地区名")
    private String areaName;

    /** 状态：启用/禁用 */
    @Excel(name = "状态")
    private String status;

    /** 排序号 */
    @Excel(name = "排序号")
    private Integer morder;

    /** 下级公司 */
    private List<OrgCompany> children = new ArrayList<>();

    public Long getId()
    {
        return id;
    }

    public void setId(Long id)
    {
        this.id = id;
    }

    public String getCompName()
    {
        return compName;
    }

    public void setCompName(String compName)
    {
        this.compName = compName;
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

    public String getAncestors()
    {
        return ancestors;
    }

    public void setAncestors(String ancestors)
    {
        this.ancestors = ancestors;
    }

    public Integer getGrade()
    {
        return grade;
    }

    public void setGrade(Integer grade)
    {
        this.grade = grade;
    }

    public String getCompanyTypeName()
    {
        return companyTypeName;
    }

    public void setCompanyTypeName(String companyTypeName)
    {
        this.companyTypeName = companyTypeName;
    }

    public String getCompCode()
    {
        return compCode;
    }

    public void setCompCode(String compCode)
    {
        this.compCode = compCode;
    }

    public String getAreaName()
    {
        return areaName;
    }

    public void setAreaName(String areaName)
    {
        this.areaName = areaName;
    }

    public String getStatus()
    {
        return status;
    }

    public void setStatus(String status)
    {
        this.status = status;
    }

    public Integer getMorder()
    {
        return morder;
    }

    public void setMorder(Integer morder)
    {
        this.morder = morder;
    }

    public List<OrgCompany> getChildren()
    {
        return children;
    }

    public void setChildren(List<OrgCompany> children)
    {
        this.children = children;
    }
}
