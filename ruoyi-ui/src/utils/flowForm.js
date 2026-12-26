/**
 * 流程表单与审批历史公共处理逻辑
 *
 * 四个任务列表打开的预览页、待办任务处理页共用本文件，
 * 避免各处重复维护表单去重、主题过滤与历史数据派生逻辑。
 */

/** 流程主题已在公共头部统一展示，表单区不再重复定义 */
function isSubjectWidget (widget) {
  if (!widget || typeof widget !== 'object') {
    return false
  }
  const label = String(widget.label || widget.name || '')
  const key = String(widget.key || widget.model || '')
  return label === '主题' || label === '流程主题' ||
    key === 'subject' || key === 'processSubject' || key === '__processSubject'
}

/** 取容器内的子控件列表，兼容 v-form 的 grid / table / tabs 结构 */
function childLists (widget) {
  const lists = []
  if (Array.isArray(widget.widgetList)) {
    lists.push(widget.widgetList)
  }
  ;['columns', 'tabs'].forEach(prop => {
    const items = widget[prop]
    if (!Array.isArray(items)) {
      return
    }
    items.forEach(item => {
      if (item && Array.isArray(item.widgetList)) {
        lists.push(item.widgetList)
      }
    })
  })
  return lists
}

/** 结构签名：同层级内结构完全一致的容器（即使字段 key 不同）视为重复块 */
function widgetSignature (widget) {
  const type = String(widget.type || '')
  const label = String(widget.label || widget.name || '')
  const children = childLists(widget)
  if (!children.length) {
    return [type, label, widget.key || widget.model || ''].join('|')
  }
  const childSignatures = []
  children.forEach(list => {
    list.forEach(child => {
      if (child && typeof child === 'object') {
        childSignatures.push(widgetSignature(child))
      }
    })
  })
  return [type, label, childSignatures.join(',')].join('|')
}

/**
 * 规范化表单 JSON：
 * 1. 移除表单中重复定义的「流程主题」字段（头部统一维护）
 * 2. 同一层级内按字段标识、结构签名去重，解决表单块重复出现
 * 3. 返回深拷贝副本，不改动流程变量中的原始表单数据
 */
export function normalizeFormJson (formJson) {
  if (!formJson || typeof formJson !== 'object') {
    return null
  }
  let cloned
  try {
    cloned = JSON.parse(JSON.stringify(formJson))
  } catch (e) {
    cloned = Object.assign({}, formJson)
  }

  const walk = list => {
    if (!Array.isArray(list)) {
      return []
    }
    const seen = new Set()
    return list.filter(widget => {
      if (!widget || typeof widget !== 'object') {
        return false
      }
      if (isSubjectWidget(widget)) {
        return false
      }
      childLists(widget).forEach(children => {
        const normalized = walk(children)
        children.splice(0, children.length, ...normalized)
      })
      const signature = widgetSignature(widget)
      if (seen.has(signature)) {
        return false
      }
      seen.add(signature)
      return true
    })
  }

  cloned.widgetList = walk(cloned.widgetList || [])
  return cloned
}

/**
 * 由流转记录派生「审批历史记录参考」表格数据。
 * 只做展示归一化，不修改原始流转记录。
 */
export function buildHistoryReferenceList (flowRecordList) {
  const list = (flowRecordList || []).map(item => {
    const type = item.comment && item.comment.type
    const commentText = item.comment ? (item.comment.comment || '') : ''
    let result = '处理中'
    let resultType = 'info'
    if (type === '3') { result = '驳回'; resultType = 'danger' }
    else if (type === '2') { result = '退回'; resultType = 'danger' }
    else if (type === '6') { result = '终止'; resultType = 'danger' }
    else if (type === '5') { result = '转办'; resultType = 'warning' }
    else if (type === '8') { result = '加签'; resultType = 'warning' }
    else if (type === '7') { result = '沟通'; resultType = 'info' }
    else if (type === '11' || commentText === '申请人重新提交') { result = '重新提交'; resultType = 'primary' }
    else if (type === '12' || commentText === '已知会') { result = '已知会'; resultType = 'info' }
    else if (item.finishTime) { result = '通过'; resultType = 'success' }
    return {
      taskName: item.taskName || '—',
      assigneeName: item.assigneeName || item.candidate || '—',
      deptName: item.deptName || '',
      comment: commentText,
      result: result,
      resultType: resultType,
      finishTime: item.finishTime || item.createTime || '',
      // 当前节点尚未办理且未留下意见，属于空行，不参与展示
      pending: !item.finishTime && !commentText
    }
  })
  return list
    .filter(item => !item.pending)
    .sort((a, b) => {
      if (!a.finishTime && !b.finishTime) return 0
      if (!a.finishTime) return 1
      if (!b.finishTime) return -1
      return a.finishTime.localeCompare(b.finishTime)
    })
}
