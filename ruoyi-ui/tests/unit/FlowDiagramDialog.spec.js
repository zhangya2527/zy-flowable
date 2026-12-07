import { createLocalVue, mount } from '@vue/test-utils'
import ElementUI from 'element-ui'

jest.mock('@/api/flowable/definition', () => ({
  getDiagram: jest.fn()
}))

jest.mock('@/components/Process/common', () => {
  const canvas = {
    zoom: jest.fn(() => 1)
  }
  const instance = {
    importXML: jest.fn(() => Promise.resolve()),
    getDefinitions: jest.fn(() => ({ diagrams: [{}] })),
    on: jest.fn(),
    off: jest.fn(),
    get: jest.fn(() => canvas),
    destroy: jest.fn()
  }
  return {
    CustomViewer: jest.fn(() => instance),
    __viewer: instance,
    __canvas: canvas
  }
})

import { getDiagram } from '@/api/flowable/definition'
import { __viewer, __canvas } from '@/components/Process/common'
import FlowDiagramDialog from '@/views/flowable/definition/components/FlowDiagramDialog.vue'

const flushPromises = () => new Promise(resolve => setTimeout(resolve, 0))

const localVue = createLocalVue()
localVue.use(ElementUI)

/** 一行流程定义数据，id 为流程定义ID */
const ROW = {
  id: 'flow_7a2b9c4e:1:25004',
  flowKey: 'flow_7a2b9c4e',
  name: '事务单审批',
  version: 1,
  deploymentId: '25001',
  deploymentTime: '2026-12-02 14:37:10'
}

function buildWrapper () {
  return mount(FlowDiagramDialog, {
    localVue,
    stubs: { transition: false }
  })
}

describe('FlowDiagramDialog 流程图预览', () => {
  beforeEach(() => {
    jest.clearAllMocks()
    __viewer.importXML.mockImplementation(() => Promise.resolve())
    __viewer.getDefinitions.mockImplementation(() => ({ diagrams: [{}] }))
    __canvas.zoom.mockImplementation(() => 1)
  })

  it('打开弹窗时按流程定义ID请求流程图并渲染', async () => {
    getDiagram.mockResolvedValue({ code: 200, data: { diagramXml: '<definitions/>', definitionKey: 'flow_7a2b9c4e', version: 1 } })
    const wrapper = buildWrapper()
    wrapper.vm.open(ROW)
    await flushPromises()

    expect(getDiagram).toHaveBeenCalledWith(ROW.id)
    expect(wrapper.vm.status).toBe('success')
    expect(wrapper.vm.xml).toBe('<definitions/>')
    expect(__viewer.importXML).toHaveBeenCalledWith('<definitions/>')
  })

  it('没有 id 时回退用 flowKey 查询', async () => {
    getDiagram.mockResolvedValue({ code: 200, data: { diagramXml: '<definitions/>' } })
    const wrapper = buildWrapper()
    wrapper.vm.open({ flowKey: 'flow_osih9q25', name: '请假' })
    await flushPromises()

    expect(getDiagram).toHaveBeenCalledWith('flow_osih9q25')
    expect(wrapper.vm.status).toBe('success')
  })

  it('接口返回内容为空时进入错误态并给出重试', async () => {
    getDiagram.mockResolvedValue({ code: 200, data: { diagramXml: '' } })
    const wrapper = buildWrapper()
    wrapper.vm.open(ROW)
    await flushPromises()

    expect(wrapper.vm.status).toBe('error')
    expect(wrapper.vm.errorMsg).toContain('接口未返回流程图内容')
    expect(wrapper.text()).toContain('重新加载')
  })

  it('接口异常时进入错误态并展示原因', async () => {
    getDiagram.mockRejectedValue(new Error('流程定义不存在：flow_x'))
    const wrapper = buildWrapper()
    wrapper.vm.open(ROW)
    await flushPromises()

    expect(wrapper.vm.status).toBe('error')
    expect(wrapper.vm.errorMsg).toBe('流程定义不存在：flow_x')
  })

  it('缺少流程定义标识时不发起请求', async () => {
    const wrapper = buildWrapper()
    wrapper.vm.open({ name: '无标识流程' })
    await flushPromises()

    expect(getDiagram).not.toHaveBeenCalled()
    expect(wrapper.vm.status).toBe('error')
    expect(wrapper.vm.errorMsg).toContain('缺少流程定义标识')
  })

  it('XML 没有图形信息时提示无法预览', async () => {
    getDiagram.mockResolvedValue({ code: 200, data: { diagramXml: '<definitions/>' } })
    __viewer.getDefinitions.mockReturnValue({ diagrams: [] })
    const wrapper = buildWrapper()
    wrapper.vm.open(ROW)
    await flushPromises()

    expect(wrapper.vm.status).toBe('empty')
  })

  it('render 阶段抛错（XML 非法）时进入错误态并销毁实例', async () => {
    getDiagram.mockResolvedValue({ code: 200, data: { diagramXml: 'not-xml' } })
    __viewer.importXML.mockImplementation(() => Promise.reject(new Error('unparsable content')))
    const wrapper = buildWrapper()
    wrapper.vm.open(ROW)
    await flushPromises()

    expect(wrapper.vm.status).toBe('error')
    expect(wrapper.vm.errorMsg).toContain('unparsable content')
    expect(__viewer.destroy).toHaveBeenCalled()
  })

  it('关闭弹窗后重置状态与 XML', async () => {
    getDiagram.mockResolvedValue({ code: 200, data: { diagramXml: '<definitions/>', version: 2 } })
    const wrapper = buildWrapper()
    wrapper.vm.open(ROW)
    await flushPromises()
    expect(wrapper.vm.status).toBe('success')

    wrapper.vm.handleClosed()
    expect(wrapper.vm.status).toBe('idle')
    expect(wrapper.vm.xml).toBe('')
    expect(wrapper.vm.info).toEqual({})
    expect(wrapper.vm.zoomLevel).toBe(1)
  })

  it('缩放按 0.1 步进且受上下限约束', async () => {
    getDiagram.mockResolvedValue({ code: 200, data: { diagramXml: '<definitions/>' } })
    __canvas.zoom.mockReturnValue(1)
    const wrapper = buildWrapper()
    wrapper.vm.open(ROW)
    await flushPromises()

    wrapper.vm.zoom(true)
    expect(__canvas.zoom).toHaveBeenCalledWith(1.1)

    wrapper.vm.zoom(false)
    expect(__canvas.zoom).toHaveBeenCalledWith(0.9)

    __canvas.zoom.mockReturnValue(3.95)
    wrapper.vm.zoom(true)
    expect(__canvas.zoom).not.toHaveBeenCalledWith(4.05)
  })

  it('缩放比例文案为百分比', async () => {
    getDiagram.mockResolvedValue({ code: 200, data: { diagramXml: '<definitions/>' } })
    __canvas.zoom.mockReturnValue(0.85)
    const wrapper = buildWrapper()
    wrapper.vm.open(ROW)
    await flushPromises()
    wrapper.vm.syncZoom()

    expect(wrapper.vm.zoomText).toBe('85%')
  })
})
