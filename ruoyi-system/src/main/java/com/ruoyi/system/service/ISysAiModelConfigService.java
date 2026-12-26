package com.ruoyi.system.service;

import java.util.List;
import java.util.Map;
import com.ruoyi.system.domain.SysAiModelConfig;

/**
 * 大模型接口密钥配置 服务层
 *
 * @author ruoyi
 */
public interface ISysAiModelConfigService
{
    /**
     * 查询配置列表（密钥已脱敏）
     */
    public List<SysAiModelConfig> selectAiModelConfigList(SysAiModelConfig config);

    /**
     * 查询配置详情（密钥已脱敏）
     */
    public SysAiModelConfig selectAiModelConfigById(Long configId);

    /**
     * 获取默认启用配置，返回的 apiKey 为解密后的明文，仅供服务端调用大模型使用
     *
     * @return 无可用配置时返回 null
     */
    public SysAiModelConfig selectDefaultConfigForUse();

    /**
     * 获取图片识别用的视觉模型配置（返回的 apiKey 为解密明文）
     * 与默认对话配置相互独立：视觉配置不占用全局默认标记。
     *
     * @return 无可用视觉配置时返回 null
     */
    public SysAiModelConfig selectVisionConfigForUse();

    /**
     * 校验配置名称是否唯一
     */
    public boolean checkConfigNameUnique(SysAiModelConfig config);

    /**
     * 新增配置
     */
    public int insertAiModelConfig(SysAiModelConfig config);

    /**
     * 修改配置（apiKey 留空表示不修改）
     */
    public int updateAiModelConfig(SysAiModelConfig config);

    /**
     * 批量删除配置
     */
    public int deleteAiModelConfigByIds(Long[] configIds);

    /**
     * 修改状态
     */
    public int changeStatus(SysAiModelConfig config);

    /**
     * 测试配置连通性
     */
    public Map<String, Object> testConnection(Long configId);
}
