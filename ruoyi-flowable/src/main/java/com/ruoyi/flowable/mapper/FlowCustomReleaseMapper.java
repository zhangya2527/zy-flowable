package com.ruoyi.flowable.mapper;

import java.util.List;
import org.apache.ibatis.annotations.Param;
import com.ruoyi.flowable.domain.FlowCustomRelease;

/**
 * 流程自定义配置发布版本Mapper接口
 *
 * @author ruoyi
 */
public interface FlowCustomReleaseMapper
{
    FlowCustomRelease selectById(Long releaseId);

    FlowCustomRelease selectLatestByConfigId(Long configId);

    FlowCustomRelease selectByConfigIdAndVersion(@Param("configId") Long configId, @Param("version") Integer version);

    List<FlowCustomRelease> selectByConfigId(Long configId);

    int insert(FlowCustomRelease release);

    int updateStatus(@Param("releaseId") Long releaseId, @Param("status") String status,
                     @Param("updateBy") String updateBy);

    int updateGeneratedFiles(@Param("releaseId") Long releaseId, @Param("generatedFiles") String generatedFiles,
                             @Param("updateBy") String updateBy);
}
