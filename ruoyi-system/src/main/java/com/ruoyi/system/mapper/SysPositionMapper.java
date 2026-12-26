package com.ruoyi.system.mapper;

import java.util.List;
import org.apache.ibatis.annotations.Param;
import com.ruoyi.system.domain.SysPosition;
import com.ruoyi.system.domain.SysPositionEmployee;
import com.ruoyi.system.domain.SysPositionGroupTree;

/**
 * 职位信息 数据层
 *
 * @author ruoyi
 */
public interface SysPositionMapper
{
    /** 查询职位列表（含上级职位、部门、公司、对应员工） */
    public List<SysPosition> selectPositionList(SysPosition position);

    /** 查询所有职位（下拉选择） */
    public List<SysPosition> selectPositionAll();

    /** 查询已配置人员的职位（默认职位下拉用） */
    public List<SysPosition> selectConfiguredPositionOptions();

    /** 查询指定用户已配置的职位（默认职位下拉用） */
    public List<SysPosition> selectConfiguredPositionOptionsByUser(@Param("userId") Long userId);

    /** 根据职位ID查询职位信息 */
    public SysPosition selectPositionById(Long positionId);

    /** 校验职位名是否唯一 */
    public SysPosition checkPositionNameUnique(SysPosition position);

    /** 新增职位 */
    public int insertPosition(SysPosition position);

    /** 修改职位 */
    public int updatePosition(SysPosition position);

    /** 删除单个职位 */
    public int deletePositionById(Long positionId);

    /** 批量删除职位 */
    public int deletePositionByIds(Long[] positionIds);

    /** 将指定职位的下级职位的上级清空 */
    public int clearParentByPositionIds(Long[] positionIds);

    /** 查询已配置人员的职位ID（用于删除前校验） */
    public Long[] selectPositionIdsWithUsers(Long[] positionIds);

    /** 查询职位已配置的人员ID */
    public List<Long> selectPositionUserIds(Long positionId);

    /** 查询人员列表分配（员工列表 + 当前职位分配状态） */
    public List<SysPositionEmployee> selectEmployeeList(SysPositionEmployee query);

    /** 查询全部职位与人员绑定（用户管理组织树筛选映射用） */
    public List<SysPositionGroupTree> selectAllPositionUserBind();

    /** 删除职位下的人员关联 */
    public int deletePositionUserByPositionId(Long positionId);

    /** 批量新增职位与人员关联 */
    public int insertPositionUsers(@Param("positionId") Long positionId, @Param("userIds") Long[] userIds);

    /** 查询指定用户已关联的职位ID */
    public List<Long> selectPositionIdsByUserId(Long userId);

    /** 删除指定用户的全部职位关联 */
    public int deletePositionUserByUserId(Long userId);

    /** 批量新增用户与职位关联 */
    public int insertUserPositions(@Param("userId") Long userId, @Param("positionIds") Long[] positionIds);
}
