package com.ruoyi.system.service;

import java.util.List;
import com.ruoyi.system.domain.SysPosition;
import com.ruoyi.system.domain.SysPositionEmployee;

/**
 * 职位信息 服务层
 *
 * @author ruoyi
 */
public interface ISysPositionService
{
    /** 查询职位列表 */
    public List<SysPosition> selectPositionList(SysPosition position);

    /** 查询所有职位（下拉选择） */
    public List<SysPosition> selectPositionAll();

    /** 查询已配置人员的职位（默认职位下拉用） */
    public List<SysPosition> selectConfiguredPositionOptions();

    /** 查询指定用户已配置的职位（默认职位下拉用，仅返回该用户在职位管理中已分配的职位） */
    public List<SysPosition> selectConfiguredPositionOptions(Long userId);

    /** 根据职位ID查询职位 */
    public SysPosition selectPositionById(Long positionId);

    /** 校验职位名是否唯一 */
    public boolean checkPositionNameUnique(SysPosition position);

    /** 新增职位 */
    public int insertPosition(SysPosition position);

    /** 修改职位 */
    public int updatePosition(SysPosition position);

    /** 批量删除职位（同时清理人员关联与下级引用） */
    public int deletePositionByIds(Long[] positionIds);

    /** 查询职位已配置的人员ID */
    public List<Long> selectPositionUserIds(Long positionId);

    /** 查询人员列表分配（员工列表 + 当前职位分配状态） */
    public List<SysPositionEmployee> selectEmployeeList(SysPositionEmployee query);

    /** 保存职位的人员配置 */
    public int savePositionUsers(Long positionId, Long[] userIds);

    /** 查询指定用户已关联的职位ID */
    public List<Long> selectPositionIdsByUserId(Long userId);

    /** 保存用户关联的职位列表（替换原有绑定） */
    public int saveUserPositions(Long userId, Long[] positionIds);
}
