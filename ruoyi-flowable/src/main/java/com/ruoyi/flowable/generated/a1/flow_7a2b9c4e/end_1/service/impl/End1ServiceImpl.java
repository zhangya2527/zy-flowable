package com.ruoyi.flowable.generated.a1.flow_7a2b9c4e.end_1.service.impl;

import jakarta.annotation.Resource;
import org.springframework.stereotype.Service;
import com.ruoyi.flowable.generated.a1.flow_7a2b9c4e.end_1.domain.dto.End1Dto;
import com.ruoyi.flowable.generated.a1.flow_7a2b9c4e.end_1.mapper.End1Mapper;
import com.ruoyi.flowable.generated.a1.flow_7a2b9c4e.end_1.service.End1Service;

@Service
public class End1ServiceImpl implements End1Service
{
    @Resource
    private End1Mapper mapper;

    @Override
    public int submit(End1Dto dto)
    {
        return mapper.insert(dto);
    }
}
