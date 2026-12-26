package com.ruoyi.flowable.service;

import java.util.List;
import com.ruoyi.flowable.domain.FlowTodoAuthorization;

/**
 * 代办授权 服务层
 *
 * @author ruoyi
 */
public interface IFlowTodoAuthService
{
    /** 分页查询授权列表（含状态计算） */
    List<FlowTodoAuthorization> selectList(FlowTodoAuthorization query);

    /** 按ID查询 */
    FlowTodoAuthorization selectById(Long authId);

    /** 新增 */
    int insert(FlowTodoAuthorization auth);

    /** 修改 */
    int update(FlowTodoAuthorization auth);

    /** 删除 */
    int deleteById(Long authId);

    /** 修改启用状态 */
    int changeEnabled(Long authId, String enabled);

    /**
     * 判断代理人是否拥有对某授权人、某流程的有效代办授权
     *
     * @param proxyId     代理人用户ID
     * @param authorizerId 授权人用户ID（任务的 assignee）
     * @param procDefKey  流程定义KEY
     * @return 命中的授权记录，未命中返回 null
     */
    FlowTodoAuthorization matchEffective(Long proxyId, Long authorizerId, String procDefKey);

    /**
     * 查询某代理人当前生效的全部授权（用于待办查询扩展）
     */
    List<FlowTodoAuthorization> listEffectiveForProxy(Long proxyId);
}
