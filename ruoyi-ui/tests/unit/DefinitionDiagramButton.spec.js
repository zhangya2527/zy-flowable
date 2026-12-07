/**
 * 流程定义列表页「流程图」按钮联动测试
 * 目的：确认点击按钮确实能驱动 FlowDiagramDialog 打开（避免 ref 拿不到导致“点击无反应”），
 *      并在组件缺失时给出可见提示而不是静默失败。
 */
import { createLocalVue, mount } from '@vue/test-utils'
import ElementUI from 'element-ui'

jest.mock('@/api/flowable/definition', () => ({
  listDefinition: jest.fn(() => Promise.resolve({ rows: [], total: 0 })),
  updateState: jest.fn(),
  delDeployment: jest.fn(),
  addDeployment: jest.fn(),
  updateDeployment: jest.fn(),
  exportDeployment: jest.fn(),
  definitionStart: jest.fn(),
  flowXmlAndNode: jest.fn(),
  getDiagram: jest.fn()
}))

jest.mock('@/api/flowable/form', () => ({
  getForm: jest.fn(),
  addDeployForm: jest.fn(),
  listForm: jest.fn(() => Promise.resolve({ rows: [], total: 0 }))
}))

// 这些子组件依赖 bpmn-js / vform，本用例只关心按钮与弹窗的联动，整体替换掉
jest.mock('@/components/Process/viewer', () => ({ name: 'BpmnViewer', render: h => h('div') }))
jest.mock('@/views/flowable/definition/model', () => ({ name: 'Model', render: h => h('div') }))
jest.mock('@/views/flowable/definition/ApiDocDialog', () => ({ name: 'ApiDocDialog', render: h => h('div') }))
jest.mock('@/views/flowable/definition/AiFlowDialog', () => ({ name: 'AiFlowDialog', render: h => h('div') }))
jest.mock('@/views/flowable/definition/StartParamDialog', () => ({ name: 'StartParamDialog', render: h => h('div') }))

// jest.mock 会被提升到文件顶部，这里通过全局钩子拿到可断言的 spy
jest.mock('@/views/flowable/definition/components/FlowDiagramDialog', () => ({
  name: 'FlowDiagramDialog',
  render: h => h('div'),
  methods: {
    open (row) {
      if (global.__diagramOpen) {
        global.__diagramOpen(row)
      }
    }
  }
}))

import DefinitionIndex from '@/views/flowable/definition/index.vue'

const localVue = createLocalVue()
localVue.use(ElementUI)
// 页面模板里用到 RuoYi 全局注入的 dict，测试环境补一个空字典
localVue.mixin({
  data () {
    return { dict: { type: {} } }
  }
})

const ROW = {
  id: 'flow_7a2b9c4e:2:45004',
  flowKey: 'flow_7a2b9c4e',
  name: '差旅审批流程',
  version: 2,
  deploymentId: '45001',
  suspensionState: 1
}

function buildWrapper () {
  return mount(DefinitionIndex, {
    localVue,
    mocks: {
      $modal: { msgError: jest.fn(), msgSuccess: jest.fn(), confirm: jest.fn() },
      $message: { error: jest.fn(), success: jest.fn() },
      $router: { push: jest.fn() },
      $route: { query: {} }
    },
    stubs: {
      'v-form-render': true,
      pagination: true
    }
  })
}

describe('流程定义列表 - 流程图按钮', () => {
  let mockOpen
  beforeEach(() => {
    mockOpen = jest.fn()
    global.__diagramOpen = mockOpen
  })

  it('点击「流程图」按钮会调用弹窗的 open 方法并传入当前行', () => {
    const wrapper = buildWrapper()
    wrapper.vm.handleDiagram(ROW)
    expect(mockOpen).toHaveBeenCalledTimes(1)
    expect(mockOpen).toHaveBeenCalledWith(ROW)
    wrapper.destroy()
  })

  it('组件未就绪时给出可见提示，而不是静默无反应', () => {
    const wrapper = buildWrapper()
    const msgError = jest.fn()
    wrapper.vm.$modal.msgError = msgError
    // 模拟 $refs 缺失
    wrapper.vm.$refs.flowDiagramDialog = undefined
    wrapper.vm.handleDiagram(ROW)
    expect(mockOpen).not.toHaveBeenCalled()
    expect(msgError).toHaveBeenCalled()
    wrapper.destroy()
  })

  it('open 抛异常时会提示失败原因', () => {
    const wrapper = buildWrapper()
    const msgError = jest.fn()
    wrapper.vm.$modal.msgError = msgError
    mockOpen.mockImplementationOnce(() => {
      throw new Error('boom')
    })
    wrapper.vm.handleDiagram(ROW)
    expect(msgError).toHaveBeenCalledWith(expect.stringContaining('boom'))
    wrapper.destroy()
  })

  it('空行数据直接忽略', () => {
    const wrapper = buildWrapper()
    wrapper.vm.handleDiagram(null)
    expect(mockOpen).not.toHaveBeenCalled()
    wrapper.destroy()
  })
})
