import {
  extractFlowParams,
  buildStartPayload,
  parseCondition,
  evaluateCondition,
  suggestValueForRule,
  matchesRule,
  describeRule,
  availableOperators,
  PROCESS_SUBJECT_KEY
} from '@/utils/flowParam'

/** 与生产环境一致的事务单流程：两个排他网关 + 两个字符串条件 */
const BUSINESS_XML = `<?xml version="1.0" encoding="UTF-8"?>
<definitions xmlns="http://www.omg.org/spec/BPMN/20100524/MODEL"
             xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
             xmlns:flowable="http://flowable.org/bpmn"
             targetNamespace="http://www.flowable.org/processdef">
  <process id="flow_test01" name="事务单审批" isExecutable="true">
    <startEvent id="start_1" name="提交事务单" />
    <userTask id="task_1" name="部门负责人审批" flowable:candidateGroups="manager" />
    <exclusiveGateway id="gw_1" name="是否需要上级部门审批" default="Flow_5" />
    <userTask id="task_3" name="上级部门审批" />
    <exclusiveGateway id="gw_2" name="是否需要法务审批" default="Flow_8" />
    <userTask id="task_4" name="法务审批" />
    <endEvent id="end_1" name="流程结束" />
    <sequenceFlow id="Flow_4" name="需要上级部门" sourceRef="gw_1" targetRef="task_3">
      <conditionExpression xsi:type="tFormalExpression"><![CDATA[\${isSuperior == 'yes'}]]></conditionExpression>
    </sequenceFlow>
    <sequenceFlow id="Flow_5" name="无需上级部门" sourceRef="gw_1" targetRef="gw_2" />
    <sequenceFlow id="Flow_7" name="需要法务审批" sourceRef="gw_2" targetRef="task_4">
      <conditionExpression xsi:type="tFormalExpression">\${isLegal == 'yes'}</conditionExpression>
    </sequenceFlow>
    <sequenceFlow id="Flow_8" name="无需法务审批" sourceRef="gw_2" targetRef="end_1" />
  </process>
</definitions>`

/** 请假流程：数字比较条件 */
const LEAVE_XML = `<?xml version="1.0" encoding="UTF-8"?>
<definitions xmlns="http://www.omg.org/spec/BPMN/20100524/MODEL"
             xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
             targetNamespace="http://www.flowable.org/processdef">
  <process id="flow_leave" name="请假审批">
    <startEvent id="start_1" name="提交申请" />
    <exclusiveGateway id="gw_1" name="请假天数" default="Flow_2" />
    <userTask id="task_1" name="上级部门审批" />
    <endEvent id="end_1" name="流程结束" />
    <sequenceFlow id="Flow_1" name="大于1天" sourceRef="gw_1" targetRef="task_1">
      <conditionExpression xsi:type="tFormalExpression"><![CDATA[\${days > 1}]]></conditionExpression>
    </sequenceFlow>
    <sequenceFlow id="Flow_2" name="小于等于1天" sourceRef="gw_1" targetRef="end_1" />
  </process>
</definitions>`

/** 带节点表单字段的流程 */
const FORM_PROPERTY_XML = `<?xml version="1.0" encoding="UTF-8"?>
<definitions xmlns="http://www.omg.org/spec/BPMN/20100524/MODEL"
             xmlns:flowable="http://flowable.org/bpmn"
             targetNamespace="http://www.flowable.org/processdef">
  <process id="flow_form" name="报销申请">
    <startEvent id="start_1" />
    <userTask id="task_1" name="部门审批">
      <extensionElements>
        <flowable:formProperty id="reason" name="报销事由" type="string" required="true" />
        <flowable:formProperty id="amount" name="报销金额" type="long" required="true" />
      </extensionElements>
    </userTask>
    <dataObject id="deptName" name="所属部门" />
    <endEvent id="end_1" />
  </process>
</definitions>`

describe('extractFlowParams - 判断分支参数', () => {
  it('能从字符串条件中识别全部参数，并用网关名称作为标签', () => {
    const result = extractFlowParams(BUSINESS_XML)

    expect(result.process).toEqual({ id: 'flow_test01', name: '事务单审批' })
    expect(result.params).toHaveLength(2)

    const keys = result.params.map(item => item.key)
    expect(keys).toEqual(expect.arrayContaining(['isSuperior', 'isLegal']))

    const superior = result.params.find(item => item.key === 'isSuperior')
    expect(superior).toMatchObject({
      label: '是否需要上级部门审批',
      type: 'string',
      group: 'branch',
      required: true,
      defaultValue: 'yes'
    })
    expect(superior.options).toContain('yes')
    expect(superior.hint).toContain('是否需要上级部门审批')
    expect(result.warnings).toHaveLength(0)
  })

  it('数字比较条件识别为 number，并给出能走通该分支的默认值', () => {
    const result = extractFlowParams(LEAVE_XML)
    expect(result.params).toHaveLength(1)

    const days = result.params[0]
    expect(days.key).toBe('days')
    expect(days.label).toBe('请假天数')
    expect(days.type).toBe('number')
    expect(days.defaultValue).toBe(2)
    expect(days.group).toBe('branch')
  })

  it('能识别 userTask 的 formProperty 与流程级 dataObject 作为节点参数', () => {
    const result = extractFlowParams(FORM_PROPERTY_XML)
    const byKey = result.params.reduce((acc, item) => {
      acc[item.key] = item
      return acc
    }, {})

    expect(Object.keys(byKey)).toEqual(expect.arrayContaining(['reason', 'amount', 'deptName']))
    expect(byKey.reason).toMatchObject({ label: '报销事由', type: 'string', required: true, group: 'node' })
    expect(byKey.amount).toMatchObject({ label: '报销金额', type: 'number', required: true, group: 'node' })
    expect(byKey.deptName).toMatchObject({ label: '所属部门', type: 'string', required: false, group: 'node' })
  })

  it('没有条件与节点字段时返回空参数并给出提示', () => {
    const xml = `<?xml version="1.0" encoding="UTF-8"?>
      <definitions xmlns="http://www.omg.org/spec/BPMN/20100524/MODEL">
        <process id="flow_empty" name="空流程">
          <startEvent id="start_1" />
          <endEvent id="end_1" />
        </process>
      </definitions>`
    const result = extractFlowParams(xml)
    expect(result.params).toHaveLength(0)
    expect(result.warnings.join()).toContain('可直接发起')
  })

  it('空内容或非法 XML 不会抛异常，只返回告警', () => {
    expect(extractFlowParams('').params).toHaveLength(0)
    expect(extractFlowParams('').warnings.length).toBeGreaterThan(0)
    expect(extractFlowParams('<definitions><process>').warnings.length).toBeGreaterThan(0)
  })
})

describe('parseCondition', () => {
  it('支持 && 组合条件', () => {
    const { vars } = parseCondition("${days > 3 && type == 'annual'}")
    expect(vars.map(item => item.key)).toEqual(['days', 'type'])
    expect(vars[0]).toMatchObject({ type: 'number', defaultValue: 4 })
    expect(vars[1]).toMatchObject({ type: 'string', defaultValue: 'annual' })
  })
})

describe('buildStartPayload', () => {
  const params = [
    { key: 'isSuperior', label: '是否需要上级部门审批', type: 'string', required: true },
    { key: 'days', label: '请假天数', type: 'number', required: true },
    { key: 'urgent', label: '是否加急', type: 'boolean', required: false }
  ]

  it('按类型转换并组装 variables', () => {
    const result = buildStartPayload(params, { isSuperior: 'yes', days: '3', urgent: 'true' })
    expect(result.errors).toHaveLength(0)
    expect(result.variables).toEqual({ isSuperior: 'yes', days: 3, urgent: true })
    expect(typeof result.variables.days).toBe('number')
    expect(typeof result.variables.urgent).toBe('boolean')
  })

  it('必填项为空时返回错误且不写入 variables', () => {
    const result = buildStartPayload(params, { isSuperior: '', days: null })
    expect(result.errors).toEqual(['是否需要上级部门审批不能为空', '请假天数不能为空'])
    expect(result.variables).toEqual({})
  })

  it('数字非法时给出明确提示', () => {
    const result = buildStartPayload(params, { isSuperior: 'yes', days: '三天' })
    expect(result.errors).toEqual(['请假天数必须是数字'])
    expect(result.variables).toEqual({ isSuperior: 'yes' })
  })

  it('非必填项留空时不进入载荷', () => {
    const result = buildStartPayload(params, { isSuperior: 'yes', days: 3 })
    expect(result.errors).toHaveLength(0)
    expect(result.variables).toEqual({ isSuperior: 'yes', days: 3 })
    expect(result.variables).not.toHaveProperty('urgent')
  })
})

describe('判定规则解析', () => {
  it('保留判定方式与阈值，并补全互斥候选值', () => {
    const result = extractFlowParams(BUSINESS_XML)
    const superior = result.params.find(item => item.key === 'isSuperior')

    expect(superior.rules).toHaveLength(1)
    expect(superior.rules[0]).toMatchObject({
      operator: '==',
      threshold: 'yes',
      flowName: '需要上级部门',
      condition: "${isSuperior == 'yes'}"
    })
    expect(superior.rule).toEqual({ operator: '==', threshold: 'yes' })
    expect(superior.options).toEqual(expect.arrayContaining(['yes', 'no']))
    expect(superior.gateway).toMatchObject({ name: '是否需要上级部门审批', defaultFlowName: '无需上级部门' })
  })

  it('数字条件解析为比较运算与数字阈值', () => {
    const result = extractFlowParams(LEAVE_XML)
    const days = result.params[0]
    expect(days.rules[0]).toMatchObject({ operator: '>', threshold: 1, flowName: '大于1天' })
    expect(days.gateway.defaultFlowName).toBe('小于等于1天')
    expect(days.options).toHaveLength(0)
  })
})

describe('suggestValueForRule - 按规则推导取值', () => {
  it('数字阈值按比较方式取到能命中条件的值', () => {
    expect(suggestValueForRule('>', 500, 'number')).toBe(501)
    expect(suggestValueForRule('>=', 500, 'number')).toBe(500)
    expect(suggestValueForRule('<', 500, 'number')).toBe(499)
    expect(suggestValueForRule('<=', 500, 'number')).toBe(500)
    expect(suggestValueForRule('==', 500, 'number')).toBe(500)
    expect(suggestValueForRule('!=', 500, 'number')).toBe(501)
  })

  it('字符串阈值为互斥值时取反，布尔值取反', () => {
    expect(suggestValueForRule('==', 'yes', 'string')).toBe('yes')
    expect(suggestValueForRule('!=', 'yes', 'string')).toBe('no')
    expect(suggestValueForRule('!=', 'true', 'boolean')).toBe('false')
    expect(suggestValueForRule('==', '自定义值', 'string')).toBe('自定义值')
  })

  it('阈值为空时返回空串', () => {
    expect(suggestValueForRule('>', '', 'number')).toBe('')
    expect(suggestValueForRule('>', null, 'number')).toBe('')
  })
})

describe('matchesRule - 校验取值是否满足自定义规则', () => {
  it('数字比较与相等性判断', () => {
    expect(matchesRule(600, '>', 500, 'number')).toBe(true)
    expect(matchesRule(400, '>', 500, 'number')).toBe(false)
    expect(matchesRule(500, '>=', 500, 'number')).toBe(true)
    expect(matchesRule(499, '<=', 500, 'number')).toBe(true)
    expect(matchesRule(600, '<', 500, 'number')).toBe(false)
  })

  it('字符串宽松比较，空值返回无法判断', () => {
    expect(matchesRule('yes', '==', 'yes', 'string')).toBe(true)
    expect(matchesRule('no', '==', 'yes', 'string')).toBe(false)
    expect(matchesRule('', '==', 'yes', 'string')).toBeNull()
    expect(matchesRule('abc', '>', 1, 'number')).toBeNull()
  })

  it('生成中文规则描述', () => {
    expect(describeRule('>', 1000)).toBe('大于 1000')
    expect(describeRule('!=', 'yes')).toBe('不等于 yes')
  })

  it('按类型限制可用判定方式', () => {
    expect(availableOperators('number').map(item => item.value)).toEqual(['==', '!=', '>', '>=', '<', '<='])
    expect(availableOperators('string').map(item => item.value)).toEqual(['==', '!='])
    expect(availableOperators('boolean').map(item => item.value)).toEqual(['==', '!='])
  })
})

describe('evaluateCondition - 预估流程走向', () => {
  it('支持字符串与数字条件', () => {
    expect(evaluateCondition("${isSuperior == 'yes'}", { isSuperior: 'yes' })).toBe(true)
    expect(evaluateCondition("${isSuperior == 'yes'}", { isSuperior: 'no' })).toBe(false)
    expect(evaluateCondition('${days > 1}', { days: 3 })).toBe(true)
    expect(evaluateCondition('${days > 1}', { days: 1 })).toBe(false)
    expect(evaluateCondition('${days >= 1}', { days: 1 })).toBe(true)
  })

  it('支持 && / || 组合与括号', () => {
    const values = { days: 3, type: 'annual' }
    expect(evaluateCondition("${days > 1 && type == 'annual'}", values)).toBe(true)
    expect(evaluateCondition("${days > 5 || type == 'annual'}", values)).toBe(true)
    expect(evaluateCondition("${(days > 5) || (type == 'annual')}", values)).toBe(true)
    expect(evaluateCondition("${days > 5 && type == 'sick'}", values)).toBe(false)
  })

  it('变量未填写时返回 null，不误判为 false', () => {
    expect(evaluateCondition('${days > 1}', {})).toBeNull()
    expect(evaluateCondition("${days > 1 && type == 'annual'}", { days: 3 })).toBeNull()
    expect(evaluateCondition('', {})).toBeNull()
  })

  it('兼容 !var 与 empty var', () => {
    expect(evaluateCondition('${!urgent}', { urgent: 'false' })).toBe(true)
    expect(evaluateCondition('${empty remark}', { remark: '' })).toBe(true)
    expect(evaluateCondition('${empty remark}', { remark: 'x' })).toBe(false)
  })
})

describe('buildStartPayload - 流程主题', () => {
  const params = [{ key: 'days', label: '请假天数', type: 'number', required: true }]

  it('主题写入保留键，业务变量保持原样', () => {
    const result = buildStartPayload(params, { days: '3' }, { subject: ' 张三的请假申请 ' })
    expect(result.errors).toHaveLength(0)
    expect(result.subject).toBe('张三的请假申请')
    expect(result.variables[PROCESS_SUBJECT_KEY]).toBe('张三的请假申请')
    expect(result.variables.days).toBe(3)
  })

  it('未传主题时不写入保留键，兼容原有调用', () => {
    const result = buildStartPayload(params, { days: '3' })
    expect(result.variables).toEqual({ days: 3 })
    expect(result.variables).not.toHaveProperty(PROCESS_SUBJECT_KEY)
  })
})
