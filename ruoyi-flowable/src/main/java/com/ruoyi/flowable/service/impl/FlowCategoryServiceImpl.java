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
import com.ruoyi.flowable.domain.FlowCategoryProcdef;
import com.ruoyi.flowable.domain.dto.FlowProcOptionDto;
import com.ruoyi.flowable.mapper.FlowCategoryMapper;
import com.ruoyi.flowable.mapper.FlowCategoryProcdefMapper;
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

    /** 分类与流程定义的多对多关联 */
    @Resource
    private FlowCategoryProcdefMapper flowCategoryProcdefMapper;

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
        Long[] categoryIds = ids.toArray(new Long[0]);
        // 分类删除后同步清理其流程绑定关系，避免残留脏数据
        flowCategoryProcdefMapper.deleteByCategoryIds(categoryIds);
        return flowCategoryMapper.deleteFlowCategoryByIds(categoryIds, SecurityUtils.getUsername());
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
        FlowCategory node = requireLeafCategory(categoryId);
        String key = StringUtils.trim(procDefKey);
        if (StringUtils.isEmpty(key))
        {
            // 空值表示解绑：清空全部关联并同步主流程字段
            flowCategoryProcdefMapper.deleteByCategoryIds(new Long[] { categoryId });
            return flowCategoryMapper.updateProcDefKey(categoryId, null, SecurityUtils.getUsername());
        }
        validateProcDef(key);
        // 单值绑定语义：覆盖原有全部关联
        flowCategoryProcdefMapper.deleteByCategoryIds(new Long[] { categoryId });
        insertProcdef(categoryId, key, 1);
        return flowCategoryMapper.updateProcDefKey(categoryId, key, SecurityUtils.getUsername());
    }

    @Override
    public List<FlowProcOptionDto> listCategoryProcDefs(Long categoryId)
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
        List<String> keys = new ArrayList<>();
        for (FlowCategoryProcdef record : flowCategoryProcdefMapper.selectByCategoryId(categoryId))
        {
            keys.add(record.getProcDefKey());
        }
        // 兼容历史数据：关联表为空但旧字段有值时按一条处理
        if (keys.isEmpty() && StringUtils.isNotEmpty(node.getProcDefKey()))
        {
            keys.add(node.getProcDefKey());
        }
        List<FlowProcOptionDto> result = new ArrayList<>(keys.size());
        for (String key : keys)
        {
            result.add(buildProcOption(key));
        }
        return result;
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public int bindCategoryProcDef(Long categoryId, String procDefKey)
    {
        FlowCategory node = requireLeafCategory(categoryId);
        String key = StringUtils.trim(procDefKey);
        if (StringUtils.isEmpty(key))
        {
            throw new ServiceException("流程定义KEY不能为空");
        }
        validateProcDef(key);
        if (flowCategoryProcdefMapper.countByCategoryAndKey(categoryId, key) > 0)
        {
            throw new ServiceException("「" + node.getCategoryName() + "」已绑定流程「" + key + "」，无需重复绑定");
        }
        int rows = insertProcdef(categoryId, key, nextProcdefSort(categoryId));
        syncPrimaryProcDefKey(categoryId);
        return rows;
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public int unbindCategoryProcDef(Long categoryId, String procDefKey)
    {
        FlowCategory node = flowCategoryMapper.selectFlowCategoryById(categoryId);
        if (node == null)
        {
            throw new ServiceException("分类不存在或已删除");
        }
        String key = StringUtils.trim(procDefKey);
        if (StringUtils.isEmpty(key))
        {
            throw new ServiceException("流程定义KEY不能为空");
        }
        int rows = flowCategoryProcdefMapper.deleteByCategoryAndKey(categoryId, key);
        if (rows == 0)
        {
            throw new ServiceException("「" + node.getCategoryName() + "」未绑定该流程，无法解绑");
        }
        syncPrimaryProcDefKey(categoryId);
        return rows;
    }

    /**
     * 校验分类存在且为末级分类（有子分类时不允许绑定流程）
     */
    private FlowCategory requireLeafCategory(Long categoryId)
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
        return node;
    }

    /**
     * 校验流程定义已部署
     */
    private void validateProcDef(String procDefKey)
    {
        if (repositoryService.createProcessDefinitionQuery().processDefinitionKey(procDefKey).count() == 0)
        {
            throw new ServiceException("流程定义「" + procDefKey + "」不存在或尚未部署");
        }
    }

    private int insertProcdef(Long categoryId, String procDefKey, int sortNum)
    {
        FlowCategoryProcdef record = new FlowCategoryProcdef();
        record.setCategoryId(categoryId);
        record.setProcDefKey(procDefKey);
        record.setSortNum(sortNum);
        record.setCreateBy(SecurityUtils.getUsername());
        record.setCreateTime(DateUtils.getNowDate());
        return flowCategoryProcdefMapper.insertProcdef(record);
    }

    private int nextProcdefSort(Long categoryId)
    {
        List<FlowCategoryProcdef> exists = flowCategoryProcdefMapper.selectByCategoryId(categoryId);
        int max = 0;
        for (FlowCategoryProcdef record : exists)
        {
            if (record.getSortNum() != null && record.getSortNum() > max)
            {
                max = record.getSortNum();
            }
        }
        return max + 1;
    }

    /**
     * 把关联表中的第一条同步为 flow_category.proc_def_key，保证旧逻辑（自定义配置生成）仍可读取主流程
     */
    private void syncPrimaryProcDefKey(Long categoryId)
    {
        List<FlowCategoryProcdef> records = flowCategoryProcdefMapper.selectByCategoryId(categoryId);
        String primary = records.isEmpty() ? null : records.get(0).getProcDefKey();
        flowCategoryMapper.updateProcDefKey(categoryId, primary, SecurityUtils.getUsername());
    }

    /**
     * 按KEY组装最新版本流程定义信息；定义已被删除时保留KEY并给出标识
     */
    private FlowProcOptionDto buildProcOption(String procDefKey)
    {
        FlowProcOptionDto option = new FlowProcOptionDto();
        option.setProcDefKey(procDefKey);
        ProcessDefinition definition = repositoryService.createProcessDefinitionQuery()
                .processDefinitionKey(procDefKey)
                .latestVersion()
                .singleResult();
        if (definition == null)
        {
            option.setProcDefName(procDefKey);
            option.setSuspensionState(0);
            return option;
        }
        option.setProcDefId(definition.getId());
        option.setProcDefName(definition.getName());
        option.setVersion(definition.getVersion());
        option.setCategory(definition.getCategory());
        option.setSuspensionState(definition.isSuspended() ? 2 : 1);
        return option;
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
