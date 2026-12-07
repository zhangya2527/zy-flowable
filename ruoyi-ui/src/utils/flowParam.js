/**
 * 流程启动参数识别与载荷组装。
 *
 * 用途：发起流程时，根据 BPMN 流程图自动推断启动所需参数。
 *  - 判断分支参数：sequenceFlow 的 conditionExpression 中引用的变量（如 ${days > 1}）
 *  - 节点参数：userTask 上的 flowable:formProperty、流程级 dataObject
 *
 * 判定参数会额外解析出「判定方式 + 阈值」，前端可让用户改写规则、自定义阈值，
 * 再据此推导本次提交的变量取值，从而改变流程走向。
 *
 * 这里只做纯计算，不依赖 Vue / 接口，便于单元测试。
 */

/** 表达式里的保留字，不作为业务参数 */
const RESERVED_WORDS = new Set([
  'true', 'false', 'null', 'empty', 'and', 'or', 'not', 'div', 'mod',
  'eq', 'ne', 'lt', 'gt', 'le', 'ge'
])

/** 变量名 → 中文标签的常见映射，识别不出来时回退为原始变量名 */
const LABEL_DICT = {
  days: '请假天数',
  day: '天数',
  amount: '金额',
  money: '金额',
  total: '合计金额',
  price: '单价',
  count: '数量',
  num: '数量',
  type: '类型',
  category: '分类',
  level: '级别',
  title: '标题',
  reason: '事由',
  remark: '备注',
  urgent: '是否加急',
  isUrgent: '是否加急',
  isSuperior: '是否需要上级部门审批',
  isLegal: '是否需要法务审批',
  isFinance: '是否需要财务审批',
  needBoss: '是否需要总经理审批',
  agree: '是否同意'
}

/** 判定方式全集（界面上按参数类型过滤） */
export const OPERATORS = [
  { value: '==', label: '等于' },
  { value: '!=', label: '不等于' },
  { value: '>', label: '大于' },
  { value: '>=', label: '大于等于' },
  { value: '<', label: '小于' },
  { value: '<=', label: '小于等于' }
]

/** 流程主题在提交载荷中的保留键，后端取出后写入流程实例名称，不落成普通变量 */
export const PROCESS_SUBJECT_KEY = '__processSubject'

/** 数字类参数的判定方式 */
const NUMBER_OPERATORS = ['==', '!=', '>', '>=', '<', '<=']
/** 字符串 / 布尔类参数只支持相等性判定 */
const STRING_OPERATORS = ['==', '!=']

/** 常见互斥取值，用于补全下拉候选与推导“不满足”时的取值 */
const NEGATION_MAP = {
  yes: 'no',
  no: 'yes',
  true: 'false',
  false: 'true',
  '1': '0',
  '0': '1',
  y: 'n',
  n: 'y',
  approve: 'reject',
  reject: 'approve',
  agree: 'disagree',
  disagree: 'agree',
  pass: 'reject',
  on: 'off',
  off: 'on'
}

/**
 * 从 BPMN XML 中识别流程启动参数
 *
 * @param {string} xmlText BPMN 2.0 XML 文本
 * @returns {{process: {id: string, name: string}, params: Array, warnings: string[]}}
 */
export function extractFlowParams (xmlText) {
  const result = { process: { id: '', name: '' }, params: [], warnings: [] }
  if (!xmlText || typeof xmlText !== 'string') {
    result.warnings.push('未获取到流程图内容，无法自动识别参数')
    return result
  }
  if (typeof DOMParser === 'undefined') {
    result.warnings.push('当前环境不支持解析流程图')
    return result
  }

  const doc = new DOMParser().parseFromString(xmlText, 'text/xml')
  if (doc.getElementsByTagName('parsererror').length > 0) {
    result.warnings.push('流程图 XML 解析失败，请检查流程定义是否正常')
    return result
  }

  const processEl = firstByLocalName(doc, 'process')
  if (processEl) {
    result.process.id = processEl.getAttribute('id') || ''
    result.process.name = processEl.getAttribute('name') || result.process.id
  }

  const gateways = collectGateways(doc)
  const params = new Map()

  // 1. 判断分支参数
  eachByLocalName(doc, 'sequenceFlow', flow => {
    const condition = readCondition(flow)
    if (!condition) {
      return
    }
    const sourceRef = flow.getAttribute('sourceRef') || ''
    const flowName = flow.getAttribute('name') || ''
    const gateway = gateways[sourceRef] || null
    const gatewayName = gateway ? gateway.name : ''
    const parsed = parseCondition(condition)
    if (parsed.vars.length === 0) {
      result.warnings.push('分支条件“' + condition + '”未能识别出参数，请人工确认')
      return
    }
    parsed.vars.forEach(item => {
      const exists = params.get(item.key)
      const entry = exists || {
        key: item.key,
        label: pickLabel(item.key, gatewayName, parsed.vars.length),
        type: item.type,
        group: 'branch',
        required: true,
        defaultValue: item.defaultValue,
        options: [],
        rules: [],
        gateway: gateway ? { id: gateway.id, name: gateway.name, defaultFlowName: gateway.defaultFlowName } : null,
        hint: '',
        sources: []
      }
      if (item.options && item.options.length) {
        item.options.forEach(opt => {
          if (entry.options.indexOf(opt) < 0) {
            entry.options.push(opt)
          }
        })
      }
      if (entry.defaultValue === null || entry.defaultValue === undefined || entry.defaultValue === '') {
        entry.defaultValue = item.defaultValue
      }
      entry.rules.push({
        gatewayId: sourceRef,
        gatewayName,
        flowId: flow.getAttribute('id') || '',
        flowName,
        condition,
        operator: item.operator,
        threshold: item.threshold,
        type: item.type,
        isDefault: false
      })
      if (!entry.hint) {
        entry.hint = buildHint(gatewayName, flowName, condition)
      }
      entry.sources.push({ gatewayName, flowName, condition })
      params.set(item.key, entry)
    })
  })

  // 2. 节点参数：userTask 上的 formProperty
  eachByLocalName(doc, 'userTask', task => {
    const taskName = task.getAttribute('name') || task.getAttribute('id') || ''
    eachByLocalName(task, 'formProperty', prop => {
      const key = prop.getAttribute('id') || prop.getAttribute('variable')
      if (!key || params.has(key)) {
        return
      }
      const required = String(prop.getAttribute('required')) === 'true'
      const type = normalizeFormType(prop.getAttribute('type'))
      const options = []
      eachByLocalName(prop, 'value', option => {
        const optionId = option.getAttribute('id')
        if (optionId !== null && optionId !== '') {
          options.push(optionId)
        }
      })
      params.set(key, {
        key,
        label: prop.getAttribute('name') || LABEL_DICT[key] || key,
        type,
        group: 'node',
        required,
        defaultValue: '',
        options,
        rules: [],
        gateway: null,
        hint: '节点「' + taskName + '」的表单字段',
        sources: [{ nodeName: taskName, condition: '' }]
      })
    })
  })

  // 3. 节点参数：流程级 dataObject
  eachByLocalName(doc, 'dataObject', data => {
    const key = data.getAttribute('id')
    if (!key || params.has(key)) {
      return
    }
    params.set(key, {
      key,
      label: data.getAttribute('name') || LABEL_DICT[key] || key,
      type: 'string',
      group: 'node',
      required: false,
      defaultValue: '',
      options: [],
      rules: [],
      gateway: null,
      hint: '流程级数据对象',
      sources: [{ nodeName: '', condition: '' }]
    })
  })

  result.params = Array.from(params.values())
  // 判定参数补全候选取值（含互斥值），让下拉能选到「不会命中该分支」的取值
  result.params.forEach(param => {
    if (param.group === 'branch') {
      param.options = buildBranchOptions(param)
      param.rule = param.rules.length
        ? { operator: param.rules[0].operator, threshold: param.rules[0].threshold }
        : { operator: '==', threshold: '' }
      param.branchOptions = param.rules.map(rule => ({
        flowName: rule.flowName,
        condition: rule.condition,
        operator: rule.operator,
        threshold: rule.threshold
      }))
    }
  })
  if (result.params.length === 0) {
    result.warnings.push('该流程未声明启动参数，可直接发起')
  }
  return result
}

/**
 * 组装发起接口的请求载荷，并返回校验错误
 *
 * @param {Array} params extractFlowParams 返回的参数定义
 * @param {Object} values 表单填写的值，key 为参数名
 * @param {{subject?: string}} [options] 流程主题等附加信息
 * @returns {{variables: Object, errors: string[], subject: string}}
 */
export function buildStartPayload (params, values, options) {
  const variables = {}
  const errors = []
  const source = values || {}
  ;(params || []).forEach(param => {
    const raw = source[param.key]
    const empty = raw === '' || raw === null || raw === undefined
    if (empty) {
      if (param.required) {
        errors.push(param.label + '不能为空')
      }
      return
    }
    if (param.type === 'number') {
      const num = Number(raw)
      if (Number.isNaN(num)) {
        errors.push(param.label + '必须是数字')
        return
      }
      variables[param.key] = num
    } else if (param.type === 'boolean') {
      variables[param.key] = raw === true || raw === 'true' || raw === 1 || raw === '1'
    } else {
      variables[param.key] = String(raw)
    }
  })

  const subject = String((options && options.subject) || '').trim()
  if (subject) {
    variables[PROCESS_SUBJECT_KEY] = subject
  }
  return { variables, errors, subject }
}

/**
 * 解析单个条件表达式，支持 a && b、a || b 的简单组合
 *
 * 每个变量除了基础的 key / type / defaultValue，还会带上 operator 与 threshold，
 * 供前端把条件改写成「判定方式 + 阈值」的规则编辑控件。
 */
export function parseCondition (expression) {
  const vars = []
  const text = String(expression || '')
    .replace(/^\s*\$\{/, '')
    .replace(/\}\s*$/, '')
    .trim()
  if (!text) {
    return { vars }
  }
  const segments = []
  splitBy(text, '||').forEach(part => {
    splitBy(part, '&&').forEach(segment => {
      if (segment) {
        segments.push(segment)
      }
    })
  })
  segments.forEach(segment => {
    const match = segment.match(/^\s*([A-Za-z_$][\w$]*)\s*(==|!=|>=|<=|>|<)\s*(.+?)\s*$/)
    if (!match) {
      return
    }
    const key = match[1]
    if (RESERVED_WORDS.has(key)) {
      return
    }
    const operator = match[2]
    const literal = parseLiteral(match[3])
    vars.push({
      key,
      operator,
      threshold: literal.value,
      type: literal.type,
      defaultValue: suggestValue(operator, literal),
      options: literal.type === 'string' && (operator === '==' || operator === '!=') ? [literal.value] : []
    })
  })
  return { vars }
}

/**
 * 按「判定方式 + 阈值」推导一个能满足该规则的取值
 *
 * @param {string} operator 判定方式
 * @param {*} threshold 阈值
 * @param {string} type 参数类型 string | number | boolean
 * @returns {string|number}
 */
export function suggestValueForRule (operator, threshold, type) {
  if (threshold === '' || threshold === null || threshold === undefined) {
    return ''
  }
  const numeric = type === 'number' || (type === undefined && isNumeric(threshold))
  if (numeric) {
    const num = Number(threshold)
    if (Number.isNaN(num)) {
      return ''
    }
    switch (operator) {
      case '!=':
        return num + 1
      case '>':
        return num + 1
      case '>=':
        return num
      case '<':
        return num - 1
      case '<=':
        return num
      default:
        return num
    }
  }
  if (type === 'boolean') {
    const current = String(threshold) === 'true'
    return String(operator === '!=' ? !current : current)
  }
  if (operator === '!=') {
    const negated = negateValue(threshold)
    return negated === null ? '' : negated
  }
  if (operator === '>') {
    return String(threshold) + 'a'
  }
  if (operator === '<') {
    return ''
  }
  return String(threshold)
}

/**
 * 按参数类型过滤可用的判定方式
 */
export function availableOperators (type) {
  const allowed = type === 'number' ? NUMBER_OPERATORS : STRING_OPERATORS
  return OPERATORS.filter(item => allowed.indexOf(item.value) >= 0)
}

/**
 * 生成判定规则的中文描述，如「大于 1000」
 */
export function describeRule (operator, threshold) {
  const found = OPERATORS.find(item => item.value === operator)
  const label = found ? found.label : operator
  return threshold === '' || threshold === null || threshold === undefined
    ? label
    : label + ' ' + threshold
}

/**
 * 判断某个取值是否满足「判定方式 + 阈值」，无法判断时返回 null
 */
export function matchesRule (value, operator, threshold, type) {
  if (value === '' || value === null || value === undefined) {
    return null
  }
  if (threshold === '' || threshold === null || threshold === undefined) {
    return null
  }
  if (operator === '==' || operator === '!=') {
    const same = normalizeScalar(value).trim() === normalizeScalar(threshold).trim()
    return operator === '==' ? same : !same
  }
  if (type !== 'number' && !isNumeric(value)) {
    return null
  }
  const actual = Number(value)
  const expected = Number(threshold)
  if (Number.isNaN(actual) || Number.isNaN(expected)) {
    return null
  }
  switch (operator) {
    case '>':
      return actual > expected
    case '>=':
      return actual >= expected
    case '<':
      return actual < expected
    case '<=':
      return actual <= expected
    default:
      return null
  }
}

/**
 * 求值 BPMN 条件表达式，用于预览按当前取值会走哪条分支
 *
 * 支持 ${...} 包裹、&& / || 组合、== != > >= < <=、!var、empty var，
 * 条件里引用的变量未填写时返回 null（无法判断），只求值不做脚本执行。
 *
 * @param {string} expression 条件表达式
 * @param {Object} values 变量取值
 * @returns {boolean|null}
 */
export function evaluateCondition (expression, values) {
  const text = normalizeExpression(expression)
  if (!text) {
    return null
  }
  const orParts = splitBy(text, '||')
  if (orParts.length > 1) {
    let unknown = false
    for (let i = 0; i < orParts.length; i++) {
      const result = evaluateCondition(orParts[i], values)
      if (result === true) {
        return true
      }
      if (result === null) {
        unknown = true
      }
    }
    return unknown ? null : false
  }
  const andParts = splitBy(text, '&&')
  if (andParts.length > 1) {
    let unknown = false
    for (let i = 0; i < andParts.length; i++) {
      const result = evaluateCondition(andParts[i], values)
      if (result === false) {
        return false
      }
      if (result === null) {
        unknown = true
      }
    }
    return unknown ? null : true
  }
  return evaluateSegment(text, values)
}

function evaluateSegment (text, values) {
  const segment = text.trim()
  const notMatch = segment.match(/^!\s*([A-Za-z_$][\w$]*)$/)
  if (notMatch) {
    const actual = readValue(values, notMatch[1])
    return actual === undefined ? null : !isTruthy(actual)
  }
  const emptyMatch = segment.match(/^(not\s+)?empty\s+([A-Za-z_$][\w$]*)$/i)
  if (emptyMatch) {
    const actual = readValue(values, emptyMatch[2])
    if (actual === undefined) {
      return null
    }
    const isEmpty = actual === '' || actual === null || actual === undefined
    return emptyMatch[1] ? !isEmpty : isEmpty
  }
  const match = segment.match(/^([A-Za-z_$][\w$]*)\s*(==|!=|>=|<=|>|<)\s*(.+)$/)
  if (match) {
    const actual = readValue(values, match[1])
    if (actual === undefined || actual === null) {
      return null
    }
    const expected = parseLiteral(match[3])
    return compareValue(actual, match[2], expected.value)
  }
  const single = segment.match(/^([A-Za-z_$][\w$]*)$/)
  if (single) {
    const actual = readValue(values, single[1])
    return actual === undefined ? null : isTruthy(actual)
  }
  return null
}

function compareValue (actual, operator, expected) {
  if (operator === '==' || operator === '!=') {
    const same = normalizeScalar(actual).trim() === normalizeScalar(expected).trim()
    return operator === '==' ? same : !same
  }
  const left = Number(actual)
  const right = Number(expected)
  if (Number.isNaN(left) || Number.isNaN(right)) {
    return null
  }
  switch (operator) {
    case '>':
      return left > right
    case '>=':
      return left >= right
    case '<':
      return left < right
    case '<=':
      return left <= right
  }
  return null
}

function parseLiteral (text) {
  const value = String(text || '').trim()
  if (/^'.*'$/.test(value) || /^".*"$/.test(value)) {
    return { type: 'string', value: value.slice(1, -1) }
  }
  if (/^-?\d+(\.\d+)?$/.test(value)) {
    return { type: 'number', value: Number(value) }
  }
  if (value === 'true' || value === 'false') {
    return { type: 'boolean', value: value === 'true' }
  }
  return { type: 'string', value }
}

/**
 * 给出让该条件成立的建议值，便于打开弹窗后直接有可用默认值
 */
function suggestValue (operator, literal) {
  if (operator === '==') {
    return literal.value
  }
  if (operator === '!=') {
    const negated = negateValue(literal.value)
    return negated === null ? null : negated
  }
  if (literal.type === 'number') {
    if (operator === '>') {
      return literal.value + 1
    }
    if (operator === '<') {
      return Math.max(0, literal.value - 1)
    }
    // >= / <= 取边界值即可满足
    return literal.value
  }
  if (literal.type === 'boolean') {
    return literal.value
  }
  return literal.value
}

function negateValue (value) {
  if (value === null || value === undefined || value === '') {
    return null
  }
  const text = String(value)
  const lower = text.toLowerCase()
  if (Object.prototype.hasOwnProperty.call(NEGATION_MAP, lower)) {
    return NEGATION_MAP[lower]
  }
  return null
}

/**
 * 补全判定参数的候选取值：条件里出现的字面量 + 互斥值 + 常见是否值
 */
function buildBranchOptions (param) {
  const options = []
  const push = value => {
    if (value === null || value === undefined || value === '') {
      return
    }
    const text = String(value)
    if (options.indexOf(text) < 0) {
      options.push(text)
    }
  }
  param.rules.forEach(rule => {
    if (rule.operator === '==' || rule.operator === '!=') {
      push(rule.threshold)
      push(negateValue(rule.threshold))
    }
  })
  const looksBoolean = /^is[A-Z_]/.test(param.key) || /^(need|has)/i.test(param.key) || /是否/.test(param.label)
  if (param.type === 'boolean') {
    push('true')
    push('false')
  } else if (looksBoolean) {
    push('yes')
    push('no')
  }
  return options
}

function normalizeExpression (expression) {
  let text = String(expression || '').trim()
  if (!text) {
    return ''
  }
  if (text.indexOf('${') === 0 && text.lastIndexOf('}') === text.length - 1) {
    text = text.slice(2, -1).trim()
  }
  while (text.charAt(0) === '(' && text.charAt(text.length - 1) === ')' && isWrapped(text)) {
    text = text.slice(1, -1).trim()
  }
  return text
}

/** 判断首尾括号是否真的配对，避免把 (a) && (b) 误当成整体包裹 */
function isWrapped (text) {
  let depth = 0
  let quote = ''
  for (let i = 0; i < text.length; i++) {
    const ch = text.charAt(i)
    if (quote) {
      if (ch === quote) {
        quote = ''
      }
      continue
    }
    if (ch === "'" || ch === '"') {
      quote = ch
      continue
    }
    if (ch === '(') {
      depth++
    } else if (ch === ')') {
      depth--
      if (depth === 0 && i < text.length - 1) {
        return false
      }
    }
  }
  return depth === 0
}

/** 按顶层分隔符切分，忽略引号与括号内部的分隔符 */
function splitBy (text, separator) {
  const parts = []
  let depth = 0
  let quote = ''
  let start = 0
  for (let i = 0; i < text.length; i++) {
    const ch = text.charAt(i)
    if (quote) {
      if (ch === quote) {
        quote = ''
      }
      continue
    }
    if (ch === "'" || ch === '"') {
      quote = ch
      continue
    }
    if (ch === '(') {
      depth++
      continue
    }
    if (ch === ')') {
      depth = Math.max(0, depth - 1)
      continue
    }
    if (depth === 0 && text.substr(i, separator.length) === separator) {
      parts.push(text.slice(start, i).trim())
      i += separator.length - 1
      start = i + 1
    }
  }
  parts.push(text.slice(start).trim())
  return parts.filter(item => item !== '')
}

function readValue (values, key) {
  if (!values || typeof values !== 'object') {
    return undefined
  }
  if (!Object.prototype.hasOwnProperty.call(values, key)) {
    return undefined
  }
  return values[key]
}

function normalizeScalar (value) {
  if (typeof value === 'boolean') {
    return value ? 'true' : 'false'
  }
  return String(value)
}

function isTruthy (value) {
  if (typeof value === 'boolean') {
    return value
  }
  const text = String(value).trim().toLowerCase()
  if (text === '') {
    return false
  }
  return ['false', '0', 'no', 'n', 'off', 'null', 'undefined'].indexOf(text) < 0
}

function isNumeric (value) {
  return value !== '' && value !== null && value !== undefined && !Number.isNaN(Number(value))
}

function readCondition (flow) {
  const nodes = flow.getElementsByTagNameNS('*', 'conditionExpression')
  if (!nodes.length) {
    return ''
  }
  const text = nodes[0].textContent || ''
  return text.trim()
}

function collectGateways (doc) {
  const gateways = {}
  const register = node => {
    const id = node.getAttribute('id')
    if (!id) {
      return
    }
    gateways[id] = {
      id,
      name: node.getAttribute('name') || '',
      defaultFlowId: node.getAttribute('default') || '',
      defaultFlowName: ''
    }
  }
  eachByLocalName(doc, 'exclusiveGateway', register)
  eachByLocalName(doc, 'inclusiveGateway', register)
  // 默认分支只有 id，需要回查一次拿到名称，供“将走默认分支”提示使用
  eachByLocalName(doc, 'sequenceFlow', flow => {
    const id = flow.getAttribute('id')
    const source = gateways[flow.getAttribute('sourceRef') || '']
    if (source && id && source.defaultFlowId === id) {
      source.defaultFlowName = flow.getAttribute('name') || ''
    }
  })
  return gateways
}

function pickLabel (key, gatewayName, varCount) {
  if (gatewayName && varCount === 1) {
    return gatewayName
  }
  return LABEL_DICT[key] || key
}

function buildHint (gatewayName, flowName, condition) {
  const parts = []
  if (gatewayName) {
    parts.push('判断节点「' + gatewayName + '」')
  }
  if (flowName) {
    parts.push('分支「' + flowName + '」')
  }
  parts.push('条件 ' + condition)
  return parts.join(' → ')
}

function normalizeFormType (type) {
  const value = String(type || '').toLowerCase()
  if (value === 'long' || value === 'integer' || value === 'int' || value === 'double' || value === 'number') {
    return 'number'
  }
  if (value === 'boolean' || value === 'bool') {
    return 'boolean'
  }
  return 'string'
}

function firstByLocalName (node, localName) {
  const list = node.getElementsByTagNameNS('*', localName)
  return list.length ? list[0] : null
}

function eachByLocalName (node, localName, handler) {
  const list = node.getElementsByTagNameNS('*', localName)
  for (let i = 0; i < list.length; i++) {
    handler(list[i])
  }
}

export default {
  extractFlowParams,
  buildStartPayload,
  parseCondition,
  suggestValueForRule,
  availableOperators,
  describeRule,
  matchesRule,
  evaluateCondition
}
