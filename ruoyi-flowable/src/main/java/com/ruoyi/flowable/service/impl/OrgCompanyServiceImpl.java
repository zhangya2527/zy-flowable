package com.ruoyi.flowable.service.impl;

import java.util.ArrayList;
import java.util.Comparator;
import java.util.HashMap;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Objects;
import java.util.Set;
import jakarta.annotation.Resource;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import com.ruoyi.common.exception.ServiceException;
import com.ruoyi.common.utils.DateUtils;
import com.ruoyi.common.utils.SecurityUtils;
import com.ruoyi.common.utils.StringUtils;
import com.ruoyi.flowable.domain.OrgCompany;
import com.ruoyi.flowable.domain.OrgDepartment;
import com.ruoyi.flowable.mapper.OrgCompanyMapper;
import com.ruoyi.flowable.mapper.OrgDepartmentMapper;
import com.ruoyi.flowable.service.IOrgCompanyService;

/**
 * 组织管理-公司 Service 实现
 */
@Service
public class OrgCompanyServiceImpl implements IOrgCompanyService
{
    @Resource
    private OrgCompanyMapper orgCompanyMapper;

    @Resource
    private OrgDepartmentMapper orgDepartmentMapper;

    @Override
    public List<OrgCompany> selectOrgCompanyTree(OrgCompany condition)
    {
        List<OrgCompany> all = orgCompanyMapper.selectOrgCompanyList(new OrgCompany());
        Map<Long, OrgCompany> byId = new LinkedHashMap<>();
        for (OrgCompany item : all)
        {
            item.setChildren(new ArrayList<>());
            byId.put(item.getId(), item);
        }
        // 补齐上级公司名称与祖级列表，保持与源系统层级一致
        for (OrgCompany item : all)
        {
            fillParentAndAncestors(item, byId);
        }
        List<OrgCompany> source = all;
        String keyword = StringUtils.trim(condition.getCompName());
        if (StringUtils.isNotEmpty(keyword))
        {
            String lower = keyword.toLowerCase();
            Set<Long> keep = new HashSet<>();
            for (OrgCompany item : all)
            {
                if (matches(item, lower))
                {
                    keep.add(item.getId());
                    OrgCompany cur = item;
                    Set<Long> guard = new HashSet<>();
                    while (cur != null && cur.getParentId() != null && cur.getParentId() > 0
                            && !guard.contains(cur.getParentId()))
                    {
                        guard.add(cur.getParentId());
                        keep.add(cur.getParentId());
                        cur = byId.get(cur.getParentId());
                    }
                }
            }
            source = new ArrayList<>();
            for (OrgCompany item : all)
            {
                if (keep.contains(item.getId()))
                {
                    source.add(item);
                }
            }
        }
        List<OrgCompany> roots = new ArrayList<>();
        for (OrgCompany item : source)
        {
            OrgCompany parent = byId.get(item.getParentId());
            if (parent != null && source.contains(parent))
            {
                parent.getChildren().add(item);
            }
            else
            {
                roots.add(item);
            }
        }
        sortTree(roots);
        return roots;
    }

    @Override
    public List<OrgCompany> selectOrgCompanyOptions()
    {
        return orgCompanyMapper.selectOrgCompanyList(new OrgCompany());
    }

    @Override
    public OrgCompany selectOrgCompanyById(Long id)
    {
        return orgCompanyMapper.selectOrgCompanyById(id);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public int insertOrgCompany(OrgCompany company)
    {
        String name = StringUtils.trim(company.getCompName());
        if (StringUtils.isEmpty(name))
        {
            throw new ServiceException("公司名称不能为空");
        }
        OrgCompany exists = orgCompanyMapper.selectOrgCompanyByName(name);
        if (exists != null)
        {
            throw new ServiceException("公司名称已存在：" + name);
        }
        Long maxId = orgCompanyMapper.selectMaxOrgCompanyId();
        company.setId(maxId == null ? 1000L : maxId + 1);
        company.setCompName(name);
        company.setParentId(company.getParentId() == null ? 0L : company.getParentId());
        OrgCompany parent = company.getParentId() > 0
                ? orgCompanyMapper.selectOrgCompanyById(company.getParentId()) : null;
        if (company.getParentId() > 0 && parent == null)
        {
            throw new ServiceException("所选上级公司不存在");
        }
        company.setParentName(parent == null ? "" : parent.getCompName());
        company.setGrade(parent != null && parent.getGrade() != null ? parent.getGrade() + 1 : 1);
        company.setAncestors(buildAncestors(company.getParentId(), parent));
        company.setStatus(StringUtils.defaultIfBlank(company.getStatus(), "启用"));
        company.setCreateBy(SecurityUtils.getUsername());
        company.setCreateTime(DateUtils.getNowDate());
        return orgCompanyMapper.insertOrgCompany(company);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public int updateOrgCompany(OrgCompany company)
    {
        OrgCompany old = orgCompanyMapper.selectOrgCompanyById(company.getId());
        if (old == null)
        {
            throw new ServiceException("公司不存在或已删除");
        }
        String name = StringUtils.trim(company.getCompName());
        if (StringUtils.isEmpty(name))
        {
            throw new ServiceException("公司名称不能为空");
        }
        OrgCompany exists = orgCompanyMapper.selectOrgCompanyByName(name);
        if (exists != null && !Objects.equals(exists.getId(), company.getId()))
        {
            throw new ServiceException("公司名称已存在：" + name);
        }
        Long parentId = company.getParentId() == null ? 0L : company.getParentId();
        if (Objects.equals(parentId, company.getId()))
        {
            throw new ServiceException("上级公司不能是公司自身");
        }
        OrgCompany parent = parentId > 0 ? orgCompanyMapper.selectOrgCompanyById(parentId) : null;
        if (parentId > 0 && parent == null)
        {
            throw new ServiceException("所选上级公司不存在");
        }
        // 禁止形成环：上级不能是当前公司的子孙
        String ancestors = buildAncestors(parentId, parent);
        if (StringUtils.isNotEmpty(ancestors) && ancestors.contains("," + company.getId() + ","))
        {
            throw new ServiceException("上级公司不能选择当前公司的下级");
        }
        company.setCompName(name);
        company.setParentId(parentId);
        company.setParentName(parent == null ? "" : parent.getCompName());
        company.setAncestors(ancestors);
        company.setGrade(parent != null && parent.getGrade() != null ? parent.getGrade() + 1 : 1);
        company.setUpdateBy(SecurityUtils.getUsername());
        company.setUpdateTime(DateUtils.getNowDate());
        int rows = orgCompanyMapper.updateOrgCompany(company);

        // 名称变更时同步部门中的公司名称及下级公司中的上级公司名称
        if (!Objects.equals(old.getCompName(), name))
        {
            OrgDepartment deptPatch = new OrgDepartment();
            deptPatch.setCompanyName(name);
            orgDepartmentMapper.updateOrgDepartmentByCompanyId(deptPatch, company.getId());
            OrgCompany childPatch = new OrgCompany();
            childPatch.setParentName(name);
            orgCompanyMapper.updateParentNameByParentId(childPatch, company.getId());
        }
        // 级联刷新后代祖级列表与等级
        refreshDescendants(company);
        return rows;
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public int deleteOrgCompanyById(Long id)
    {
        OrgCompany company = orgCompanyMapper.selectOrgCompanyById(id);
        if (company == null)
        {
            throw new ServiceException("公司不存在或已删除");
        }
        if (orgCompanyMapper.countChildrenByParentId(id) > 0)
        {
            throw new ServiceException("该公司下存在下级公司，请先删除或调整下级公司");
        }
        if (orgDepartmentMapper.countByCompanyId(id) > 0)
        {
            throw new ServiceException("该公司下存在部门数据，请先删除或调整所属部门");
        }
        return orgCompanyMapper.deleteOrgCompanyById(id);
    }

    private boolean matches(OrgCompany item, String lower)
    {
        return StringUtils.containsIgnoreCase(item.getCompName(), lower)
                || StringUtils.containsIgnoreCase(item.getCompCode(), lower)
                || StringUtils.containsIgnoreCase(item.getParentName(), lower)
                || StringUtils.containsIgnoreCase(item.getAreaName(), lower);
    }

    private void fillParentAndAncestors(OrgCompany item, Map<Long, OrgCompany> byId)
    {
        OrgCompany parent = byId.get(item.getParentId());
        if (parent != null)
        {
            item.setParentName(parent.getCompName());
        }
        List<Long> chain = new ArrayList<>();
        OrgCompany cur = item;
        Set<Long> guard = new HashSet<>();
        while (cur != null && guard.add(cur.getId()))
        {
            chain.add(cur.getId());
            cur = byId.get(cur.getParentId());
        }
        StringBuilder sb = new StringBuilder("0");
        for (int i = chain.size() - 1; i >= 0; i--)
        {
            sb.append(',').append(chain.get(i));
        }
        item.setAncestors(sb.toString());
    }

    private String buildAncestors(Long parentId, OrgCompany parent)
    {
        if (parent == null || parentId == null || parentId <= 0)
        {
            return "0";
        }
        return StringUtils.defaultIfBlank(parent.getAncestors(), "0") + "," + parent.getId();
    }

    private void refreshDescendants(OrgCompany root)
    {
        List<OrgCompany> all = orgCompanyMapper.selectOrgCompanyList(new OrgCompany());
        for (OrgCompany item : all)
        {
            if (Objects.equals(item.getId(), root.getId()))
            {
                continue;
            }
            if (StringUtils.isNotEmpty(item.getAncestors())
                    && item.getAncestors().contains("," + root.getId() + ","))
            {
                OrgCompany parent = all.stream()
                        .filter(x -> Objects.equals(x.getId(), item.getParentId())).findFirst().orElse(null);
                OrgCompany patch = new OrgCompany();
                patch.setId(item.getId());
                patch.setAncestors(buildAncestors(item.getParentId(), parent));
                patch.setGrade(parent != null && parent.getGrade() != null ? parent.getGrade() + 1 : 1);
                patch.setUpdateBy(SecurityUtils.getUsername());
                patch.setUpdateTime(DateUtils.getNowDate());
                orgCompanyMapper.updateOrgCompany(patch);
            }
        }
    }

    private void sortTree(List<OrgCompany> nodes)
    {
        nodes.sort(Comparator.comparing((OrgCompany c) -> c.getGrade() == null ? 99 : c.getGrade())
                .thenComparing(c -> c.getMorder() == null ? 9999 : c.getMorder())
                .thenComparing(c -> StringUtils.defaultString(c.getCompCode()))
                .thenComparing(OrgCompany::getId));
        for (OrgCompany node : nodes)
        {
            sortTree(node.getChildren());
        }
    }
}
