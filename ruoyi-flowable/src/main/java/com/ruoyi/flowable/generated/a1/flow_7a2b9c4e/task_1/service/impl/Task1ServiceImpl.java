package com.ruoyi.flowable.generated.a1.flow_7a2b9c4e.task_1.service.impl;

import jakarta.annotation.Resource;
import org.springframework.stereotype.Service;
import com.ruoyi.flowable.generated.a1.flow_7a2b9c4e.task_1.domain.dto.Task1Dto;
import com.ruoyi.flowable.generated.a1.flow_7a2b9c4e.task_1.mapper.Task1Mapper;
import com.ruoyi.flowable.generated.a1.flow_7a2b9c4e.task_1.service.Task1Service;

@Service
public class Task1ServiceImpl implements Task1Service
{
    @Resource
    private Task1Mapper mapper;

    @Override
    public int submit(Task1Dto dto)
    {
        return mapper.insert(dto);
    }
}
