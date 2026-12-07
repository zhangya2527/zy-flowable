import { createLocalVue, mount } from '@vue/test-utils'
import ElementUI from 'element-ui'

jest.mock('@/api/flowable/definition', () => ({
  definitionStart: jest.fn(),
  readXml: jest.fn(),
  roleList: jest.fn(() => Promise.resolve({ data: [] }))
}))

jest.mock('@/api/flowable/node', () => ({
  listFlowNodes: jest.fn(),
  saveNodeAssignee: jest.fn(),
  resetNodeAssignee: jest.fn(),
  listAssigneeUsers: jest.fn(() => Promise.resolve({ data: [] })),
  listAssigneeRoles: jest.fn(() => Promise.resolve({ data: [] }))
}))

import { definitionStart, readXml } from '@/api/flowable/definition'
import { listFlowNodes } from '@/api/flowable/node'
import StartParamDialog from '@/views/flowable/definition/StartParamDialog.vue'

// vue-test-utils 1.x 未导出 flushPromises，用宏任务等待所有 Promise 结算
const flushPromises = () => new Promise(resolve => setTimeout(resolve, 0))

const localVue = createLocalVue()
localVue.use(ElementUI)

/** 模拟后端保存的事务单流程图：两个判断分支，两个分支参数 */
const BUSINESS_XML = `<?xml version="1.0" encoding="UTF-8"?>
<definitions xmlns="http://www.omg.org/spec/BPMN/20100524/MODEL"
             xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
             targetNamespace="http://www.flowable.org/processdef">
  <process id="flow_test01" name="事务单审批">
    <startEvent id="start_1" name="提交事务单" />
    <exclusiveGateway id="gw_1" name="是否需要上级部门审批" default="Flow_5" />
    <userTask id="task_3" name="上级部门审批" />
    <exclusiveGateway id="gw_2" name="是否需要法务审批" default="Flow_8" />
    <userTask id="task_4" name="法务审批" />
    <endEvent id="end_1" />
    <sequenceFlow id="Flow_1" sourceRef="start_1" targetRef="gw_1" />
    <sequenceFlow id="Flow_4" name="需要上级部门" sourceRef="gw_1" targetRef="task_3">
      <conditionExpression xsi:type="tFormalExpression"><![CDATA[\${isSuperior == 'yes'}]]></conditionExpression>
    </sequenceFlow>
    <sequenceFlow id="Flow_5" name="无需上级部门" sourceRef="gw_1" targetRef="gw_2" />
    <sequenceFlow id="Flow_6" sourceRef="task_3" targetRef="gw_2" />
    <sequenceFlow id="Flow_7" name="需要法务审批" sourceRef="gw_2" targetRef="task_4">
      <conditionExpression xsi:type="tFormalExpression"><![CDATA[\${isLegal == 'yes'}]]></conditionExpression>
    </sequenceFlow>
    <sequenceFlow id="Flow_8" name="无需法务审批" sourceRef="gw_2" targetRef="end_1" />
  </process>
</definitions>`

/** 带节点表单字段的流程：用于验证节点参数也会被自动填入 */
const NODE_PARAM_XML = `<?xml version="1.0" encoding="UTF-8"?>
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
    <endEvent id="end_1" />
  </process>
</definitions>`

/** 金额阈值流程：数字判定 + 默认分支，用于验证自定义阈值 */
const EXPENSE_XML = `<?xml version="1.0" encoding="UTF-8"?>
<definitions xmlns="http://www.omg.org/spec/BPMN/20100524/MODEL"
             xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
             xmlns:flowable="http://flowable.org/bpmn"
             targetNamespace="http://www.flowable.org/processdef">
  <process id="flow_expense" name="费用报销">
    <startEvent id="start_1" />
    <exclusiveGateway id="gw_amount" name="报销金额" default="Flow_low" />
    <userTask id="task_mgr" name="部门经理审批">
      <extensionElements>
        <flowable:formProperty id="reason" name="报销事由" type="string" required="true" />
      </extensionElements>
    </userTask>
    <endEvent id="end_1" />
    <sequenceFlow id="Flow_start" sourceRef="start_1" targetRef="gw_amount" />
    <sequenceFlow id="Flow_high" name="大于500元" sourceRef="gw_amount" targetRef="task_mgr">
      <conditionExpression xsi:type="tFormalExpression"><![CDATA[\${amount > 500}]]></conditionExpression>
    </sequenceFlow>
    <sequenceFlow id="Flow_low" name="不超过500元" sourceRef="gw_amount" targetRef="end_1" />
  </process>
</definitions>`

const PROC_DEF = {
  id: 'flow_test01:1:1001',
  name: '事务单审批',
  deploymentId: '25001'
}

function createWrapper (propsData = {}) {
  return mount(StartParamDialog, {
    localVue,
    attachTo: document.body,
    propsData: {
      value: false,
      procDef: PROC_DEF,
      ...propsData
    },
    mocks: {
      $modal: {
        msgSuccess: jest.fn(),
        msgError: jest.fn()
      }
    }
  })
}

/** 从载荷中剥离流程主题，便于只断言业务变量 */
function businessVariables (payload) {
  const clone = { ...payload }
  delete clone.__processSubject
  return clone
}

describe('StartParamDialog - 打开弹窗自动识别参数', () => {
  let wrapper

  beforeEach(() => {
    readXml.mockResolvedValue({ data: BUSINESS_XML })
    definitionStart.mockResolvedValue({ code: 200, msg: '流程启动成功' })
    wrapper = createWrapper()
  })

  afterEach(() => {
    wrapper.destroy()
  })

  it('打开时按 deploymentId 拉取流程图并填充全部参数', async () => {
    await wrapper.setProps({ value: true })
    await flushPromises()

    expect(readXml).toHaveBeenCalledWith('25001')
    expect(wrapper.vm.loading).toBe(false)
    expect(wrapper.vm.params).toHaveLength(2)

    // 参数定义完整：key / 标签 / 类型 / 分组 / 必填
    const keys = wrapper.vm.params.map(item => item.key)
    expect(keys).toEqual(expect.arrayContaining(['isSuperior', 'isLegal']))
    wrapper.vm.params.forEach(item => {
      expect(item.label).not.toBe('')
      expect(item.type).toBe('string')
      expect(item.group).toBe('branch')
      expect(item.required).toBe(true)
    })

    // 默认值全部自动填写，打开即可提交
    expect(wrapper.vm.formValues).toEqual({ isSuperior: 'yes', isLegal: 'yes' })
    expect(wrapper.vm.submitError).toBe('')
  })

  it('判定参数的候选取值包含互斥值，也允许自定义输入', async () => {
    await wrapper.setProps({ value: true })
    await flushPromises()

    const superior = wrapper.vm.params.find(item => item.key === 'isSuperior')
    // 条件里只出现 yes，但候选中要补出 no，用户才能选到“不走该分支”
    expect(superior.options).toEqual(expect.arrayContaining(['yes', 'no']))
    expect(superior.rules[0]).toMatchObject({ operator: '==', threshold: 'yes', flowName: '需要上级部门' })
    expect(superior.gateway.defaultFlowName).toBe('无需上级部门')
  })

  it('流程图加载失败时给出告警，仍允许发起', async () => {
    readXml.mockRejectedValueOnce(new Error('network error'))
    await wrapper.setProps({ value: true })
    await flushPromises()

    expect(wrapper.vm.loading).toBe(false)
    expect(wrapper.vm.params).toHaveLength(0)
    expect(wrapper.vm.warnings.join()).toContain('流程图加载失败')

    await wrapper.vm.submit()
    expect(definitionStart).toHaveBeenCalledTimes(1)
    expect(businessVariables(definitionStart.mock.calls[0][1])).toEqual({})
  })

  it('节点参数（formProperty）同样自动填入并参与提交', async () => {
    readXml.mockResolvedValueOnce({ data: NODE_PARAM_XML })
    await wrapper.setProps({ value: false })
    await wrapper.setProps({ value: true })
    await flushPromises()

    const nodeParams = wrapper.vm.params.filter(item => item.group === 'node')
    expect(nodeParams.map(item => item.key)).toEqual(expect.arrayContaining(['reason', 'amount']))
    expect(wrapper.vm.params).toHaveLength(2)

    // 必填节点参数默认留空，需要用户填写
    expect(wrapper.vm.formValues.reason).toBe('')
    expect(wrapper.vm.formValues.amount).toBe('')

    await wrapper.setData({ formValues: { reason: '差旅报销', amount: 800 } })
    await wrapper.vm.submit()

    expect(businessVariables(definitionStart.mock.calls[0][1])).toEqual({ reason: '差旅报销', amount: 800 })
  })

  it('关闭弹窗会清空上次填写内容', async () => {
    await wrapper.setProps({ value: true })
    await flushPromises()
    expect(wrapper.vm.params).toHaveLength(2)

    await wrapper.setProps({ value: false })
    expect(wrapper.vm.params).toHaveLength(0)
    expect(wrapper.vm.formValues).toEqual({})
    expect(wrapper.vm.subject).toBe('')
    expect(wrapper.vm.submitError).toBe('')
  })
})

describe('StartParamDialog - 流程主题', () => {
  let wrapper

  beforeEach(async () => {
    readXml.mockResolvedValue({ data: EXPENSE_XML })
    definitionStart.mockResolvedValue({ code: 200, msg: '流程启动成功' })
    wrapper = createWrapper({ procDef: { id: 'flow_expense:1:2001', name: '费用报销', deploymentId: '26001' } })
    await wrapper.setProps({ value: true })
    await flushPromises()
  })

  afterEach(() => {
    wrapper.destroy()
  })

  it('打开时自动生成主题，包含流程名称并作为实例名称提交', async () => {
    expect(wrapper.vm.subject).toContain('费用报销')
    expect(wrapper.vm.subject.length).toBeGreaterThan(0)

    await wrapper.setData({ formValues: { amount: 600, reason: '打车费' } })
    await wrapper.vm.submit()

    const payload = definitionStart.mock.calls[0][1]
    expect(payload.__processSubject).toBe(wrapper.vm.subject)
    expect(payload.amount).toBe(600)
  })

  it('自定义主题后按新主题提交', async () => {
    await wrapper.setData({ subject: '市场部团建费用报销', formValues: { amount: 600, reason: '团建' } })
    await wrapper.vm.submit()

    expect(definitionStart.mock.calls[0][1].__processSubject).toBe('市场部团建费用报销')
  })

  it('主题为空或超长时拦截提交并给出提示', async () => {
    await wrapper.setData({ formValues: { amount: 600, reason: '打车费' } })

    await wrapper.setData({ subject: '   ' })
    await wrapper.vm.submit()
    expect(definitionStart).not.toHaveBeenCalled()
    expect(wrapper.vm.fieldErrors.__subject).toBe('请填写流程主题')
    expect(wrapper.vm.submitError).toBe('请填写流程主题')

    await wrapper.setData({ subject: '主'.repeat(101) })
    await wrapper.vm.submit()
    expect(definitionStart).not.toHaveBeenCalled()
    expect(wrapper.vm.fieldErrors.__subject).toContain('不能超过')
  })
})

describe('StartParamDialog - 判定规则与自定义阈值', () => {
  let wrapper

  beforeEach(async () => {
    readXml.mockResolvedValue({ data: EXPENSE_XML })
    definitionStart.mockResolvedValue({ code: 200, msg: '流程启动成功' })
    wrapper = createWrapper({ procDef: { id: 'flow_expense:1:2001', name: '费用报销', deploymentId: '26001' } })
    await wrapper.setProps({ value: true })
    await flushPromises()
  })

  afterEach(() => {
    wrapper.destroy()
  })

  it('数值条件解析为「大于 500」，并给出能命中分支的默认取值', () => {
    const amount = wrapper.vm.params.find(item => item.key === 'amount')
    expect(amount.type).toBe('number')
    expect(amount.rules[0]).toMatchObject({ operator: '>', threshold: 500, flowName: '大于500元' })
    expect(wrapper.vm.ruleConfig.amount).toEqual({ operator: '>', threshold: 500 })
    expect(wrapper.vm.formValues.amount).toBe(501)
    expect(wrapper.vm.autoSync.amount).toBe(true)
  })

  it('修改判定方式后自动推导取值，并预览为走默认分支', async () => {
    await wrapper.setData({
      ruleConfig: { amount: { operator: '<', threshold: 500 } },
      formValues: { amount: 501, reason: '打车费' }
    })
    wrapper.vm.handleRuleChange(wrapper.vm.params.find(item => item.key === 'amount'))
    await flushPromises()

    // 小于 500 → 自动取 499
    expect(wrapper.vm.formValues.amount).toBe(499)
    const preview = wrapper.vm.previewOf(wrapper.vm.params.find(item => item.key === 'amount'))
    expect(preview.text).toContain('满足「小于 500」')
    expect(preview.text).toContain('默认分支「不超过500元」')

    await wrapper.vm.submit()
    expect(definitionStart.mock.calls[0][1].amount).toBe(499)
  })

  it('自定义阈值为 1000 时，取值跟随阈值并参与提交', async () => {
    await wrapper.setData({
      ruleConfig: { amount: { operator: '>', threshold: 1000 } },
      formValues: { amount: 501, reason: '设备采购' }
    })
    wrapper.vm.handleRuleChange(wrapper.vm.params.find(item => item.key === 'amount'))
    await flushPromises()

    expect(wrapper.vm.formValues.amount).toBe(1001)
    await wrapper.vm.submit()

    expect(definitionStart.mock.calls[0][1].amount).toBe(1001)
    expect(definitionStart.mock.calls[0][1].reason).toBe('设备采购')
  })

  it('手动修改取值后取消自动同步，规则变化不再覆盖用户输入', async () => {
    const amount = wrapper.vm.params.find(item => item.key === 'amount')
    await wrapper.setData({ formValues: { amount: 800, reason: '打车费' } })

    wrapper.vm.handleValueChange(amount)
    expect(wrapper.vm.autoSync.amount).toBe(false)

    await wrapper.setData({ ruleConfig: { amount: { operator: '>', threshold: 2000 } } })
    wrapper.vm.handleRuleChange(amount)
    expect(wrapper.vm.formValues.amount).toBe(800)
  })

  it('阈值为空或非数字时拦截提交', async () => {
    await wrapper.setData({ formValues: { amount: 600, reason: '打车费' } })

    await wrapper.setData({ ruleConfig: { amount: { operator: '>', threshold: '' } } })
    await wrapper.vm.submit()
    expect(definitionStart).not.toHaveBeenCalled()
    expect(wrapper.vm.fieldErrors['amount.threshold']).toBe('请填写判定阈值')

    await wrapper.setData({ ruleConfig: { amount: { operator: '>', threshold: '五百' } } })
    await wrapper.vm.submit()
    expect(definitionStart).not.toHaveBeenCalled()
    expect(wrapper.vm.fieldErrors['amount.threshold']).toBe('判定阈值必须是数字')
  })

  it('判定取值非数字时拦截提交', async () => {
    await wrapper.setData({ formValues: { amount: '很多', reason: '打车费' } })
    await wrapper.vm.submit()

    expect(definitionStart).not.toHaveBeenCalled()
    expect(wrapper.vm.fieldErrors.amount).toBe('报销金额必须是数字')
  })

  it('恢复默认值会还原判定规则、取值与主题', async () => {
    await wrapper.setData({
      subject: '临时主题',
      ruleConfig: { amount: { operator: '<', threshold: 10 } },
      formValues: { amount: 9, reason: 'x' }
    })
    wrapper.vm.resetDefaults()

    expect(wrapper.vm.ruleConfig.amount).toEqual({ operator: '>', threshold: 500 })
    expect(wrapper.vm.formValues.amount).toBe(501)
    expect(wrapper.vm.subject).toContain('费用报销')
    expect(wrapper.vm.fieldErrors).toEqual({})
  })

  it('判定方式按参数类型限制：数字可选比较运算，字符串只能选相等性', async () => {
    const amount = wrapper.vm.params.find(item => item.key === 'amount')
    expect(wrapper.vm.operatorOptions(amount).map(item => item.value)).toEqual(['==', '!=', '>', '>=', '<', '<='])

    readXml.mockResolvedValueOnce({ data: BUSINESS_XML })
    await wrapper.setProps({ value: false })
    await wrapper.setProps({ value: true })
    await flushPromises()
    const superior = wrapper.vm.params.find(item => item.key === 'isSuperior')
    expect(wrapper.vm.operatorOptions(superior).map(item => item.value)).toEqual(['==', '!='])
  })
})

describe('StartParamDialog - 提交与结果处理', () => {
  let wrapper

  beforeEach(async () => {
    readXml.mockResolvedValue({ data: BUSINESS_XML })
    definitionStart.mockResolvedValue({ code: 200, msg: '流程启动成功' })
    wrapper = createWrapper()
    await wrapper.setProps({ value: true })
    await flushPromises()
  })

  afterEach(() => {
    wrapper.destroy()
  })

  it('提交时按参数名组装 variables 并调用发起接口', async () => {
    await wrapper.vm.submit()

    expect(definitionStart).toHaveBeenCalledTimes(1)
    expect(definitionStart.mock.calls[0][0]).toBe(PROC_DEF.id)
    expect(businessVariables(definitionStart.mock.calls[0][1])).toEqual({
      isSuperior: 'yes',
      isLegal: 'yes'
    })
    expect(definitionStart.mock.calls[0][1].__processSubject).toContain('事务单审批')
  })

  it('修改参数后提交，载荷跟随最新填写值', async () => {
    await wrapper.setData({ formValues: { isSuperior: 'no', isLegal: 'yes' } })
    await wrapper.vm.submit()

    expect(businessVariables(definitionStart.mock.calls[0][1])).toEqual({
      isSuperior: 'no',
      isLegal: 'yes'
    })
  })

  it('发起成功时提示成功、抛出 success 并关闭弹窗', async () => {
    await wrapper.vm.submit()
    await flushPromises()

    expect(wrapper.vm.$modal.msgSuccess).toHaveBeenCalledWith('流程启动成功')
    expect(wrapper.emitted('success')).toBeTruthy()
    expect(wrapper.emitted('error')).toBeFalsy()

    const inputEvents = wrapper.emitted('input')
    expect(inputEvents[inputEvents.length - 1]).toEqual([false])
    expect(wrapper.vm.submitting).toBe(false)
  })

  it('发起失败时回显错误、保持弹窗打开且不误报成功', async () => {
    definitionStart.mockRejectedValueOnce(new Error('流程已被挂起,请先激活流程'))

    await wrapper.vm.submit()
    await flushPromises()

    expect(wrapper.vm.submitError).toBe('流程已被挂起,请先激活流程')
    expect(wrapper.vm.$modal.msgSuccess).not.toHaveBeenCalled()
    expect(wrapper.emitted('success')).toBeFalsy()
    expect(wrapper.emitted('error')).toBeTruthy()

    // 弹窗未关闭，用户可修改后重试
    expect(wrapper.vm.visible).toBe(true)
    expect(wrapper.vm.submitting).toBe(false)
  })

  it('必填参数为空时不发起请求', async () => {
    await wrapper.setData({ formValues: { isSuperior: '', isLegal: '' } })

    await wrapper.vm.submit()

    expect(definitionStart).not.toHaveBeenCalled()
    expect(wrapper.emitted('success')).toBeFalsy()
  })

  it('缺少流程定义 ID 时直接提示，不调用接口', async () => {
    await wrapper.setProps({ procDef: { name: '异常流程' } })
    await wrapper.vm.submit()

    expect(definitionStart).not.toHaveBeenCalled()
    expect(wrapper.vm.submitError).toContain('缺少流程定义信息')
  })
})

describe('StartParamDialog - 审批路径预览', () => {
  let wrapper

  beforeEach(async () => {
    readXml.mockResolvedValue({ data: BUSINESS_XML })
    definitionStart.mockResolvedValue({ code: 200, msg: '流程启动成功' })
    wrapper = createWrapper()
    await wrapper.setProps({ value: true })
    await flushPromises()
  })

  afterEach(() => {
    wrapper.destroy()
  })

  it('打开后把流程图交给预览，并随判定取值实时更新走向', async () => {
    const preview = wrapper.findComponent({ name: 'FlowPathPreview' })
    expect(preview.exists()).toBe(true)
    expect(wrapper.vm.xmlContent).toContain('事务单审批')
    expect(preview.vm.tree.taskCount).toBe(2)
    expect(preview.vm.path.decisions.gw_1).toBe('Flow_4')
    expect(preview.vm.path.nodeIds.has('task_3')).toBe(true)

    await wrapper.setData({ formValues: { isSuperior: 'no', isLegal: 'yes' } })
    await flushPromises()

    expect(preview.vm.path.decisions.gw_1).toBe('Flow_5')
    expect(preview.vm.path.nodeIds.has('task_3')).toBe(false)
    expect(preview.findAll('.fp-node.is-dim').length).toBeGreaterThan(0)
  })

  it('换一个流程重新打开时预览同步刷新', async () => {
    await wrapper.setProps({ value: false })

    readXml.mockResolvedValueOnce({ data: EXPENSE_XML })
    await wrapper.setProps({ value: true })
    await flushPromises()

    expect(wrapper.vm.xmlContent).toContain('费用报销')
    const preview = wrapper.findComponent({ name: 'FlowPathPreview' })
    expect(preview.vm.graph.process.name).toBe('费用报销')
    expect(preview.vm.tree.taskCount).toBe(1)
  })
})

describe('StartParamDialog - 审批人设置标签页', () => {
  let wrapper

  beforeEach(async () => {
    readXml.mockResolvedValue({ data: BUSINESS_XML })
    listFlowNodes.mockResolvedValue({
      data: [
        {
          nodeKey: 'task_1',
          nodeName: '部门负责人审批',
          nodeType: 'userTask',
          assignable: true,
          status: 'pending',
          statusText: '待流转',
          modelAssignee: '候选角色：manager',
          assigneeText: '候选角色：manager',
          configured: false
        },
        {
          nodeKey: 'task_3',
          nodeName: '上级部门审批',
          nodeType: 'userTask',
          assignable: true,
          status: 'pending',
          statusText: '待流转',
          modelAssignee: '候选角色：superior',
          assigneeType: 'user',
          assigneeValue: '100',
          assigneeText: '指定人员：张三',
          configured: true
        }
      ]
    })
    wrapper = createWrapper()
    await wrapper.setProps({ value: true })
    await flushPromises()
  })

  afterEach(() => {
    wrapper.destroy()
  })

  it('切换到审批人设置时按当前流程定义同步节点信息', async () => {
    const tab = wrapper.findAll('.el-tabs__item').wrappers.find(item => item.text() === '审批人设置')
    expect(tab).toBeTruthy()
    tab.trigger('click')
    await flushPromises()

    expect(listFlowNodes).toHaveBeenCalledWith({
      procDefId: 'flow_test01:1:1001',
      deployId: '25001'
    })
    const items = wrapper.findAll('.fna-item')
    expect(items).toHaveLength(2)
    expect(items.at(1).text()).toContain('指定人员：张三')
  })

  it('已保存的自定义审批人会同步到审批路径预览', async () => {
    wrapper.setData({
      assigneeOverrides: { task_3: { type: 'user', text: '指定人员：张三' } }
    })
    await flushPromises()

    const preview = wrapper.findComponent({ name: 'FlowPathPreview' })
    expect(preview.props('assigneeOverrides')).toEqual({
      task_3: { type: 'user', text: '指定人员：张三' }
    })
  })
})
