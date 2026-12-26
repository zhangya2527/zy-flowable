package com.ruoyi.flowable.mapper;

import java.util.List;
import com.ruoyi.flowable.domain.OrgDepartment;

/**
 * 组织管理-部门 Mapper
 */
public interface OrgDepartmentMapper
{
    List<OrgDepartment> selectOrgDepartmentList(OrgDepartment department);

    OrgDepartment selectOrgDepartmentById(Long id);

    Long selectMaxOrgDepartmentId();

    int countByCompanyId(Long companyId);

    int insertOrgDepartment(OrgDepartment department);

    int updateOrgDepartment(OrgDepartment department);

    int updateOrgDepartmentByCompanyId(OrgDepartment department, Long companyId);

    int deleteOrgDepartmentById(Long id);
}
