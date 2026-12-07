/**
 * 流程节点配置 —— 数据适配
 *
 * 节点本身来自流程定义（/flowable/node/diagram），这里只负责：
 * 1. 把接口节点补成节点表单需要的字段结构；
 * 2. 提供「分配字段」页签的示例字段（字段与表单引擎的映射尚未接入）。
 */

// 节点类别文案
export const CATEGORY_LABEL = {
  start: '开始',
  approval: '审批',
  condition: '条件',
  auto: '自动',
  end: '结束'
}

// 节点类别对应的标签颜色（el-tag type）
export const CATEGORY_TAG_TYPE = {
  start: 'info',
  approval: 'primary',
  condition: 'warning',
  auto: 'success',
  end: 'info'
}

/**
 * 由流程图节点生成节点表单数据
 * @param {Object} diagramNode 接口返回的节点 { nodeKey, nodeName, nodeCategory, sort, assigneeText }
 * @param {Object} flow 所属流程 { flowKey }
 */
export function buildNodeInfo(diagramNode, flow) {
  const category = diagramNode.nodeCategory
  const startOrEnd = category === 'start' || category === 'end'
  return {
    flowName: flow ? flow.flowKey : '',
    tableName: '',
    customCode: '0',
    customCodeName: '',
    alias: diagramNode.nodeKey,
    sort: String(diagramNode.sort),
    isApplicant: category === 'start' ? '1' : '0',
    nodeType: '',
    allowRepeatSkip: '1',
    nodeCategory: category,
    allowAuto: category === 'condition' || category === 'auto' ? '1' : '0',
    formPrint: '0',
    pageTitle: diagramNode.nodeName,
    customPage: '1',
    customPageName: '',
    description: diagramNode.nodeName,
    sendSms: '0',
    params: diagramNode.nodeKey || '',
    deadline: '',
    hasStartAction: '0',
    hasDraft: '0',
    inEfficiency: startOrEnd ? '0' : '1',
    // 其它页签的占位数据
    children: [],
    approvalType: 'single',
    passRate: '100',
    assigneeScope: 'role',
    assigneeNames: diagramNode.assigneeText ? [diagramNode.assigneeText] : [],
    remindHours: '',
    remindWay: ['站内信'],
    fields: []
  }
}

// 「分配字段」页签的示例字段（字段来源尚未接入表单引擎）
export const fieldDemoList = [
  { field: 'applyNo', label: '申请单号', widget: '单行文本', width: '160', visible: true, required: true },
  { field: 'applicant', label: '申请人', widget: '人员选择', width: '120', visible: true, required: true },
  { field: 'deptName', label: '申请部门', widget: '部门选择', width: '160', visible: true, required: true },
  { field: 'applyDate', label: '申请日期', widget: '日期', width: '140', visible: true, required: true },
  { field: 'amount', label: '金额（元）', widget: '数字', width: '120', visible: true, required: true },
  { field: 'reason', label: '申请事由', widget: '多行文本', width: '240', visible: true, required: false },
  { field: 'attachment', label: '附件', widget: '上传', width: '160', visible: true, required: false },
  { field: 'remark', label: '备注', widget: '多行文本', width: '200', visible: false, required: false }
]
