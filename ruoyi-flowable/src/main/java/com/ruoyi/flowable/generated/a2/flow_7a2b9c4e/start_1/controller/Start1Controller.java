package com.ruoyi.flowable.generated.a2.flow_7a2b9c4e.start_1.controller;

import jakarta.annotation.Resource;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import com.ruoyi.common.core.controller.BaseController;
import com.ruoyi.common.core.domain.AjaxResult;
import com.ruoyi.flowable.generated.a2.flow_7a2b9c4e.start_1.domain.dto.Start1Dto;
import com.ruoyi.flowable.generated.a2.flow_7a2b9c4e.start_1.service.Start1Service;

@RestController
@RequestMapping("/generated/flow_7a2b9c4e/start_1")
public class Start1Controller extends BaseController
{
    @Resource
    private Start1Service service;

    @PostMapping("/submit")
    public AjaxResult submit(@RequestBody Start1Dto dto)
    {
        return toAjax(service.submit(dto));
    }
}
