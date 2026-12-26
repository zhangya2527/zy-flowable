package com.ruoyi.web.controller.system;

import java.util.HashMap;
import java.util.List;
import java.util.Map;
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
import org.springframework.web.bind.annotation.RestController;
import com.ruoyi.common.annotation.Log;
import com.ruoyi.common.core.controller.BaseController;
import com.ruoyi.common.core.domain.AjaxResult;
import com.ruoyi.common.core.page.TableDataInfo;
import com.ruoyi.common.enums.BusinessType;
import com.ruoyi.system.domain.SysPositionGroup;
import com.ruoyi.system.domain.SysPositionGroupTree;
import com.ruoyi.system.service.ISysPositionGroupService;

/**
 * 岗位组管理（组织管理菜单下）
 *
 * @author ruoyi
 */
@RestController
@RequestMapping("/system/positionGroup")
public class SysPositionGroupController extends BaseController
{
    @Autowired
    private ISysPositionGroupService positionGroupService;

    /**
     * 查询岗位组列表
     */
    @PreAuthorize("@ss.hasPermi('system:positionGroup:list')")
    @GetMapping("/list")
    public TableDataInfo list(SysPositionGroup group)
    {
        startPage();
        List<SysPositionGroup> list = positionGroupService.selectGroupList(group);
        return getDataTable(list);
    }

    /**
     * 获取岗位组详细信息
     */
    @PreAuthorize("@ss.hasPermi('system:positionGroup:query')")
    @GetMapping(value = "/{groupId}")
    public AjaxResult getInfo(@PathVariable Long groupId)
    {
        return success(positionGroupService.selectGroupById(groupId));
    }

    /**
     * 新增岗位组
     */
    @PreAuthorize("@ss.hasPermi('system:positionGroup:add')")
    @Log(title = "岗位组管理", businessType = BusinessType.INSERT)
    @PostMapping
    public AjaxResult add(@Validated @RequestBody SysPositionGroup group)
    {
        if (!positionGroupService.checkGroupNameUnique(group))
        {
            return error("新增岗位组'" + group.getGroupName() + "'失败，岗位组名称已存在");
        }
        group.setCreateBy(getUsername());
        return toAjax(positionGroupService.insertGroup(group));
    }

    /**
     * 修改岗位组
     */
    @PreAuthorize("@ss.hasPermi('system:positionGroup:edit')")
    @Log(title = "岗位组管理", businessType = BusinessType.UPDATE)
    @PutMapping
    public AjaxResult edit(@Validated @RequestBody SysPositionGroup group)
    {
        if (!positionGroupService.checkGroupNameUnique(group))
        {
            return error("修改岗位组'" + group.getGroupName() + "'失败，岗位组名称已存在");
        }
        group.setUpdateBy(getUsername());
        return toAjax(positionGroupService.updateGroup(group));
    }

    /**
     * 删除岗位组
     */
    @PreAuthorize("@ss.hasPermi('system:positionGroup:remove')")
    @Log(title = "岗位组管理", businessType = BusinessType.DELETE)
    @DeleteMapping("/{groupIds}")
    public AjaxResult remove(@PathVariable Long[] groupIds)
    {
        return toAjax(positionGroupService.deleteGroupByIds(groupIds));
    }

    /**
     * 获取岗位组下拉列表
     */
    @GetMapping("/optionselect")
    public AjaxResult optionselect()
    {
        return success(positionGroupService.selectGroupAll());
    }

    /**
     * 查询组织架构树（公司 C -> 部门 D -> 职位 P -> 已绑定人员 U），供配置岗位组与组织展示使用
     */
    @PreAuthorize("@ss.hasPermi('system:positionGroup:config')")
    @GetMapping("/orgTree")
    public AjaxResult orgTree()
    {
        return success(positionGroupService.selectOrgTree());
    }

    /**
     * 查询岗位组已配置的职位ID
     */
    @PreAuthorize("@ss.hasPermi('system:positionGroup:config')")
    @GetMapping("/config/{groupId}")
    public AjaxResult getConfig(@PathVariable Long groupId)
    {
        Map<String, Object> data = new HashMap<>();
        data.put("groupId", groupId);
        data.put("positionIds", positionGroupService.selectGroupPositionIds(groupId));
        return success(data);
    }

    /**
     * 保存岗位组配置的职位
     */
    @PreAuthorize("@ss.hasPermi('system:positionGroup:config')")
    @Log(title = "岗位组管理", businessType = BusinessType.UPDATE)
    @PutMapping("/config")
    public AjaxResult saveConfig(@RequestBody SysPositionGroup group)
    {
        int count = positionGroupService.saveGroupPositions(group.getGroupId(), group.getPositionIds());
        return success(count);
    }
}
