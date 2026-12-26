import request from '@/utils/request'

// 查询流程分类树
export function listCategory(query) {
  return request({
    url: '/flowable/category/list',
    method: 'get',
    params: query
  })
}

// 查询分类详情
export function getCategory(categoryId) {
  return request({
    url: '/flowable/category/' + categoryId,
    method: 'get'
  })
}

// 新增分类（返回新分类ID）
export function addCategory(data) {
  return request({
    url: '/flowable/category',
    method: 'post',
    data: data
  })
}

// 修改分类
export function updateCategory(data) {
  return request({
    url: '/flowable/category',
    method: 'put',
    data: data
  })
}

// 修改展示状态
export function changeCategoryVisible(data) {
  return request({
    url: '/flowable/category/visible',
    method: 'put',
    data: data
  })
}

// 删除分类（级联删除下级）
export function delCategory(categoryId) {
  return request({
    url: '/flowable/category/' + categoryId,
    method: 'delete'
  })
}

// 可绑定的流程定义选项（每个KEY取最新版本）
export function listDefinitionOptions() {
  return request({
    url: '/flowable/category/definitionOptions',
    method: 'get'
  })
}

// 给末级分类绑定流程定义（procDefKey 为空表示解绑）
export function bindCategoryFlow(data) {
  return request({
    url: '/flowable/category/bind',
    method: 'put',
    data: data
  })
}

// 查询分类下已关联的流程列表
export function listCategoryProcDefs(categoryId) {
  return request({
    url: '/flowable/category/' + categoryId + '/procDefs',
    method: 'get'
  })
}

// 给分类绑定流程（支持一分类多流程）
export function bindCategoryProcDef(categoryId, procDefKey) {
  return request({
    url: '/flowable/category/' + categoryId + '/procDefs',
    method: 'post',
    data: { procDefKey: procDefKey }
  })
}

// 解除分类与流程的绑定
export function unbindCategoryProcDef(categoryId, procDefKey) {
  return request({
    url: '/flowable/category/' + categoryId + '/procDefs/' + encodeURIComponent(procDefKey),
    method: 'delete'
  })
}
