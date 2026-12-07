/**
 * 流程主题链接打开逻辑（统一实现）
 *
 * - 已办 / 已发 / 流程跟踪 / 我的申请：打开只读预览页
 * - 待办任务：打开带审批操作的待办详情页
 * 统一携带单号、部署ID、任务ID、流程主题、来源页参数，
 * 统一使用独立浏览器窗口，被拦截时降级为新标签页。
 */
function openFlowWindow (router, path, query, from) {
  const route = router.resolve({
    path: path,
    query: Object.assign({}, query, {
      from: from || '',
      standalone: '1'
    })
  })

  // 先创建空白弹窗再写入地址，避免浏览器把带参数的 open 直接转成标签页
  const width = Math.min(1280, window.screen.availWidth - 80)
  const height = Math.min(800, window.screen.availHeight - 80)
  const left = Math.max(0, (window.screen.availWidth - width) / 2)
  const top = Math.max(0, (window.screen.availHeight - height) / 2)
  const features = `resizable=yes,scrollbars=yes,width=${width},height=${height},left=${left},top=${top}`
  const win = window.open('', '_blank', features)
  if (win) {
    win.opener = null
    win.location.href = route.href
    win.focus()
  } else {
    // 弹窗被浏览器拦截时降级为普通新标签页
    window.open(route.href, '_blank')
  }
}

/** 打开只读流程预览（已办 / 已发 / 流程跟踪 / 我的申请共用） */
export function openFlowPreview (router, row, from) {
  const data = row || {}
  openFlowWindow(router, '/flowable/task/myProcess/detail/index', {
    procInsId: data.procInsId,
    procInstName: data.procInstName,
    deployId: data.deployId,
    taskId: data.taskId
  }, from)
}

/**
 * 打开待办任务审批页（待办列表的流程主题链接专用）
 *
 * 带上审批所需的全部任务参数，确保审批页与列表行数据一致：
 * 流程实例、部署、任务、执行流、节点名称、发起人信息、流程主题。
 */
export function openFlowApproval (router, row, from) {
  const data = row || {}
  openFlowWindow(router, '/flowable/task/todo/detail/index', {
    procInsId: data.procInsId,
    procInstName: data.procInstName,
    deployId: data.deployId,
    taskId: data.taskId,
    executionId: data.executionId,
    taskName: data.taskName,
    startUser: [data.startUserName, data.startDeptName].filter(Boolean).join('-')
  }, from)
}
