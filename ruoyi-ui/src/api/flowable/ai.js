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

/**
 * 图片文字识别：上传图片，返回识别出的纯文本
 * @param {File} file 图片文件
 */
export function recognizeImageText(file) {
  const data = new FormData()
  data.append('file', file)
  return request({
    url: '/flowable/ai/ocr',
    method: 'post',
    data,
    // 多模态识别较慢，单独放宽超时；不要手动设置 Content-Type，浏览器会自动带 boundary
    timeout: 180000
  }).then(res => res.data || '')
}

/** 查询图片识别能力状态（是否配置了视觉模型） */
export function getAiOcrStatus() {
  return request({
    url: '/flowable/ai/ocr/status',
    method: 'get'
  })
}
