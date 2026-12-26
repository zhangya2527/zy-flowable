package com.ruoyi.flowable.service.impl;

import java.util.List;
import java.util.Objects;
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
import com.ruoyi.flowable.service.IOrgDepartmentService;

/**
 * 组织管理-部门 Service 实现
 */
@Service
public class OrgDepartmentServiceImpl implements IOrgDepartmentService
{
    @Resource
    private OrgDepartmentMapper orgDepartmentMapper;

    @Resource
    private OrgCompanyMapper orgCompanyMapper;

    @Override
    public List<OrgDepartment> selectOrgDepartmentList(OrgDepartment department)
    {
        List<OrgDepartment> list = orgDepartmentMapper.selectOrgDepartmentList(department);
        for (OrgDepartment item : list)
        {
            if (item.getCompanyId() != null)
            {
                OrgCompany company = orgCompanyMapper.selectOrgCompanyById(item.getCompanyId());
                if (company != null && StringUtils.isEmpty(item.getCompanyName()))
                {
                    item.setCompanyName(company.getCompName());
                }
            }
        }
        return list;
    }

    @Override
    public OrgDepartment selectOrgDepartmentById(Long id)
    {
        return orgDepartmentMapper.selectOrgDepartmentById(id);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public int insertOrgDepartment(OrgDepartment department)
    {
        String name = StringUtils.trim(department.getDeptName());
        if (StringUtils.isEmpty(name))
        {
            throw new ServiceException("部门名称不能为空");
        }
        OrgCompany company = resolveCompany(department.getCompanyId());
        Long maxId = orgDepartmentMapper.selectMaxOrgDepartmentId();
        department.setId(maxId == null ? 1000L : maxId + 1);
        department.setDeptName(name);
        department.setCompanyId(company.getId());
        department.setCompanyName(company.getCompName());
        department.setPdeptName(StringUtils.defaultIfBlank(department.getPdeptName(),
                company.getCompName() + "_" + name));
        department.setCreateBy(SecurityUtils.getUsername());
        department.setCreateTime(DateUtils.getNowDate());
        return orgDepartmentMapper.insertOrgDepartment(department);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public int updateOrgDepartment(OrgDepartment department)
    {
        OrgDepartment old = orgDepartmentMapper.selectOrgDepartmentById(department.getId());
        if (old == null)
        {
            throw new ServiceException("部门不存在或已删除");
        }
        String name = StringUtils.trim(department.getDeptName());
        if (StringUtils.isEmpty(name))
        {
            throw new ServiceException("部门名称不能为空");
        }
        OrgCompany company = resolveCompany(department.getCompanyId());
        department.setDeptName(name);
        department.setCompanyId(company.getId());
        department.setCompanyName(company.getCompName());
        // 公司或名称变更时，若上级部门仍为原路径则同步更新
        String autoPath = company.getCompName() + "_" + name;
        if (StringUtils.isEmpty(department.getPdeptName())
                || Objects.equals(department.getPdeptName(), old.getPdeptName()))
        {
            department.setPdeptName(autoPath);
        }
        department.setUpdateBy(SecurityUtils.getUsername());
        department.setUpdateTime(DateUtils.getNowDate());
        return orgDepartmentMapper.updateOrgDepartment(department);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public int deleteOrgDepartmentById(Long id)
    {
        OrgDepartment department = orgDepartmentMapper.selectOrgDepartmentById(id);
        if (department == null)
        {
            throw new ServiceException("部门不存在或已删除");
        }
        return orgDepartmentMapper.deleteOrgDepartmentById(id);
    }

    private OrgCompany resolveCompany(Long companyId)
    {
        if (companyId == null)
        {
            throw new ServiceException("请选择所属公司");
        }
        OrgCompany company = orgCompanyMapper.selectOrgCompanyById(companyId);
        if (company == null)
        {
            throw new ServiceException("所选所属公司不存在");
        }
        return company;
    }
}
