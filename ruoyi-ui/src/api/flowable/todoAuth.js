import request from '@/utils/request'
import { listCategory, listCategoryProcDefs } from '@/api/flowable/category'

// 重新导出：流程分类树 / 分类下流程（供授权弹窗树形选择复用）
export { listCategory, listCategoryProcDefs }

// 查询代办授权列表
export function listTodoAuth(query) {
  return request({
    url: '/flowable/todoAuth/list',
    method: 'get',
    params: query
  })
}

// 查询代办授权详情
export function getTodoAuth(authId) {
  return request({
    url: '/flowable/todoAuth/' + authId,
    method: 'get'
  })
}

// 新增代办授权
export function addTodoAuth(data) {
  return request({
    url: '/flowable/todoAuth',
    method: 'post',
    data: data
  })
}

// 修改代办授权
export function updateTodoAuth(data) {
  return request({
    url: '/flowable/todoAuth',
    method: 'put',
    data: data
  })
}

// 启用/停用
export function changeTodoAuthEnabled(data) {
  return request({
    url: '/flowable/todoAuth/enabled',
    method: 'put',
    data: data
  })
}

// 删除代办授权
export function delTodoAuth(authIds) {
  return request({
    url: '/flowable/todoAuth/' + authIds,
    method: 'delete'
  })
}

// 流程定义选项（供流程选择）
export function listDefinitionOptions() {
  return request({
    url: '/flowable/category/definitionOptions',
    method: 'get'
  })
}

// 用户候选（供授权人/代理人选择）
export function listUserOptions(keyword) {
  return request({
    url: '/flowable/node/userOptions',
    method: 'get',
    params: { keyword: keyword }
  })
}
