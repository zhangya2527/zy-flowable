package com.ruoyi.web.controller.syncapi;

import java.util.Map;

/**
 * HTTP 代理转发请求参数
 * 
 * @author ruoyi
 */
public class ProxyRequest
{
    /** 目标地址，仅允许 http/https 协议 */
    private String url;

    /** 请求方式：GET 或 POST */
    private String method;

    /** 请求体，可为 Map 或字符串 */
    private Object body;

    /** 请求头 */
    private Map<String, String> headers;

    /** 超时时间（毫秒），默认 30000，上限 60000 */
    private Integer timeoutMs;

    public String getUrl()
    {
        return url;
    }

    public void setUrl(String url)
    {
        this.url = url;
    }

    public String getMethod()
    {
        return method;
    }

    public void setMethod(String method)
    {
        this.method = method;
    }

    public Object getBody()
    {
        return body;
    }

    public void setBody(Object body)
    {
        this.body = body;
    }

    public Map<String, String> getHeaders()
    {
        return headers;
    }

    public void setHeaders(Map<String, String> headers)
    {
        this.headers = headers;
    }

    public Integer getTimeoutMs()
    {
        return timeoutMs;
    }

    public void setTimeoutMs(Integer timeoutMs)
    {
        this.timeoutMs = timeoutMs;
    }
}
