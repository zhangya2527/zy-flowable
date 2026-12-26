package com.ruoyi.flowable.generated.a2.flow_7a2b9c4e.start_1.service.impl;

import jakarta.annotation.Resource;
import org.springframework.stereotype.Service;
import com.ruoyi.flowable.generated.a2.flow_7a2b9c4e.start_1.domain.dto.Start1Dto;
import com.ruoyi.flowable.generated.a2.flow_7a2b9c4e.start_1.mapper.Start1Mapper;
import com.ruoyi.flowable.generated.a2.flow_7a2b9c4e.start_1.service.Start1Service;

@Service
public class Start1ServiceImpl implements Start1Service
{
    @Resource
    private Start1Mapper mapper;

    @Override
    public int submit(Start1Dto dto)
    {
        return mapper.insert(dto);
    }
}
