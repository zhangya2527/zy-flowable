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
import com.ruoyi.flowable.domain.OrgDepartment;
import com.ruoyi.flowable.service.IOrgDepartmentService;
import io.swagger.annotations.Api;
import io.swagger.annotations.ApiOperation;

/**
 * 组织管理-部门管理
 */
@Api(tags = "组织管理-部门管理")
@RestController
@RequestMapping("/org/department")
public class OrgDepartmentController extends BaseController
{
    @Resource
    private IOrgDepartmentService orgDepartmentService;

    @ApiOperation(value = "查询部门列表")
    @PreAuthorize("@ss.hasPermi('org:department:list')")
    @GetMapping("/list")
    public AjaxResult list(OrgDepartment department)
    {
        List<OrgDepartment> list = orgDepartmentService.selectOrgDepartmentList(department);
        return success(list);
    }

    @ApiOperation(value = "获取部门详情")
    @PreAuthorize("@ss.hasPermi('org:department:query')")
    @GetMapping(value = "/{id}")
    public AjaxResult getInfo(@PathVariable("id") Long id)
    {
        return success(orgDepartmentService.selectOrgDepartmentById(id));
    }

    @ApiOperation(value = "新增部门")
    @PreAuthorize("@ss.hasPermi('org:department:edit')")
    @Log(title = "部门管理", businessType = BusinessType.INSERT)
    @PostMapping
    public AjaxResult add(@RequestBody OrgDepartment department)
    {
        orgDepartmentService.insertOrgDepartment(department);
        return AjaxResult.success("新增成功", department.getId());
    }

    @ApiOperation(value = "修改部门")
    @PreAuthorize("@ss.hasPermi('org:department:edit')")
    @Log(title = "部门管理", businessType = BusinessType.UPDATE)
    @PutMapping
    public AjaxResult edit(@RequestBody OrgDepartment department)
    {
        return toAjax(orgDepartmentService.updateOrgDepartment(department));
    }

    @ApiOperation(value = "删除部门")
    @PreAuthorize("@ss.hasPermi('org:department:edit')")
    @Log(title = "部门管理", businessType = BusinessType.DELETE)
    @DeleteMapping("/{id}")
    public AjaxResult remove(@PathVariable("id") Long id)
    {
        return toAjax(orgDepartmentService.deleteOrgDepartmentById(id));
    }
}
