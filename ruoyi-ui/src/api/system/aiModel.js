import request from '@/utils/request'

// 查询大模型配置列表
export function listAiModel(query) {
  return request({
    url: '/system/aiModel/list',
    method: 'get',
    params: query
  })
}

// 查询大模型配置详情（密钥脱敏）
export function getAiModel(configId) {
  return request({
    url: '/system/aiModel/' + configId,
    method: 'get'
  })
}

// 新增大模型配置
export function addAiModel(data) {
  return request({
    url: '/system/aiModel',
    method: 'post',
    data: data
  })
}

// 修改大模型配置
export function updateAiModel(data) {
  return request({
    url: '/system/aiModel',
    method: 'put',
    data: data
  })
}

// 修改状态
export function changeAiModelStatus(configId, status) {
  return request({
    url: '/system/aiModel/changeStatus',
    method: 'put',
    data: { configId, status }
  })
}

// 删除大模型配置
export function delAiModel(configId) {
  return request({
    url: '/system/aiModel/' + configId,
    method: 'delete'
  })
}

// 测试连通性
export function testAiModel(configId) {
  return request({
    url: '/system/aiModel/test/' + configId,
    method: 'post'
  })
}
