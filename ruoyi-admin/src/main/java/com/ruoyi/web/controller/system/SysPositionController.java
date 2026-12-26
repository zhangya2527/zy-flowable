package com.ruoyi.web.controller.system;

import java.util.List;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import com.ruoyi.common.annotation.Log;
import com.ruoyi.common.core.controller.BaseController;
import com.ruoyi.common.core.domain.AjaxResult;
import com.ruoyi.common.core.page.TableDataInfo;
import com.ruoyi.common.enums.BusinessType;
import com.ruoyi.system.domain.SysPosition;
import com.ruoyi.system.domain.SysPositionEmployee;
import com.ruoyi.system.service.ISysPositionService;

/**
 * 职位信息管理
 *
 * @author ruoyi
 */
@RestController
@RequestMapping("/system/position")
public class SysPositionController extends BaseController
{
    @Autowired
    private ISysPositionService positionService;

    /**
     * 查询职位列表
     */
    @PreAuthorize("@ss.hasPermi('system:position:list')")
    @GetMapping("/list")
    public TableDataInfo list(SysPosition position)
    {
        startPage();
        List<SysPosition> list = positionService.selectPositionList(position);
        return getDataTable(list);
    }

    /**
     * 获取职位详细信息
     */
    @PreAuthorize("@ss.hasPermi('system:position:query')")
    @GetMapping(value = "/{positionId}")
    public AjaxResult getInfo(@PathVariable Long positionId)
    {
        return success(positionService.selectPositionById(positionId));
    }

    /**
     * 新增职位
     */
    @PreAuthorize("@ss.hasPermi('system:position:add')")
    @Log(title = "职位管理", businessType = BusinessType.INSERT)
    @PostMapping
    public AjaxResult add(@Validated @RequestBody SysPosition position)
    {
        if (!positionService.checkPositionNameUnique(position))
        {
            return error("新增职位'" + position.getPositionName() + "'失败，职位名已存在");
        }
        position.setCreateBy(getUsername());
        return toAjax(positionService.insertPosition(position));
    }

    /**
     * 修改职位
     */
    @PreAuthorize("@ss.hasPermi('system:position:edit')")
    @Log(title = "职位管理", businessType = BusinessType.UPDATE)
    @PutMapping
    public AjaxResult edit(@Validated @RequestBody SysPosition position)
    {
        if (!positionService.checkPositionNameUnique(position))
        {
            return error("修改职位'" + position.getPositionName() + "'失败，职位名已存在");
        }
        position.setUpdateBy(getUsername());
        return toAjax(positionService.updatePosition(position));
    }

    /**
     * 删除职位
     */
    @PreAuthorize("@ss.hasPermi('system:position:remove')")
    @Log(title = "职位管理", businessType = BusinessType.DELETE)
    @DeleteMapping("/{positionIds}")
    public AjaxResult remove(@PathVariable Long[] positionIds)
    {
        return toAjax(positionService.deletePositionByIds(positionIds));
    }

    /**
     * 获取职位选择框列表（供审批配置「选择职位」使用）
     */
    @GetMapping("/optionselect")
    public AjaxResult optionselect()
    {
        return success(positionService.selectPositionAll());
    }

    /**
     * 获取已配置人员的职位选择框列表（供用户管理「默认职位」使用）
     * 传入 userId 时，仅返回该用户在职位管理中已配置的职位
     */
    @GetMapping("/configuredOptionselect")
    public AjaxResult configuredOptionselect(@RequestParam(required = false) Long userId)
    {
        return success(positionService.selectConfiguredPositionOptions(userId));
    }

    /**
     * 查询职位已配置的人员ID
     */
    @PreAuthorize("@ss.hasPermi('system:position:user')")
    @GetMapping("/users/{positionId}")
    public AjaxResult getPositionUsers(@PathVariable Long positionId)
    {
        return success(positionService.selectPositionUserIds(positionId));
    }

    /**
     * 查询人员列表分配（员工列表 + 当前职位分配状态，支持分页与多条件筛选）
     */
    @PreAuthorize("@ss.hasPermi('system:position:user')")
    @GetMapping("/employees")
    public TableDataInfo employees(SysPositionEmployee query)
    {
        startPage();
        return getDataTable(positionService.selectEmployeeList(query));
    }

    /**
     * 配置职位对应人员
     */
    @PreAuthorize("@ss.hasPermi('system:position:user')")
    @Log(title = "职位管理", businessType = BusinessType.UPDATE)
    @PostMapping("/users")
    public AjaxResult savePositionUsers(@RequestBody SysPosition position)
    {
        return toAjax(positionService.savePositionUsers(position.getPositionId(), position.getUserIds()));
    }
}
