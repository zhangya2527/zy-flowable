package com.ruoyi.flowable.domain;

import java.util.Date;
import com.ruoyi.common.core.domain.BaseEntity;
import io.swagger.annotations.ApiModel;
import io.swagger.annotations.ApiModelProperty;
import lombok.Data;
import lombok.EqualsAndHashCode;

/**
 * 流程自定义配置发布版本对象 flow_custom_release
 *
 * @author ruoyi
 */
@Data
@EqualsAndHashCode(callSuper = true)
@ApiModel("流程自定义配置发布版本")
public class FlowCustomRelease extends BaseEntity
{
    private static final long serialVersionUID = 1L;

    @ApiModelProperty("发布版本ID")
    private Long releaseId;

    @ApiModelProperty("流程自定义配置ID")
    private Long configId;

    @ApiModelProperty("流程定义KEY")
    private String procDefKey;

    @ApiModelProperty("发布版本号")
    private Integer version;

    @ApiModelProperty("配置包结构版本")
    private String schemaVersion;

    @ApiModelProperty("发布状态：published已发布 rollback已回滚")
    private String status;

    @ApiModelProperty("完整配置包JSON")
    private String packageJson;

    @ApiModelProperty("生成文件清单JSON")
    private String generatedFiles;

    @ApiModelProperty("配置包校验值")
    private String checksum;

    @ApiModelProperty("发布者")
    private String publishBy;

    @ApiModelProperty("发布时间")
    private Date publishTime;

    @ApiModelProperty("删除标志：0存在 2删除")
    private String delFlag;
}
