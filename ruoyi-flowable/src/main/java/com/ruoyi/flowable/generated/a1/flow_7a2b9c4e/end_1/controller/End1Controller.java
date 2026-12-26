package com.ruoyi.flowable.generated.a1.flow_7a2b9c4e.end_1.controller;

import jakarta.annotation.Resource;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import com.ruoyi.common.core.controller.BaseController;
import com.ruoyi.common.core.domain.AjaxResult;
import com.ruoyi.flowable.generated.a1.flow_7a2b9c4e.end_1.domain.dto.End1Dto;
import com.ruoyi.flowable.generated.a1.flow_7a2b9c4e.end_1.service.End1Service;

@RestController
@RequestMapping("/generated/flow_7a2b9c4e/end_1")
public class End1Controller extends BaseController
{
    @Resource
    private End1Service service;

    @PostMapping("/submit")
    public AjaxResult submit(@RequestBody End1Dto dto)
    {
        return toAjax(service.submit(dto));
    }
}
