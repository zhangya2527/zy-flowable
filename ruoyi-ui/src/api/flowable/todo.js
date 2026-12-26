import request from '@/utils/request'
import da from "element-ui/src/locale/lang/da";

// 查询待办任务列表
export function todoList(query) {
  return request({
    url: '/flowable/task/todoList',
    method: 'get',
    params: query
  })
}

// 完成任务
export function complete(data) {
  return request({
    url: '/flowable/task/complete',
    method: 'post',
    data: data
  })
}

// 委派任务
export function delegate(data) {
  return request({
    url: '/flowable/task/delegate',
    method: 'post',
    data: data
  })
}

// 退回任务
export function returnTask(data) {
  return request({
    url: '/flowable/task/return',
    method: 'post',
    data: data
  })
}

// 驳回任务
export function rejectTask(data) {
  return request({
    url: '/flowable/task/reject',
    method: 'post',
    data: data
  })
}

// 可退回任务列表
export function returnList(data) {
  return request({
    url: '/flowable/task/returnList',
    method: 'post',
    data: data
  })
}

// 下一节点
export function getNextFlowNode(data) {
  return request({
    url: '/flowable/task/nextFlowNode',
    method: 'post',
    data: data
  })
}

// 下一节点
export function getNextFlowNodeByStart(data) {
  return request({
    url: '/flowable/task/nextFlowNodeByStart',
    method: 'post',
    data: data
  })
}

// 部署流程实例
export function deployStart(deployId) {
  return request({
    url: '/flowable/process/startFlow/' + deployId,
    method: 'get',
  })
}

// 查询流程定义详细
export function getDeployment(id) {
  return request({
    url: '/system/deployment/' + id,
    method: 'get'
  })
}

// 新增流程定义
export function addDeployment(data) {
  return request({
    url: '/system/deployment',
    method: 'post',
    data: data
  })
}

// 修改流程定义
export function updateDeployment(data) {
  return request({
    url: '/system/deployment',
    method: 'put',
    data: data
  })
}

// 删除流程定义
export function delDeployment(id) {
  return request({
    url: '/system/deployment/' + id,
    method: 'delete'
  })
}

// 导出流程定义
export function exportDeployment(query) {
  return request({
    url: '/system/deployment/export',
    method: 'get',
    params: query
  })
}
// 流程节点表单
export function flowTaskForm(query) {
  return request({
    url: '/flowable/task/flowTaskForm',
    method: 'get',
    params: query
  })
}

// 转办任务
export function assignTask(data) {
  return request({
    url: '/flowable/task/assignTask',
    method: 'post',
    data: data
  })
}

// 加签邀请（邀请其他人参与当前任务并给出意见）
export function addSign(data) {
  return request({
    url: '/flowable/task/addSign',
    method: 'post',
    data: data
  })
}

// 查询加签记录
export function addSignList(procInsId) {
  return request({
    url: '/flowable/task/addSignList',
    method: 'get',
    params: { procInsId: procInsId }
  })
}

// 查询任务当前状态
export function taskStatus(taskId) {
  return request({
    url: '/flowable/task/taskStatus',
    method: 'get',
    params: { taskId: taskId }
  })
}

// 中止流程（仅驳回到起始节点时可用，幂等）
export function abortProcess(data) {
  return request({
    url: '/flowable/task/abortProcess',
    method: 'post',
    data: data
  })
}
