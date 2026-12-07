package com.ruoyi.flowable.domain.dto;

import com.ruoyi.flowable.domain.FlowCustomConfig;
import com.ruoyi.flowable.domain.FlowCustomNodeConfig;
import com.ruoyi.flowable.domain.FlowCustomRelease;
import io.swagger.annotations.ApiModel;
import io.swagger.annotations.ApiModelProperty;
import lombok.Data;

/**
 * 流程自定义页面运行时配置
 *
 * @author ruoyi
 */
@Data
@ApiModel("流程自定义页面运行时配置")
public class FlowCustomRuntimeDto
{
    @ApiModelProperty("流程级配置")
    private FlowCustomConfig config;

    @ApiModelProperty("节点级配置")
    private FlowCustomNodeConfig node;

    @ApiModelProperty("发布版本")
    private FlowCustomRelease release;
}
