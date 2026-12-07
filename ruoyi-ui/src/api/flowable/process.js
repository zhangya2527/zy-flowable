import request from '@/utils/request'
import da from "element-ui/src/locale/lang/da";

// 我的发起的流程
export function myProcessList(query) {
  return request({
    url: '/flowable/task/myProcess',
    method: 'get',
    params: query
  })
}

// 流程跟踪：我发起 + 我审批（含转办、加签）合并列表
export function traceList(query) {
  return request({
    url: '/flowable/task/traceList',
    method: 'get',
    params: query
  })
}

export function flowFormData(query) {
  return request({
    url: '/flowable/task/flowFormData',
    method: 'get',
    params: query
  })
}

// 流程实例头部信息（发起公司/发起人/发起日期等）
// procInsId：详情页传；deployId：发起页传（尚未产生流程实例）
export function getProcInsInfo(query) {
  return request({
    url: '/flowable/task/procInsInfo',
    method: 'get',
    params: query
  })
}

export function flowTaskInfo(query) {
  return request({
    url: '/flowable/task/flowTaskInfo',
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

// 取消申请
export function stopProcess(data) {
  return request({
    url: '/flowable/task/stopProcess',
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
