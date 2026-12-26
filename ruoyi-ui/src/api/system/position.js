import request from '@/utils/request'

// 查询职位列表
export function listPosition(query) {
  return request({
    url: '/system/position/list',
    method: 'get',
    params: query
  })
}

// 查询职位详细
export function getPosition(positionId) {
  return request({
    url: '/system/position/' + positionId,
    method: 'get'
  })
}

// 新增职位
export function addPosition(data) {
  return request({
    url: '/system/position',
    method: 'post',
    data: data
  })
}

// 修改职位
export function updatePosition(data) {
  return request({
    url: '/system/position',
    method: 'put',
    data: data
  })
}

// 删除职位
export function delPosition(positionIds) {
  return request({
    url: '/system/position/' + positionIds,
    method: 'delete'
  })
}

// 查询职位下拉列表（供审批配置使用）
export function optionPositionSelect() {
  return request({
    url: '/system/position/optionselect',
    method: 'get'
  })
}

// 查询已配置人员的职位下拉列表（供用户管理「默认职位」使用）
// 传入 userId 时仅返回该用户已配置的职位
export function configuredPositionSelect(userId) {
  return request({
    url: '/system/position/configuredOptionselect',
    method: 'get',
    params: userId != null ? { userId } : {}
  })
}

// 查询人员列表分配（员工列表 + 当前职位分配状态）
export function listPositionEmployees(query) {
  return request({
    url: '/system/position/employees',
    method: 'get',
    params: query
  })
}

// 查询职位已配置的人员ID
export function getPositionUsers(positionId) {
  return request({
    url: '/system/position/users/' + positionId,
    method: 'get'
  })
}

// 保存职位对应人员
export function savePositionUsers(data) {
  return request({
    url: '/system/position/users',
    method: 'post',
    data: data
  })
}
