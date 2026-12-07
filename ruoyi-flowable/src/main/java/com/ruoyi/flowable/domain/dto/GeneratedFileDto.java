package com.ruoyi.flowable.domain.dto;

import io.swagger.annotations.ApiModel;
import io.swagger.annotations.ApiModelProperty;
import lombok.Data;

/**
 * 生成文件清单项
 *
 * @author ruoyi
 */
@Data
@ApiModel("生成文件清单项")
public class GeneratedFileDto
{
    @ApiModelProperty("文件相对路径")
    private String path;

    @ApiModelProperty("文件类型：frontend/backend")
    private String category;

    @ApiModelProperty("生成动作：create/update")
    private String action;
}
