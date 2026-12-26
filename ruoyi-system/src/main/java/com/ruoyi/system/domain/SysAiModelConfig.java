package com.ruoyi.system.domain;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import org.apache.commons.lang3.builder.ToStringBuilder;
import org.apache.commons.lang3.builder.ToStringStyle;
import com.ruoyi.common.core.domain.BaseEntity;

/**
 * 大模型接口密钥配置 sys_ai_model_config
 *
 * <p>apiKey 只用于入参（新增/修改时提交明文），查询接口不会返回明文，
 * 仅通过 keyMask 返回脱敏后的展示值。</p>
 *
 * @author ruoyi
 */
public class SysAiModelConfig extends BaseEntity
{
    private static final long serialVersionUID = 1L;

    /** 配置主键 */
    private Long configId;

    /** 配置名称 */
    private String configName;

    /** 平台标识（字典 sys_ai_platform） */
    private String platform;

    /** 用途：chat-对话模型（默认） / vision-图片识别模型 */
    private String modelType;

    /** 接口地址 */
    private String baseUrl;

    /** 模型名称 */
    private String model;

    /** API 密钥：入参明文，出参置空 */
    private String apiKey;

    /** 密钥脱敏展示值，如 sk-abc****wxyz */
    private String keyMask;

    /** 超时时间（秒） */
    private Integer timeout;

    /** 是否默认（Y是 N否） */
    private String isDefault;

    /** 状态（0正常 1停用） */
    private String status;

    public Long getConfigId()
    {
        return configId;
    }

    public void setConfigId(Long configId)
    {
        this.configId = configId;
    }

    @NotBlank(message = "配置名称不能为空")
    @Size(min = 0, max = 100, message = "配置名称不能超过100个字符")
    public String getConfigName()
    {
        return configName;
    }

    public void setConfigName(String configName)
    {
        this.configName = configName;
    }

    @NotBlank(message = "平台类型不能为空")
    @Size(min = 0, max = 50, message = "平台类型不能超过50个字符")
    public String getPlatform()
    {
        return platform;
    }

    public void setPlatform(String platform)
    {
        this.platform = platform;
    }

    public String getModelType()
    {
        return modelType;
    }

    public void setModelType(String modelType)
    {
        this.modelType = modelType;
    }

    @NotBlank(message = "接口地址不能为空")
    @Size(min = 0, max = 255, message = "接口地址不能超过255个字符")
    public String getBaseUrl()
    {
        return baseUrl;
    }

    public void setBaseUrl(String baseUrl)
    {
        this.baseUrl = baseUrl;
    }

    @NotBlank(message = "模型名称不能为空")
    @Size(min = 0, max = 100, message = "模型名称不能超过100个字符")
    public String getModel()
    {
        return model;
    }

    public void setModel(String model)
    {
        this.model = model;
    }

    @Size(min = 0, max = 1000, message = "API密钥不能超过1000个字符")
    public String getApiKey()
    {
        return apiKey;
    }

    public void setApiKey(String apiKey)
    {
        this.apiKey = apiKey;
    }

    public String getKeyMask()
    {
        return keyMask;
    }

    public void setKeyMask(String keyMask)
    {
        this.keyMask = keyMask;
    }

    @Min(value = 10, message = "超时时间不能小于10秒")
    @Max(value = 600, message = "超时时间不能大于600秒")
    public Integer getTimeout()
    {
        return timeout;
    }

    public void setTimeout(Integer timeout)
    {
        this.timeout = timeout;
    }

    public String getIsDefault()
    {
        return isDefault;
    }

    public void setIsDefault(String isDefault)
    {
        this.isDefault = isDefault;
    }

    public String getStatus()
    {
        return status;
    }

    public void setStatus(String status)
    {
        this.status = status;
    }

    @Override
    public String toString()
    {
        // 注意：不输出 apiKey，避免密钥进入日志
        return new ToStringBuilder(this, ToStringStyle.MULTI_LINE_STYLE)
                .append("configId", getConfigId())
                .append("configName", getConfigName())
                .append("platform", getPlatform())
                .append("modelType", getModelType())
                .append("baseUrl", getBaseUrl())
                .append("model", getModel())
                .append("keyMask", getKeyMask())
                .append("timeout", getTimeout())
                .append("isDefault", getIsDefault())
                .append("status", getStatus())
                .append("createBy", getCreateBy())
                .append("createTime", getCreateTime())
                .append("updateBy", getUpdateBy())
                .append("updateTime", getUpdateTime())
                .append("remark", getRemark())
                .toString();
    }
}
