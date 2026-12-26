package com.ruoyi.flowable.service.impl;

import java.util.Arrays;
import java.util.Date;
import java.util.HashSet;
import java.util.List;
import java.util.Set;
import jakarta.annotation.Resource;
import org.springframework.stereotype.Service;
import com.ruoyi.common.core.domain.AjaxResult;
import com.ruoyi.common.exception.CustomException;
import com.ruoyi.common.utils.DateUtils;
import com.ruoyi.common.utils.SecurityUtils;
import com.ruoyi.common.utils.StringUtils;
import com.ruoyi.flowable.domain.FlowTodoAuthorization;
import com.ruoyi.flowable.mapper.FlowTodoAuthorizationMapper;
import com.ruoyi.flowable.service.IFlowTodoAuthService;

/**
 * 代办授权 服务层实现
 *
 * @author ruoyi
 */
@Service
public class FlowTodoAuthServiceImpl implements IFlowTodoAuthService
{
    @Resource
    private FlowTodoAuthorizationMapper mapper;

    @Override
    public List<FlowTodoAuthorization> selectList(FlowTodoAuthorization query)
    {
        List<FlowTodoAuthorization> list = mapper.selectList(query);
        Date now = new Date();
        for (FlowTodoAuthorization auth : list)
        {
            applyStatus(auth, now);
        }
        return list;
    }

    @Override
    public FlowTodoAuthorization selectById(Long authId)
    {
        FlowTodoAuthorization auth = mapper.selectById(authId);
        if (auth != null)
        {
            applyStatus(auth, new Date());
        }
        return auth;
    }

    /** 计算状态：DISABLED > EXPIRED > PENDING > VALID */
    private void applyStatus(FlowTodoAuthorization auth, Date now)
    {
        if (!"1".equals(auth.getEnabled()))
        {
            auth.setStatus("DISABLED");
            auth.setStatusText("已停用");
            return;
        }
        if (auth.getEndTime() != null && now.after(auth.getEndTime()))
        {
            auth.setStatus("EXPIRED");
            auth.setStatusText("已过期");
            return;
        }
        if (auth.getStartTime() != null && now.before(auth.getStartTime()))
        {
            auth.setStatus("PENDING");
            auth.setStatusText("未生效");
            return;
        }
        auth.setStatus("VALID");
        auth.setStatusText("生效中");
    }

    @Override
    public int insert(FlowTodoAuthorization auth)
    {
        validate(auth, null);
        String username = SecurityUtils.getUsername();
        auth.setCreateBy(username);
        auth.setCreateTime(DateUtils.getNowDate());
        auth.setEnabled(StringUtils.defaultIfBlank(auth.getEnabled(), "1"));
        fillNames(auth);
        return mapper.insert(auth);
    }

    @Override
    public int update(FlowTodoAuthorization auth)
    {
        if (auth.getAuthId() == null)
        {
            throw new CustomException("授权ID不能为空");
        }
        validate(auth, auth.getAuthId());
        String username = SecurityUtils.getUsername();
        auth.setUpdateBy(username);
        auth.setUpdateTime(DateUtils.getNowDate());
        fillNames(auth);
        return mapper.update(auth);
    }

    /** 补充授权人/代理人名称、流程名称（若前端未传） */
    private void fillNames(FlowTodoAuthorization auth)
    {
        // 前端一般会带上名称；此处仅对流程名称做兜底清洗，避免超长
        if (auth.getProcDefNames() != null && auth.getProcDefNames().length() > 1000)
        {
            auth.setProcDefNames(auth.getProcDefNames().substring(0, 1000));
        }
    }

    /** 校验：必填项、时间区间、流程KEY、重叠 */
    private void validate(FlowTodoAuthorization auth, Long excludeAuthId)
    {
        if (auth.getAuthorizerId() == null)
        {
            throw new CustomException("请选择授权人");
        }
        if (auth.getProxyId() == null)
        {
            throw new CustomException("请选择代理人");
        }
        if (auth.getAuthorizerId().equals(auth.getProxyId()))
        {
            throw new CustomException("授权人与代理人不能是同一人");
        }
        if (StringUtils.isBlank(auth.getProcDefKeys()))
        {
            throw new CustomException("请至少选择一个授权流程");
        }
        if (auth.getStartTime() == null || auth.getEndTime() == null)
        {
            throw new CustomException("请选择生效时间范围");
        }
        if (auth.getStartTime().after(auth.getEndTime()))
        {
            throw new CustomException("开始时间不能晚于结束时间");
        }
        Set<String> keys = parseKeys(auth.getProcDefKeys());
        if (keys.isEmpty())
        {
            throw new CustomException("授权流程不能为空");
        }
        int overlap = mapper.countOverlap(auth.getAuthorizerId(), auth.getProxyId(), keys,
                auth.getStartTime(), auth.getEndTime(), excludeAuthId);
        if (overlap > 0)
        {
            throw new CustomException("该授权人与代理人在此时间范围内已存在相同流程的授权，请勿重复添加");
        }
    }

    @Override
    public int deleteById(Long authId)
    {
        return mapper.deleteById(authId, SecurityUtils.getUsername());
    }

    @Override
    public int changeEnabled(Long authId, String enabled)
    {
        FlowTodoAuthorization auth = new FlowTodoAuthorization();
        auth.setAuthId(authId);
        auth.setEnabled(enabled);
        auth.setUpdateBy(SecurityUtils.getUsername());
        auth.setUpdateTime(DateUtils.getNowDate());
        return mapper.update(auth);
    }

    @Override
    public FlowTodoAuthorization matchEffective(Long proxyId, Long authorizerId, String procDefKey)
    {
        if (proxyId == null || authorizerId == null || StringUtils.isBlank(procDefKey))
        {
            return null;
        }
        List<FlowTodoAuthorization> list = listEffectiveForProxy(proxyId);
        for (FlowTodoAuthorization auth : list)
        {
            if (!authorizerId.equals(auth.getAuthorizerId()))
            {
                continue;
            }
            if (parseKeys(auth.getProcDefKeys()).contains(procDefKey))
            {
                return auth;
            }
        }
        return null;
    }

    @Override
    public List<FlowTodoAuthorization> listEffectiveForProxy(Long proxyId)
    {
        if (proxyId == null)
        {
            return java.util.Collections.emptyList();
        }
        return mapper.selectEffectiveByProxy(proxyId, new Date());
    }

    /** 解析逗号分隔的流程KEY */
    public static Set<String> parseKeys(String procDefKeys)
    {
        Set<String> set = new HashSet<>();
        if (StringUtils.isBlank(procDefKeys))
        {
            return set;
        }
        Arrays.stream(procDefKeys.split(","))
                .map(String::trim)
                .filter(StringUtils::isNotBlank)
                .forEach(set::add);
        return set;
    }
}
