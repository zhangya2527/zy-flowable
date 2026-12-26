package com.ruoyi.system.mapper;

import java.util.List;
import java.util.Map;
import org.apache.ibatis.annotations.Param;
import com.ruoyi.system.domain.SysPosition;
import com.ruoyi.system.domain.SysPositionGroupTree;
import com.ruoyi.system.domain.SysPositionGroup;

/**
 * 岗位组管理 数据层
 *
 * @author ruoyi
 */
public interface SysPositionGroupMapper
{
    /** 按条件查询岗位组列表 */
    public List<SysPositionGroup> selectGroupList(SysPositionGroup group);

    /** 查询全部岗位组 */
    public List<SysPositionGroup> selectGroupAll();

    /** 按ID查询岗位组 */
    public SysPositionGroup selectGroupById(Long groupId);

    /** 校验岗位组名称唯一 */
    public SysPositionGroup checkGroupNameUnique(String groupName);

    /** 新增岗位组 */
    public int insertGroup(SysPositionGroup group);

    /** 修改岗位组 */
    public int updateGroup(SysPositionGroup group);

    /** 批量删除岗位组 */
    public int deleteGroupByIds(Long[] groupIds);

    /** 查询岗位组已配置的职位ID */
    public List<Long> selectGroupPositionIds(Long groupId);

    /** 清空岗位组的职位配置 */
    public int deleteGroupItemsByGroupId(Long groupId);

    /** 批量写入岗位组职位配置 */
    public int insertGroupItems(@Param("groupId") Long groupId, @Param("positionIds") Long[] positionIds);

    /** 删除职位时清理岗位组关联 */
    public int deleteGroupItemsByPositionIds(Long[] positionIds);

    /** 查询组织树用的公司数据（org_company） */
    public List<Map<String, Object>> selectOrgCompanies();

    /** 查询组织树用的部门数据（org_department） */
    public List<Map<String, Object>> selectOrgDepartments();

    /** 查询组织树用的职位数据（sys_position） */
    public List<SysPosition> selectOrgPositions();

    /** 查询职位与人员的绑定关系（sys_position_user JOIN sys_user） */
    public List<SysPositionGroupTree> selectOrgPositionUsers();
}
