package com.ruoyi.flowable.service;

import com.ruoyi.flowable.domain.dto.AiFlowGenerateVo;
import com.ruoyi.flowable.domain.dto.AiFlowResultVo;

import java.util.Map;

/**
 * AI 流程图生成服务
 *
 * @author ruoyi
 */
public interface IFlowAiService {

    /**
     * 根据自然语言描述生成流程规格与 bpmn20.xml
     *
     * @param vo 请求参数（描述文本 + 历史对话）
     * @return 流程规格；信息不足时 sufficient=false 并返回追问
     */
    AiFlowResultVo generate(AiFlowGenerateVo vo);

    /**
     * 查询 AI 能力状态：是否已配置密钥、当前使用的模型与来源
     */
    Map<String, Object> status();
}
