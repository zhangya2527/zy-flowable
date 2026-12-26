package com.ruoyi.flowable.mapper;

import java.util.List;
import org.apache.ibatis.annotations.Param;
import com.ruoyi.flowable.domain.FlowCustomNodeConfig;

/**
 * 节点自定义配置Mapper接口
 *
 * @author ruoyi
 */
public interface FlowCustomNodeConfigMapper
{
    FlowCustomNodeConfig selectById(Long nodeConfigId);

    List<FlowCustomNodeConfig> selectByConfigId(Long configId);

    FlowCustomNodeConfig selectByConfigIdAndNodeKey(@Param("configId") Long configId, @Param("nodeKey") String nodeKey);

    FlowCustomNodeConfig selectPublishedByProcDefKeyAndNodeKey(@Param("procDefKey") String procDefKey,
                                                              @Param("nodeKey") String nodeKey);

    /** 读取运行时生效的节点配置：优先已发布版本，其次最近一次保存的配置 */
    FlowCustomNodeConfig selectEffectiveByProcDefKeyAndNodeKey(@Param("procDefKey") String procDefKey,
                                                               @Param("nodeKey") String nodeKey);

    int checkAliasUnique(@Param("configId") Long configId, @Param("alias") String alias,
                         @Param("excludeId") Long excludeId);

    int insert(FlowCustomNodeConfig node);

    int update(FlowCustomNodeConfig node);

    int updateStatus(@Param("configId") Long configId, @Param("status") String status,
                     @Param("updateBy") String updateBy);

    int deleteByConfigId(@Param("configId") Long configId, @Param("updateBy") String updateBy);

    int deleteById(@Param("nodeConfigId") Long nodeConfigId, @Param("updateBy") String updateBy);
}
