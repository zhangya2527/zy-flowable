/**
 * 流程图只读解析：把 BPMN XML 转成「审批路径」结构。
 *
 * 用途：发起流程前，以只读方式展示完整审批路径
 *  - 节点顺序、节点名称、审批人 / 候选角色
 *  - 条件分支的条件表达式与默认分支
 *  - 结合当前表单取值，推算出本次实际会经过的节点（用于高亮）
 *
 * 与 flowParam.js 一样，这里只做纯计算，不依赖 Vue / 接口，便于单元测试。
 */

import { evaluateCondition } from './flowParam'

/** Flowable 扩展命名空间，办理人属性都在这个命名空间下 */
const FLOWABLE_NS = 'http://flowable.org/bpmn'

/** 网关类型：这些节点会产生「分支」 */
const GATEWAY_TYPES = [
  'exclusiveGateway',
  'inclusiveGateway',
  'parallelGateway',
  'eventBasedGateway',
  'complexGateway'
]

/** 节点类型 → 展示信息 */
const TYPE_META = {
  startEvent: { label: '开始', icon: 'el-icon-video-play', kind: 'start' },
  endEvent: { label: '结束', icon: 'el-icon-switch-button', kind: 'end' },
  userTask: { label: '审批节点', icon: 'el-icon-user', kind: 'task' },
  manualTask: { label: '人工任务', icon: 'el-icon-edit-outline', kind: 'task' },
  serviceTask: { label: '系统任务', icon: 'el-icon-cpu', kind: 'task' },
  scriptTask: { label: '脚本任务', icon: 'el-icon-document', kind: 'task' },
  businessRuleTask: { label: '规则任务', icon: 'el-icon-set-up', kind: 'task' },
  receiveTask: { label: '等待任务', icon: 'el-icon-time', kind: 'task' },
  sendTask: { label: '发送任务', icon: 'el-icon-message', kind: 'task' },
  callActivity: { label: '子流程', icon: 'el-icon-folder-opened', kind: 'task' },
  subProcess: { label: '子流程', icon: 'el-icon-folder', kind: 'task' },
  exclusiveGateway: { label: '条件分支', icon: 'el-icon-s-operation', kind: 'gateway' },
  inclusiveGateway: { label: '条件分支', icon: 'el-icon-s-operation', kind: 'gateway' },
  parallelGateway: { label: '并行分支', icon: 'el-icon-s-grid', kind: 'gateway' },
  eventBasedGateway: { label: '事件分支', icon: 'el-icon-s-operation', kind: 'gateway' },
  complexGateway: { label: '复杂分支', icon: 'el-icon-s-operation', kind: 'gateway' },
  intermediateCatchEvent: { label: '等待事件', icon: 'el-icon-time', kind: 'event' },
  intermediateThrowEvent: { label: '触发事件', icon: 'el-icon-position', kind: 'event' },
  boundaryEvent: { label: '边界事件', icon: 'el-icon-warning-outline', kind: 'event' }
}

const DEFAULT_META = { label: '流程节点', icon: 'el-icon-document', kind: 'task' }

/** process 下的非节点元素，解析时跳过 */
const NON_NODE_ELEMENTS = new Set([
  'sequenceFlow',
  'documentation',
  'extensionElements',
  'laneSet',
  'dataObject',
  'dataObjectReference',
  'textAnnotation',
  'association',
  'property',
  'ioSpecification'
])

/** 递归 / 环路的保护上限，避免异常流程图把页面拖死 */
const MAX_DEPTH = 40
const MAX_VISIT = 500

/** 常见角色键的中文兜底，避免接口不可用时只显示英文 key */
const ROLE_LABELS = {
  admin: '管理员',
  common: '普通角色'
}

/**
 * 读取节点类型的展示信息
 */
export function nodeTypeMeta (type) {
  return TYPE_META[type] || DEFAULT_META
}

export function isGatewayType (type) {
  return GATEWAY_TYPES.indexOf(type) >= 0
}

/**
 * 解析 BPMN XML，得到节点、连线与索引
 *
 * @param {string} xmlText BPMN 2.0 XML
 * @returns {Object} graph
 */
export function parseFlowPath (xmlText) {
  const graph = {
    process: { id: '', name: '', documentation: '' },
    nodes: [],
    flows: [],
    nodeMap: {},
    outgoing: {},
    incoming: {},
    start: '',
    ends: [],
    warnings: [],
    error: ''
  }

  if (!xmlText || typeof xmlText !== 'string') {
    graph.error = '未获取到流程图内容'
    return graph
  }
  if (typeof DOMParser === 'undefined') {
    graph.error = '当前环境不支持解析流程图'
    return graph
  }

  let doc = null
  try {
    doc = new DOMParser().parseFromString(xmlText, 'text/xml')
  } catch (e) {
    graph.error = '流程图解析失败，请检查流程定义是否正常'
    return graph
  }
  if (!doc || hasParseError(doc)) {
    graph.error = '流程图解析失败，请检查流程定义是否正常'
    return graph
  }

  const processEl = firstByLocalName(doc, 'process')
  if (!processEl) {
    graph.error = '未找到流程定义（process）节点'
    return graph
  }
  graph.process.id = processEl.getAttribute('id') || ''
  graph.process.name = processEl.getAttribute('name') || graph.process.id
  graph.process.documentation = readDocumentation(processEl)

  // 只取 process 的直接子节点，避免把子流程内部节点重复算进来
  directChildren(processEl).forEach(el => {
    const type = localName(el)
    if (type === 'sequenceFlow') {
      const flow = readFlow(el)
      if (flow.id) {
        graph.flows.push(flow)
      }
      return
    }
    if (NON_NODE_ELEMENTS.has(type)) {
      return
    }
    const node = readNode(el, type)
    if (!node.id) {
      return
    }
    graph.nodes.push(node)
    graph.nodeMap[node.id] = node
  })

  graph.flows.forEach(flow => {
    ;(graph.outgoing[flow.sourceRef] || (graph.outgoing[flow.sourceRef] = [])).push(flow)
    ;(graph.incoming[flow.targetRef] || (graph.incoming[flow.targetRef] = [])).push(flow)
  })

  // 网关的默认分支只有 id，回查到连线上做标记
  graph.nodes.forEach(node => {
    if (!node.defaultFlowId) {
      return
    }
    const flow = graph.flows.find(item => item.id === node.defaultFlowId)
    if (flow) {
      flow.isDefault = true
    }
  })

  const startNode = graph.nodes.find(node => node.type === 'startEvent')
  graph.start = startNode ? startNode.id : ''
  graph.ends = graph.nodes.filter(node => node.type === 'endEvent').map(node => node.id)

  if (!graph.start) {
    graph.warnings.push('流程缺少开始节点，审批路径可能不完整')
  }
  if (!graph.ends.length) {
    graph.warnings.push('流程缺少结束节点，审批路径可能不完整')
  }
  return graph
}

/**
 * 把图结构展开成可渲染的路径树
 *
 * 线性节点直接串起来；网关展开成多个分支，若各分支最终汇合到同一节点，
 * 汇合后的公共路径只在分支之后渲染一次，避免重复。
 *
 * @param {Object} graph parseFlowPath 的结果
 * @returns {{steps: Array, taskCount: number, gatewayCount: number}}
 */
export function buildPathTree (graph) {
  const result = { steps: [], taskCount: 0, gatewayCount: 0 }
  if (!graph || graph.error || !graph.start) {
    return result
  }
  result.steps = walk(graph, graph.start, new Set(), 0, '')

  const taskIds = {}
  const gatewayIds = {}
  collectTree(result.steps, taskIds, gatewayIds)
  result.taskCount = Object.keys(taskIds).length
  result.gatewayCount = Object.keys(gatewayIds).length
  return result
}

/**
 * 结合当前表单取值，推算本次会经过的节点与分支
 *
 * @param {Object} graph parseFlowPath 的结果
 * @param {Object} values 参数取值，key 为变量名
 * @returns {{nodeIds: Set, flowIds: Set, decisions: Object, unknown: Object, known: boolean}}
 */
export function resolveActivePath (graph, values) {
  const nodeIds = new Set()
  const flowIds = new Set()
  const decisions = {}
  const unknown = {}

  if (!graph || graph.error || !graph.start) {
    return { nodeIds, flowIds, decisions, unknown, known: false }
  }

  const queue = [graph.start]
  let guard = 0
  while (queue.length && guard++ < MAX_VISIT) {
    const id = queue.shift()
    if (!id || nodeIds.has(id)) {
      continue
    }
    const node = graph.nodeMap[id]
    if (!node) {
      continue
    }
    nodeIds.add(id)
    if (node.type === 'endEvent') {
      continue
    }
    const flows = graph.outgoing[id] || []
    if (!flows.length) {
      continue
    }
    if (isGatewayType(node.type) && flows.length > 1) {
      const picked = pickFlows(node, flows, values, decisions, unknown)
      picked.forEach(flow => {
        flowIds.add(flow.id)
        queue.push(flow.targetRef)
      })
      continue
    }
    flowIds.add(flows[0].id)
    queue.push(flows[0].targetRef)
  }

  return { nodeIds, flowIds, decisions, unknown, known: nodeIds.size > 0 }
}

/**
 * 汇总分支条件的走向说明，供预览头部提示
 */
export function describePathStatus (graph, path) {
  if (!graph || graph.error) {
    return { type: 'info', text: '' }
  }
  if (!path || !path.known) {
    return { type: 'info', text: '填写判定参数后，将高亮本次实际走向' }
  }
  const unknown = path.unknown || {}
  const gateways = Object.keys(unknown)
  if (gateways.length) {
    const pending = gateways.some(id => unknown[id] === 'unknown')
    return pending
      ? { type: 'warning', text: '部分条件参数尚未填写，走向暂时无法确定' }
      : { type: 'warning', text: '当前取值不满足任何分支条件，请调整判定参数' }
  }
  return { type: 'success', text: '已按当前填写内容高亮本次审批路径' }
}

/**
 * 解析办理人配置：发起人、指定人员、候选用户、候选角色
 *
 * @param {Object} node 节点
 * @param {Object} values 参数取值（支持 ${approver} 这类动态办理人）
 * @param {Object} roleMap 角色 key → 角色名称
 * @returns {{items: Array, text: string, missing: boolean}}
 */
export function resolveAssignees (node, values, roleMap) {
  const items = []
  if (!node) {
    return { items, text: '', missing: false }
  }
  const assignee = String(node.assignee || '').trim()
  if (assignee) {
    if (/\$\{\s*initiator\s*\}/i.test(assignee)) {
      items.push({ type: 'initiator', label: '发起人', text: '发起人（提交人）' })
    } else {
      const dynamic = assignee.match(/^\$\{\s*([A-Za-z_$][\w$]*)\s*\}$/)
      const resolved = dynamic ? (values || {})[dynamic[1]] : undefined
      if (dynamic && resolved !== undefined && resolved !== null && resolved !== '') {
        items.push({ type: 'expression', label: '办理人', text: '办理人：' + resolved })
      } else if (dynamic) {
        items.push({ type: 'expression', label: '办理人', text: '办理人：发起时按「' + dynamic[1] + '」确定' })
      } else {
        items.push({ type: 'assignee', label: '办理人', text: '指定人员：' + assignee })
      }
    }
  }

  splitValues(node.candidateUsers).forEach(user => {
    items.push({ type: 'user', label: '候选用户', text: '用户：' + user })
  })
  splitValues(node.candidateGroups).forEach(group => {
    const name = (roleMap && roleMap[group]) || ROLE_LABELS[group] || group
    items.push({ type: 'role', label: '候选角色', text: '角色：' + name, key: group })
  })

  const isUserTask = node.type === 'userTask' || node.type === 'manualTask'
  const missing = isUserTask && items.length === 0
  return {
    items,
    text: items.map(item => item.text).join(' 或 '),
    missing
  }
}

/* ------------------------------ 内部实现 ------------------------------ */

function walk (graph, nodeId, visiting, depth, stopAt) {
  const steps = []
  // 到达汇合节点：交给外层统一渲染，分支内不再重复
  if (!nodeId || nodeId === stopAt) {
    return steps
  }
  const node = graph.nodeMap[nodeId]
  if (!node) {
    return steps
  }
  if (visiting.has(nodeId) || depth > MAX_DEPTH) {
    // 回环：只提示回到哪个节点，不再继续展开
    steps.push({ type: 'merge', node })
    return steps
  }

  const nextVisiting = new Set(visiting)
  nextVisiting.add(nodeId)

  const flows = graph.outgoing[nodeId] || []
  if (node.type === 'endEvent' || flows.length === 0) {
    steps.push({ type: 'node', node })
    return steps
  }

  if (isGatewayType(node.type) && flows.length > 1) {
    const joinId = findJoin(graph, node, flows)
    steps.push({
      type: 'branch',
      node,
      joinId,
      branches: flows.map(flow => ({
        flowId: flow.id,
        name: flow.name,
        condition: flow.condition,
        isDefault: !!flow.isDefault,
        steps: walk(graph, flow.targetRef, nextVisiting, depth + 1, joinId)
      }))
    })
    if (joinId) {
      walk(graph, joinId, nextVisiting, depth + 1, '').forEach(step => steps.push(step))
    }
    return steps
  }

  steps.push({ type: 'node', node })
  walk(graph, flows[0].targetRef, nextVisiting, depth + 1, stopAt).forEach(step => steps.push(step))
  return steps
}

/**
 * 找出各分支的汇合节点：所有分支都能到达、且在第一条分支里最先出现的节点
 */
function findJoin (graph, gateway, flows) {
  if (flows.length < 2) {
    return ''
  }
  let common = null
  let firstOrder = []
  for (let i = 0; i < flows.length; i++) {
    const order = reachableOrder(graph, flows[i].targetRef, gateway.id)
    if (i === 0) {
      firstOrder = order
    }
    const set = new Set(order)
    common = common === null ? set : new Set(Array.from(common).filter(id => set.has(id)))
    if (!common.size) {
      return ''
    }
  }
  if (!common) {
    return ''
  }
  for (let i = 0; i < firstOrder.length; i++) {
    const id = firstOrder[i]
    if (id !== gateway.id && common.has(id)) {
      return id
    }
  }
  return ''
}

/** 从某个节点出发的广度优先顺序（用于挑最近的汇合点） */
function reachableOrder (graph, startId, excludeId) {
  const order = []
  const seen = new Set()
  const queue = [startId]
  while (queue.length && order.length < MAX_VISIT) {
    const id = queue.shift()
    if (!id || seen.has(id) || id === excludeId) {
      continue
    }
    seen.add(id)
    order.push(id)
    ;(graph.outgoing[id] || []).forEach(flow => queue.push(flow.targetRef))
  }
  return order
}

function collectTree (steps, taskIds, gatewayIds) {
  ;(steps || []).forEach(step => {
    if (step.type === 'node') {
      if (step.node.type === 'userTask' || step.node.type === 'manualTask') {
        taskIds[step.node.id] = true
      }
      return
    }
    if (step.type === 'branch') {
      gatewayIds[step.node.id] = true
      step.branches.forEach(branch => collectTree(branch.steps, taskIds, gatewayIds))
    }
  })
}

/** 依据当前取值挑选网关的出边；返回本次真正会走的连线 */
function pickFlows (node, flows, values, decisions, unknown) {
  if (node.type === 'parallelGateway') {
    decisions[node.id] = flows.map(flow => flow.id)
    return flows
  }

  const matched = []
  let pending = false
  flows.forEach(flow => {
    if (!flow.condition) {
      return
    }
    const result = evaluateCondition(flow.condition, values)
    if (result === true) {
      matched.push(flow)
    } else if (result === null) {
      pending = true
    }
  })

  if (matched.length) {
    const picked = node.type === 'inclusiveGateway' ? matched : [matched[0]]
    decisions[node.id] = picked.length === 1 ? picked[0].id : picked.map(flow => flow.id)
    return picked
  }

  // 没有任何条件命中：优先走默认分支，其次走无条件分支
  const fallback = flows.find(flow => flow.isDefault) || flows.find(flow => !flow.condition)
  if (fallback && !pending) {
    decisions[node.id] = fallback.id
    return [fallback]
  }
  if (pending) {
    // 条件里还有未填写的参数，此时不宜给出“将走默认分支”的结论
    unknown[node.id] = 'unknown'
  } else {
    unknown[node.id] = 'none'
  }
  decisions[node.id] = ''
  return []
}

function readNode (el, type) {
  const id = el.getAttribute('id') || ''
  const name = el.getAttribute('name') || nodeTypeMeta(type).label
  const node = {
    id,
    type,
    name,
    documentation: readDocumentation(el),
    assignee: readFlowableAttr(el, 'assignee'),
    candidateUsers: readFlowableAttr(el, 'candidateUsers'),
    candidateGroups: readFlowableAttr(el, 'candidateGroups'),
    defaultFlowId: el.getAttribute('default') || '',
    formProperties: readFormProperties(el)
  }
  return node
}

function readFlow (el) {
  const condEl = el.getElementsByTagNameNS('*', 'conditionExpression')
  const condition = condEl.length ? String(condEl[0].textContent || '').trim() : ''
  return {
    id: el.getAttribute('id') || '',
    name: el.getAttribute('name') || '',
    sourceRef: el.getAttribute('sourceRef') || '',
    targetRef: el.getAttribute('targetRef') || '',
    condition,
    isDefault: false
  }
}

function readFormProperties (el) {
  const list = el.getElementsByTagNameNS('*', 'formProperty')
  const result = []
  for (let i = 0; i < list.length; i++) {
    const prop = list[i]
    const id = prop.getAttribute('id') || prop.getAttribute('variable') || ''
    if (!id) {
      continue
    }
    result.push({
      id,
      name: prop.getAttribute('name') || id,
      type: prop.getAttribute('type') || 'string',
      required: String(prop.getAttribute('required')) === 'true'
    })
  }
  return result
}

function readDocumentation (el) {
  const nodes = el.getElementsByTagNameNS('*', 'documentation')
  return nodes.length ? String(nodes[0].textContent || '').trim() : ''
}

function readFlowableAttr (el, name) {
  const qualified = el.getAttribute('flowable:' + name)
  if (qualified !== null && qualified !== undefined) {
    return qualified
  }
  const namespaced = el.getAttributeNS(FLOWABLE_NS, name)
  if (namespaced !== null && namespaced !== undefined) {
    return namespaced
  }
  const attrs = el.attributes || []
  for (let i = 0; i < attrs.length; i++) {
    if (localName(attrs[i]) === name) {
      return attrs[i].value
    }
  }
  return ''
}

function splitValues (text) {
  return String(text || '')
    .split(/[,;，、\s]+/)
    .map(item => item.trim())
    .filter(item => !!item)
}

function directChildren (el) {
  const list = []
  const nodes = el.childNodes || []
  for (let i = 0; i < nodes.length; i++) {
    if (nodes[i].nodeType === 1) {
      list.push(nodes[i])
    }
  }
  return list
}

function localName (node) {
  if (!node) {
    return ''
  }
  if (node.localName) {
    return node.localName
  }
  const name = node.nodeName || node.tagName || ''
  const index = name.indexOf(':')
  return index >= 0 ? name.slice(index + 1) : name
}

function firstByLocalName (node, name) {
  const list = node.getElementsByTagNameNS('*', name)
  return list.length ? list[0] : null
}

function hasParseError (doc) {
  if (!doc) {
    return true
  }
  if (doc.getElementsByTagNameNS('*', 'parsererror').length) {
    return true
  }
  return doc.getElementsByTagName('parsererror').length > 0
}

export default {
  parseFlowPath,
  buildPathTree,
  resolveActivePath,
  describePathStatus,
  resolveAssignees,
  nodeTypeMeta,
  isGatewayType
}
