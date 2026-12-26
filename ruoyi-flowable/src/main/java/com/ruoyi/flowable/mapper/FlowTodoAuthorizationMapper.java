package com.ruoyi.flowable.mapper;

import java.util.Date;
import java.util.List;
import java.util.Set;
import org.apache.ibatis.annotations.Param;
import com.ruoyi.flowable.domain.FlowTodoAuthorization;

/**
 * 代办授权 数据层
 *
 * @author ruoyi
 */
public interface FlowTodoAuthorizationMapper
{
    /**
     * 分页查询授权列表
     */
    List<FlowTodoAuthorization> selectList(FlowTodoAuthorization query);

    /**
     * 按ID查询
     */
    FlowTodoAuthorization selectById(Long authId);

    /**
     * 新增
     */
    int insert(FlowTodoAuthorization auth);

    /**
     * 修改
     */
    int update(FlowTodoAuthorization auth);

    /**
     * 逻辑删除
     */
    int deleteById(@Param("authId") Long authId, @Param("updateBy") String updateBy);

    /**
     * 查询某代理人在指定时刻生效的授权（用于待办查询与办理放行）
     * 条件：enabled=1、del_flag=0、proxy_id=代理人、start_time<=now、end_time>=now
     */
    List<FlowTodoAuthorization> selectEffectiveByProxy(@Param("proxyId") Long proxyId, @Param("now") Date now);

    /**
     * 查询某代理人的全部授权（不过时间，用于详情展示等）
     */
    List<FlowTodoAuthorization> selectByProxy(Long proxyId);

    /**
     * 校验同一 授权人+代理人+流程 是否存在重叠的有效期授权（新增/编辑时防重复）
     */
    int countOverlap(@Param("authorizerId") Long authorizerId,
                     @Param("proxyId") Long proxyId,
                     @Param("procDefKeys") Set<String> procDefKeys,
                     @Param("startTime") Date startTime,
                     @Param("endTime") Date endTime,
                     @Param("excludeAuthId") Long excludeAuthId);
}
