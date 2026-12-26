package com.ruoyi.system.domain;

import java.util.ArrayList;
import java.util.List;

/**
 * 组织架构树节点（岗位组配置 / 组织架构展示通用）
 *
 * 层级映射（公司按上下级嵌套，其下按 部门 -> 职位 -> 人员 排列）：
 *   company    <- org_company（按 parent_id 真实嵌套，同级按 morder 排序）
 *   dept       <- org_department（按 company_id 挂到对应公司）
 *   position   <- sys_position（优先 dept_id，其次 company_id）
 *   user       <- sys_position_user JOIN sys_user（按 position_id 挂到职位）
 *
 * 节点字段：
 *   id            节点唯一键，带层级前缀 c_/d_/p_/u_，避免跨层ID冲突
 *   label         展示名称，带 (C)/(D)/(P)/(U) 类型后缀
 *   type          company / dept / position / user
 *   level         节点在树中的真实深度（从 1 开始，顶级公司为 1）
 *   companyId     所属公司ID（org_company.id），四层均有值
 *   deptId        所属部门ID（org_department.id），dept/position/user 有值
 *   positionId    职位ID（sys_position.position_id），position/user 有值
 *   userId        用户ID（sys_user.user_id），仅 user 节点有值
 *   userName      登录账号，仅 user 节点有值
 *   employeeNames 源系统「对应员工」姓名快照（历史辅助信息，非当前绑定关系）
 *   selectable    是否允许勾选，仅 position 节点为 true
 *   disabled      el-tree 勾选禁用标记，与 selectable 相反
 *   children      子节点列表
 *
 * @author ruoyi
 */
public class SysPositionGroupTree
{
    /** 节点唯一键（c_100 / d_103 / p_5 / u_5_1 / unassigned 等） */
    private String id;

    /** 展示名称（带 (C)/(D)/(P)/(U) 后缀） */
    private String label;

    /** 节点类型：company / dept / position / user */
    private String type;

    /** 节点在树中的真实深度（从 1 开始，顶级公司为 1） */
    private Integer level;

    /** 职位ID（仅 position / user 节点有值） */
    private Long positionId;

    /** 部门ID（dept / position / user 节点有值） */
    private Long deptId;

    /** 公司ID（company / dept / position / user 节点有值） */
    private Long companyId;

    /** 用户ID（仅 user 节点有值） */
    private Long userId;

    /** 用户账号（仅 user 节点有值） */
    private String userName;

    /** 源系统对应员工姓名快照（历史辅助信息，非 sys_position_user 绑定） */
    private String employeeNames;

    /** 是否可勾选（仅职位节点为 true） */
    private boolean selectable;

    /** 是否禁用勾选（公司/部门/人员为 true） */
    private boolean disabled;

    /** 子节点 */
    private List<SysPositionGroupTree> children = new ArrayList<>();

    public String getId()
    {
        return id;
    }

    public void setId(String id)
    {
        this.id = id;
    }

    public String getLabel()
    {
        return label;
    }

    public void setLabel(String label)
    {
        this.label = label;
    }

    public String getType()
    {
        return type;
    }

    public void setType(String type)
    {
        this.type = type;
    }

    public Integer getLevel()
    {
        return level;
    }

    public void setLevel(Integer level)
    {
        this.level = level;
    }

    public Long getPositionId()
    {
        return positionId;
    }

    public void setPositionId(Long positionId)
    {
        this.positionId = positionId;
    }

    public Long getDeptId()
    {
        return deptId;
    }

    public void setDeptId(Long deptId)
    {
        this.deptId = deptId;
    }

    public Long getCompanyId()
    {
        return companyId;
    }

    public void setCompanyId(Long companyId)
    {
        this.companyId = companyId;
    }

    public Long getUserId()
    {
        return userId;
    }

    public void setUserId(Long userId)
    {
        this.userId = userId;
    }

    public String getUserName()
    {
        return userName;
    }

    public void setUserName(String userName)
    {
        this.userName = userName;
    }

    public String getEmployeeNames()
    {
        return employeeNames;
    }

    public void setEmployeeNames(String employeeNames)
    {
        this.employeeNames = employeeNames;
    }

    public boolean isSelectable()
    {
        return selectable;
    }

    public void setSelectable(boolean selectable)
    {
        this.selectable = selectable;
    }

    public boolean isDisabled()
    {
        return disabled;
    }

    public void setDisabled(boolean disabled)
    {
        this.disabled = disabled;
    }

    public List<SysPositionGroupTree> getChildren()
    {
        return children;
    }

    public void setChildren(List<SysPositionGroupTree> children)
    {
        this.children = children;
    }
}
