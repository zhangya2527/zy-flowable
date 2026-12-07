package com.ruoyi.flowable.service.impl;

import java.util.ArrayList;
import java.util.Comparator;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Objects;
import java.util.Set;
import java.util.stream.Collectors;
import jakarta.annotation.Resource;
import org.flowable.engine.RepositoryService;
import org.flowable.engine.repository.ProcessDefinition;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import com.ruoyi.common.exception.ServiceException;
import com.ruoyi.common.utils.DateUtils;
import com.ruoyi.common.utils.SecurityUtils;
import com.ruoyi.common.utils.StringUtils;
import com.ruoyi.flowable.domain.FlowCategory;
import com.ruoyi.flowable.domain.dto.FlowProcOptionDto;
import com.ruoyi.flowable.mapper.FlowCategoryMapper;
import com.ruoyi.flowable.service.IFlowCategoryService;

/**
 * 流程分类Service业务层处理
 *
 * @author ruoyi
 */
@Service
public class FlowCategoryServiceImpl implements IFlowCategoryService
{
    /** 一级分类的上级ID */
    private static final Long ROOT_PARENT_ID = 0L;

    @Resource
    private FlowCategoryMapper flowCategoryMapper;

    /** 读取已部署的流程定义，用于分类绑定流程时的校验与下拉选项 */
    @Resource
    private RepositoryService repositoryService;

    @Override
    public List<FlowCategory> selectFlowCategoryTree(FlowCategory flowCategory)
    {
        FlowCategory condition = new FlowCategory();
        condition.setVisible(flowCategory.getVisible());
        List<FlowCategory> all = flowCategoryMapper.selectFlowCategoryList(condition);
        String keyword = StringUtils.trim(flowCategory.getCategoryName());
        if (StringUtils.isNotEmpty(keyword))
        {
            all = filterByKeyword(all, keyword);
        }
        return buildTree(all);
    }

    @Override
    public FlowCategory selectFlowCategoryById(Long categoryId)
    {
        return flowCategoryMapper.selectFlowCategoryById(categoryId);
    }

    @Override
    public int insertFlowCategory(FlowCategory flowCategory)
    {
        normalize(flowCategory);
        validate(flowCategory, true);
        flowCategory.setAncestors(buildAncestors(flowCategory.getParentId()));
        flowCategory.setCreateBy(SecurityUtils.getUsername());
        flowCategory.setCreateTime(DateUtils.getNowDate());
        return flowCategoryMapper.insertFlowCategory(flowCategory);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public int updateFlowCategory(FlowCategory flowCategory)
    {
        FlowCategory old = flowCategoryMapper.selectFlowCategoryById(flowCategory.getCategoryId());
        if (old == null)
        {
            throw new ServiceException("分类不存在或已删除");
        }
        normalize(flowCategory);
        validate(flowCategory, false);

        boolean parentChanged = !Objects.equals(old.getParentId(), flowCategory.getParentId());
        if (parentChanged)
        {
            flowCategory.setAncestors(buildAncestors(flowCategory.getParentId()));
        }
        else
        {
            // 未调整上级时不覆盖祖级列表
            flowCategory.setAncestors(null);
        }
        flowCategory.setUpdateBy(SecurityUtils.getUsername());
        flowCategory.setUpdateTime(DateUtils.getNowDate());

        int rows = flowCategoryMapper.updateFlowCategory(flowCategory);
        if (parentChanged)
        {
            refreshChildrenAncestors(flowCategory.getCategoryId());
        }
        return rows;
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public int deleteFlowCategoryById(Long categoryId)
    {
        FlowCategory node = flowCategoryMapper.selectFlowCategoryById(categoryId);
        if (node == null)
        {
            throw new ServiceException("分类不存在或已删除");
        }
        List<Long> ids = new ArrayList<>();
        ids.add(categoryId);
        for (FlowCategory child : flowCategoryMapper.selectDescendants(categoryId))
        {
            ids.add(child.getCategoryId());
        }
        return flowCategoryMapper.deleteFlowCategoryByIds(ids.toArray(new Long[0]), SecurityUtils.getUsername());
    }

    @Override
    public int changeVisible(Long categoryId, Integer visible)
    {
        if (visible == null || (visible != 0 && visible != 1))
        {
            throw new ServiceException("展示状态只能是 0 或 1");
        }
        int rows = flowCategoryMapper.updateVisible(categoryId, visible, SecurityUtils.getUsername());
        if (rows == 0)
        {
            throw new ServiceException("分类不存在或已删除");
        }
        return rows;
    }

    @Override
    public List<FlowProcOptionDto> listProcDefinitionOptions()
    {
        List<ProcessDefinition> definitions = repositoryService.createProcessDefinitionQuery()
                .latestVersion()
                .orderByProcessDefinitionName().asc()
                .list();
        List<FlowProcOptionDto> options = new ArrayList<>(definitions.size());
        for (ProcessDefinition definition : definitions)
        {
            FlowProcOptionDto option = new FlowProcOptionDto();
            option.setProcDefId(definition.getId());
            option.setProcDefKey(definition.getKey());
            option.setProcDefName(definition.getName());
            option.setVersion(definition.getVersion());
            option.setCategory(definition.getCategory());
            option.setSuspensionState(definition.isSuspended() ? 2 : 1);
            options.add(option);
        }
        return options;
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public int bindProcDef(Long categoryId, String procDefKey)
    {
        if (categoryId == null)
        {
            throw new ServiceException("分类ID不能为空");
        }
        FlowCategory node = flowCategoryMapper.selectFlowCategoryById(categoryId);
        if (node == null)
        {
            throw new ServiceException("分类不存在或已删除");
        }
        List<FlowCategory> children = flowCategoryMapper.selectChildrenByParentId(categoryId);
        if (children != null && !children.isEmpty())
        {
            throw new ServiceException("「" + node.getCategoryName() + "」下还有子分类，只有末级分类可以绑定流程");
        }
        String key = StringUtils.trim(procDefKey);
        if (StringUtils.isEmpty(key))
        {
            key = null;
        }
        else if (repositoryService.createProcessDefinitionQuery().processDefinitionKey(key).count() == 0)
        {
            throw new ServiceException("流程定义「" + key + "」不存在或尚未部署");
        }
        return flowCategoryMapper.updateProcDefKey(categoryId, key, SecurityUtils.getUsername());
    }

    @Override
    public boolean checkNameUnique(FlowCategory flowCategory)
    {
        Long parentId = flowCategory.getParentId() == null ? ROOT_PARENT_ID : flowCategory.getParentId();
        String name = StringUtils.trim(flowCategory.getCategoryName());
        int count = flowCategoryMapper.checkNameUnique(parentId, name, flowCategory.getCategoryId());
        return count == 0;
    }

    /**
     * 默认值与首尾空格处理
     */
    private void normalize(FlowCategory flowCategory)
    {
        if (flowCategory.getParentId() == null)
        {
            flowCategory.setParentId(ROOT_PARENT_ID);
        }
        if (flowCategory.getCategoryName() != null)
        {
            flowCategory.setCategoryName(flowCategory.getCategoryName().trim());
        }
        if (flowCategory.getSortNum() == null)
        {
            flowCategory.setSortNum(1);
        }
        if (StringUtils.isEmpty(flowCategory.getClassType()))
        {
            flowCategory.setClassType("A1");
        }
        if (flowCategory.getVisible() == null)
        {
            flowCategory.setVisible(1);
        }
    }

    /**
     * 入参与业务校验
     */
    private void validate(FlowCategory flowCategory, boolean isInsert)
    {
        String name = flowCategory.getCategoryName();
        if (StringUtils.isEmpty(name))
        {
            throw new ServiceException("分类名称不能为空");
        }
        if (name.length() > 50)
        {
            throw new ServiceException("分类名称不能超过 50 个字符");
        }
        if (flowCategory.getSortNum() == null || flowCategory.getSortNum() < 1 || flowCategory.getSortNum() > 999)
        {
            throw new ServiceException("排序号需在 1-999 之间");
        }
        if (flowCategory.getVisible() == null
                || (flowCategory.getVisible() != 0 && flowCategory.getVisible() != 1))
        {
            throw new ServiceException("展示状态只能是 0 或 1");
        }
        checkParent(flowCategory);
        if (!isInsert && flowCategory.getCategoryId() == null)
        {
            throw new ServiceException("分类ID不能为空");
        }
        if (!checkNameUnique(flowCategory))
        {
            throw new ServiceException("同级下已存在同名分类「" + name + "」");
        }
    }

    /**
     * 上级存在性与循环引用校验
     */
    private void checkParent(FlowCategory flowCategory)
    {
        Long parentId = flowCategory.getParentId();
        if (parentId == null || ROOT_PARENT_ID.equals(parentId))
        {
            return;
        }
        Long categoryId = flowCategory.getCategoryId();
        if (parentId.equals(categoryId))
        {
            throw new ServiceException("上级分类不能是自己");
        }
        FlowCategory parent = flowCategoryMapper.selectFlowCategoryById(parentId);
        if (parent == null)
        {
            throw new ServiceException("上级分类不存在或已删除");
        }
        if (categoryId != null && StringUtils.isNotEmpty(parent.getAncestors()))
        {
            for (String ancestor : parent.getAncestors().split(","))
            {
                if (String.valueOf(categoryId).equals(ancestor))
                {
                    throw new ServiceException("上级分类不能是自己的下级");
                }
            }
        }
    }

    /**
     * 生成祖级列表
     */
    private String buildAncestors(Long parentId)
    {
        if (parentId == null || ROOT_PARENT_ID.equals(parentId))
        {
            return "0";
        }
        FlowCategory parent = flowCategoryMapper.selectFlowCategoryById(parentId);
        if (parent == null)
        {
            throw new ServiceException("上级分类不存在或已删除");
        }
        return parent.getAncestors() + "," + parentId;
    }

    /**
     * 移动分类后同步所有下级的祖级列表
     */
    private void refreshChildrenAncestors(Long categoryId)
    {
        FlowCategory current = flowCategoryMapper.selectFlowCategoryById(categoryId);
        if (current == null)
        {
            return;
        }
        List<FlowCategory> children = flowCategoryMapper.selectChildrenByParentId(categoryId);
        String ancestors = current.getAncestors() + "," + categoryId;
        String operator = SecurityUtils.getUsername();
        for (FlowCategory child : children)
        {
            flowCategoryMapper.updateAncestors(child.getCategoryId(), ancestors, operator);
            refreshChildrenAncestors(child.getCategoryId());
        }
    }

    /**
     * 名称过滤：命中节点保留其所有上级，保证树结构完整
     */
    private List<FlowCategory> filterByKeyword(List<FlowCategory> all, String keyword)
    {
        Map<Long, FlowCategory> map = all.stream()
                .collect(Collectors.toMap(FlowCategory::getCategoryId, item -> item, (a, b) -> a, LinkedHashMap::new));
        Set<Long> keep = new HashSet<>();
        for (FlowCategory node : all)
        {
            if (node.getCategoryName() != null && node.getCategoryName().contains(keyword))
            {
                keep.add(node.getCategoryId());
                FlowCategory parent = map.get(node.getParentId());
                while (parent != null && keep.add(parent.getCategoryId()))
                {
                    parent = map.get(parent.getParentId());
                }
            }
        }
        return all.stream().filter(item -> keep.contains(item.getCategoryId())).collect(Collectors.toList());
    }

    /**
     * 平铺列表转树，同级按排序号升序
     */
    private List<FlowCategory> buildTree(List<FlowCategory> list)
    {
        Map<Long, FlowCategory> map = new LinkedHashMap<>();
        for (FlowCategory node : list)
        {
            node.setChildren(new ArrayList<>());
            map.put(node.getCategoryId(), node);
        }
        List<FlowCategory> roots = new ArrayList<>();
        for (FlowCategory node : list)
        {
            Long parentId = node.getParentId();
            FlowCategory parent = parentId == null ? null : map.get(parentId);
            if (parent == null || ROOT_PARENT_ID.equals(parentId))
            {
                roots.add(node);
            }
            else
            {
                parent.getChildren().add(node);
            }
        }
        sortNodes(roots);
        return roots;
    }

    private void sortNodes(List<FlowCategory> nodes)
    {
        nodes.sort(Comparator
                .comparing(FlowCategory::getSortNum, Comparator.nullsLast(Integer::compareTo))
                .thenComparing(FlowCategory::getCategoryId, Comparator.nullsLast(Long::compareTo)));
        for (FlowCategory node : nodes)
        {
            sortNodes(node.getChildren());
        }
    }
}
