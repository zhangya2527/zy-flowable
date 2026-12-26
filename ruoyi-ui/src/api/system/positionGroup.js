import request from '@/utils/request'

/** 查询岗位组列表 */
export function listPositionGroup(query) {
  return request({
    url: '/system/positionGroup/list',
    method: 'get',
    params: query
  })
}

/** 查询岗位组详情 */
export function getPositionGroup(groupId) {
  return request({
    url: '/system/positionGroup/' + groupId,
    method: 'get'
  })
}

/** 新增岗位组 */
export function addPositionGroup(data) {
  return request({
    url: '/system/positionGroup',
    method: 'post',
    data: data
  })
}

/** 修改岗位组 */
export function updatePositionGroup(data) {
  return request({
    url: '/system/positionGroup',
    method: 'put',
    data: data
  })
}

/** 删除岗位组 */
export function delPositionGroup(groupIds) {
  return request({
    url: '/system/positionGroup/' + groupIds,
    method: 'delete'
  })
}

/** 岗位组下拉列表 */
export function optionselectPositionGroup() {
  return request({
    url: '/system/positionGroup/optionselect',
    method: 'get'
  })
}

/** 查询组织树（公司 C -> 部门 D -> 职位 P） */
export function getPositionOrgTree() {
  return request({
    url: '/system/positionGroup/orgTree',
    method: 'get'
  })
}

/** 查询岗位组已配置的职位ID */
export function getPositionGroupConfig(groupId) {
  return request({
    url: '/system/positionGroup/config/' + groupId,
    method: 'get'
  })
}

/** 保存岗位组配置的职位 */
export function savePositionGroupConfig(groupId, positionIds) {
  return request({
    url: '/system/positionGroup/config',
    method: 'put',
    data: { groupId: groupId, positionIds: positionIds }
  })
}
