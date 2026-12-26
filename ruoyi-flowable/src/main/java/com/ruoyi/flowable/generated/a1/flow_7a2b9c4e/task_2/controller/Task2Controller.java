package com.ruoyi.flowable.generated.a1.flow_7a2b9c4e.task_2.controller;

import jakarta.annotation.Resource;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import com.ruoyi.common.core.controller.BaseController;
import com.ruoyi.common.core.domain.AjaxResult;
import com.ruoyi.flowable.generated.a1.flow_7a2b9c4e.task_2.domain.dto.Task2Dto;
import com.ruoyi.flowable.generated.a1.flow_7a2b9c4e.task_2.service.Task2Service;

@RestController
@RequestMapping("/generated/flow_7a2b9c4e/task_2")
public class Task2Controller extends BaseController
{
    @Resource
    private Task2Service service;

    @PostMapping("/submit")
    public AjaxResult submit(@RequestBody Task2Dto dto)
    {
        return toAjax(service.submit(dto));
    }
}
