import request from '@/utils/request'

// 同步获取流程节点信息（含节点状态与已保存的审批人）
export function listFlowNodes(query) {
  return request({
    url: '/flowable/node/list',
    method: 'get',
    params: query
  })
}

// 流程图全部节点（开始/审批/条件/自动/结束，按流程图顺序）
export function listDiagramNodes(query) {
  return request({
    url: '/flowable/node/diagram',
    method: 'get',
    params: query
  })
}

// 保存 / 更新节点审批人
export function saveNodeAssignee(data) {
  return request({
    url: '/flowable/node/assignee',
    method: 'put',
    data: data
  })
}

// 恢复节点默认审批人
export function resetNodeAssignee(params) {
  return request({
    url: '/flowable/node/assignee',
    method: 'delete',
    params: params
  })
}

// 审批人候选用户
export function listAssigneeUsers(query) {
  return request({
    url: '/flowable/node/userOptions',
    method: 'get',
    params: query
  })
}

// 审批人候选角色
export function listAssigneeRoles() {
  return request({
    url: '/flowable/node/roleOptions',
    method: 'get'
  })
}
