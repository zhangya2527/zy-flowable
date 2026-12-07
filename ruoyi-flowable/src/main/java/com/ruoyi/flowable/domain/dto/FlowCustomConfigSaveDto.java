package com.ruoyi.flowable.domain.dto;

import java.util.List;
import com.ruoyi.flowable.domain.FlowCustomConfig;
import com.ruoyi.flowable.domain.FlowCustomNodeConfig;
import io.swagger.annotations.ApiModel;
import io.swagger.annotations.ApiModelProperty;
import lombok.Data;
import lombok.EqualsAndHashCode;

/**
 * 流程自定义配置保存参数
 *
 * @author ruoyi
 */
@Data
@EqualsAndHashCode(callSuper = true)
@ApiModel("流程自定义配置保存参数")
public class FlowCustomConfigSaveDto extends FlowCustomConfig
{
    private static final long serialVersionUID = 1L;

    @ApiModelProperty("节点配置列表")
    private List<FlowCustomNodeConfig> nodes;
}
