package com.ruoyi.flowable.domain.dto;

import java.util.List;
import io.swagger.annotations.ApiModel;
import io.swagger.annotations.ApiModelProperty;
import lombok.Data;

/**
 * 自定义代码生成结果
 *
 * @author ruoyi
 */
@Data
@ApiModel("自定义代码生成结果")
public class FlowCustomGenerateResultDto
{
    @ApiModelProperty("发布版本ID")
    private Long releaseId;

    @ApiModelProperty("发布版本号")
    private Integer version;

    @ApiModelProperty("生成文件清单")
    private List<GeneratedFileDto> files;

    @ApiModelProperty("结果说明")
    private String message;
}
