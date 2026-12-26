package com.ruoyi.flowable.mapper;

import java.util.List;
import com.ruoyi.flowable.domain.OrgCompany;

/**
 * 组织管理-公司 Mapper
 */
public interface OrgCompanyMapper
{
    List<OrgCompany> selectOrgCompanyList(OrgCompany company);

    OrgCompany selectOrgCompanyById(Long id);

    OrgCompany selectOrgCompanyByName(String compName);

    Long selectMaxOrgCompanyId();

    int countChildrenByParentId(Long parentId);

    int insertOrgCompany(OrgCompany company);

    int updateOrgCompany(OrgCompany company);

    int updateParentNameByParentId(OrgCompany company, Long parentId);

    int deleteOrgCompanyById(Long id);
}
