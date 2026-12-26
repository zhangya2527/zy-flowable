package com.ruoyi.flowable.generated.a2.flow_7a2b9c4e.start_1.domain.dto;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.Date;
import jakarta.validation.constraints.NotNull;
import lombok.Data;

@Data
public class Start1Dto
{
    @NotNull(message = "申请单号不能为空")
    private String applyNo;
    @NotNull(message = "申请人不能为空")
    private String applicant;
    @NotNull(message = "申请部门不能为空")
    private String deptName;
    @NotNull(message = "申请日期不能为空")
    private String applyDate;
    @NotNull(message = "金额（元）不能为空")
    private String amount;
    private String reason;
    private String attachment;
    private String remark;
}
