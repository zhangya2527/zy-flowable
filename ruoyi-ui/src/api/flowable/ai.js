import request from '@/utils/request'

/**
 * AI 根据自然语言描述生成流程图
 * @param {Object} data { text, history, category }
 */
export function generateFlowByAi(data) {
  return request({
    url: '/flowable/ai/generate',
    method: 'post',
    data: data,
    // 大模型生成较慢，单独放宽超时
    timeout: 180000
  })
}

/** 查询 AI 能力状态（是否已配置 DeepSeek Key） */
export function getAiFlowStatus() {
  return request({
    url: '/flowable/ai/status',
    method: 'get'
  })
}
