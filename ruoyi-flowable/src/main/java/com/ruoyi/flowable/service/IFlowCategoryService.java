package com.ruoyi.flowable.service;

import java.util.List;
import com.ruoyi.flowable.domain.FlowCategory;
import com.ruoyi.flowable.domain.dto.FlowProcOptionDto;

/**
 * 流程分类Service接口
 *
 * @author ruoyi
 */
public interface IFlowCategoryService
{
    /**
     * 查询流程分类树
     *
     * @param flowCategory 查询条件（名称模糊、展示状态）
     * @return 分类树
     */
    List<FlowCategory> selectFlowCategoryTree(FlowCategory flowCategory);

    /**
     * 查询流程分类详情
     *
     * @param categoryId 分类ID
     * @return 流程分类
     */
    FlowCategory selectFlowCategoryById(Long categoryId);

    /**
     * 新增流程分类
     *
     * @param flowCategory 流程分类
     * @return 结果
     */
    int insertFlowCategory(FlowCategory flowCategory);

    /**
     * 修改流程分类（支持调整上级，自动维护下级祖级列表）
     *
     * @param flowCategory 流程分类
     * @return 结果
     */
    int updateFlowCategory(FlowCategory flowCategory);

    /**
     * 删除流程分类（级联删除下级）
     *
     * @param categoryId 分类ID
     * @return 结果
     */
    int deleteFlowCategoryById(Long categoryId);

    /**
     * 修改展示状态
     *
     * @param categoryId 分类ID
     * @param visible 是否展示：1 是 0 否
     * @return 结果
     */
    int changeVisible(Long categoryId, Integer visible);

    /**
     * 获取可绑定的流程定义选项（每个KEY取最新版本）
     *
     * @return 流程定义选项
     */
    List<FlowProcOptionDto> listProcDefinitionOptions();

    /**
     * 给末级分类绑定流程定义（procDefKey 为空表示解绑）
     *
     * @param categoryId 分类ID
     * @param procDefKey 流程定义KEY
     * @return 结果
     */
    int bindProcDef(Long categoryId, String procDefKey);

    /**
     * 查询分类下已关联的流程列表（每个KEY取最新版本，含名称、版本、状态）
     *
     * @param categoryId 分类ID
     * @return 已关联流程
     */
    List<FlowProcOptionDto> listCategoryProcDefs(Long categoryId);

    /**
     * 给分类绑定流程定义（支持多流程，自动同步主流程字段）
     *
     * @param categoryId 分类ID
     * @param procDefKey 流程定义KEY
     * @return 结果
     */
    int bindCategoryProcDef(Long categoryId, String procDefKey);

    /**
     * 解除分类与流程定义的绑定
     *
     * @param categoryId 分类ID
     * @param procDefKey 流程定义KEY
     * @return 结果
     */
    int unbindCategoryProcDef(Long categoryId, String procDefKey);

    /**
     * 校验同级分类名称是否唯一
     *
     * @param flowCategory 流程分类
     * @return true 唯一
     */
    boolean checkNameUnique(FlowCategory flowCategory);
}
