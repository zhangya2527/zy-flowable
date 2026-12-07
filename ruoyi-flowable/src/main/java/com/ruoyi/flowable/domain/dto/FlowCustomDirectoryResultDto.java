package com.ruoyi.flowable.domain.dto;

import java.util.List;
import io.swagger.annotations.ApiModel;
import io.swagger.annotations.ApiModelProperty;
import lombok.Data;

/**
 * 生成自定义文件目录结果
 *
 * @author ruoyi
 */
@Data
@ApiModel("生成自定义文件目录结果")
public class FlowCustomDirectoryResultDto
{
    @ApiModelProperty("根目录相对路径")
    private String rootDir;

    @ApiModelProperty("流程目录名称")
    private String flowDir;

    @ApiModelProperty("节点数量")
    private Integer nodeCount;

    @ApiModelProperty("参数模块数量")
    private Integer moduleCount;

    @ApiModelProperty("创建/更新的文件清单")
    private List<GeneratedFileDto> files;

    @ApiModelProperty("目录树文本")
    private String treeText;

    @ApiModelProperty("结果说明")
    private String message;
}
