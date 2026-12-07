package com.ruoyi.flowable.generated.a1.flow_7a2b9c4e.controller;

import org.springframework.web.bind.annotation.*;
import com.ruoyi.common.core.controller.BaseController;
import com.ruoyi.common.core.domain.AjaxResult;
import com.ruoyi.flowable.generated.a1.flow_7a2b9c4e.domain.dto.Flow7a2b9c4eDto;

/** flow_7a2b9c4e 流程接口骨架 */
@RestController
@RequestMapping("/generated/flow_7a2b9c4e")
public class Flow7a2b9c4eController extends BaseController
{
    @PostMapping("/{nodeKey}/submit")
    public AjaxResult submit(@PathVariable String nodeKey, @RequestBody Flow7a2b9c4eDto dto)
    {
        // TODO 按节点实现业务提交逻辑
        return success();
    }
}
