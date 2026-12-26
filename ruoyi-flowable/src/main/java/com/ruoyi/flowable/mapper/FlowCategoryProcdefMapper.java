package com.ruoyi.flowable.mapper;

import java.util.List;
import org.apache.ibatis.annotations.Param;
import com.ruoyi.flowable.domain.FlowCategoryProcdef;

/**
 * 流程分类与流程定义关联Mapper
 *
 * @author ruoyi
 */
public interface FlowCategoryProcdefMapper
{
    /**
     * 查询某分类下已关联的流程KEY（按排序号、主键升序）
     *
     * @param categoryId 分类ID
     * @return 关联列表
     */
    List<FlowCategoryProcdef> selectByCategoryId(@Param("categoryId") Long categoryId);

    /**
     * 统计分类与流程KEY的关联是否存在
     *
     * @param categoryId 分类ID
     * @param procDefKey 流程定义KEY
     * @return 关联数量
     */
    int countByCategoryAndKey(@Param("categoryId") Long categoryId, @Param("procDefKey") String procDefKey);

    /**
     * 新增关联
     *
     * @param record 关联记录
     * @return 结果
     */
    int insertProcdef(FlowCategoryProcdef record);

    /**
     * 删除单条关联
     *
     * @param categoryId 分类ID
     * @param procDefKey 流程定义KEY
     * @return 结果
     */
    int deleteByCategoryAndKey(@Param("categoryId") Long categoryId, @Param("procDefKey") String procDefKey);

    /**
     * 分类删除时级联清理关联
     *
     * @param categoryIds 分类ID数组
     * @return 结果
     */
    int deleteByCategoryIds(@Param("categoryIds") Long[] categoryIds);
}
