import request from '@/utils/request'

// 按末级流程分类加载自定义配置（含节点）
export function getCustomConfig(categoryId) {
  return request({
    url: '/flowable/customConfig/category/' + categoryId,
    method: 'get'
  })
}

// 保存流程与节点配置草稿
export function saveCustomConfig(data) {
  return request({
    url: '/flowable/customConfig',
    method: 'post',
    data: data
  })
}

// 删除流程自定义配置
export function deleteCustomConfig(configId) {
  return request({
    url: '/flowable/customConfig/' + configId,
    method: 'delete'
  })
}

// 校验并发布配置
export function publishCustomConfig(configId) {
  return request({
    url: '/flowable/customConfig/' + configId + '/publish',
    method: 'post'
  })
}

// 生成自定义前后台代码
export function generateCustomCode(configId) {
  return request({
    url: '/flowable/customConfig/' + configId + '/generate',
    method: 'post'
  })
}

// 生成自定义文件目录（按流程名与节点参数）
export function generateCustomDirectories(configId) {
  return request({
    url: '/flowable/customConfig/' + configId + '/generateDirs',
    method: 'post'
  })
}

// 导出配置包
export function exportCustomConfig(configId) {
  return request({
    url: '/flowable/customConfig/' + configId + '/export',
    method: 'get'
  })
}

// 导入配置包
export function importCustomConfig(data) {
  return request({
    url: '/flowable/customConfig/import',
    method: 'post',
    data: data
  })
}

// 运行时读取已发布配置
export function getCustomRuntime(params) {
  return request({
    url: '/flowable/customConfig/runtime',
    method: 'get',
    params: params
  })
}

// 查询发布版本
export function listCustomReleases(configId) {
  return request({
    url: '/flowable/customConfig/' + configId + '/releases',
    method: 'get'
  })
}

// 回滚发布版本
export function rollbackCustomRelease(releaseId) {
  return request({
    url: '/flowable/customConfig/releases/' + releaseId + '/rollback',
    method: 'post'
  })
}
