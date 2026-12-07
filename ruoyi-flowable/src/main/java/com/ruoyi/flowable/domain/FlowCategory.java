package com.ruoyi.flowable.domain;

import java.util.ArrayList;
import java.util.List;
import com.ruoyi.common.annotation.Excel;
import com.ruoyi.common.core.domain.BaseEntity;

/**
 * 流程分类对象 flow_category
 *
 * @author ruoyi
 */
public class FlowCategory extends BaseEntity
{
    private static final long serialVersionUID = 1L;

    /** 分类ID */
    private Long categoryId;

    /** 上级分类ID，0 为一级分类 */
    private Long parentId;

    /** 分类名称 */
    @Excel(name = "分类名称")
    private String categoryName;

    /** 排序号，同级升序 */
    @Excel(name = "排序号")
    private Integer sortNum;

    /** 分类类型 bxs.model.classType */
    @Excel(name = "分类类型")
    private String classType;

    /** 是否展示：1 是 0 否 */
    @Excel(name = "是否展示", readConverterExp = "1=是,0=否")
    private Integer visible;

    /** 绑定的流程定义KEY，末级分类专用 */
    @Excel(name = "绑定流程定义")
    private String procDefKey;

    /** 祖级列表，逗号分隔 */
    private String ancestors;

    /** 删除标志：0 存在 2 删除 */
    private String delFlag;

    /** 子分类 */
    private List<FlowCategory> children = new ArrayList<>();

    public Long getCategoryId()
    {
        return categoryId;
    }

    public void setCategoryId(Long categoryId)
    {
        this.categoryId = categoryId;
    }

    public Long getParentId()
    {
        return parentId;
    }

    public void setParentId(Long parentId)
    {
        this.parentId = parentId;
    }

    public String getCategoryName()
    {
        return categoryName;
    }

    public void setCategoryName(String categoryName)
    {
        this.categoryName = categoryName;
    }

    public Integer getSortNum()
    {
        return sortNum;
    }

    public void setSortNum(Integer sortNum)
    {
        this.sortNum = sortNum;
    }

    public String getClassType()
    {
        return classType;
    }

    public void setClassType(String classType)
    {
        this.classType = classType;
    }

    public Integer getVisible()
    {
        return visible;
    }

    public void setVisible(Integer visible)
    {
        this.visible = visible;
    }

    public String getProcDefKey()
    {
        return procDefKey;
    }

    public void setProcDefKey(String procDefKey)
    {
        this.procDefKey = procDefKey;
    }

    public String getAncestors()
    {
        return ancestors;
    }

    public void setAncestors(String ancestors)
    {
        this.ancestors = ancestors;
    }

    public String getDelFlag()
    {
        return delFlag;
    }

    public void setDelFlag(String delFlag)
    {
        this.delFlag = delFlag;
    }

    public List<FlowCategory> getChildren()
    {
        return children;
    }

    public void setChildren(List<FlowCategory> children)
    {
        this.children = children;
    }
}
