package com.ruoyi.system.service;

import java.util.List;
import com.ruoyi.system.domain.SysPositionGroup;
import com.ruoyi.system.domain.SysPositionGroupTree;

/**
 * 岗位组管理 服务层
 *
 * @author ruoyi
 */
public interface ISysPositionGroupService
{
    /** 查询岗位组列表 */
    public List<SysPositionGroup> selectGroupList(SysPositionGroup group);

    /** 查询全部岗位组 */
    public List<SysPositionGroup> selectGroupAll();

    /** 按ID查询岗位组 */
    public SysPositionGroup selectGroupById(Long groupId);

    /** 校验岗位组名称是否唯一 */
    public boolean checkGroupNameUnique(SysPositionGroup group);

    /** 新增岗位组 */
    public int insertGroup(SysPositionGroup group);

    /** 修改岗位组 */
    public int updateGroup(SysPositionGroup group);

    /** 批量删除岗位组（同时清理组内职位配置） */
    public int deleteGroupByIds(Long[] groupIds);

    /** 查询岗位组已配置的职位ID */
    public List<Long> selectGroupPositionIds(Long groupId);

    /** 保存岗位组职位配置 */
    public int saveGroupPositions(Long groupId, Long[] positionIds);

    /** 查询组织树（公司 C -> 部门 D -> 职位 P） */
    public List<SysPositionGroupTree> selectOrgTree();
}
