package com.ruoyi.flowable.controller;

import java.util.List;
import jakarta.annotation.Resource;
import org.springframework.security.access.prepost.PreAuthorize;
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
import com.ruoyi.common.enums.BusinessType;
import com.ruoyi.flowable.domain.FlowCategory;
import com.ruoyi.flowable.service.IFlowCategoryService;
import io.swagger.annotations.Api;
import io.swagger.annotations.ApiOperation;

/**
 * 流程分类配置
 *
 * @author ruoyi
 */
@Api(tags = "流程分类")
@RestController
@RequestMapping("/flowable/category")
public class FlowCategoryController extends BaseController
{
    @Resource
    private IFlowCategoryService flowCategoryService;

    /**
     * 查询流程分类树（不分页，按排序号升序）
     */
    @ApiOperation(value = "查询流程分类树")
    @PreAuthorize("@ss.hasPermi('flowable:category:list')")
    @GetMapping("/list")
    public AjaxResult list(FlowCategory flowCategory)
    {
        List<FlowCategory> tree = flowCategoryService.selectFlowCategoryTree(flowCategory);
        return success(tree);
    }

    /**
     * 获取流程分类详细信息
     */
    @ApiOperation(value = "获取流程分类详情")
    @PreAuthorize("@ss.hasPermi('flowable:category:query')")
    @GetMapping(value = "/{categoryId}")
    public AjaxResult getInfo(@PathVariable("categoryId") Long categoryId)
    {
        return success(flowCategoryService.selectFlowCategoryById(categoryId));
    }

    /**
     * 新增流程分类
     */
    @ApiOperation(value = "新增流程分类")
    @PreAuthorize("@ss.hasPermi('flowable:category:add')")
    @Log(title = "流程分类", businessType = BusinessType.INSERT)
    @PostMapping
    public AjaxResult add(@RequestBody FlowCategory flowCategory)
    {
        flowCategoryService.insertFlowCategory(flowCategory);
        return AjaxResult.success("新增成功", flowCategory.getCategoryId());
    }

    /**
     * 修改流程分类
     */
    @ApiOperation(value = "修改流程分类")
    @PreAuthorize("@ss.hasPermi('flowable:category:edit')")
    @Log(title = "流程分类", businessType = BusinessType.UPDATE)
    @PutMapping
    public AjaxResult edit(@RequestBody FlowCategory flowCategory)
    {
        return toAjax(flowCategoryService.updateFlowCategory(flowCategory));
    }

    /**
     * 修改展示状态
     */
    @ApiOperation(value = "修改分类展示状态")
    @PreAuthorize("@ss.hasPermi('flowable:category:edit')")
    @Log(title = "流程分类", businessType = BusinessType.UPDATE)
    @PutMapping("/visible")
    public AjaxResult changeVisible(@RequestBody FlowCategory flowCategory)
    {
        return toAjax(flowCategoryService.changeVisible(flowCategory.getCategoryId(), flowCategory.getVisible()));
    }

    /**
     * 可绑定的流程定义选项
     */
    @ApiOperation(value = "可绑定的流程定义选项")
    @PreAuthorize("@ss.hasPermi('flowable:category:list')")
    @GetMapping("/definitionOptions")
    public AjaxResult definitionOptions()
    {
        return AjaxResult.success(flowCategoryService.listProcDefinitionOptions());
    }

    /**
     * 给末级分类绑定流程定义（procDefKey 为空表示解绑）
     */
    @ApiOperation(value = "绑定流程定义")
    @PreAuthorize("@ss.hasPermi('flowable:category:edit')")
    @Log(title = "流程分类", businessType = BusinessType.UPDATE)
    @PutMapping("/bind")
    public AjaxResult bind(@RequestBody FlowCategory flowCategory)
    {
        return toAjax(flowCategoryService.bindProcDef(flowCategory.getCategoryId(), flowCategory.getProcDefKey()));
    }

    /**
     * 查询分类下已关联的流程列表
     */
    @ApiOperation(value = "查询分类已关联流程")
    @PreAuthorize("@ss.hasPermi('flowable:category:list')")
    @GetMapping("/{categoryId}/procDefs")
    public AjaxResult listProcDefs(@PathVariable("categoryId") Long categoryId)
    {
        return AjaxResult.success(flowCategoryService.listCategoryProcDefs(categoryId));
    }

    /**
     * 给分类绑定流程（支持一分类多流程）
     */
    @ApiOperation(value = "绑定分类流程")
    @PreAuthorize("@ss.hasPermi('flowable:category:edit')")
    @Log(title = "流程分类", businessType = BusinessType.INSERT)
    @PostMapping("/{categoryId}/procDefs")
    public AjaxResult bindProcDef(@PathVariable("categoryId") Long categoryId, @RequestBody FlowCategory flowCategory)
    {
        return toAjax(flowCategoryService.bindCategoryProcDef(categoryId, flowCategory.getProcDefKey()));
    }

    /**
     * 解除分类与流程的绑定
     */
    @ApiOperation(value = "解绑分类流程")
    @PreAuthorize("@ss.hasPermi('flowable:category:edit')")
    @Log(title = "流程分类", businessType = BusinessType.DELETE)
    @DeleteMapping("/{categoryId}/procDefs/{procDefKey}")
    public AjaxResult unbindProcDef(@PathVariable("categoryId") Long categoryId, @PathVariable("procDefKey") String procDefKey)
    {
        return toAjax(flowCategoryService.unbindCategoryProcDef(categoryId, procDefKey));
    }

    /**
     * 删除流程分类（级联删除下级）
     */
    @ApiOperation(value = "删除流程分类")
    @PreAuthorize("@ss.hasPermi('flowable:category:remove')")
    @Log(title = "流程分类", businessType = BusinessType.DELETE)
    @DeleteMapping("/{categoryId}")
    public AjaxResult remove(@PathVariable("categoryId") Long categoryId)
    {
        return toAjax(flowCategoryService.deleteFlowCategoryById(categoryId));
    }
}
