package com.ruoyi.system.service.impl;

import java.util.HashSet;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Set;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import com.ruoyi.common.constant.UserConstants;
import com.ruoyi.common.core.domain.entity.SysUser;
import com.ruoyi.common.exception.ServiceException;
import com.ruoyi.common.utils.StringUtils;
import com.ruoyi.system.domain.SysPosition;
import com.ruoyi.system.domain.SysPositionEmployee;
import com.ruoyi.system.mapper.SysPositionGroupMapper;
import com.ruoyi.system.mapper.SysPositionMapper;
import com.ruoyi.system.mapper.SysUserMapper;
import com.ruoyi.system.service.ISysPositionService;

/**
 * 职位信息 服务层处理
 *
 * @author ruoyi
 */
@Service
public class SysPositionServiceImpl implements ISysPositionService
{
    @Autowired
    private SysPositionMapper positionMapper;

    @Autowired
    private SysUserMapper userMapper;

    @Autowired
    private SysPositionGroupMapper positionGroupMapper;

    @Override
    public List<SysPosition> selectPositionList(SysPosition position)
    {
        return positionMapper.selectPositionList(position);
    }

    @Override
    public List<SysPosition> selectPositionAll()
    {
        return positionMapper.selectPositionAll();
    }

    @Override
    public List<SysPosition> selectConfiguredPositionOptions()
    {
        return positionMapper.selectConfiguredPositionOptions();
    }

    @Override
    public List<SysPosition> selectConfiguredPositionOptions(Long userId)
    {
        if (userId == null)
        {
            return positionMapper.selectConfiguredPositionOptions();
        }
        return positionMapper.selectConfiguredPositionOptionsByUser(userId);
    }

    @Override
    public SysPosition selectPositionById(Long positionId)
    {
        return positionMapper.selectPositionById(positionId);
    }

    @Override
    public boolean checkPositionNameUnique(SysPosition position)
    {
        Long positionId = StringUtils.isNull(position.getPositionId()) ? -1L : position.getPositionId();
        SysPosition info = positionMapper.checkPositionNameUnique(position);
        if (StringUtils.isNotNull(info) && info.getPositionId().longValue() != positionId.longValue())
        {
            return UserConstants.NOT_UNIQUE;
        }
        return UserConstants.UNIQUE;
    }

    @Override
    public int insertPosition(SysPosition position)
    {
        if (StringUtils.isNull(position.getOrderNum()))
        {
            position.setOrderNum(0);
        }
        if (StringUtils.isEmpty(position.getIsVirtual()))
        {
            position.setIsVirtual("0");
        }
        if (StringUtils.isEmpty(position.getStatus()))
        {
            position.setStatus("0");
        }
        if (StringUtils.isNull(position.getParentId()))
        {
            position.setParentId(0L);
        }
        return positionMapper.insertPosition(position);
    }

    @Override
    @Transactional
    public int updatePosition(SysPosition position)
    {
        if (StringUtils.isNotNull(position.getParentId())
                && StringUtils.isNotNull(position.getPositionId())
                && position.getParentId().longValue() == position.getPositionId().longValue())
        {
            throw new RuntimeException("上级职位不能选择自己");
        }
        return positionMapper.updatePosition(position);
    }

    @Override
    @Transactional
    public int deletePositionByIds(Long[] positionIds)
    {
        if (StringUtils.isNull(positionIds) || positionIds.length == 0)
        {
            return 0;
        }
        Long[] occupied = positionMapper.selectPositionIdsWithUsers(positionIds);
        if (StringUtils.isNotNull(occupied) && occupied.length > 0)
        {
            throw new ServiceException("已选中职位中有对应人员存在，请先将其关系删除~!");
        }
        // 清理岗位组中对该职位的配置，避免残留无效关联
        positionGroupMapper.deleteGroupItemsByPositionIds(positionIds);
        positionMapper.clearParentByPositionIds(positionIds);
        for (Long positionId : positionIds)
        {
            positionMapper.deletePositionUserByPositionId(positionId);
        }
        return positionMapper.deletePositionByIds(positionIds);
    }

    @Override
    public List<Long> selectPositionUserIds(Long positionId)
    {
        return positionMapper.selectPositionUserIds(positionId);
    }

    @Override
    public List<SysPositionEmployee> selectEmployeeList(SysPositionEmployee query)
    {
        return positionMapper.selectEmployeeList(query);
    }

    @Override
    @Transactional
    public int savePositionUsers(Long positionId, Long[] userIds)
    {
        if (StringUtils.isNull(positionId))
        {
            throw new RuntimeException("职位ID不能为空");
        }
        SysPosition position = positionMapper.selectPositionById(positionId);
        if (StringUtils.isNull(position))
        {
            throw new RuntimeException("职位不存在或已被删除");
        }
        Set<Long> validIds = new HashSet<>();
        if (StringUtils.isNotNull(userIds) && userIds.length > 0)
        {
            for (Long userId : userIds)
            {
                if (StringUtils.isNotNull(userId))
                {
                    SysUser user = userMapper.selectUserById(userId);
                    if (StringUtils.isNull(user))
                    {
                        throw new RuntimeException("用户ID不存在：" + userId);
                    }
                    validIds.add(userId);
                }
            }
        }
        positionMapper.deletePositionUserByPositionId(positionId);
        Long[] cleanIds = validIds.toArray(new Long[0]);
        if (cleanIds.length > 0)
        {
            positionMapper.insertPositionUsers(positionId, cleanIds);
        }
        return cleanIds.length;
    }

    @Override
    public List<Long> selectPositionIdsByUserId(Long userId)
    {
        return positionMapper.selectPositionIdsByUserId(userId);
    }

    @Override
    @Transactional
    public int saveUserPositions(Long userId, Long[] positionIds)
    {
        if (StringUtils.isNull(userId))
        {
            throw new RuntimeException("用户ID不能为空");
        }
        Set<Long> validIds = new LinkedHashSet<>();
        if (StringUtils.isNotNull(positionIds))
        {
            for (Long positionId : positionIds)
            {
                if (StringUtils.isNotNull(positionId) && positionMapper.selectPositionById(positionId) != null)
                {
                    validIds.add(positionId);
                }
            }
        }
        positionMapper.deletePositionUserByUserId(userId);
        Long[] cleanIds = validIds.toArray(new Long[0]);
        if (cleanIds.length > 0)
        {
            positionMapper.insertUserPositions(userId, cleanIds);
        }
        return cleanIds.length;
    }
}
