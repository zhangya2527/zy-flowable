package com.ruoyi.flowable.service;

import java.util.List;
import com.ruoyi.flowable.domain.OrgDepartment;

/**
 * 组织管理-部门 Service
 */
public interface IOrgDepartmentService
{
    List<OrgDepartment> selectOrgDepartmentList(OrgDepartment department);

    OrgDepartment selectOrgDepartmentById(Long id);

    int insertOrgDepartment(OrgDepartment department);

    int updateOrgDepartment(OrgDepartment department);

    int deleteOrgDepartmentById(Long id);
}
