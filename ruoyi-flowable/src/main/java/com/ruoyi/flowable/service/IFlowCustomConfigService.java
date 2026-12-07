package com.ruoyi.flowable.service;

import java.util.List;
import com.ruoyi.flowable.domain.FlowCustomRelease;
import com.ruoyi.flowable.domain.dto.FlowCustomConfigPackageDto;
import com.ruoyi.flowable.domain.dto.FlowCustomConfigSaveDto;
import com.ruoyi.flowable.domain.dto.FlowCustomRuntimeDto;

/**
 * 流程自定义配置Service接口
 *
 * @author ruoyi
 */
public interface IFlowCustomConfigService
{
    /**
     * 按末级流程分类加载配置（含节点）
     */
    FlowCustomConfigPackageDto getConfigByCategoryId(Long categoryId);

    /**
     * 保存流程与节点配置草稿
     *
     * @return 配置ID
     */
    Long saveConfig(FlowCustomConfigSaveDto dto);

    /**
     * 删除配置（逻辑删除，同时删除节点配置）
     */
    int deleteConfig(Long configId);

    /**
     * 校验并发布配置，生成新版本
     *
     * @return 发布结果说明
     */
    String publish(Long configId);

    /**
     * 导出配置包
     */
    FlowCustomConfigPackageDto exportConfig(Long configId);

    /**
     * 导入配置包，保存为草稿
     *
     * @return 配置ID
     */
    Long importConfig(FlowCustomConfigPackageDto pkg);

    /**
     * 运行时读取已发布配置（只读发布包，草稿不影响线上）
     */
    FlowCustomRuntimeDto getRuntime(String procDefKey, String nodeKey);

    /**
     * 查询发布版本列表
     */
    List<FlowCustomRelease> listReleases(Long configId);

    /**
     * 回滚到指定发布版本
     */
    int rollback(Long releaseId);
}
