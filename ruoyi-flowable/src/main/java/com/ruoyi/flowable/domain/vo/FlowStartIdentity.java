package com.ruoyi.flowable.domain.vo;

import com.fasterxml.jackson.annotation.JsonProperty;
import io.swagger.annotations.ApiModelProperty;
import lombok.Data;

/**
 * 流程发起身份（当前登录人在职位管理中已配置的某一职位身份）
 */
@Data
public class FlowStartIdentity
{
    @ApiModelProperty("职位ID")
    private Long positionId;

    @ApiModelProperty("职位名称")
    private String positionName;

    @ApiModelProperty("组织公司ID（org_company）")
    private Long companyId;

    @ApiModelProperty("公司名称")
    private String companyName;

    @ApiModelProperty("组织部门ID（org_department）")
    private Long deptId;

    @ApiModelProperty("部门名称")
    private String deptName;

    @ApiModelProperty("身份展示文案：公司-部门-职位")
    private String identityLabel;

    @ApiModelProperty("是否为当前用户的默认职位")
    @JsonProperty("isDefault")
    private boolean defaultIdentity;
}
