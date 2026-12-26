package com.ruoyi.system.service.impl;

import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.time.Duration;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.alibaba.fastjson2.JSON;
import com.alibaba.fastjson2.JSONArray;
import com.alibaba.fastjson2.JSONObject;
import com.ruoyi.common.exception.ServiceException;
import com.ruoyi.common.utils.StringUtils;
import com.ruoyi.common.utils.sign.AiKeyCipher;
import com.ruoyi.system.domain.SysAiModelConfig;
import com.ruoyi.system.mapper.SysAiModelConfigMapper;
import com.ruoyi.system.service.ISysAiModelConfigService;

/**
 * 大模型接口密钥配置 服务实现
 *
 * <p>密钥落库前使用 {@link AiKeyCipher} 加密，查询接口统一做脱敏处理。</p>
 *
 * @author ruoyi
 */
@Service
public class SysAiModelConfigServiceImpl implements ISysAiModelConfigService
{
    private static final Logger log = LoggerFactory.getLogger(SysAiModelConfigServiceImpl.class);

    private static final String YES = "Y";

    private static final String NO = "N";

    private static final String STATUS_ENABLED = "0";

    private static final String STATUS_DISABLED = "1";

    @Autowired
    private SysAiModelConfigMapper aiModelConfigMapper;

    @Override
    public List<SysAiModelConfig> selectAiModelConfigList(SysAiModelConfig config)
    {
        List<SysAiModelConfig> list = aiModelConfigMapper.selectAiModelConfigList(config);
        for (SysAiModelConfig item : list)
        {
            desensitize(item);
        }
        return list;
    }

    @Override
    public SysAiModelConfig selectAiModelConfigById(Long configId)
    {
        SysAiModelConfig config = aiModelConfigMapper.selectAiModelConfigById(configId);
        desensitize(config);
        return config;
    }

    @Override
    public SysAiModelConfig selectDefaultConfigForUse()
    {
        SysAiModelConfig config = aiModelConfigMapper.selectDefaultConfig();
        if (config == null)
        {
            return null;
        }
        String plain = AiKeyCipher.decrypt(config.getApiKey());
        if (StringUtils.isEmpty(plain))
        {
            log.warn("大模型配置[{}]的密钥无法解密，请在该配置页面重新填写密钥", config.getConfigName());
            return null;
        }
        config.setApiKey(plain);
        return config;
    }

    @Override
    public SysAiModelConfig selectVisionConfigForUse()
    {
        SysAiModelConfig config = aiModelConfigMapper.selectVisionConfig();
        if (config == null)
        {
            return null;
        }
        String plain = AiKeyCipher.decrypt(config.getApiKey());
        if (StringUtils.isEmpty(plain))
        {
            log.warn("视觉模型配置[{}]的密钥无法解密，请在配置页面重新填写密钥", config.getConfigName());
            return null;
        }
        config.setApiKey(plain);
        return config;
    }

    @Override
    public boolean checkConfigNameUnique(SysAiModelConfig config)
    {
        Long configId = config.getConfigId() == null ? -1L : config.getConfigId();
        SysAiModelConfig exist = aiModelConfigMapper.checkConfigNameUnique(config.getConfigName());
        return exist == null || exist.getConfigId().longValue() == configId.longValue();
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public int insertAiModelConfig(SysAiModelConfig config)
    {
        if (!checkConfigNameUnique(config))
        {
            throw new ServiceException("新增配置'" + config.getConfigName() + "'失败，配置名称已存在");
        }
        if (StringUtils.isEmpty(config.getApiKey()))
        {
            throw new ServiceException("API密钥不能为空");
        }
        validateBaseUrl(config.getBaseUrl());
        normalize(config);

        boolean firstEnabled = aiModelConfigMapper.countEnabled() == 0;
        // 停用或视觉用途的配置不允许作为默认；仅第一条启用的对话配置自动成为默认
        if (STATUS_DISABLED.equals(config.getStatus()) || "vision".equalsIgnoreCase(config.getModelType()))
        {
            config.setIsDefault(NO);
        }
        else if (firstEnabled)
        {
            config.setIsDefault(YES);
        }
        if (YES.equals(config.getIsDefault()))
        {
            aiModelConfigMapper.clearDefault(null);
        }
        config.setApiKey(AiKeyCipher.encrypt(config.getApiKey().trim()));
        return aiModelConfigMapper.insertAiModelConfig(config);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public int updateAiModelConfig(SysAiModelConfig config)
    {
        SysAiModelConfig old = aiModelConfigMapper.selectAiModelConfigById(config.getConfigId());
        if (old == null)
        {
            throw new ServiceException("配置不存在或已被删除");
        }
        if (!checkConfigNameUnique(config))
        {
            throw new ServiceException("修改配置'" + config.getConfigName() + "'失败，配置名称已存在");
        }
        validateBaseUrl(config.getBaseUrl());
        normalize(config);

        if (StringUtils.isEmpty(config.getApiKey()))
        {
            // 留空表示不修改，置 null 让 SQL 跳过 api_key 列
            config.setApiKey(null);
        }
        else
        {
            config.setApiKey(AiKeyCipher.encrypt(config.getApiKey().trim()));
        }
        if (STATUS_DISABLED.equals(config.getStatus()) && YES.equals(config.getIsDefault()))
        {
            config.setIsDefault(NO);
        }
        if (YES.equals(config.getIsDefault()))
        {
            aiModelConfigMapper.clearDefault(config.getConfigId());
        }
        int rows = aiModelConfigMapper.updateAiModelConfig(config);
        ensureDefaultExists();
        return rows;
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public int deleteAiModelConfigByIds(Long[] configIds)
    {
        int rows = aiModelConfigMapper.deleteAiModelConfigByIds(configIds);
        if (rows > 0)
        {
            ensureDefaultExists();
        }
        return rows;
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public int changeStatus(SysAiModelConfig config)
    {
        SysAiModelConfig old = aiModelConfigMapper.selectAiModelConfigById(config.getConfigId());
        if (old == null)
        {
            throw new ServiceException("配置不存在或已被删除");
        }
        if (!STATUS_ENABLED.equals(config.getStatus()) && !STATUS_DISABLED.equals(config.getStatus()))
        {
            throw new ServiceException("状态值不合法");
        }
        SysAiModelConfig patch = new SysAiModelConfig();
        patch.setConfigId(config.getConfigId());
        patch.setStatus(config.getStatus());
        patch.setUpdateBy(config.getUpdateBy());
        if (STATUS_DISABLED.equals(config.getStatus()))
        {
            patch.setIsDefault(NO);
        }
        int rows = aiModelConfigMapper.updateAiModelConfig(patch);
        ensureDefaultExists();
        return rows;
    }

    @Override
    public Map<String, Object> testConnection(Long configId)
    {
        SysAiModelConfig config = aiModelConfigMapper.selectAiModelConfigById(configId);
        if (config == null)
        {
            throw new ServiceException("配置不存在或已被删除");
        }
        String apiKey = AiKeyCipher.decrypt(config.getApiKey());
        if (StringUtils.isEmpty(apiKey))
        {
            throw new ServiceException("密钥无法解密，请在编辑页面重新填写 API 密钥");
        }
        String url = trimEnd(config.getBaseUrl()) + "/models";
        long start = System.currentTimeMillis();
        Map<String, Object> result = new HashMap<>(4);
        try
        {
            HttpClient client = HttpClient.newBuilder().connectTimeout(Duration.ofSeconds(10)).build();
            HttpRequest request = HttpRequest.newBuilder(URI.create(url))
                    .timeout(Duration.ofSeconds(20))
                    .header("Authorization", "Bearer " + apiKey.trim())
                    .GET()
                    .build();
            HttpResponse<String> response = client.send(request, HttpResponse.BodyHandlers.ofString());
            result.put("elapsed", System.currentTimeMillis() - start);
            int status = response.statusCode();
            if (status == 200)
            {
                List<String> models = new ArrayList<>();
                try
                {
                    JSONObject json = JSON.parseObject(response.body());
                    JSONArray data = json == null ? null : json.getJSONArray("data");
                    if (data != null)
                    {
                        for (int i = 0; i < data.size() && models.size() < 10; i++)
                        {
                            String id = data.getJSONObject(i).getString("id");
                            if (id != null)
                            {
                                models.add(id);
                            }
                        }
                    }
                }
                catch (Exception ignore)
                {
                    // 部分网关 /models 返回非标准结构，只要状态码 200 即认为连通
                }
                result.put("success", true);
                result.put("models", models);
                result.put("message", models.isEmpty() ? "连接成功" : "连接成功，可用模型 " + models.size() + " 个");
                return result;
            }
            result.put("success", false);
            if (status == 401 || status == 403)
            {
                result.put("message", "连接失败：密钥无效或无权限（HTTP " + status + "）");
            }
            else if (status == 404)
            {
                result.put("message", "连接失败：接口地址不存在，请确认是否填写到 /v1 层级（HTTP 404）");
            }
            else
            {
                result.put("message", "连接失败：服务返回 HTTP " + status);
            }
            return result;
        }
        catch (java.net.http.HttpTimeoutException e)
        {
            result.put("success", false);
            result.put("message", "连接失败：请求超时，请检查网络或稍后重试");
            return result;
        }
        catch (InterruptedException e)
        {
            Thread.currentThread().interrupt();
            throw new ServiceException("测试连接被中断，请重试");
        }
        catch (Exception e)
        {
            result.put("success", false);
            result.put("message", "连接失败：" + e.getMessage());
            return result;
        }
    }

    /**
     * 脱敏：先算出掩码，再把明文/密文清空，保证任何查询接口都不会返回密钥
     */
    private void desensitize(SysAiModelConfig config)
    {
        if (config == null)
        {
            return;
        }
        config.setKeyMask(AiKeyCipher.mask(config.getApiKey()));
        config.setApiKey(null);
    }

    /**
     * 补齐默认配置：删除 / 停用默认配置后，自动把最近更新的启用配置设为默认，避免 AI 功能整体不可用
     */
    private void ensureDefaultExists()
    {
        if (aiModelConfigMapper.selectDefaultConfig() != null)
        {
            return;
        }
        SysAiModelConfig latest = aiModelConfigMapper.selectLatestEnabled();
        if (latest == null)
        {
            return;
        }
        SysAiModelConfig patch = new SysAiModelConfig();
        patch.setConfigId(latest.getConfigId());
        patch.setIsDefault(YES);
        patch.setUpdateBy("system");
        aiModelConfigMapper.updateAiModelConfig(patch);
    }

    /**
     * 补默认值：状态 / 默认标记 / 超时
     */
    private void normalize(SysAiModelConfig config)
    {
        if (StringUtils.isEmpty(config.getPlatform()))
        {
            config.setPlatform("deepseek");
        }
        if (StringUtils.isEmpty(config.getModelType()))
        {
            config.setModelType("chat");
        }
        config.setModelType(config.getModelType().trim());
        // 视觉模型不参与「全局默认」竞争，避免清掉现有对话模型的默认配置
        if ("vision".equalsIgnoreCase(config.getModelType()))
        {
            config.setModelType("vision");
            config.setIsDefault(NO);
        }
        else
        {
            config.setModelType("chat");
        }
        config.setConfigName(config.getConfigName() == null ? null : config.getConfigName().trim());
        config.setBaseUrl(trimEnd(config.getBaseUrl()));
        config.setModel(config.getModel() == null ? null : config.getModel().trim());
        if (config.getTimeout() == null || config.getTimeout() < 10)
        {
            config.setTimeout(120);
        }
        if (StringUtils.isEmpty(config.getStatus()))
        {
            config.setStatus(STATUS_ENABLED);
        }
        if (StringUtils.isEmpty(config.getIsDefault()))
        {
            config.setIsDefault(NO);
        }
    }

    /**
     * 校验接口地址必须是 http/https 且带域名
     */
    private void validateBaseUrl(String baseUrl)
    {
        if (StringUtils.isEmpty(baseUrl))
        {
            throw new ServiceException("接口地址不能为空");
        }
        String value = baseUrl.trim();
        try
        {
            URI uri = new URI(value);
            String scheme = uri.getScheme();
            if (scheme == null || !("http".equalsIgnoreCase(scheme) || "https".equalsIgnoreCase(scheme)))
            {
                throw new ServiceException("接口地址必须以 http:// 或 https:// 开头");
            }
            if (uri.getHost() == null)
            {
                throw new ServiceException("接口地址格式不正确，请填写完整域名");
            }
        }
        catch (java.net.URISyntaxException e)
        {
            throw new ServiceException("接口地址格式不正确：" + value);
        }
    }

    private String trimEnd(String url)
    {
        if (url == null)
        {
            return null;
        }
        String value = url.trim();
        while (value.endsWith("/"))
        {
            value = value.substring(0, value.length() - 1);
        }
        return value;
    }
}
