package com.ruoyi.flowable.controller;

import com.ruoyi.common.annotation.Log;
import com.ruoyi.common.core.controller.BaseController;
import com.ruoyi.common.core.domain.AjaxResult;
import com.ruoyi.common.enums.BusinessType;
import com.ruoyi.flowable.domain.vo.FlowNodeAssigneeVo;
import com.ruoyi.flowable.service.IFlowNodeService;
import io.swagger.annotations.Api;
import io.swagger.annotations.ApiOperation;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import jakarta.annotation.Resource;

/**
 * 流程节点与节点审批人
 *
 * @author ruoyi
 */
@Api(tags = "流程节点")
@RestController
@RequestMapping("/flowable/node")
public class FlowNodeController extends BaseController {

    @Resource
    private IFlowNodeService flowNodeService;

    @ApiOperation(value = "同步获取流程节点信息")
    @GetMapping("/list")
    public AjaxResult list(@RequestParam(value = "procDefId", required = false) String procDefId,
                           @RequestParam(value = "deployId", required = false) String deployId,
                           @RequestParam(value = "procInsId", required = false) String procInsId) {
        return AjaxResult.success(flowNodeService.listNodes(procDefId, deployId, procInsId));
    }

    @ApiOperation(value = "保存节点审批人")
    @Log(title = "流程节点审批人", businessType = BusinessType.UPDATE)
    @PutMapping("/assignee")
    public AjaxResult saveAssignee(@RequestBody FlowNodeAssigneeVo vo) {
        return AjaxResult.success("审批人已保存", flowNodeService.saveAssignee(vo));
    }

    @ApiOperation(value = "恢复节点默认审批人")
    @Log(title = "流程节点审批人", businessType = BusinessType.DELETE)
    @DeleteMapping("/assignee")
    public AjaxResult resetAssignee(@RequestParam(value = "procDefId", required = false) String procDefId,
                                    @RequestParam(value = "deployId", required = false) String deployId,
                                    @RequestParam(value = "nodeKey") String nodeKey) {
        flowNodeService.resetAssignee(procDefId, deployId, nodeKey);
        return AjaxResult.success("已恢复为流程图默认办理人");
    }

    @ApiOperation(value = "流程图全部节点（开始/审批/条件/自动/结束，按流程图顺序）")
    @GetMapping("/diagram")
    public AjaxResult diagram(@RequestParam(value = "procDefId", required = false) String procDefId,
                              @RequestParam(value = "deployId", required = false) String deployId) {
        return AjaxResult.success(flowNodeService.listDiagramNodes(procDefId, deployId));
    }

    @ApiOperation(value = "审批人候选用户")
    @GetMapping("/userOptions")
    public AjaxResult userOptions(@RequestParam(value = "keyword", required = false) String keyword) {
        return AjaxResult.success(flowNodeService.listUserOptions(keyword));
    }

    @ApiOperation(value = "审批人候选角色")
    @GetMapping("/roleOptions")
    public AjaxResult roleOptions() {
        return AjaxResult.success(flowNodeService.listRoleOptions());
    }
}
