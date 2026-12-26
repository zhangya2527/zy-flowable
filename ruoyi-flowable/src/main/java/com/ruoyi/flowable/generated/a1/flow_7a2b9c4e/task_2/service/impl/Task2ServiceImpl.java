package com.ruoyi.flowable.generated.a1.flow_7a2b9c4e.task_2.service.impl;

import jakarta.annotation.Resource;
import org.springframework.stereotype.Service;
import com.ruoyi.flowable.generated.a1.flow_7a2b9c4e.task_2.domain.dto.Task2Dto;
import com.ruoyi.flowable.generated.a1.flow_7a2b9c4e.task_2.mapper.Task2Mapper;
import com.ruoyi.flowable.generated.a1.flow_7a2b9c4e.task_2.service.Task2Service;

@Service
public class Task2ServiceImpl implements Task2Service
{
    @Resource
    private Task2Mapper mapper;

    @Override
    public int submit(Task2Dto dto)
    {
        return mapper.insert(dto);
    }
}
