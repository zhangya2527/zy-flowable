package com.ruoyi.flowable.domain.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.io.Serializable;

/**
 * 审批人可选项（角色）
 *
 * @author ruoyi
 */
@Data
@AllArgsConstructor
@NoArgsConstructor
public class FlowRoleOptionDto implements Serializable {

    private static final long serialVersionUID = 1L;

    private String roleKey;

    private String roleName;
}
