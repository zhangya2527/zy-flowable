// jsdom 缺少的浏览器 API，Element UI 部分组件会用到
if (!global.ResizeObserver) {
  global.ResizeObserver = class {
    observe () {}
    unobserve () {}
    disconnect () {}
  }
}

if (!window.matchMedia) {
  window.matchMedia = () => ({
    matches: false,
    addListener () {},
    removeListener () {},
    addEventListener () {},
    removeEventListener () {}
  })
}
