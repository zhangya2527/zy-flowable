package com.ruoyi.flowable.domain.dto;

import lombok.Data;

import java.io.Serializable;
import java.util.List;

/**
 * AI 生成流程图的请求参数
 *
 * @author ruoyi
 */
@Data
public class AiFlowGenerateVo implements Serializable {

    private static final long serialVersionUID = 1L;

    /** 用户本次输入的流程描述（追问阶段则是补充说明） */
    private String text;

    /** 历史对话，用于多轮补充（role 取 user/assistant） */
    private List<Message> history;

    /** 可选的流程分类提示，例如 leave */
    private String category;

    /** 会话消息 */
    @Data
    public static class Message implements Serializable {

        private static final long serialVersionUID = 1L;

        /** user / assistant */
        private String role;

        /** 消息内容 */
        private String content;
    }
}
