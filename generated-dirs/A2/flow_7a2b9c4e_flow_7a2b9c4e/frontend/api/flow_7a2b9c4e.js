import request from '@/utils/request'

// 流程 KEY：flow_7a2b9c4e，由「生成自定义文件目录」生成
export function submitStart1(data) {
  return request({ url: '/generated/flow_7a2b9c4e/start_1/submit', method: 'post', data })
}

export function submitTask1(data) {
  return request({ url: '/generated/flow_7a2b9c4e/task_1/submit', method: 'post', data })
}

export function submitTask2(data) {
  return request({ url: '/generated/flow_7a2b9c4e/task_2/submit', method: 'post', data })
}

export function submitEnd1(data) {
  return request({ url: '/generated/flow_7a2b9c4e/end_1/submit', method: 'post', data })
}

