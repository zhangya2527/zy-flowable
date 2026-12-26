import { startIdentities } from '@/api/flowable/definition'

/** 发起身份在发起载荷中的保留键：值为所选身份的 positionId */
export const START_IDENTITY_KEY = '__startIdentity'

/**
 * 统一处理流程发起前的身份判断与确认：
 * - 仅一个职位身份（或无职位配置）时直接返回，不弹确认框，保持原有发起流程；
 * - 多个职位身份时弹出确认框，取消则 reject，终止发起且不提交数据。
 * - 身份接口异常时降级为不传身份，由后端按默认职位处理，不阻断既有流程。
 */
export function confirmFlowStartIdentity(dialogRef) {
  return startIdentities().then(res => {
    const list = (res && res.data) || []
    if (list.length <= 1) {
      return Promise.resolve(list[0] || null)
    }
    if (!dialogRef || typeof dialogRef.confirm !== 'function') {
      return Promise.resolve(null)
    }
    return dialogRef.confirm(list)
  }).catch(err => {
    if (err && err.message === 'cancel') {
      return Promise.reject(err)
    }
    return Promise.resolve(null)
  })
}
