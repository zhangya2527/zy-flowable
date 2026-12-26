package com.ruoyi.system.mapper;

import java.util.List;
import org.apache.ibatis.annotations.Param;
import com.ruoyi.system.domain.SysAiModelConfig;

/**
 * 大模型接口密钥配置 数据层
 *
 * @author ruoyi
 */
public interface SysAiModelConfigMapper
{
    /**
     * 查询配置列表
     */
    public List<SysAiModelConfig> selectAiModelConfigList(SysAiModelConfig config);

    /**
     * 根据主键查询配置（含密文）
     */
    public SysAiModelConfig selectAiModelConfigById(Long configId);

    /**
     * 查询默认且启用的配置
     */
    public SysAiModelConfig selectDefaultConfig();

    /**
     * 查询最近更新的一条启用视觉模型（图片识别专用，不依赖全局默认标记）
     */
    public SysAiModelConfig selectVisionConfig();

    /**
     * 查询最近更新的一条启用配置，用于兜底默认
     */
    public SysAiModelConfig selectLatestEnabled();

    /**
     * 统计启用中的配置数量
     */
    public int countEnabled();

    /**
     * 清除默认标记
     *
     * @param excludeId 需要保留的记录主键，可为空
     */
    public int clearDefault(@Param("excludeId") Long excludeId);

    /**
     * 按名称查询（唯一性校验）
     */
    public SysAiModelConfig checkConfigNameUnique(String configName);

    /**
     * 新增配置
     */
    public int insertAiModelConfig(SysAiModelConfig config);

    /**
     * 修改配置（apiKey 为空时不更新该列）
     */
    public int updateAiModelConfig(SysAiModelConfig config);

    /**
     * 批量删除配置
     */
    public int deleteAiModelConfigByIds(Long[] configIds);
}
