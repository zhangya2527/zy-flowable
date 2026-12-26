package com.ruoyi.flowable.service;

import java.util.List;
import com.ruoyi.flowable.domain.OrgCompany;

/**
 * 组织管理-公司 Service
 */
public interface IOrgCompanyService
{
    List<OrgCompany> selectOrgCompanyTree(OrgCompany company);

    List<OrgCompany> selectOrgCompanyOptions();

    OrgCompany selectOrgCompanyById(Long id);

    int insertOrgCompany(OrgCompany company);

    int updateOrgCompany(OrgCompany company);

    int deleteOrgCompanyById(Long id);
}
