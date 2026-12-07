package com.ruoyi.flowable.controller;

import com.ruoyi.common.annotation.Log;
import com.ruoyi.common.core.controller.BaseController;
import com.ruoyi.common.core.domain.AjaxResult;
import com.ruoyi.common.enums.BusinessType;
import com.ruoyi.flowable.domain.dto.OpsChangeAssigneeDto;
import com.ruoyi.flowable.domain.vo.FlowQueryVo;
import com.ruoyi.flowable.service.IFlowOpsService;
import io.swagger.annotations.Api;
import io.swagger.annotations.ApiOperation;
import io.swagger.annotations.ApiParam;
import jakarta.annotation.Resource;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

/**
 * 流程运维管理：全部实例、节点状态与运维换人
 *
 * @author ruoyi
 */
@Api(tags = "流程运维管理")
@RestController
@RequestMapping("/flowable/ops")
public class FlowOpsController extends BaseController {

    @Resource
    private IFlowOpsService flowOpsService;

    @ApiOperation("全部已发起流程实例（分页）")
    @PreAuthorize("@ss.hasPermi('flowable:opsManage:list')")
    @GetMapping("/instanceList")
    public AjaxResult instanceList(FlowQueryVo queryVo) {
        return flowOpsService.instanceList(queryVo);
    }

    @ApiOperation("流程实例全部节点及状态")
    @PreAuthorize("@ss.hasPermi('flowable:opsManage:list')")
    @GetMapping("/nodes")
    public AjaxResult nodes(@ApiParam(value = "流程实例ID", required = true)
                            @RequestParam(value = "procInsId") String procInsId) {
        return AjaxResult.success(flowOpsService.nodeList(procInsId));
    }

    @ApiOperation("运维换人")
    @PreAuthorize("@ss.hasPermi('flowable:opsManage:changeAssignee')")
    @Log(title = "运维换人", businessType = BusinessType.UPDATE)
    @PostMapping("/changeAssignee")
    public AjaxResult changeAssignee(@RequestBody OpsChangeAssigneeDto dto) {
        return AjaxResult.success(flowOpsService.changeAssignee(dto));
    }
}
