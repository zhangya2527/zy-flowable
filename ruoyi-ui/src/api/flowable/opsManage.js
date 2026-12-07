import request from '@/utils/request'

// 全部已发起流程实例（分页）：{ pageNum, pageSize, name, status }
export function instanceList(query) {
  return request({
    url: '/flowable/ops/instanceList',
    method: 'get',
    params: query
  })
}

// 流程实例全部节点及状态（含未来节点）
export function opsNodes(procInsId) {
  return request({
    url: '/flowable/ops/nodes',
    method: 'get',
    params: { procInsId }
  })
}

// 运维换人：{ procInsId, nodeKey, newAssignee, reason }
export function changeAssignee(data) {
  return request({
    url: '/flowable/ops/changeAssignee',
    method: 'post',
    data: data
  })
}
