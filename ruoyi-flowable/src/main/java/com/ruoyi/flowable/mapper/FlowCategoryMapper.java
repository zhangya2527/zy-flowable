package com.ruoyi.flowable.mapper;

import java.util.List;
import org.apache.ibatis.annotations.Param;
import com.ruoyi.flowable.domain.FlowCategory;

/**
 * 流程分类Mapper接口
 *
 * @author ruoyi
 */
public interface FlowCategoryMapper
{
    /**
     * 查询流程分类列表（不包含已删除）
     *
     * @param flowCategory 查询条件
     * @return 流程分类集合
     */
    List<FlowCategory> selectFlowCategoryList(FlowCategory flowCategory);

    /**
     * 查询流程分类
     *
     * @param categoryId 分类ID
     * @return 流程分类
     */
    FlowCategory selectFlowCategoryById(Long categoryId);

    /**
     * 查询直接子分类
     *
     * @param parentId 上级分类ID
     * @return 子分类集合
     */
    List<FlowCategory> selectChildrenByParentId(Long parentId);

    /**
     * 查询所有下级分类（按祖级列表匹配）
     *
     * @param categoryId 分类ID
     * @return 下级分类集合
     */
    List<FlowCategory> selectDescendants(Long categoryId);

    /**
     * 校验同级分类名称是否唯一
     *
     * @param parentId 上级分类ID
     * @param categoryName 分类名称
     * @param excludeId 需要排除的分类ID（修改时传自身）
     * @return 已存在的数量
     */
    int checkNameUnique(@Param("parentId") Long parentId, @Param("categoryName") String categoryName,
                        @Param("excludeId") Long excludeId);

    /**
     * 新增流程分类
     *
     * @param flowCategory 流程分类
     * @return 结果
     */
    int insertFlowCategory(FlowCategory flowCategory);

    /**
     * 修改流程分类
     *
     * @param flowCategory 流程分类
     * @return 结果
     */
    int updateFlowCategory(FlowCategory flowCategory);

    /**
     * 仅更新祖级列表（移动分类时同步下级）
     *
     * @param categoryId 分类ID
     * @param ancestors 新祖级列表
     * @param updateBy 更新者
     * @return 结果
     */
    int updateAncestors(@Param("categoryId") Long categoryId, @Param("ancestors") String ancestors,
                        @Param("updateBy") String updateBy);

    /**
     * 仅更新绑定的流程定义KEY（传 null 表示解绑）
     *
     * @param categoryId 分类ID
     * @param procDefKey 流程定义KEY
     * @param updateBy 更新者
     * @return 结果
     */
    int updateProcDefKey(@Param("categoryId") Long categoryId, @Param("procDefKey") String procDefKey,
                         @Param("updateBy") String updateBy);

    /**
     * 修改展示状态
     *
     * @param categoryId 分类ID
     * @param visible 是否展示：1 是 0 否
     * @param updateBy 更新者
     * @return 结果
     */
    int updateVisible(@Param("categoryId") Long categoryId, @Param("visible") Integer visible,
                      @Param("updateBy") String updateBy);

    /**
     * 批量逻辑删除流程分类
     *
     * @param categoryIds 需要删除的分类ID集合
     * @param updateBy 操作人
     * @return 结果
     */
    int deleteFlowCategoryByIds(@Param("categoryIds") Long[] categoryIds, @Param("updateBy") String updateBy);
}
