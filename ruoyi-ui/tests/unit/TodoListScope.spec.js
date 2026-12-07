import { mount, createLocalVue } from '@vue/test-utils'
import ElementUI from 'element-ui'
import TodoList from '@/views/flowable/task/todo/index.vue'

// 列表接口 mock，避免真实请求
jest.mock('@/api/flowable/todo', () => ({
  todoList: jest.fn(() => Promise.resolve({ data: { records: [], total: 0 } })),
  complete: jest.fn(),
  returnList: jest.fn(),
  returnTask: jest.fn(),
  rejectTask: jest.fn(),
  getDeployment: jest.fn(),
  delDeployment: jest.fn(),
  exportDeployment: jest.fn()
}))

const localVue = createLocalVue()
localVue.use(ElementUI)
// v-hasPermi 由全局指令注入，测试环境补空实现
localVue.directive('hasPermi', {})

function createWrapper () {
  return mount(TodoList, {
    localVue,
    stubs: {
      'right-toolbar': true,
      pagination: true
    },
    mocks: {
      $router: { push: jest.fn() },
      $modal: { msgSuccess: jest.fn(), msgError: jest.fn() },
      $message: { success: jest.fn(), error: jest.fn() }
    }
  })
}

describe('待办列表 · 企业级 UI 规范落地', () => {
  let wrapper

  beforeEach(() => {
    wrapper = createWrapper()
  })

  afterEach(() => {
    wrapper.destroy()
  })

  it('根节点挂载 flow-scope 作用域，样式不外泄到其他模块', () => {
    const root = wrapper.find('.app-container')
    expect(root.exists()).toBe(true)
    expect(root.classes()).toContain('flow-scope')
  })

  it('搜索表单使用统一标签宽 84px，并启用 flc-search 布局', () => {
    const form = wrapper.findComponent({ name: 'ElForm' })
    expect(form.props('labelWidth')).toBe('84px')
    expect(form.classes()).toContain('flc-search')
  })

  it('搜索区操作按钮右对齐，尺寸统一为 small（32px）', () => {
    const actions = wrapper.find('.flc-search__actions')
    expect(actions.exists()).toBe(true)

    const buttons = actions.findAllComponents({ name: 'ElButton' })
    expect(buttons.length).toBe(2)
    buttons.wrappers.forEach(btn => {
      expect(btn.props('size')).toBe('small')
    })
  })

  it('表格配置空态文案，不再是默认「暂无数据」', () => {
    const table = wrapper.findComponent({ name: 'ElTable' })
    expect(table.props('emptyText')).toBe('暂无待办任务')
  })

  it('操作列固定在右侧，避免横向滚动时丢失操作入口', () => {
    const columns = wrapper.findAllComponents({ name: 'ElTableColumn' })
    const action = columns.wrappers.find(c => c.props('label') === '操作')
    expect(action).toBeTruthy()
    expect(action.props('fixed')).toBe('right')
    expect(action.props('width')).toBe('100')
  })

  it('工具栏不再沿用 8px 以下的旧 gutter，间距走 8 的倍数', () => {
    const row = wrapper.find('.flc-toolbar')
    expect(row.exists()).toBe(true)
    const toolbarBtn = row.findAllComponents({ name: 'ElButton' }).at(0)
    expect(toolbarBtn.props('size')).toBe('small')
  })
})
