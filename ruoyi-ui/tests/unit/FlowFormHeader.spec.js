/**
 * 流程单据通用头部（FlowFormHeader）测试
 * 覆盖：实例信息渲染、发起页草稿态、接口失败降级、缺少标识不发请求
 */
import { createLocalVue, mount } from '@vue/test-utils'
import ElementUI from 'element-ui'

jest.mock('@/api/flowable/process', () => ({
  getProcInsInfo: jest.fn()
}))

import { getProcInsInfo } from '@/api/flowable/process'
import FlowFormHeader from '@/views/flowable/components/FlowFormHeader.vue'

const localVue = createLocalVue()
localVue.use(ElementUI)

const flushPromises = () => new Promise(resolve => setTimeout(resolve, 0))

const INSTANCE_DATA = {
  procInsId: '40054',
  procDefId: 'flow_7a2b9c4e:1:25004',
  procDefKey: 'flow_7a2b9c4e',
  procDefName: '事务单审批',
  version: 1,
  deployId: '25001',
  startUserId: '1',
  startUserName: '若依',
  startUserAccount: 'admin',
  startDeptId: 103,
  startDeptName: '研发部门',
  startCompanyName: '若依科技',
  startTime: '2026-12-02 17:02:51',
  status: 'running',
  statusText: '审批中',
  currentTaskNames: '法务审批'
}

function buildWrapper (propsData) {
  return mount(FlowFormHeader, {
    localVue,
    propsData
  })
}

describe('FlowFormHeader 流程单据通用头部', () => {
  it('按流程实例渲染发起公司/部门/发起人/发起日期与状态', async () => {
    getProcInsInfo.mockResolvedValue({ code: 200, data: INSTANCE_DATA })
    const wrapper = buildWrapper({ procInsId: '40054', deployId: '25001' })
    await flushPromises()
    const text = wrapper.text()
    expect(getProcInsInfo).toHaveBeenCalledWith({ procInsId: '40054', deployId: '25001' })
    expect(text).toContain('事务单审批')
    expect(text).toContain('若依科技')
    expect(text).toContain('研发部门')
    expect(text).toContain('若依（admin）')
    expect(text).toContain('2026-12-02 17:02')
    expect(text).toContain('审批中')
    expect(text).toContain('法务审批')
    expect(text).toContain('单号：40054')
    wrapper.destroy()
  })

  it('发起页（仅 deployId）显示待提交与“提交后生成”单号', async () => {
    getProcInsInfo.mockResolvedValue({
      code: 200,
      data: {
        ...INSTANCE_DATA,
        procInsId: null,
        status: 'draft',
        statusText: '待提交',
        currentTaskNames: null
      }
    })
    const wrapper = buildWrapper({ deployId: '45001' })
    await flushPromises()
    const text = wrapper.text()
    expect(getProcInsInfo).toHaveBeenCalledWith({ procInsId: undefined, deployId: '45001' })
    expect(text).toContain('待提交')
    expect(text).toContain('单号：提交后生成')
    expect(text).not.toContain('当前节点')
    wrapper.destroy()
  })

  it('接口失败时降级展示兜底发起人，并标记错误', async () => {
    getProcInsInfo.mockRejectedValue(new Error('网络异常'))
    const wrapper = buildWrapper({ procInsId: '40054', startUser: '张三' })
    await flushPromises()
    expect(wrapper.text()).toContain('张三')
    expect(wrapper.vm.loadError).toBe('网络异常')
    expect(wrapper.find('.ffh__error').exists()).toBe(true)
    wrapper.destroy()
  })

  it('缺少标识时不发请求，直接标记错误', async () => {
    getProcInsInfo.mockClear()
    const wrapper = buildWrapper({})
    await flushPromises()
    expect(getProcInsInfo).not.toHaveBeenCalled()
    expect(wrapper.vm.loadError).toContain('缺少流程实例ID与部署ID')
    wrapper.destroy()
  })

  it('不展示发起部门时可关闭该栏', async () => {
    getProcInsInfo.mockResolvedValue({ code: 200, data: INSTANCE_DATA })
    const wrapper = buildWrapper({ procInsId: '40054', showDept: false })
    await flushPromises()
    expect(wrapper.text()).not.toContain('发起部门')
    wrapper.destroy()
  })
})
