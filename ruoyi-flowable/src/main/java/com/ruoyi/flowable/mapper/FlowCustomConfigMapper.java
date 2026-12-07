package com.ruoyi.flowable.mapper;

import org.apache.ibatis.annotations.Param;
import com.ruoyi.flowable.domain.FlowCustomConfig;

/**
 * 流程自定义配置Mapper接口
 *
 * @author ruoyi
 */
public interface FlowCustomConfigMapper
{
    FlowCustomConfig selectByConfigId(Long configId);

    FlowCustomConfig selectByCategoryId(Long categoryId);

    FlowCustomConfig selectPublishedByProcDefKey(String procDefKey);

    int insert(FlowCustomConfig config);

    int update(FlowCustomConfig config);

    int deleteById(@Param("configId") Long configId, @Param("updateBy") String updateBy);

    int updatePublishedVersion(@Param("configId") Long configId, @Param("version") Integer version,
                               @Param("status") String status, @Param("updateBy") String updateBy);
}
