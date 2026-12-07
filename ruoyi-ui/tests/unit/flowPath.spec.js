import { createLocalVue, mount } from '@vue/test-utils'
import ElementUI from 'element-ui'

jest.mock('@/api/flowable/definition', () => ({
  roleList: jest.fn(() => Promise.resolve({
    data: [
      { roleKey: 'manager', roleName: '部门经理' },
      { roleKey: 'legal', roleName: '法务' }
    ]
  }))
}))

import {
  parseFlowPath,
  buildPathTree,
  resolveActivePath,
  describePathStatus,
  resolveAssignees,
  nodeTypeMeta
} from '@/utils/flowPath'
import FlowPathPreview from '@/views/flowable/definition/components/FlowPathPreview.vue'

const localVue = createLocalVue()
localVue.use(ElementUI)

const BUSINESS_XML = `<?xml version="1.0" encoding="UTF-8"?>
<definitions xmlns="http://www.omg.org/spec/BPMN/20100524/MODEL"
             xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
             xmlns:flowable="http://flowable.org/bpmn"
             targetNamespace="http://www.flowable.org/processdef">
  <process id="flow_test01" name="事务单审批">
    <documentation>事务单审批流程说明</documentation>
    <startEvent id="start_1" name="提交事务单" />
    <exclusiveGateway id="gw_1" name="是否需要上级部门审批" default="Flow_5" />
    <userTask id="task_3" name="上级部门审批" flowable:candidateGroups="manager" />
    <exclusiveGateway id="gw_2" name="是否需要法务审批" default="Flow_8" />
    <userTask id="task_4" name="法务审批" flowable:assignee="\${initiator}">
      <extensionElements>
        <flowable:formProperty id="opinion" name="法务意见" type="string" required="true" />
      </extensionElements>
      <documentation>法务合规审核</documentation>
    </userTask>
    <endEvent id="end_1" name="结束" />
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
    <sequenceFlow id="Flow_9" sourceRef="task_4" targetRef="end_1" />
  </process>
</definitions>`

const EXPENSE_XML = `<?xml version="1.0" encoding="UTF-8"?>
<definitions xmlns="http://www.omg.org/spec/BPMN/20100524/MODEL"
             xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
             xmlns:flowable="http://flowable.org/bpmn"
             targetNamespace="http://www.flowable.org/processdef">
  <process id="flow_expense" name="费用报销">
    <startEvent id="start_1" name="提交报销" />
    <exclusiveGateway id="gw_amount" name="报销金额" default="Flow_low" />
    <userTask id="task_mgr" name="部门经理审批" flowable:candidateUsers="zhangsan,lisi" />
    <endEvent id="end_1" name="结束" />
    <sequenceFlow id="Flow_start" sourceRef="start_1" targetRef="gw_amount" />
    <sequenceFlow id="Flow_high" name="大于 500 元" sourceRef="gw_amount" targetRef="task_mgr">
      <conditionExpression xsi:type="tFormalExpression"><![CDATA[\${amount > 500}]]></conditionExpression>
    </sequenceFlow>
    <sequenceFlow id="Flow_low" name="不超过 500 元" sourceRef="gw_amount" targetRef="end_1" />
    <sequenceFlow id="Flow_mgr_end" sourceRef="task_mgr" targetRef="end_1" />
  </process>
</definitions>`

const PARALLEL_XML = `<?xml version="1.0" encoding="UTF-8"?>
<definitions xmlns="http://www.omg.org/spec/BPMN/20100524/MODEL"
             targetNamespace="http://www.flowable.org/processdef">
  <process id="flow_parallel" name="并行审批">
    <startEvent id="start_1" name="发起" />
    <parallelGateway id="gw_parallel" name="并行" />
    <userTask id="task_a" name="财务审批" />
    <userTask id="task_b" name="人事审批" />
    <endEvent id="end_1" name="结束" />
    <sequenceFlow id="f1" sourceRef="start_1" targetRef="gw_parallel" />
    <sequenceFlow id="f2" sourceRef="gw_parallel" targetRef="task_a" />
    <sequenceFlow id="f3" sourceRef="gw_parallel" targetRef="task_b" />
    <sequenceFlow id="f4" sourceRef="task_a" targetRef="end_1" />
    <sequenceFlow id="f5" sourceRef="task_b" targetRef="end_1" />
  </process>
</definitions>`

describe('flowPath - 解析流程图', () => {
  it('识别流程信息、节点、连线与默认分支', () => {
    const graph = parseFlowPath(BUSINESS_XML)

    expect(graph.error).toBe('')
    expect(graph.process).toMatchObject({ id: 'flow_test01', name: '事务单审批' })
    expect(graph.nodes).toHaveLength(6)
    expect(graph.start).toBe('start_1')
    expect(graph.ends).toEqual(['end_1'])

    const superior = graph.nodeMap.task_3
    expect(superior.name).toBe('上级部门审批')
    expect(superior.candidateGroups).toBe('manager')
    expect(nodeTypeMeta(superior.type)).toMatchObject({ label: '审批节点', kind: 'task' })

    const legal = graph.nodeMap.task_4
    expect(legal.assignee).toBe('${initiator}')
    expect(legal.documentation).toBe('法务合规审核')
    expect(legal.formProperties).toEqual([
      { id: 'opinion', name: '法务意见', type: 'string', required: true }
    ])

    const needSuperior = graph.flows.find(flow => flow.id === 'Flow_4')
    expect(needSuperior.condition).toContain("isSuperior == 'yes'")
    expect(needSuperior.isDefault).toBe(false)
    // default 属性指向的连线标记为默认分支
    expect(graph.flows.find(flow => flow.id === 'Flow_5').isDefault).toBe(true)
    expect(graph.flows.find(flow => flow.id === 'Flow_8').isDefault).toBe(true)
  })

  it('XML 非法或缺少内容时给出错误，不抛异常', () => {
    expect(parseFlowPath('').error).toContain('未获取到')
    expect(parseFlowPath('<definitions><process></definitions>').error).toContain('解析失败')
    expect(parseFlowPath('<definitions><foo /></definitions>').error).toContain('未找到流程定义')
  })

  it('缺少开始 / 结束节点时给出告警', () => {
    const graph = parseFlowPath(`<definitions xmlns="http://www.omg.org/spec/BPMN/20100524/MODEL">
      <process id="p1" name="空流程"><userTask id="t1" name="审批" /></process>
    </definitions>`)
    expect(graph.warnings.join()).toContain('缺少开始节点')
    expect(graph.warnings.join()).toContain('缺少结束节点')
  })
})

describe('flowPath - 审批路径展开', () => {
  it('按网关展开分支，汇合后的公共节点只渲染一次', () => {
    const tree = buildPathTree(parseFlowPath(BUSINESS_XML))

    // start → 上级部门判断 →（汇合到法务判断）→ end
    expect(tree.steps.map(step => step.type)).toEqual(['node', 'branch', 'branch', 'node'])
    expect(tree.steps[0].node.type).toBe('startEvent')
    expect(tree.steps[3].node.id).toBe('end_1')

    const superiorGateway = tree.steps[1]
    expect(superiorGateway.node.id).toBe('gw_1')
    expect(superiorGateway.joinId).toBe('gw_2')
    expect(superiorGateway.branches).toHaveLength(2)
    expect(superiorGateway.branches[0]).toMatchObject({ flowId: 'Flow_4', name: '需要上级部门', isDefault: false })
    expect(superiorGateway.branches[0].steps.map(step => step.node.id)).toEqual(['task_3'])
    // 默认分支直接汇合到法务判断，不重复渲染
    expect(superiorGateway.branches[1].steps).toEqual([])

    const legalGateway = tree.steps[2]
    expect(legalGateway.node.id).toBe('gw_2')
    expect(legalGateway.joinId).toBe('end_1')
    expect(legalGateway.branches[0].steps.map(step => step.node.id)).toEqual(['task_4'])
    expect(legalGateway.branches[1].steps).toEqual([])

    expect(tree.taskCount).toBe(2)
    expect(tree.gatewayCount).toBe(2)
  })

  it('并行网关展开成多条分支，且不会无限递归', () => {
    const tree = buildPathTree(parseFlowPath(PARALLEL_XML))
    const branch = tree.steps.find(step => step.type === 'branch')
    expect(branch.branches).toHaveLength(2)
    expect(branch.branches[0].steps[0].node.id).toBe('task_a')
    expect(branch.branches[1].steps[0].node.id).toBe('task_b')
    // 两条分支都在 end_1 汇合，结束节点只出现一次
    expect(tree.steps.filter(step => step.type === 'node' && step.node.type === 'endEvent')).toHaveLength(1)
  })
})

describe('flowPath - 按当前取值推算走向', () => {
  const graph = parseFlowPath(BUSINESS_XML)

  it('全部条件满足时经过两个审批节点', () => {
    const path = resolveActivePath(graph, { isSuperior: 'yes', isLegal: 'yes' })

    expect(path.known).toBe(true)
    expect(Array.from(path.nodeIds)).toEqual(expect.arrayContaining(['start_1', 'gw_1', 'task_3', 'gw_2', 'task_4', 'end_1']))
    expect(path.decisions.gw_1).toBe('Flow_4')
    expect(path.decisions.gw_2).toBe('Flow_7')
    expect(Object.keys(path.unknown)).toHaveLength(0)
  })

  it('不满足上级部门条件时跳过该审批节点，走默认分支', () => {
    const path = resolveActivePath(graph, { isSuperior: 'no', isLegal: 'yes' })

    expect(path.nodeIds.has('task_3')).toBe(false)
    expect(path.nodeIds.has('task_4')).toBe(true)
    expect(path.decisions.gw_1).toBe('Flow_5')
    expect(path.flowIds.has('Flow_4')).toBe(false)
  })

  it('参数未填写时不误判走向，并给出待确认状态', () => {
    const path = resolveActivePath(graph, {})

    expect(path.decisions.gw_1).toBe('')
    expect(path.unknown.gw_1).toBe('unknown')
    expect(path.nodeIds.has('task_3')).toBe(false)
    expect(describePathStatus(graph, path).type).toBe('warning')
  })

  it('数字阈值：金额大于 500 时进入经理审批，否则直接结束', () => {
    const expense = parseFlowPath(EXPENSE_XML)

    const high = resolveActivePath(expense, { amount: 600 })
    expect(high.decisions.gw_amount).toBe('Flow_high')
    expect(high.nodeIds.has('task_mgr')).toBe(true)

    const low = resolveActivePath(expense, { amount: 100 })
    expect(low.decisions.gw_amount).toBe('Flow_low')
    expect(low.nodeIds.has('task_mgr')).toBe(false)
    expect(describePathStatus(expense, low)).toMatchObject({ type: 'success' })
  })

  it('并行网关会同时点亮两条分支', () => {
    const parallel = parseFlowPath(PARALLEL_XML)
    const path = resolveActivePath(parallel, {})
    expect(path.nodeIds.has('task_a')).toBe(true)
    expect(path.nodeIds.has('task_b')).toBe(true)
    expect(path.decisions.gw_parallel).toEqual(['f2', 'f3'])
  })
})

describe('flowPath - 办理人展示', () => {
  it('识别发起人、候选角色并翻译角色名称', () => {
    const graph = parseFlowPath(BUSINESS_XML)
    const legal = resolveAssignees(graph.nodeMap.task_4, {}, {})
    expect(legal.text).toBe('发起人（提交人）')

    const superior = resolveAssignees(graph.nodeMap.task_3, {}, { manager: '部门经理' })
    expect(superior.text).toBe('角色：部门经理')
    expect(superior.items[0]).toMatchObject({ type: 'role', key: 'manager' })
  })

  it('候选用户拆分为多个办理人，未配置时提示缺失', () => {
    const graph = parseFlowPath(EXPENSE_XML)
    const manager = resolveAssignees(graph.nodeMap.task_mgr, {}, {})
    expect(manager.items.map(item => item.text)).toEqual(['用户：zhangsan', '用户：lisi'])
    expect(manager.missing).toBe(false)

    const orphan = resolveAssignees({ id: 'x', type: 'userTask' }, {}, {})
    expect(orphan.missing).toBe(true)
  })

  it('支持 ${变量} 形式的动态办理人，取值变化后文案同步更新', () => {
    const node = { id: 't', type: 'userTask', assignee: '${approver}' }
    expect(resolveAssignees(node, {}, {}).text).toBe('办理人：发起时按「approver」确定')
    expect(resolveAssignees(node, { approver: '张三' }, {}).text).toBe('办理人：张三')
  })
})

describe('FlowPathPreview - 只读预览组件', () => {
  function createWrapper (propsData = {}) {
    return mount(FlowPathPreview, {
      localVue,
      propsData: {
        xml: BUSINESS_XML,
        values: { isSuperior: 'yes', isLegal: 'yes' },
        ...propsData
      }
    })
  }

  it('渲染完整审批路径与节点顺序', () => {
    const wrapper = createWrapper()
    const names = wrapper.findAll('.fp-node-name').wrappers.map(item => item.text())

    expect(names).toEqual(['提交事务单', '上级部门审批', '法务审批', '结束'])
    expect(wrapper.vm.tree.taskCount).toBe(2)
    expect(wrapper.text()).toContain('共 2 个审批节点')
    expect(wrapper.text()).toContain('本次经过 2 个')
    wrapper.destroy()
  })

  it('按当前取值高亮实际分支，改取值后即时更新', async () => {
    const wrapper = createWrapper()

    expect(wrapper.findAll('.fp-branch.is-active')).toHaveLength(2)
    expect(wrapper.findAll('.fp-node.is-dim')).toHaveLength(0)

    await wrapper.setProps({ values: { isSuperior: 'no', isLegal: 'yes' } })
    const activeBranches = wrapper.findAll('.fp-branch.is-active')
    // 上级部门走默认分支、法务走条件分支，共两条活跃分支
    expect(activeBranches).toHaveLength(2)
    expect(activeBranches.at(0).text()).toContain('无需上级部门')
    // 被跳过的审批节点弱化展示
    expect(wrapper.findAll('.fp-node.is-dim').length).toBeGreaterThan(0)
    wrapper.destroy()
  })

  it('点击节点可展开办理人、表单字段等详情', async () => {
    const wrapper = createWrapper()
    const node = wrapper.findAll('.fp-node').at(2)
    expect(node.text()).not.toContain('节点标识')

    await node.find('.fp-node-head').trigger('click')
    expect(node.text()).toContain('节点标识')
    expect(node.text()).toContain('发起人（提交人）')
    expect(node.text()).toContain('法务意见')
    wrapper.destroy()
  })

  it('流程图缺失时展示空状态，移动端默认收起', async () => {
    const wrapper = createWrapper({ xml: '' })
    expect(wrapper.text()).toContain('未获取到流程图内容')

    const narrow = createWrapper({ narrow: true })
    expect(narrow.vm.expanded).toBe(false)
    expect(narrow.find('.fp-panel-body').element.style.display).toBe('none')

    await narrow.find('.fp-toggle').trigger('click')
    expect(narrow.vm.expanded).toBe(true)
    wrapper.destroy()
    narrow.destroy()
  })
})
