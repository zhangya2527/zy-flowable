package com.ruoyi.flowable.domain.dto;

import java.util.List;
import com.ruoyi.flowable.domain.FlowCustomConfig;
import com.ruoyi.flowable.domain.FlowCustomNodeConfig;
import io.swagger.annotations.ApiModel;
import io.swagger.annotations.ApiModelProperty;
import lombok.Data;

/**
 * 流程自定义配置导入导出包
 *
 * @author ruoyi
 */
@Data
@ApiModel("流程自定义配置导入导出包")
public class FlowCustomConfigPackageDto
{
    @ApiModelProperty("配置包结构版本")
    private String schemaVersion = "1.0";

    @ApiModelProperty("流程级配置")
    private FlowCustomConfig config;

    @ApiModelProperty("节点级配置")
    private List<FlowCustomNodeConfig> nodes;
}
