package com.ruoyi.flowable.controller;

import java.util.List;
import jakarta.annotation.Resource;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import com.ruoyi.common.annotation.Log;
import com.ruoyi.common.core.controller.BaseController;
import com.ruoyi.common.core.domain.AjaxResult;
import com.ruoyi.common.enums.BusinessType;
import com.ruoyi.flowable.domain.OrgCompany;
import com.ruoyi.flowable.service.IOrgCompanyService;
import io.swagger.annotations.Api;
import io.swagger.annotations.ApiOperation;

/**
 * 组织管理-公司管理
 */
@Api(tags = "组织管理-公司管理")
@RestController
@RequestMapping("/org/company")
public class OrgCompanyController extends BaseController
{
    @Resource
    private IOrgCompanyService orgCompanyService;

    @ApiOperation(value = "查询公司树")
    @PreAuthorize("@ss.hasPermi('org:company:list')")
    @GetMapping("/list")
    public AjaxResult list(OrgCompany company)
    {
        return success(orgCompanyService.selectOrgCompanyTree(company));
    }

    @ApiOperation(value = "公司下拉选项")
    @PreAuthorize("@ss.hasPermi('org:company:list')")
    @GetMapping("/options")
    public AjaxResult options()
    {
        return success(orgCompanyService.selectOrgCompanyOptions());
    }

    @ApiOperation(value = "获取公司详情")
    @PreAuthorize("@ss.hasPermi('org:company:query')")
    @GetMapping(value = "/{id}")
    public AjaxResult getInfo(@PathVariable("id") Long id)
    {
        return success(orgCompanyService.selectOrgCompanyById(id));
    }

    @ApiOperation(value = "新增公司")
    @PreAuthorize("@ss.hasPermi('org:company:add')")
    @Log(title = "公司管理", businessType = BusinessType.INSERT)
    @PostMapping
    public AjaxResult add(@RequestBody OrgCompany company)
    {
        orgCompanyService.insertOrgCompany(company);
        return AjaxResult.success("新增成功", company.getId());
    }

    @ApiOperation(value = "修改公司")
    @PreAuthorize("@ss.hasPermi('org:company:edit')")
    @Log(title = "公司管理", businessType = BusinessType.UPDATE)
    @PutMapping
    public AjaxResult edit(@RequestBody OrgCompany company)
    {
        return toAjax(orgCompanyService.updateOrgCompany(company));
    }

    @ApiOperation(value = "删除公司")
    @PreAuthorize("@ss.hasPermi('org:company:remove')")
    @Log(title = "公司管理", businessType = BusinessType.DELETE)
    @DeleteMapping("/{id}")
    public AjaxResult remove(@PathVariable("id") Long id)
    {
        return toAjax(orgCompanyService.deleteOrgCompanyById(id));
    }
}
