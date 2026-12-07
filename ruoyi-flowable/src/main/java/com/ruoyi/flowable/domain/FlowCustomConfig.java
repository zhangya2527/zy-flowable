package com.ruoyi.flowable.domain;

import com.ruoyi.common.core.domain.BaseEntity;
import io.swagger.annotations.ApiModel;
import io.swagger.annotations.ApiModelProperty;
import lombok.Data;
import lombok.EqualsAndHashCode;

/**
 * 流程自定义配置对象 flow_custom_config
 *
 * @author ruoyi
 */
@Data
@EqualsAndHashCode(callSuper = true)
@ApiModel("流程自定义配置")
public class FlowCustomConfig extends BaseEntity
{
    private static final long serialVersionUID = 1L;

    @ApiModelProperty("流程自定义配置ID")
    private Long configId;

    @ApiModelProperty("末级流程分类ID")
    private Long categoryId;

    @ApiModelProperty("流程定义KEY")
    private String procDefKey;

    @ApiModelProperty("模型分类，用于生成代码目录")
    private String modelCategory;

    @ApiModelProperty("生成代码包路径")
    private String packagePath;

    @ApiModelProperty("流程中文名称")
    private String chineseName;

    @ApiModelProperty("流程英文名称，用于生成目录名")
    private String englishName;

    @ApiModelProperty("模版节点KEY")
    private String templateNode;

    @ApiModelProperty("是否启用自定义页面：0否 1是")
    private String customPage;

    @ApiModelProperty("是否启用自定义后台代码：0否 1是")
    private String customCode;

    @ApiModelProperty("是否启用自定义打印：0否 1是")
    private String customPrint;

    @ApiModelProperty("起草角色策略，基础配置")
    private String draftStrategy;

    @ApiModelProperty("重复审批跳过规则，基础配置")
    private String repeatSkip;

    @ApiModelProperty("业务流程图附件，基础配置")
    private String flowChartFile;

    @ApiModelProperty("流程级自定义配置扩展JSON")
    private String contentJson;

    @ApiModelProperty("配置包结构版本")
    private String schemaVersion;

    @ApiModelProperty("配置状态：draft草稿 published已发布")
    private String status;

    @ApiModelProperty("当前配置版本号")
    private Integer version;

    @ApiModelProperty("当前已发布版本号")
    private Integer publishedVersion;

    @ApiModelProperty("删除标志：0存在 2删除")
    private String delFlag;
}
