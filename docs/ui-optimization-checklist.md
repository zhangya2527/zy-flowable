# 流程模块存量页面 · 企业级 UI 规范差距清单

> 依据：`enterprise-ui-optimizer/references/design-tokens.md`（主色 #1677FF / 8pt 间距 / 圆角 2-4-6-8 / 状态色浅底深字）  
> 扫描范围：`ruoyi-ui/src/views/flowable/` 全部 23 个 `.vue`，共 9932 行  
> 采集时间：2026-12-03

## 执行进度

| 阶段 | 状态 | 说明 |
|---|---|---|
| P0 令牌层 | **已完成** | `src/assets/styles/design-tokens.scss`，作用域 `.flow-scope`（方案 B，不影响其他模块）；已在 `main.js` 引入 |
| P1 试点 | **已完成** | `task/todo/index.vue`：容器 24、表头 #FAFAFA、行高 54、按钮 32、label 84、搜索按钮居右、空态文案、操作列固定右侧 |
| P1 铺开 | 待确认 | 其余 9 个列表页仅需在根节点加 `flow-scope` + 少量属性调整 |
| P2–P4 | 未开始 | 见下方分区方案 |

**试点验证**：单测 105/105 通过（新增 `tests/unit/TodoListScope.spec.js` 6 条）；像素核对表头 `#FAFAFA`、分割线 `#F0F0F0` 均生效。




---

## 一、问题（实测数据，非主观感受）

### 1.1 全局层（一项配置，影响所有页面）

| 项      | 现状                                                                 | 规范                        | 影响面           |
| ------ | ------------------------------------------------------------------ | ------------------------- | ------------- |
| 页面容器内距 | `.app-container { padding: 20px }`（`assets/styles/index.scss:123`） | 左右 24                     | **全部 23 个页面** |
| 主色     | Element 默认 `#409EFF`，另有蓝系硬编码 **22 处**                              | `#1677FF`                 | 6 个文件         |
| 表格样式   | **0 个页面**配置表头底色/行高/数字对齐/操作列固定                                      | 表头 #FAFAFA、行高 54/46、金额右对齐 | 10 个列表页       |
| 空态     | 仅 2 处自定义（`StartParamDialog`、`todo/detail`），列表页依赖默认「暂无数据」           | 「暂无数据」+ 引导动作              | 10 个列表页       |
| 分页     | 9 个列表页各写一份，无统一右对齐与总条数文案                                            | 右下、含总数                    | 9 个列表页        |

### 1.2 控件与排版（跨页面不一致）

| 项            | 实测分布                                                                            | 判定                               |
| ------------ | ------------------------------------------------------------------------------- | -------------------------------- |
| 按钮尺寸         | `mini` **117** · `small` **51** · `medium` **4**                                | 同一页面混用；`mini` 仅 28px 高，低于规范控件 32 |
| 搜索表单 label 宽 | 68px(10) · 80px(9) · 90px · 100px · 150px                                       | 5 种值，视觉参差                        |
| 圆角           | 4px(15) · 6px(5) · 3px(4) · 8px(3) · 5px(2) · 2px(2)                            | 3/5 不在允许档位；卡片应为 8                |
| 字号           | 12px(55) · 13px(18) · 11px(15) · 14px(11) · 及 15/22/26/34/40/42px               | 11/13 非标；大数字未走 KPI 30/600        |
| 阴影           | 3 处彩色阴影：`rgba(64,158,255,.12)`、`rgba(103,194,58,.12)`、`inset 0 0 0 1px #409eff` | 规范禁止彩色阴影与彩色描边                    |
| 弹窗宽度         | 500px · 60% · 65% · 68% · 70% · 50% · 400px                                     | 7 种值，无档位                         |
| 非 8 倍数间距     | **15 个文件、51 处**（10/11/14/18/26/5/7/9px）                                         | 集中在弹窗与流程视图组件                     |

### 1.3 按文件的问题密度（改造量预估）

| 文件                                            | 行数   | 主要差距                                         | 改动点 |
| --------------------------------------------- | ---- | -------------------------------------------- | --- |
| `definition/index.vue`                        | 679  | 操作列 450 宽未固定、按钮 mini、无表头样式、AI 入口视觉不统一        | ~8  |
| `task/todo/detail/index.vue`                  | 919  | 4 个 tab 内距 `15px`、审批历史表无表头样式、附件区无空态          | ~7  |
| `task/myApply/index.vue`                      | 364  | KPI 卡 `#409eff` + 圆形图标底 + 蓝色光晕、圆角 6、内距 14/18 | ~6  |
| `task/flowTrace/index.vue`                    | 261  | 关系标签用 el-tag 默认色、空态 36px、自定义样式最多             | ~6  |
| `task/myProcess/index.vue`                    | 382  | 与 todo/finished 三页近乎复制                       | ~5  |
| `task/form/index.vue`                         | 361  | 列表 + 弹窗 500px                                | ~5  |
| `listener/index.vue`                          | 339  | 标准三件套                                        | ~4  |
| `expression/index.vue`                        | 301  | 标准三件套                                        | ~4  |
| `task/finished/index.vue`                     | 289  | 同 myProcess                                  | ~5  |
| `task/todo/index.vue`                         | 214  | 同上                                           | ~5  |
| `task/myProcess/send/index.vue`               | 368  | 内距 15px、无表单提示用默认 el-alert                    | ~4  |
| `task/myProcess/detail/index.vue`             | 221  | 内距 15px                                      | ~3  |
| `task/finished/detail/index.vue`              | 225  | 内距 15px                                      | ~3  |
| `task/flowForm/index.vue`                     | 123  | 简单列表                                         | ~3  |
| `definition/StartParamDialog.vue`             | 1000 | padding 26/18/14/12、5px/7px                  | ~9  |
| `definition/ApiDocDialog.vue`                 | 757  | padding 10/11/14、代码块样式                       | ~7  |
| `definition/components/FlowNodeAssignee.vue`  | 703  | 5/7/9px 密集、蓝系 5 处                            | ~10 |
| `definition/AiFlowDialog.vue`                 | 534  | 蓝系 4 处、圆角 6                                  | ~6  |
| `definition/components/FlowPathNode.vue`      | 378  | 蓝系 6 处、`2px 7px` 标签                          | ~8  |
| `definition/components/FlowPathPreview.vue`   | 361  | `26px 10px` 内距、蓝系 2 处                        | ~5  |
| `definition/components/FlowPathSteps.vue`     | 263  | `7px` 间距                                     | ~3  |
| `definition/components/FlowDiagramDialog.vue` | 338  | 较新，仅工具栏按钮尺寸                                  | ~2  |
| `definition/model.vue`                        | 192  | `0 15px`                                     | ~2  |
| `components/FlowFormHeader.vue`               | 360  | **已合规，作为基准样例**                               | 0   |

---

## 二、思路

**不做「23 个页面逐页手改」，而是分两层：**

1. **令牌层先行**：新建一份全局 scss，用 CSS 变量 + 选择器覆盖，把「表头、行高、按钮高度、空态、分页、卡片、圆角」一次性拉齐。10 个列表页**不改结构**即可吃到 70~80% 的规范收益，风险最低。
2. **页面层精修**：只处理令牌层覆盖不到的部分——布局骨架、业务专属卡片（KPI、关系标签、状态点）、弹窗内部排版。

理由：这批页面 90% 是若依标准三段式（搜索表单 + 工具栏 + `el-table` + 分页），同构度极高。逐页改会产生 10 份重复样式，后续维护成本反而上升。

---

## 三、分区方案

### P0 · 令牌层（1 个新文件，覆盖全部页面）

新建 `ruoyi-ui/src/assets/styles/design-tokens.scss`，在 `App.vue` 或 `index.scss` 末尾引入：

- `:root` 定义令牌：`--c-primary:#1677FF`、`--c-border-split:#F0F0F0`、`--c-text-1/2/3`、`--radius-card:8px`、`--space-*`
- `.app-container { padding: 24px }`
- `.el-table th` → 背景 `#FAFAFA`、字重 500、`rgba(0,0,0,.88)`、行高 47
- `.el-table td` → 行高 54（紧凑表 46）、纵向分割线 `#F0F0F0`、去掉全框 `border` 的深色边
- `.el-table .cell` → 数字列 `font-variant-numeric: tabular-nums`
- `.el-button--mini` → 高度统一到 32（或全项目改用 `small`）
- `.el-pagination` → `justify-content: flex-end`、`margin-top: 16px`
- `.el-empty` / `el-table__empty-text` → 「暂无数据」+ 12px `.45` 说明
- `.el-dialog` → 圆角 8、header 内距 16/24、body 24
- 全局禁用彩色阴影，统一 `shadow-card`

**验收**：任意列表页刷新后，表头变浅灰、行高变 54、按钮同高、分页居右。

### P1 · 10 个列表页（结构微调）

1. 工具栏按钮 `mini` → `small`；同一操作区主按钮 ≤1
2. 搜索区：筛选 ≤4 个/行，查询/重置居右（`float: right` 或 flex 尾部）
3. `label-width` 统一（建议 84px，覆盖「流程名称」4 字 + 冒号）
4. 表格：去掉 `border` 全框，改纵向分割线；操作列 `fixed="right"`；数字列 `align="right"`
5. 空态：加引导文案与主操作（如「暂无待办，去发起流程」）
6. 分页：统一 `layout="total, sizes, prev, pager, next, jumper"`
7. **抽公共组件**：`todo` / `finished` / `myProcess` 三页结构同源，抽 `FlowTaskTable`（可选，P1 末尾做）

### P2 · 4 个详情/发起页

1. `15px` 内距 → `24px`（4 处 `margin:15px auto; padding:15px`）
2. tab 内容区统一 24 内距，tab 头与内容分割线 `#F0F0F0`
3. 审批历史表套用 P0 表头样式；空态改「暂无审批记录」
4. 附件、表单区加空态与错误态（已有 `FlowFormHeader` 作为头部，保持不动）
5. 底部操作条：主按钮右对齐、次按钮左对齐、间距 8

### P3 · 9 个弹窗与流程视图

1. 51 处非 8 倍数间距收敛（5/7/9/10/11/14/18/26 → 4/8/12/16/24）
2. 22 处蓝系硬编码 → `--c-primary`
3. 圆角 3/5/6 → 2/4/8
4. 弹窗宽度收敛为 `480 / 640 / 800 / 960` 四档
5. `FlowPathNode` / `FlowPathPreview` 的标签改为「浅底深字」状态标签规格

### P4 · 遗留低优先级

`expression`、`listener`、`flowForm`、`model.vue`——使用频次低，仅吃 P0 令牌层收益，不单独精修。

### 明确不改（避免过度改造）

- Element UI 控件内部实现样式（除高度/圆角/颜色外不动）
- `v-form-render` 渲染器内部 DOM（第三方，取值改样风险高）
- `bpmn-js` 画布内 SVG 样式（业务语义强，改色会误导节点类型）
- 侧边栏 / 顶栏（属全局框架，另立任务）

---

## 四、规范落地（执行顺序与验收）

| 阶段 | 内容     | 产出                        | 验收标准                                   |
| -- | ------ | ------------------------- | -------------------------------------- |
| 1  | P0 令牌层 | `design-tokens.scss` + 引入 | 任选 3 个列表页截图对比，表头/行高/按钮/分页一致            |
| 2  | P1 列表页 | 10 页微调                    | 表头统一、操作列固定、空态有引导、`label-width` 唯一      |
| 3  | P2 详情页 | 4 页内距与表格                  | 详情页左右留白 24、审批历史可读性提升                   |
| 4  | P3 弹窗  | 9 个组件                     | 非 8 倍数间距归零、蓝系统一为 #1677FF               |
| 5  | 回归     | 单测 + 手工                   | `npx jest` 全绿（当前 94/94）、发起→审批→办结全链路可走通 |

**回归风险点**：P0 改的是全局选择器，会影响流程模块之外的页面（如系统管理）。建议令牌层样式**限定作用域**——仅在 `.app-container` 与 `#app .el-table` 下生效，或加 `.flow-scope` 类名只在流程页挂载，避免波及其他模块。

---

## 五、能力提升

1. **样式不再散落在页面里**：令牌层建成后，新页面只写结构不写颜色，改主题只需改一处。
2. **同构页面收敛为组件**：`todo/finished/myProcess` 抽表后，三页合计 885 行可压到约 400 行，后续加字段只改一处。
3. **可量化的守卫**：把本次扫描脚本固化为 `tools/ui-lint.js`，CI 里检查「非 8 倍数间距、非标字号、蓝系硬编码」，防止新代码再把规范稀释。
4. **交付一致性**：弹窗宽度、按钮高度、状态标签三处统一后，流程模块视觉与其他业务模块可对齐同一套语言。

---

## 附：建议的第一批动作（最小可验证）

1. 建 `design-tokens.scss`，只做三件事：容器 24、表头 #FAFAFA、按钮统一 32
2. 拿 `task/todo/index.vue`（214 行，最小）试点，跑通前后对比
3. 试点确认后再铺开其余 9 个列表页
