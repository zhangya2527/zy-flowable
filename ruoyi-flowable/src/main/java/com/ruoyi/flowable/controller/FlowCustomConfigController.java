package com.ruoyi.flowable.controller;

import jakarta.annotation.Resource;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import com.ruoyi.common.annotation.Log;
import com.ruoyi.common.core.controller.BaseController;
import com.ruoyi.common.core.domain.AjaxResult;
import com.ruoyi.common.enums.BusinessType;
import com.ruoyi.flowable.domain.dto.FlowCustomConfigPackageDto;
import com.ruoyi.flowable.domain.dto.FlowCustomConfigSaveDto;
import com.ruoyi.flowable.domain.dto.FlowCustomDirectoryResultDto;
import com.ruoyi.flowable.domain.dto.FlowCustomGenerateResultDto;
import com.ruoyi.flowable.service.FlowCustomCodeGeneratorService;
import com.ruoyi.flowable.service.FlowCustomDirectoryService;
import com.ruoyi.flowable.service.IFlowCustomConfigService;
import io.swagger.annotations.Api;
import io.swagger.annotations.ApiOperation;

/**
 * 流程自定义配置
 *
 * @author ruoyi
 */
@Api(tags = "流程自定义配置")
@RestController
@RequestMapping("/flowable/customConfig")
public class FlowCustomConfigController extends BaseController
{
    @Resource
    private IFlowCustomConfigService flowCustomConfigService;

    @Resource
    private FlowCustomCodeGeneratorService flowCustomCodeGeneratorService;

    @Resource
    private FlowCustomDirectoryService flowCustomDirectoryService;

    @ApiOperation(value = "按末级流程分类加载配置")
    @PreAuthorize("@ss.hasPermi('flowable:category:list')")
    @GetMapping("/category/{categoryId}")
    public AjaxResult getByCategoryId(@PathVariable("categoryId") Long categoryId)
    {
        return success(flowCustomConfigService.getConfigByCategoryId(categoryId));
    }

    @ApiOperation(value = "保存流程自定义配置草稿")
    @PreAuthorize("@ss.hasPermi('flowable:category:edit')")
    @Log(title = "流程自定义配置", businessType = BusinessType.UPDATE)
    @PostMapping
    public AjaxResult save(@RequestBody FlowCustomConfigSaveDto dto)
    {
        return AjaxResult.success("保存成功", flowCustomConfigService.saveConfig(dto));
    }

    @ApiOperation(value = "删除流程自定义配置")
    @PreAuthorize("@ss.hasPermi('flowable:category:remove')")
    @Log(title = "流程自定义配置", businessType = BusinessType.DELETE)
    @DeleteMapping("/{configId}")
    public AjaxResult remove(@PathVariable("configId") Long configId)
    {
        return toAjax(flowCustomConfigService.deleteConfig(configId));
    }

    @ApiOperation(value = "发布流程自定义配置")
    @PreAuthorize("@ss.hasPermi('flowable:category:edit')")
    @Log(title = "流程自定义配置", businessType = BusinessType.UPDATE)
    @PostMapping("/{configId}/publish")
    public AjaxResult publish(@PathVariable("configId") Long configId)
    {
        return AjaxResult.success(flowCustomConfigService.publish(configId));
    }

    @ApiOperation(value = "生成自定义前后台代码")
    @PreAuthorize("@ss.hasPermi('flowable:category:edit')")
    @Log(title = "流程自定义配置", businessType = BusinessType.UPDATE)
    @PostMapping("/{configId}/generate")
    public AjaxResult generate(@PathVariable("configId") Long configId)
    {
        FlowCustomGenerateResultDto result = flowCustomCodeGeneratorService.generate(configId);
        return AjaxResult.success(result.getMessage(), result);
    }

    @ApiOperation(value = "生成自定义文件目录（按流程名与节点参数）")
    @PreAuthorize("@ss.hasPermi('flowable:category:edit')")
    @Log(title = "流程自定义配置", businessType = BusinessType.UPDATE)
    @PostMapping("/{configId}/generateDirs")
    public AjaxResult generateDirs(@PathVariable("configId") Long configId)
    {
        FlowCustomDirectoryResultDto result = flowCustomDirectoryService.generate(configId);
        return AjaxResult.success(result.getMessage(), result);
    }

    @ApiOperation(value = "导出配置包")
    @PreAuthorize("@ss.hasPermi('flowable:category:list')")
    @GetMapping("/{configId}/export")
    public AjaxResult export(@PathVariable("configId") Long configId)
    {
        return success(flowCustomConfigService.exportConfig(configId));
    }

    @ApiOperation(value = "导入配置包")
    @PreAuthorize("@ss.hasPermi('flowable:category:edit')")
    @Log(title = "流程自定义配置", businessType = BusinessType.INSERT)
    @PostMapping("/import")
    public AjaxResult importConfig(@RequestBody FlowCustomConfigPackageDto pkg)
    {
        return AjaxResult.success("导入成功", flowCustomConfigService.importConfig(pkg));
    }

    @ApiOperation(value = "运行时读取已发布配置")
    @GetMapping("/runtime")
    public AjaxResult runtime(@RequestParam("procDefKey") String procDefKey,
                              @RequestParam(value = "nodeKey", required = false) String nodeKey)
    {
        return success(flowCustomConfigService.getRuntime(procDefKey, nodeKey));
    }

    @ApiOperation(value = "查询发布版本")
    @PreAuthorize("@ss.hasPermi('flowable:category:list')")
    @GetMapping("/{configId}/releases")
    public AjaxResult releases(@PathVariable("configId") Long configId)
    {
        return success(flowCustomConfigService.listReleases(configId));
    }

    @ApiOperation(value = "回滚到指定发布版本")
    @PreAuthorize("@ss.hasPermi('flowable:category:edit')")
    @Log(title = "流程自定义配置", businessType = BusinessType.UPDATE)
    @PostMapping("/releases/{releaseId}/rollback")
    public AjaxResult rollback(@PathVariable("releaseId") Long releaseId)
    {
        return toAjax(flowCustomConfigService.rollback(releaseId));
    }
}
