import request from '@/utils/request'

export function submitStart1(data) {
  return request({
    url: '/generated/flow_7a2b9c4e/start_1/submit',
    method: 'post',
    data: data
  })
}

