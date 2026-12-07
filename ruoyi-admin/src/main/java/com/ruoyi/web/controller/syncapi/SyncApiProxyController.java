package com.ruoyi.web.controller.syncapi;

import java.net.URI;
import java.util.LinkedHashMap;
import java.util.Map;

import org.springframework.http.HttpEntity;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpMethod;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.http.client.SimpleClientHttpRequestFactory;
import org.springframework.util.StringUtils;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.client.HttpClientErrorException;
import org.springframework.web.client.HttpServerErrorException;
import org.springframework.web.client.ResourceAccessException;
import org.springframework.web.client.RestTemplate;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.ruoyi.common.core.domain.AjaxResult;

/**
 * 同步接口 HTTP 代理转发
 * 
 * @author ruoyi
 */
@RestController
@RequestMapping("/syncapi")
public class SyncApiProxyController
{
    private static final int DEFAULT_TIMEOUT_MS = 30000;
    private static final int MAX_TIMEOUT_MS = 60000;

    private final ObjectMapper objectMapper = new ObjectMapper();

    /**
     * 转发外部系统接口请求，解决浏览器跨域限制
     */
    @PostMapping("/proxy")
    public AjaxResult proxy(@RequestBody ProxyRequest request)
    {
        if (request == null || !StringUtils.hasText(request.getUrl()))
        {
            return buildResult(false, 0, null, "请求地址不能为空");
        }
        String url = request.getUrl().trim();
        if (!isSupportedUrl(url))
        {
            return buildResult(false, 0, null, "仅支持 http/https 协议的目标地址");
        }

        int timeoutMs = resolveTimeout(request.getTimeoutMs());
        try
        {
            RestTemplate restTemplate = createRestTemplate(timeoutMs);
            HttpHeaders headers = buildHeaders(request.getHeaders(), request.getBody());
            HttpEntity<Object> entity = new HttpEntity<Object>(request.getBody(), headers);
            HttpMethod method = "POST".equalsIgnoreCase(request.getMethod()) ? HttpMethod.POST : HttpMethod.GET;

            ResponseEntity<String> response = restTemplate.exchange(url, method, entity, String.class);
            return buildResult(true, response.getStatusCode().value(), parseBody(response.getBody()), null);
        }
        catch (HttpClientErrorException e)
        {
            return buildResult(true, e.getStatusCode().value(), parseBody(e.getResponseBodyAsString()), null);
        }
        catch (HttpServerErrorException e)
        {
            return buildResult(true, e.getStatusCode().value(), parseBody(e.getResponseBodyAsString()), null);
        }
        catch (ResourceAccessException e)
        {
            if (isTimeout(e))
            {
                return buildResult(false, 0, null, "请求超时");
            }
            return buildResult(false, 0, null, "网络连接失败：" + e.getMessage());
        }
        catch (Exception e)
        {
            return buildResult(false, 0, null, "请求失败：" + e.getMessage());
        }
    }

    /**
     * 创建带连接/读取超时控制的 RestTemplate
     */
    private RestTemplate createRestTemplate(int timeoutMs)
    {
        SimpleClientHttpRequestFactory factory = new SimpleClientHttpRequestFactory();
        factory.setConnectTimeout(timeoutMs);
        factory.setReadTimeout(timeoutMs);
        return new RestTemplate(factory);
    }

    /**
     * 透传请求头；body 为 Map 时补充 JSON 内容类型
     */
    private HttpHeaders buildHeaders(Map<String, String> source, Object body)
    {
        HttpHeaders headers = new HttpHeaders();
        boolean hasContentType = false;
        if (source != null)
        {
            for (Map.Entry<String, String> entry : source.entrySet())
            {
                if (!StringUtils.hasText(entry.getKey()))
                {
                    continue;
                }
                headers.set(entry.getKey(), entry.getValue() == null ? "" : entry.getValue());
                if (HttpHeaders.CONTENT_TYPE.equalsIgnoreCase(entry.getKey()))
                {
                    hasContentType = true;
                }
            }
        }
        if (!hasContentType && body instanceof Map)
        {
            headers.setContentType(MediaType.APPLICATION_JSON);
        }
        return headers;
    }

    /**
     * 仅允许 http/https 协议，拦截 file、jar 等协议
     */
    private boolean isSupportedUrl(String url)
    {
        try
        {
            URI uri = new URI(url);
            String scheme = uri.getScheme();
            return uri.getHost() != null && ("http".equalsIgnoreCase(scheme) || "https".equalsIgnoreCase(scheme));
        }
        catch (Exception e)
        {
            return false;
        }
    }

    private int resolveTimeout(Integer timeoutMs)
    {
        if (timeoutMs == null || timeoutMs <= 0)
        {
            return DEFAULT_TIMEOUT_MS;
        }
        return Math.min(timeoutMs, MAX_TIMEOUT_MS);
    }

    private boolean isTimeout(ResourceAccessException e)
    {
        String message = e.getMessage();
        if (!StringUtils.hasText(message))
        {
            return false;
        }
        String lower = message.toLowerCase();
        return lower.contains("timeout") || lower.contains("timed out");
    }

    /**
     * 目标响应优先解析为 JSON 对象/数组，解析失败时原样返回字符串
     */
    private Object parseBody(String rawBody)
    {
        if (!StringUtils.hasText(rawBody))
        {
            return rawBody;
        }
        try
        {
            return objectMapper.readValue(rawBody, Object.class);
        }
        catch (Exception e)
        {
            return rawBody;
        }
    }

    /**
     * 统一以 code=200 的 AjaxResult 返回，避免前端全局错误提示
     */
    private AjaxResult buildResult(boolean ok, int status, Object body, String error)
    {
        Map<String, Object> data = new LinkedHashMap<String, Object>();
        data.put("ok", ok);
        data.put("status", status);
        data.put("body", body);
        data.put("error", error);
        return AjaxResult.success(data);
    }
}
