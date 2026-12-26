import request from '@/utils/request'

// ===== 公司管理 =====
export function listOrgCompany(query) {
  return request({
    url: '/org/company/list',
    method: 'get',
    params: query
  })
}

export function listOrgCompanyOptions() {
  return request({
    url: '/org/company/options',
    method: 'get'
  })
}

export function getOrgCompany(id) {
  return request({
    url: '/org/company/' + id,
    method: 'get'
  })
}

export function addOrgCompany(data) {
  return request({
    url: '/org/company',
    method: 'post',
    data: data
  })
}

export function updateOrgCompany(data) {
  return request({
    url: '/org/company',
    method: 'put',
    data: data
  })
}

export function delOrgCompany(id) {
  return request({
    url: '/org/company/' + id,
    method: 'delete'
  })
}

// ===== 部门管理 =====
export function listOrgDepartment(query) {
  return request({
    url: '/org/department/list',
    method: 'get',
    params: query
  })
}

export function getOrgDepartment(id) {
  return request({
    url: '/org/department/' + id,
    method: 'get'
  })
}

export function addOrgDepartment(data) {
  return request({
    url: '/org/department',
    method: 'post',
    data: data
  })
}

export function updateOrgDepartment(data) {
  return request({
    url: '/org/department',
    method: 'put',
    data: data
  })
}

export function delOrgDepartment(id) {
  return request({
    url: '/org/department/' + id,
    method: 'delete'
  })
}
