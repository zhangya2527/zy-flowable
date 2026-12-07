import { createLocalVue, mount } from '@vue/test-utils'
import ElementUI from 'element-ui'

jest.mock('@/api/flowable/node', () => ({
  listFlowNodes: jest.fn(),
  saveNodeAssignee: jest.fn(),
  resetNodeAssignee: jest.fn(),
  listAssigneeUsers: jest.fn(() => Promise.resolve({ data: [] })),
  listAssigneeRoles: jest.fn(() => Promise.resolve({ data: [] }))
}))

import {
  listFlowNodes,
  saveNodeAssignee,
  resetNodeAssignee,
  listAssigneeUsers,
  listAssigneeRoles
} from '@/api/flowable/node'
import FlowNodeAssignee from '@/views/flowable/definition/components/FlowNodeAssignee.vue'

const flushPromises = () => new Promise(resolve => setTimeout(resolve, 0))

const localVue = createLocalVue()
localVue.use(ElementUI)

/** 模拟后端返回的节点列表：顺序与流程图一致，第三个节点已配置审批人 */
function buildNodes () {
  return [
    {
      nodeKey: 'task_1',
      nodeName: '部门负责人审批',
      nodeType: 'userTask',
      assignable: true,
      status: 'pending',
      statusText: '待流转',
      modelAssignee: '候选角色：manager',
      assigneeType: '',
      assigneeValue: '',
      assigneeText: '候选角色：manager',
      configured: false
    },
    {
      nodeKey: 'task_2',
      nodeName: '总经理审批',
      nodeType: 'userTask',
      assignable: true,
      status: 'pending',
      statusText: '待流转',
      modelAssignee: '指定人员：${initiator}',
      assigneeType: '',
      assigneeValue: '',
      assigneeText: '发起人',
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
}

function createWrapper (propsData = {}) {
  return mount(FlowNodeAssignee, {
    localVue,
    propsData: Object.assign({ procDefId: 'flow_7a2b9c4e:1:25004', deployId: '25001' }, propsData),
    mocks: {
      $modal: { msgSuccess: jest.fn() },
      $confirm: jest.fn(() => Promise.resolve())
    }
  })
}

function findButton (wrapper, text) {
  return wrapper.findAll('button').wrappers.find(button => button.text().indexOf(text) >= 0)
}

describe('FlowNodeAssignee - 节点审批人', () => {
  beforeEach(() => {
    jest.clearAllMocks()
    listFlowNodes.mockResolvedValue({ data: buildNodes() })
    listAssigneeUsers.mockResolvedValue({
      data: [
        { userId: 1, userName: 'admin', nickName: '若依' },
        { userId: 100, userName: 'zhangsan', nickName: '张三' }
      ]
    })
    listAssigneeRoles.mockResolvedValue({
      data: [{ roleKey: 'common', roleName: '普通角色' }]
    })
    saveNodeAssignee.mockResolvedValue({
      code: 200,
      msg: '审批人已保存',
      data: Object.assign({}, buildNodes()[1], {
        configured: true,
        assigneeType: 'user',
        assigneeValue: '100',
        assigneeText: '指定人员：张三'
      })
    })
    resetNodeAssignee.mockResolvedValue({ code: 200, msg: '已恢复为流程图默认办理人' })
  })

  it('打开后同步获取节点，按流程图顺序展示并默认选中第一个节点', async () => {
    const wrapper = createWrapper()
    await flushPromises()

    expect(listFlowNodes).toHaveBeenCalledWith({
      procDefId: 'flow_7a2b9c4e:1:25004',
      deployId: '25001'
    })
    const items = wrapper.findAll('.fna-item')
    expect(items).toHaveLength(3)
    expect(items.at(0).text()).toContain('部门负责人审批')
    expect(items.at(2).text()).toContain('指定人员：张三')
    // 已配置的节点带「自定义」标记，未配置的保留流程图默认文案
    expect(items.at(2).text()).toContain('自定义')
    expect(wrapper.vm.currentKey).toBe('task_1')
    expect(wrapper.text()).toContain('共 3 个审批节点 · 已自定义 1 个')

    wrapper.destroy()
  })

  it('节点信息获取失败时给出错误提示，点击重试后恢复', async () => {
    listFlowNodes.mockRejectedValueOnce(new Error('节点接口超时'))
    const wrapper = createWrapper()
    await flushPromises()

    expect(wrapper.find('.fna-error').exists()).toBe(true)
    expect(wrapper.text()).toContain('节点接口超时')
    expect(wrapper.findAll('.fna-item')).toHaveLength(0)

    findButton(wrapper, '重试').trigger('click')
    await flushPromises()

    expect(wrapper.find('.fna-error').exists()).toBe(false)
    expect(wrapper.findAll('.fna-item')).toHaveLength(3)

    wrapper.destroy()
  })

  it('审批人为空时拦截保存，不调用接口', async () => {
    const wrapper = createWrapper()
    await flushPromises()

    // 切换到需要选择人员的节点
    wrapper.vm.switchTo(wrapper.vm.nodes[1])
    await flushPromises()
    await wrapper.setData({ draft: { type: 'user', value: [] } })

    findButton(wrapper, '保存审批人').trigger('click')
    await flushPromises()

    expect(wrapper.text()).toContain('请选择审批人，审批人不能为空')
    expect(saveNodeAssignee).not.toHaveBeenCalled()

    wrapper.destroy()
  })

  it('候选角色为空时同样拦截保存', async () => {
    const wrapper = createWrapper()
    await flushPromises()

    wrapper.vm.switchTo(wrapper.vm.nodes[1])
    await wrapper.setData({ draft: { type: 'role', value: [] } })

    findButton(wrapper, '保存审批人').trigger('click')
    await flushPromises()

    expect(wrapper.text()).toContain('请选择候选角色，候选角色不能为空')
    expect(saveNodeAssignee).not.toHaveBeenCalled()

    wrapper.destroy()
  })

  it('保存审批人：提交正确载荷，节点标记为自定义并同步给预览', async () => {
    const wrapper = createWrapper()
    await flushPromises()

    wrapper.vm.switchTo(wrapper.vm.nodes[1])
    await wrapper.setData({ draft: { type: 'user', value: ['100'] } })

    findButton(wrapper, '保存审批人').trigger('click')
    await flushPromises()

    expect(saveNodeAssignee).toHaveBeenCalledWith({
      procDefId: 'flow_7a2b9c4e:1:25004',
      deployId: '25001',
      nodeKey: 'task_2',
      assigneeType: 'user',
      assigneeValue: '100'
    })
    const node = wrapper.vm.nodes.find(item => item.nodeKey === 'task_2')
    expect(node.configured).toBe(true)
    expect(node.assigneeText).toBe('指定人员：张三')
    expect(wrapper.vm.dirty).toBe(false)
    expect(wrapper.emitted().change).toBeTruthy()
    expect(wrapper.emitted().change.pop()[0]).toMatchObject({
      task_2: { type: 'user', text: '指定人员：张三' }
    })
    expect(wrapper.vm.$modal.msgSuccess).toHaveBeenCalled()

    wrapper.destroy()
  })

  it('保存失败时展示错误信息，保留当前编辑内容', async () => {
    saveNodeAssignee.mockRejectedValueOnce(new Error('审批人不存在或已删除：100'))
    const wrapper = createWrapper()
    await flushPromises()

    wrapper.vm.switchTo(wrapper.vm.nodes[1])
    await wrapper.setData({ draft: { type: 'user', value: ['100'] } })

    findButton(wrapper, '保存审批人').trigger('click')
    await flushPromises()

    expect(wrapper.vm.draftError).toBe('审批人不存在或已删除：100')
    expect(wrapper.vm.draft.value).toEqual(['100'])
    expect(wrapper.vm.dirty).toBe(true)

    wrapper.destroy()
  })

  it('节点切换：有未保存修改时二次确认，取消则留在当前节点', async () => {
    const wrapper = createWrapper()
    await flushPromises()

    wrapper.vm.switchTo(wrapper.vm.nodes[1])
    await wrapper.setData({ draft: { type: 'user', value: ['100'] } })
    wrapper.vm.$confirm.mockImplementationOnce(() => Promise.reject(new Error('cancel')))

    wrapper.findAll('.fna-item').at(2).trigger('click')
    await flushPromises()

    expect(wrapper.vm.$confirm).toHaveBeenCalled()
    expect(wrapper.vm.currentKey).toBe('task_2')

    wrapper.destroy()
  })

  it('节点切换：确认放弃修改后进入新节点，并按新节点重建草稿', async () => {
    const wrapper = createWrapper()
    await flushPromises()

    wrapper.vm.switchTo(wrapper.vm.nodes[1])
    await wrapper.setData({ draft: { type: 'user', value: ['100'] } })

    wrapper.findAll('.fna-item').at(2).trigger('click')
    await flushPromises()

    expect(wrapper.vm.currentKey).toBe('task_3')
    expect(wrapper.vm.draft).toEqual({ type: 'user', value: ['100'] })
    expect(wrapper.vm.dirty).toBe(false)

    wrapper.destroy()
  })

  it('切换节点后保存的是新节点，不会写回上一个节点', async () => {
    saveNodeAssignee.mockResolvedValue({
      code: 200,
      data: Object.assign({}, buildNodes()[2], {
        configured: true,
        assigneeType: 'role',
        assigneeValue: 'common',
        assigneeText: '候选角色：普通角色'
      })
    })
    const wrapper = createWrapper()
    await flushPromises()

    wrapper.vm.switchTo(wrapper.vm.nodes[2])
    await wrapper.setData({ draft: { type: 'role', value: ['common'] } })

    findButton(wrapper, '保存审批人').trigger('click')
    await flushPromises()

    expect(saveNodeAssignee).toHaveBeenCalledWith(
      expect.objectContaining({ nodeKey: 'task_3', assigneeType: 'role', assigneeValue: 'common' })
    )

    wrapper.destroy()
  })

  it('恢复默认：调用接口并回到流程图原有办理人', async () => {
    const wrapper = createWrapper()
    await flushPromises()

    wrapper.vm.switchTo(wrapper.vm.nodes[2])
    await wrapper.setData({ draft: { type: 'role', value: ['superior'] } })

    findButton(wrapper, '恢复默认').trigger('click')
    await flushPromises()

    expect(resetNodeAssignee).toHaveBeenCalledWith({
      procDefId: 'flow_7a2b9c4e:1:25004',
      deployId: '25001',
      nodeKey: 'task_3'
    })
    const node = wrapper.vm.nodes.find(item => item.nodeKey === 'task_3')
    expect(node.configured).toBe(false)
    expect(node.assigneeText).toBe('候选角色：superior')
    expect(wrapper.emitted().change.pop()[0]).toEqual({})

    wrapper.destroy()
  })

  it('流程没有审批节点时展示空状态', async () => {
    listFlowNodes.mockResolvedValue({ data: [] })
    const wrapper = createWrapper()
    await flushPromises()

    expect(wrapper.text()).toContain('当前流程没有可设置审批人的节点')

    wrapper.destroy()
  })

  it('缺少流程定义信息时不发请求，直接提示', async () => {
    const wrapper = createWrapper({ procDefId: '', deployId: '' })
    await flushPromises()

    expect(listFlowNodes).not.toHaveBeenCalled()
    expect(wrapper.text()).toContain('缺少流程定义信息')
  })
})
