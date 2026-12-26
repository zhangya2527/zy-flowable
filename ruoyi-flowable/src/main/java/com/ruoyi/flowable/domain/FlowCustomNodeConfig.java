package com.ruoyi.flowable.domain;

import com.ruoyi.common.core.domain.BaseEntity;
import io.swagger.annotations.ApiModel;
import io.swagger.annotations.ApiModelProperty;
import lombok.Data;
import lombok.EqualsAndHashCode;

/**
 * 节点自定义配置对象 flow_custom_node_config
 *
 * @author ruoyi
 */
@Data
@EqualsAndHashCode(callSuper = true)
@ApiModel("节点自定义配置")
public class FlowCustomNodeConfig extends BaseEntity
{
    private static final long serialVersionUID = 1L;

    @ApiModelProperty("节点自定义配置ID")
    private Long nodeConfigId;

    @ApiModelProperty("流程自定义配置ID")
    private Long configId;

    @ApiModelProperty("流程定义KEY")
    private String procDefKey;

    @ApiModelProperty("BPMN节点KEY")
    private String nodeKey;

    @ApiModelProperty("节点名称")
    private String nodeName;

    @ApiModelProperty("节点别名，页面与代码生成标识")
    private String alias;

    @ApiModelProperty("业务表名，生成后台代码时使用")
    private String tableName;

    @ApiModelProperty("节点类别：start/approval/condition/end")
    private String nodeCategory;

    @ApiModelProperty("是否生成后台代码：0否 1是")
    private String customCode;

    @ApiModelProperty("自定义代码名称")
    private String customCodeName;

    @ApiModelProperty("是否生成自定义页面：0否 1是")
    private String customPage;

    @ApiModelProperty("自定义界面名称")
    private String customPageName;

    @ApiModelProperty("是否启用自定义打印：0否 1是")
    private String customPrint;

    @ApiModelProperty("自定义页面标题")
    private String pageTitle;

    @ApiModelProperty("节点描述，用于页面与接口说明")
    private String description;

    @ApiModelProperty("节点参数JSON，参与后台DTO生成")
    private String paramsJson;

    @ApiModelProperty("自定义字段schema JSON，不引用现有表单定义")
    private String fieldSchemaJson;

    @ApiModelProperty("子节点配置JSON")
    private String childrenJson;

    @ApiModelProperty("审批规则配置JSON")
    private String approvalRulesJson;

    @ApiModelProperty("基础配置JSON，仅存储不参与代码生成")
    private String basicJson;

    @ApiModelProperty("节点排序")
    private Integer sortNum;

    @ApiModelProperty("配置状态：draft草稿 published已发布")
    private String status;

    @ApiModelProperty("当前配置版本号")
    private Integer version;

    @ApiModelProperty("删除标志：0存在 2删除")
    private String delFlag;
}
