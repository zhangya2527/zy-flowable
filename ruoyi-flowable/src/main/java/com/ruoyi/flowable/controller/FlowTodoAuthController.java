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
import com.ruoyi.common.core.page.TableDataInfo;
import com.ruoyi.common.enums.BusinessType;
import com.ruoyi.common.utils.SecurityUtils;
import com.ruoyi.flowable.domain.FlowTodoAuthorization;
import com.ruoyi.flowable.service.IFlowTodoAuthService;
import io.swagger.annotations.Api;
import io.swagger.annotations.ApiOperation;

/**
 * 代办授权管理
 *
 * @author ruoyi
 */
@Api(tags = "代办授权")
@RestController
@RequestMapping("/flowable/todoAuth")
public class FlowTodoAuthController extends BaseController
{
    @Resource
    private IFlowTodoAuthService flowTodoAuthService;

    @ApiOperation(value = "查询代办授权列表")
    @PreAuthorize("@ss.hasPermi('flowable:todoAuth:list')")
    @GetMapping("/list")
    public TableDataInfo list(FlowTodoAuthorization query)
    {
        startPage();
        List<FlowTodoAuthorization> list = flowTodoAuthService.selectList(query);
        return getDataTable(list);
    }

    @ApiOperation(value = "获取代办授权详情")
    @PreAuthorize("@ss.hasPermi('flowable:todoAuth:query')")
    @GetMapping(value = "/{authId}")
    public AjaxResult getInfo(@PathVariable("authId") Long authId)
    {
        return success(flowTodoAuthService.selectById(authId));
    }

    @ApiOperation(value = "新增代办授权")
    @PreAuthorize("@ss.hasPermi('flowable:todoAuth:add')")
    @Log(title = "代办授权", businessType = BusinessType.INSERT)
    @PostMapping
    public AjaxResult add(@RequestBody FlowTodoAuthorization auth)
    {
        flowTodoAuthService.insert(auth);
        return AjaxResult.success("新增成功", auth.getAuthId());
    }

    @ApiOperation(value = "修改代办授权")
    @PreAuthorize("@ss.hasPermi('flowable:todoAuth:edit')")
    @Log(title = "代办授权", businessType = BusinessType.UPDATE)
    @PutMapping
    public AjaxResult edit(@RequestBody FlowTodoAuthorization auth)
    {
        return toAjax(flowTodoAuthService.update(auth));
    }

    @ApiOperation(value = "启用/停用作废代办授权")
    @PreAuthorize("@ss.hasPermi('flowable:todoAuth:edit')")
    @Log(title = "代办授权", businessType = BusinessType.UPDATE)
    @PutMapping("/enabled")
    public AjaxResult changeEnabled(@RequestBody FlowTodoAuthorization auth)
    {
        return toAjax(flowTodoAuthService.changeEnabled(auth.getAuthId(), auth.getEnabled()));
    }

    @ApiOperation(value = "删除代办授权")
    @PreAuthorize("@ss.hasPermi('flowable:todoAuth:remove')")
    @Log(title = "代办授权", businessType = BusinessType.DELETE)
    @DeleteMapping("/{authIds}")
    public AjaxResult remove(@PathVariable Long[] authIds)
    {
        int count = 0;
        for (Long authId : authIds)
        {
            count += flowTodoAuthService.deleteById(authId);
        }
        return toAjax(count);
    }

    @ApiOperation(value = "当前登录人作为代理人已生效的授权")
    @GetMapping("/myEffective")
    public AjaxResult myEffective()
    {
        Long userId = SecurityUtils.getUserId();
        return success(flowTodoAuthService.listEffectiveForProxy(userId));
    }
}
