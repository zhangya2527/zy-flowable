package com.ruoyi.web.controller.system;

import java.util.List;
import java.util.Map;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import com.ruoyi.common.annotation.Log;
import com.ruoyi.common.core.controller.BaseController;
import com.ruoyi.common.core.domain.AjaxResult;
import com.ruoyi.common.core.page.TableDataInfo;
import com.ruoyi.common.enums.BusinessType;
import com.ruoyi.system.domain.SysAiModelConfig;
import com.ruoyi.system.service.ISysAiModelConfigService;

/**
 * 大模型接口密钥配置
 *
 * <p>密钥属于敏感信息：列表/详情接口只返回脱敏值，操作日志也排除 apiKey 字段。</p>
 *
 * @author ruoyi
 */
@RestController
@RequestMapping("/system/aiModel")
public class SysAiModelConfigController extends BaseController
{
    @Autowired
    private ISysAiModelConfigService aiModelConfigService;

    /**
     * 查询配置列表
     */
    @PreAuthorize("@ss.hasPermi('system:aiModel:list')")
    @GetMapping("/list")
    public TableDataInfo list(SysAiModelConfig config)
    {
        startPage();
        List<SysAiModelConfig> list = aiModelConfigService.selectAiModelConfigList(config);
        return getDataTable(list);
    }

    /**
     * 获取配置详情（密钥脱敏）
     */
    @PreAuthorize("@ss.hasPermi('system:aiModel:query')")
    @GetMapping("/{configId}")
    public AjaxResult getInfo(@PathVariable Long configId)
    {
        return success(aiModelConfigService.selectAiModelConfigById(configId));
    }

    /**
     * 新增配置
     */
    @PreAuthorize("@ss.hasPermi('system:aiModel:add')")
    @Log(title = "大模型配置", businessType = BusinessType.INSERT, excludeParamNames = { "apiKey" })
    @PostMapping
    public AjaxResult add(@Validated @RequestBody SysAiModelConfig config)
    {
        config.setCreateBy(getUsername());
        return toAjax(aiModelConfigService.insertAiModelConfig(config));
    }

    /**
     * 修改配置（apiKey 留空表示不修改）
     */
    @PreAuthorize("@ss.hasPermi('system:aiModel:edit')")
    @Log(title = "大模型配置", businessType = BusinessType.UPDATE, excludeParamNames = { "apiKey" })
    @PutMapping
    public AjaxResult edit(@Validated @RequestBody SysAiModelConfig config)
    {
        config.setUpdateBy(getUsername());
        return toAjax(aiModelConfigService.updateAiModelConfig(config));
    }

    /**
     * 修改状态
     */
    @PreAuthorize("@ss.hasPermi('system:aiModel:edit')")
    @Log(title = "大模型配置", businessType = BusinessType.UPDATE, excludeParamNames = { "apiKey" })
    @PutMapping("/changeStatus")
    public AjaxResult changeStatus(@RequestBody SysAiModelConfig config)
    {
        config.setUpdateBy(getUsername());
        return toAjax(aiModelConfigService.changeStatus(config));
    }

    /**
     * 删除配置
     */
    @PreAuthorize("@ss.hasPermi('system:aiModel:remove')")
    @Log(title = "大模型配置", businessType = BusinessType.DELETE, excludeParamNames = { "apiKey" })
    @DeleteMapping("/{configIds}")
    public AjaxResult remove(@PathVariable Long[] configIds)
    {
        return toAjax(aiModelConfigService.deleteAiModelConfigByIds(configIds));
    }

    /**
     * 测试配置连通性
     */
    @PreAuthorize("@ss.hasPermi('system:aiModel:edit')")
    @Log(title = "大模型配置", businessType = BusinessType.OTHER, excludeParamNames = { "apiKey" })
    @PostMapping("/test/{configId}")
    public AjaxResult test(@PathVariable Long configId)
    {
        Map<String, Object> result = aiModelConfigService.testConnection(configId);
        AjaxResult ajax = AjaxResult.success(result);
        ajax.put("msg", result.get("message"));
        return ajax;
    }
}
