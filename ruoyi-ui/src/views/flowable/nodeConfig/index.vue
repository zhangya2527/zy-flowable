<template>
  <div class="app-container node-config-page">
    <div class="ncp-layout">
      <!-- 左：流程目录（分类 = 一级，流程 = 二级，节点 = 三级，顺序与流程图一致） -->
      <aside class="ncp-aside">
        <div class="ncp-aside-head">
          <span class="ncp-aside-title">流程目录</span>
          <span class="ncp-aside-count">{{ flowCount }} 个流程</span>
        </div>

        <div class="ncp-aside-search">
          <el-input
            v-model="keyword"
            size="small"
            clearable
            placeholder="搜索流程名称 / 节点"
            prefix-icon="el-icon-search"
          />
        </div>

        <div v-loading="loading" class="ncp-tree">
          <div v-for="row in rows" :key="row.key">
            <!-- 一级：分类 -->
            <div
              v-if="row.kind === 'category'"
              class="ncp-cat-row"
              :class="{ 'is-hidden': !row.node.visible }"
              :style="{ paddingLeft: 8 + row.level * 14 + 'px' }"
              @click="toggleCategory(row.node)"
            >
              <i
                class="ncp-caret"
                :class="isCollapsed(row.node) ? 'el-icon-caret-right' : 'el-icon-caret-bottom'"
              />
              <i class="ncp-cat-icon" :class="row.node.visible ? 'el-icon-folder-opened' : 'el-icon-folder'" />
              <span class="ncp-cat-name" :title="row.node.categoryName">{{ row.node.categoryName }}</span>
              <span v-if="!row.node.visible" class="ncp-hidden-tag">隐藏</span>
              <span class="ncp-cat-count">{{ leafCount(row.node) }}</span>
              <i
                v-hasPermi="['flowable:category:edit']"
                class="ncp-eye"
                :class="row.node.visible ? 'el-icon-view' : 'el-icon-turn-off'"
                :title="row.node.visible ? '点击设为不展示' : '点击设为展示'"
                @click.stop="toggleVisible(row.node)"
              />
            </div>

            <!-- 二级：流程（末级分类） -->
            <div
              v-else-if="row.kind === 'flow'"
              class="ncp-flow-row"
              :class="{
                'is-active': row.node.categoryId === activeCategoryId && (row.node.procDefKey || '') === activeProcDefKey,
                'is-hidden': !row.node.visible
              }"
              :style="{ paddingLeft: 8 + row.level * 14 + 'px' }"
              @click="selectFlow(row.node)"
            >
              <i
                v-if="row.node.procDefKey"
                class="ncp-caret ncp-flow-caret"
                :class="isFlowCollapsed(row.flowKey) ? 'el-icon-caret-right' : 'el-icon-caret-bottom'"
                :title="isFlowCollapsed(row.flowKey) ? '展开流程节点' : '折叠流程节点'"
                @click.stop="toggleFlowNodes(row.flowKey)"
              />
              <i v-else class="ncp-caret ncp-caret--placeholder" />
              <i class="ncp-flow-icon" :class="row.node.procDefKey ? 'el-icon-document' : 'el-icon-document-delete'" />
              <div class="ncp-flow-main">
                <div class="ncp-flow-name" :title="row.node.flowName || row.node.categoryName">
                  {{ row.node.flowName || row.node.categoryName }}
                  <span v-if="!row.node.visible" class="ncp-hidden-tag">隐藏</span>
                </div>
                <div class="ncp-flow-sub" :title="flowSub(row.node)">{{ flowSub(row.node) }}</div>
              </div>
              <span v-if="row.node.procDefKey" class="ncp-flow-badge">{{ nodeCount(row.node) }}</span>
              <el-button
                v-else
                v-hasPermi="['flowable:category:edit']"
                type="text"
                size="mini"
                class="ncp-flow-bind"
                @click.stop="openBind(row.node)"
              >绑定</el-button>
              <i
                v-hasPermi="['flowable:category:edit']"
                class="ncp-eye"
                :class="row.node.visible ? 'el-icon-view' : 'el-icon-turn-off'"
                :title="row.node.visible ? '点击设为不展示' : '点击设为展示'"
                @click.stop="toggleVisible(row.node)"
              />
            </div>

            <!-- 三级：节点 -->
            <div
              v-else
              class="ncp-node-row"
              :class="{ 'is-active': row.node.nodeKey === activeNodeKey && row.flowId === activeCategoryId && (row.procDefKey || '') === activeProcDefKey }"
              :style="{ paddingLeft: 8 + row.level * 14 + 'px' }"
              @click="selectNode(row.flowId, row.node.nodeKey, row.procDefKey)"
            >
              <span class="ncp-node-index" :class="'is-' + row.node.nodeCategory">{{ pad(row.node.sort) }}</span>
              <span class="ncp-node-name" :title="row.node.nodeName">{{ row.node.nodeName }}</span>
              <span class="ncp-node-tag" :class="'is-' + row.node.nodeCategory">{{ row.node.categoryLabel }}</span>
            </div>
          </div>

          <div v-if="!loading && !rows.length" class="ncp-empty ncp-empty--page">
            <i class="el-icon-folder-opened" />
            <p>{{ keyword ? '没有匹配的分类、流程或节点' : '还没有流程分类' }}</p>
            <el-button v-if="keyword" type="text" @click="keyword = ''">清空搜索</el-button>
          </div>
        </div>

        <div class="ncp-aside-foot">
          <i class="el-icon-sort" />
          分类与流程来自流程分类配置，节点读自流程图
        </div>
      </aside>

      <!-- 右：流程 / 节点配置 -->
      <section class="ncp-main">
        <div class="ncp-main-head">
          <div class="ncp-crumb">
            <template v-if="currentFlow">
              <span v-if="currentFlow.path" class="ncp-crumb-path">{{ currentFlow.path }} /</span>
              <span class="ncp-crumb-flow">{{ currentFlow.name }}</span>
              <template v-if="currentNode">
                <i class="el-icon-arrow-right ncp-crumb-sep" />
                <span class="ncp-crumb-node">{{ currentNode.name }}</span>
              </template>
              <el-tag v-if="!currentNode" size="mini" effect="plain" class="ncp-crumb-tag">流程配置</el-tag>
              <el-tag v-else size="mini" effect="plain" class="ncp-crumb-tag">节点配置</el-tag>
              <el-tag v-if="!currentFlow.visible" size="mini" type="info" effect="plain" class="ncp-crumb-tag">已隐藏</el-tag>
            </template>
            <span v-else class="ncp-crumb-flow">未选择流程</span>
          </div>
          <div class="ncp-main-tools">
            <span class="ncp-proto-tip">
              <i class="el-icon-info" />
              {{ configStatusText }}
            </span>
            <el-button
              v-hasPermi="['flowable:category:edit']"
              size="mini"
              icon="el-icon-connection"
              :disabled="!currentFlow"
              @click="openBind(currentFlow && currentFlow.leaf)"
            >绑定流程定义</el-button>
            <el-button size="mini" icon="el-icon-picture-outline" @click="handlePreviewChart">查看流程图</el-button>
            <el-button
              v-hasPermi="['flowable:category:edit']"
              size="mini"
              type="primary"
              plain
              icon="el-icon-upload2"
              :loading="publishing"
              :disabled="!customConfig.config || !customConfig.config.configId"
              @click="handlePublish"
            >发布</el-button>
          </div>
        </div>

        <!-- 流程顺序条：点击可跳到对应节点 -->
        <div v-if="currentFlow" class="ncp-steps">
          <div class="ncp-steps-label">流程顺序</div>
          <div class="ncp-steps-scroll">
            <template v-for="(node, index) in currentFlow.nodes">
              <i v-if="index > 0" :key="'sep-' + node.alias" class="el-icon-right ncp-steps-sep" />
              <div
                :key="node.alias"
                class="ncp-step"
                :class="{ 'is-active': node.alias === activeNodeKey }"
                @click="selectNode(currentFlow.categoryId, node.alias, currentFlow.procDefKey)"
              >
                <span class="ncp-step-no">{{ pad(node.sort) }}</span>
                <span class="ncp-step-name">{{ node.name }}</span>
              </div>
            </template>
            <span v-if="!currentFlow.nodes.length" class="ncp-steps-empty">
              {{ currentFlow.procDefKey ? '该流程定义暂时没有可展示的节点' : '绑定流程定义后才能读取节点' }}
            </span>
          </div>
        </div>

        <div class="ncp-content">
          <div v-if="loadError && !loading" class="ncp-placeholder">
            <i class="el-icon-warning-outline" />
            <p>{{ loadError }}</p>
            <el-button size="small" @click="loadData">重新加载</el-button>
          </div>
          <flow-config-form
            v-else-if="currentFlow && !currentNode"
            :flow="currentFlow"
            :config="activeCustomConfig"
            :dir-generating="dirGenerating"
            @save-config="handleSaveConfig"
            @clear-config="handleClear"
            @generate-dirs="handleGenerateDirs"
          />
          <node-config-form
            v-else-if="currentNode"
            :node="currentNode"
            :flow="currentFlow"
            :generating="generating"
            @save-node="handleSaveNode"
            @delete-node="handleDeleteNode"
            @generate-page="handleGenerate"
          />
          <div v-else class="ncp-placeholder">
            <i class="el-icon-notebook-2" />
            <p>请在左侧选择分类下的流程或节点</p>
          </div>
        </div>
      </section>
    </div>

    <!-- 绑定流程定义（与「流程分类配置」共用同一份关联关系） -->
    <el-dialog title="绑定流程定义" :visible.sync="bindDialog" width="560px" append-to-body>
      <el-form label-width="96px" size="small">
        <el-form-item label="分类">
          <span class="ncp-bind-name">{{ bindCategoryName }}</span>
        </el-form-item>
        <el-form-item label="已关联流程">
          <div v-if="bindFlows.length" class="ncp-bind-list">
            <div v-for="item in bindFlows" :key="item.procDefKey" class="ncp-bind-item">
              <span class="ncp-bind-item-name" :title="item.procDefName + ' · ' + item.procDefKey + ' v' + item.version">
                {{ (item.procDefName || item.procDefKey) + ' · ' + item.procDefKey + (item.version ? ' v' + item.version : '') }}
              </span>
              <el-button type="text" size="mini" :loading="binding" @click="handleUnbindFlow(item)">解绑</el-button>
            </div>
          </div>
          <span v-else class="ncp-bind-empty">暂无已关联流程</span>
        </el-form-item>
        <el-form-item label="新增绑定">
          <el-select v-model="bindKey" clearable filterable placeholder="请选择已部署的流程定义" class="ncp-bind-select">
            <el-option
              v-for="item in procOptions"
              :key="item.procDefKey"
              :label="item.procDefName + ' · ' + item.procDefKey + ' v' + item.version"
              :value="item.procDefKey"
            />
          </el-select>
        </el-form-item>
      </el-form>
      <div class="ncp-bind-tip">
        此处与「流程分类配置」的已关联流程实时同步；支持一个分类绑定多个流程，节点分别读取各自流程图。
      </div>
      <span slot="footer">
        <el-button size="small" @click="bindDialog = false">关闭</el-button>
        <el-button size="small" type="primary" :loading="binding" @click="handleBind">绑定</el-button>
      </span>
    </el-dialog>

    <!-- 生成自定义文件目录结果 -->
    <el-dialog title="生成自定义文件目录" :visible.sync="dirDialog" width="720px" append-to-body>
      <div v-if="dirResult" class="ncp-dir-result">
        <div class="ncp-dir-summary">
          <el-tag size="small" effect="plain">流程目录：{{ dirResult.flowDir }}</el-tag>
          <el-tag size="small" effect="plain" type="success">{{ dirResult.nodeCount }} 个节点</el-tag>
          <el-tag size="small" effect="plain" type="warning">{{ dirResult.moduleCount }} 个参数模块</el-tag>
          <el-tag size="small" effect="plain" type="info">{{ (dirResult.files || []).length }} 个文件</el-tag>
        </div>
        <div class="ncp-dir-path">根目录：<code>{{ dirResult.rootDir }}</code></div>
        <div class="ncp-dir-tree">
          <pre>{{ dirResult.treeText }}</pre>
        </div>
      </div>
      <span slot="footer">
        <el-button size="small" type="primary" @click="dirDialog = false">关闭</el-button>
      </span>
    </el-dialog>
  </div>
</template>

<script>
import FlowConfigForm from './components/FlowConfigForm'
import NodeConfigForm from './components/NodeConfigForm'
import { CATEGORY_LABEL, fieldDemoList } from './helper'
import {
  listCategory,
  changeCategoryVisible,
  listDefinitionOptions,
  listCategoryProcDefs,
  bindCategoryProcDef,
  unbindCategoryProcDef
} from '@/api/flowable/category'
import { listDiagramNodes } from '@/api/flowable/node'
import {
  getCustomConfig,
  saveCustomConfig,
  deleteCustomConfig,
  publishCustomConfig,
  generateCustomCode,
  generateCustomDirectories
} from '@/api/flowable/customConfig'

export default {
  name: 'FlowNodeConfig',
  components: { FlowConfigForm, NodeConfigForm },
  data() {
    return {
      keyword: '',
      loading: false,
      loadError: '',
      categoryTree: [],
      procOptions: [],
      // 分类ID -> 分类配置中已关联的流程定义列表（与「流程分类配置」保持一致）
      categoryProcDefs: {},
      // 流程定义KEY -> 节点列表
      nodesCache: {},
      nodesFailed: {},
      collapsed: {},
      // 流程行折叠状态：默认全部折叠，不展开流程节点
      flowCollapsed: {},
      activeCategoryId: null,
      activeProcDefKey: '',
      activeNodeKey: '',
      customConfig: { config: null, nodes: [] },
      configLoading: false,
      saving: false,
      publishing: false,
      generating: false,
      dirGenerating: false,
      dirDialog: false,
      dirResult: null,
      bindDialog: false,
      bindCategoryId: null,
      bindCategoryName: '',
      bindFlows: [],
      bindKey: '',
      binding: false
    }
  },
  computed: {
    // 流程定义KEY -> 最新版本定义
    procMap() {
      const map = {}
      this.procOptions.forEach(item => {
        map[item.procDefKey] = item
      })
      return map
    },
    // 末级分类（= 流程）索引，附带上级分类路径
    leafIndex() {
      const map = {}
      const walk = (list, trail) => {
        list.forEach(node => {
          const children = node.children || []
          if (children.length) {
            walk(children, trail.concat(node.categoryName))
          } else {
            map[node.categoryId] = { leaf: node, path: trail.join(' / ') }
          }
        })
      }
      walk(this.categoryTree, [])
      return map
    },
    flowCount() {
      const leaves = Object.keys(this.leafIndex).map(id => this.leafIndex[id].leaf)
      return leaves.reduce((sum, leaf) => sum + Math.max(1, this.boundFlowsOf(leaf).length), 0)
    },
    activeCustomConfig() {
      const config = this.customConfig && this.customConfig.config
      if (!config || config.categoryId !== this.activeCategoryId) {
        return {}
      }
      // 同一分类绑定多个流程时，避免把上一个流程的自定义配置显示到当前流程
      if (config.procDefKey && this.activeProcDefKey && config.procDefKey !== this.activeProcDefKey) {
        return {}
      }
      return config
    },
    nodeConfigMap() {
      const map = {}
      const nodes = (this.customConfig && this.customConfig.nodes) || []
      nodes.forEach(node => {
        if (node && node.nodeKey) {
          map[node.nodeKey] = node
        }
      })
      return map
    },
    configStatusText() {
      const config = this.activeCustomConfig
      if (!config || !config.configId) {
        return '当前流程尚未保存自定义配置'
      }
      const status = config.status === 'published' ? '已发布' : '草稿'
      return status + (config.publishedVersion ? ' · v' + config.publishedVersion : ' · 未发布')
    },
    // 搜索过滤：命中子级保留父级链，命中父级保留全部子级
    visibleTree() {
      const kw = (this.keyword || '').trim().toLowerCase()
      if (!kw) {
        return this.categoryTree
      }
      const filter = list => {
        const result = []
        list.forEach(node => {
          const children = node.children || []
          if (children.length) {
            const selfHit = node.categoryName.toLowerCase().indexOf(kw) > -1
            const kept = selfHit ? children : filter(children)
            if (selfHit || kept.length) {
              result.push(Object.assign({}, node, { children: kept }))
            }
          } else if (this.flowHit(node, kw)) {
            result.push(node)
          }
        })
        return result
      }
      return filter(this.categoryTree)
    },
    // 平铺成待渲染的行：分类 / 流程 / 未绑定 / 节点
    // 末级分类绑定多个流程时，先展示分类行，再逐个展示已关联流程及其节点
    rows() {
      const out = []
      const pushNodes = (item, flowId, procDefKey, level, flowKey) => {
        if (this.isFlowCollapsed(flowKey)) {
          return
        }
        this.nodesOf(item).forEach(node => {
          out.push({
            key: 'n-' + flowId + '-' + (procDefKey || '') + '-' + node.nodeKey,
            kind: 'node',
            level: level,
            node: node,
            flowId: flowId,
            procDefKey: procDefKey
          })
        })
      }
      const walk = (list, level) => {
        list.forEach(node => {
          const children = node.children || []
          if (children.length) {
            out.push({ key: 'c-' + node.categoryId, kind: 'category', level: level, node: node })
            if (!this.isCollapsed(node)) {
              walk(children, level + 1)
            }
            return
          }
          const flows = this.boundFlowsOf(node)
          if (flows.length > 1) {
            out.push({ key: 'c-' + node.categoryId, kind: 'category', level: level, node: node })
            if (!this.isCollapsed(node)) {
              flows.forEach(option => {
                const flowNode = this.flowRowNode(node, option, true)
                const flowKey = node.categoryId + '::' + option.procDefKey
                out.push({
                  key: 'f-' + node.categoryId + '-' + option.procDefKey,
                  kind: 'flow',
                  level: level + 1,
                  node: flowNode,
                  flowKey: flowKey
                })
                pushNodes(flowNode, node.categoryId, option.procDefKey, level + 2, flowKey)
              })
            }
            return
          }
          const flowNode = flows.length === 1 ? this.flowRowNode(node, flows[0], false) : node
          const flowKey = node.categoryId + '::' + (flowNode.procDefKey || '')
          out.push({ key: 'f-' + node.categoryId, kind: 'flow', level: level, node: flowNode, flowKey: flowKey })
          pushNodes(flowNode, node.categoryId, flowNode.procDefKey, level + 1, flowKey)
        })
      }
      walk(this.visibleTree, 0)
      return out
    },
    currentFlow() {
      const entry = this.leafIndex[this.activeCategoryId]
      if (!entry) {
        return null
      }
      const leaf = entry.leaf
      const flows = this.boundFlowsOf(leaf)
      const bound = flows.find(item => item.procDefKey === this.activeProcDefKey) || flows[0] || {}
      const procDefKey = bound.procDefKey || leaf.procDefKey || ''
      const option = this.procMap[procDefKey] || bound || {}
      const custom = this.activeCustomConfig || {}
      const flow = {
        leaf: leaf,
        categoryId: leaf.categoryId,
        name: flows.length > 1
          ? (bound.procDefName || custom.chineseName || leaf.categoryName)
          : (custom.chineseName || leaf.categoryName),
        flowKey: procDefKey,
        procDefKey: procDefKey,
        path: entry.path,
        version: option.version ? 'v' + option.version : '',
        modelCategory: custom.modelCategory || leaf.classType,
        templateNode: custom.templateNode || 'Start',
        draftStrategy: custom.draftStrategy || 'self',
        repeatSkip: custom.repeatSkip || '1',
        customPrint: custom.customPrint || '0',
        flowChartFile: custom.flowChartFile || '',
        configId: custom.configId || null,
        visible: !!leaf.visible,
        nodeLoadFailed: !!this.nodesFailed[procDefKey],
        nodes: []
      }
      flow.nodes = this.nodesOf({ procDefKey: procDefKey }).map(item => {
        const savedCategory = (this.nodeConfigMap[item.nodeKey] || {}).nodeCategory
        const category = savedCategory || item.nodeCategory
        return {
        alias: item.nodeKey,
        name: item.nodeName,
        sort: item.sort,
        category: category,
        categoryLabel: CATEGORY_LABEL[category] || item.categoryLabel || '节点',
        assignable: item.assignable,
        assigneeText: item.assigneeText || '',
        info: this.buildNodeFormInfo(this.nodeConfigMap[item.nodeKey], item, flow)
        }
      })
      return flow
    },
    currentNode() {
      if (!this.currentFlow || !this.activeNodeKey) {
        return null
      }
      return this.currentFlow.nodes.find(node => node.alias === this.activeNodeKey) || null
    }
  },
  watch: {
    activeCategoryId(categoryId) {
      if (categoryId) {
        this.loadCustomConfig(categoryId)
      } else {
        this.customConfig = { config: null, nodes: [] }
      }
    }
  },
  created() {
    this.loadData()
  },
  methods: {
    pad(num) {
      return num < 10 ? '0' + num : String(num)
    },
    /** 分类配置中已关联的流程列表（兼容主流程字段的历史数据） */
    boundFlowsOf(leaf) {
      if (!leaf) {
        return []
      }
      const bound = this.categoryProcDefs[leaf.categoryId]
      if (Array.isArray(bound) && bound.length) {
        return bound
      }
      if (leaf.procDefKey) {
        const option = this.procMap[leaf.procDefKey] || {}
        return [Object.assign({ procDefKey: leaf.procDefKey, procDefName: leaf.categoryName }, option)]
      }
      return []
    },
    /** 构造树中流程行的展示对象，名称同步分类配置里的已关联流程 */
    flowRowNode(leaf, option, multi) {
      return Object.assign({}, leaf, {
        procDefKey: option.procDefKey,
        flowName: multi ? (option.procDefName || leaf.categoryName) : leaf.categoryName,
        version: option.version,
        boundOption: option
      })
    },
    nodesOf(node) {
      if (!node || !node.procDefKey) {
        return []
      }
      return this.nodesCache[node.procDefKey] || []
    },
    nodeCount(node) {
      return this.nodesOf(node).length
    },
    flowSub(node) {
      if (!node.procDefKey) {
        return '未绑定流程定义'
      }
      const option = node.boundOption || this.procMap[node.procDefKey] || {}
      return node.procDefKey + (option.version ? ' · v' + option.version : '')
    },
    leafCount(node) {
      const children = node.children || []
      if (!children.length) {
        return Math.max(1, this.boundFlowsOf(node).length)
      }
      return children.reduce((sum, child) => {
        const grandChildren = child.children || []
        return sum + (grandChildren.length ? this.leafCount(child) : 1)
      }, 0)
    },
    isCollapsed(node) {
      // 搜索状态下全部展开，方便直接看到命中节点
      if ((this.keyword || '').trim()) {
        return false
      }
      return !!this.collapsed[node.categoryId]
    },
    toggleCategory(node) {
      this.$set(this.collapsed, node.categoryId, !this.collapsed[node.categoryId])
    },
    isFlowCollapsed(flowKey) {
      // 搜索状态下全部展开，方便直接看到命中节点；默认不展开流程节点
      if ((this.keyword || '').trim()) {
        return false
      }
      return this.flowCollapsed[flowKey] !== false
    },
    toggleFlowNodes(flowKey) {
      this.$set(this.flowCollapsed, flowKey, !this.isFlowCollapsed(flowKey))
    },
    flowHit(node, kw) {
      if ((node.categoryName || '').toLowerCase().indexOf(kw) > -1) {
        return true
      }
      const flows = this.boundFlowsOf(node)
      if (flows.some(item => ((item.procDefName || '') + ' ' + (item.procDefKey || '')).toLowerCase().indexOf(kw) > -1)) {
        return true
      }
      return flows.some(item =>
        (this.nodesCache[item.procDefKey] || []).some(node => (node.nodeName || '').toLowerCase().indexOf(kw) > -1)
      )
    },
    selectFlow(node) {
      const procDefKey = node.procDefKey || ''
      // 同一流程下若已选中节点，再次点击流程行应退回流程配置，而不是直接忽略
      if (this.activeCategoryId === node.categoryId && this.activeProcDefKey === procDefKey && !this.activeNodeKey) {
        return
      }
      this.activeCategoryId = node.categoryId
      this.activeProcDefKey = procDefKey
      this.activeNodeKey = ''
    },
    selectNode(categoryId, nodeKey, procDefKey) {
      this.activeCategoryId = categoryId
      if (procDefKey !== undefined) {
        this.activeProcDefKey = procDefKey
      }
      this.activeNodeKey = nodeKey
    },
    toggleVisible(node) {
      const visible = node.visible ? 0 : 1
      changeCategoryVisible({ categoryId: node.categoryId, visible: visible }).then(() => {
        node.visible = visible
        this.$modal.msgSuccess('「' + node.categoryName + '」已设为' + (visible ? '展示' : '不展示'))
      })
    },
    openBind(leaf) {
      if (!leaf) {
        this.$modal.msgWarning('请先在左侧选择一个流程')
        return
      }
      this.bindCategoryId = leaf.categoryId
      this.bindCategoryName = leaf.categoryName
      this.bindFlows = (this.categoryProcDefs[leaf.categoryId] || []).slice()
      this.bindKey = ''
      this.bindDialog = true
    },
    handleBind() {
      if (!this.bindKey) {
        this.$modal.msgWarning('请选择要绑定的流程定义')
        return
      }
      this.binding = true
      bindCategoryProcDef(this.bindCategoryId, this.bindKey)
        .then(() => {
          this.$modal.msgSuccess('已绑定流程定义')
          this.bindDialog = false
          this.bindKey = ''
          return this.loadData()
        })
        .finally(() => {
          this.binding = false
        })
    },
    handleUnbindFlow(item) {
      this.$modal.confirm('确认解除「' + (item.procDefName || item.procDefKey) + '」与当前分类的绑定吗？')
        .then(() => {
          this.binding = true
          return unbindCategoryProcDef(this.bindCategoryId, item.procDefKey)
            .then(() => {
              this.$modal.msgSuccess('已解除绑定')
              this.bindFlows = this.bindFlows.filter(row => row.procDefKey !== item.procDefKey)
              return this.loadData()
            })
            .finally(() => {
              this.binding = false
            })
        })
        .catch(() => {})
    },
    clone(value) {
      return JSON.parse(JSON.stringify(value))
    },
    parseJson(text, fallback) {
      if (!text) {
        return fallback
      }
      try {
        return JSON.parse(text)
      } catch (e) {
        return fallback
      }
    },
    toParamsText(paramsJson) {
      const value = this.parseJson(paramsJson, [])
      if (Array.isArray(value)) {
        return value.join(',')
      }
      return typeof value === 'string' ? value : ''
    },
    toParamsJson(text) {
      if (!text || !String(text).trim()) {
        return '[]'
      }
      return JSON.stringify(String(text).split(',').map(item => item.trim()).filter(Boolean))
    },
    buildNodeFormInfo(saved, item, flow) {
      const cfg = saved || {}
      const basic = this.parseJson(cfg.basicJson, {}) || {}
      const fields = this.parseJson(cfg.fieldSchemaJson, null)
      const approvals = this.parseJson(cfg.approvalRulesJson, [])
      const savedParams = this.toParamsText(cfg.paramsJson)
      const nodeId = item.nodeKey || item.alias || ''
      const params = !savedParams || savedParams === cfg.alias ? nodeId : savedParams
      return {
        flowName: flow.flowKey,
        tableName: cfg.tableName || '',
        customCode: cfg.customCode || '0',
        customCodeName: cfg.customCodeName || '',
        customPageName: cfg.customPageName || '',
        alias: cfg.alias || item.alias || item.nodeKey,
        sort: cfg.sortNum || item.sort,
        isApplicant: basic.isApplicant || ((item.nodeCategory || item.category) === 'start' ? '1' : '0'),
        nodeType: basic.nodeType || '',
        allowRepeatSkip: basic.allowRepeatSkip || '1',
        nodeCategory: cfg.nodeCategory || item.nodeCategory || item.category,
        allowAuto: basic.allowAuto || '0',
        formPrint: cfg.customPrint || '0',
        pageTitle: cfg.pageTitle || item.name,
        customPage: cfg.customPage || '0',
        description: cfg.description || item.name,
        sendSms: basic.sendSms || '0',
        params: params,
        deadline: basic.deadline || '',
        hasStartAction: basic.hasStartAction || '0',
        hasDraft: basic.hasDraft || '0',
        inEfficiency: basic.inEfficiency || ((item.nodeCategory || item.category) === 'start' || (item.nodeCategory || item.category) === 'end' ? '0' : '1'),
        children: this.parseJson(cfg.childrenJson, []),
        approvalConfigs: Array.isArray(approvals) && approvals.length ? approvals : [],
        fields: fields,
        assigneeNames: [],
        assigneeScope: 'role',
        approvalType: 'single',
        passRate: '100'
      }
    },
    loadCustomConfig(categoryId) {
      this.configLoading = true
      return getCustomConfig(categoryId)
        .then(res => {
          if (this.activeCategoryId !== categoryId) {
            return
          }
          const data = res && res.data ? res.data : {}
          this.customConfig = {
            config: data.config || null,
            nodes: Array.isArray(data.nodes) ? data.nodes : []
          }
        })
        .catch(err => {
          this.customConfig = { config: null, nodes: [] }
          this.$modal.msgError('自定义配置加载失败：' + ((err && err.msg) || (err && err.message) || '接口异常'))
        })
        .finally(() => {
          this.configLoading = false
        })
    },
    buildSavePayload(configPatch, nodePatch, excludeNodeKey) {
      const flow = this.currentFlow || {}
      const base = this.activeCustomConfig || {}
      const config = {
        configId: base.configId,
        categoryId: flow.categoryId,
        procDefKey: flow.procDefKey,
        modelCategory: configPatch ? configPatch.modelCategory : (base.modelCategory || flow.modelCategory),
        packagePath: base.packagePath,
        chineseName: configPatch ? configPatch.chineseName : (base.chineseName || flow.name),
        englishName: configPatch && configPatch.englishName !== undefined
          ? configPatch.englishName
          : (base.englishName || ''),
        templateNode: configPatch ? configPatch.templateNode : (base.templateNode || flow.templateNode),
        customPage: base.customPage || '0',
        customCode: base.customCode || '0',
        customPrint: configPatch ? configPatch.viewPrint : (base.customPrint || flow.customPrint || '0'),
        draftStrategy: configPatch ? configPatch.draftStrategy : (base.draftStrategy || flow.draftStrategy),
        repeatSkip: configPatch ? configPatch.repeatSkip : (base.repeatSkip || flow.repeatSkip),
        flowChartFile: configPatch ? configPatch.flowChartFile : (base.flowChartFile || ''),
        contentJson: base.contentJson,
        schemaVersion: base.schemaVersion || '1.0'
      }
      if (nodePatch) {
        if (nodePatch.customPage) {
          config.customPage = nodePatch.customPage
        }
        if (nodePatch.customCode) {
          config.customCode = nodePatch.customCode
        }
      }

      const nodes = []
      const flowNodes = flow.nodes || []
      flowNodes.forEach(item => {
        if (item.alias === excludeNodeKey) {
          return
        }
        const saved = this.nodeConfigMap[item.alias] || {}
        const info = item.info || {}
        const patch = nodePatch && nodePatch.nodeKey === item.alias ? nodePatch : null
        const fields = patch ? patch.fields : (info.fields || this.clone(fieldDemoList))
        const approvals = patch ? patch.approvalConfigs : this.parseJson(saved.approvalRulesJson, [])
        const basic = patch ? patch.basic : this.parseJson(saved.basicJson, {})
        nodes.push({
          nodeConfigId: saved.nodeConfigId,
          nodeKey: item.alias,
          nodeName: item.name,
          alias: patch ? patch.alias : (saved.alias || info.alias || item.alias || item.nodeKey),
          tableName: patch ? patch.tableName : (saved.tableName || info.tableName),
          nodeCategory: patch ? patch.nodeCategory : (saved.nodeCategory || info.nodeCategory),
          customCode: patch ? patch.customCode : (saved.customCode || info.customCode || '0'),
          customCodeName: patch ? (patch.customCodeName || '') : (saved.customCodeName || info.customCodeName || ''),
          customPage: patch ? patch.customPage : (saved.customPage || info.customPage || '0'),
          customPageName: patch ? (patch.customPageName || '') : (saved.customPageName || info.customPageName || ''),
          customPrint: patch ? patch.formPrint : (saved.customPrint || info.formPrint || '0'),
          pageTitle: patch ? patch.pageTitle : (saved.pageTitle || info.pageTitle),
          description: patch ? patch.description : (saved.description || info.description),
          paramsJson: patch ? this.toParamsJson(patch.params) : (saved.paramsJson || '[]'),
          fieldSchemaJson: JSON.stringify(fields || []),
          childrenJson: JSON.stringify(patch ? (patch.children || []) : (info.children || [])),
          approvalRulesJson: JSON.stringify(Array.isArray(approvals) ? approvals : []),
          basicJson: JSON.stringify(basic || {}),
          sortNum: patch ? Number(patch.sort) : (saved.sortNum || item.sort),
          version: saved.version,
          status: saved.status
        })
      })
      return Object.assign(config, { nodes: nodes })
    },
    doSave(payload) {
      this.saving = true
      return saveCustomConfig(payload)
        .then(res => {
          this.$modal.msgSuccess('保存成功')
          const id = res && res.data ? res.data : null
          if (id && this.customConfig.config) {
            this.customConfig.config.configId = id
          }
          return this.loadCustomConfig(this.activeCategoryId)
        })
        .catch(err => {
          this.$modal.msgError('保存失败：' + ((err && err.msg) || (err && err.message) || '接口异常'))
        })
        .finally(() => {
          this.saving = false
        })
    },
    handleSaveConfig(configPatch) {
      return this.doSave(this.buildSavePayload(configPatch))
    },
    handleSaveNode(nodePatch) {
      return this.doSave(this.buildSavePayload(null, nodePatch))
    },
    handleDeleteNode(payload) {
      this.$modal.confirm('确认删除节点「' + (payload.nodeKey || '') + '」的自定义配置并保存吗？').then(() => {
        return this.doSave(this.buildSavePayload(null, null, payload.nodeKey))
      }).catch(() => {})
    },
    handlePublish() {
      const config = this.activeCustomConfig
      if (!config || !config.configId) {
        this.$modal.msgWarning('请先保存配置再发布')
        return
      }
      this.$modal.confirm('确认发布当前配置吗？发布后运行时将使用新版本。').then(() => {
        this.publishing = true
        return publishCustomConfig(config.configId)
          .then(res => {
            this.$modal.msgSuccess((res && res.msg) || '发布成功')
            return this.loadCustomConfig(this.activeCategoryId)
          })
          .catch(err => {
            this.$modal.msgError('发布失败：' + ((err && err.msg) || (err && err.message) || '接口异常'))
          })
          .finally(() => {
            this.publishing = false
          })
      }).catch(() => {})
    },
    handleGenerate() {
      const config = this.activeCustomConfig
      if (!config || !config.configId) {
        this.$modal.msgWarning('请先保存并发布配置，再生成代码')
        return
      }
      if (config.status !== 'published') {
        this.$modal.msgWarning('当前配置尚未发布，请先发布后再生成')
        return
      }
      this.$modal.confirm('确认根据当前已发布配置生成前后台代码？生成后需要重新构建前后端项目。').then(() => {
        this.generating = true
        return generateCustomCode(config.configId)
          .then(res => {
            const result = res && res.data ? res.data : {}
            const files = Array.isArray(result.files) ? result.files : []
            this.$modal.msgSuccess((res && res.msg) || '生成完成，共 ' + files.length + ' 个文件')
            return this.loadCustomConfig(this.activeCategoryId)
          })
          .catch(err => {
            this.$modal.msgError('生成失败：' + ((err && err.msg) || (err && err.message) || '接口异常'))
          })
          .finally(() => {
            this.generating = false
          })
      }).catch(() => {})
    },
    handleGenerateDirs() {
      const config = this.activeCustomConfig
      if (!config || !config.configId) {
        this.$modal.msgWarning('请先保存流程配置，再生成自定义文件目录')
        return
      }
      const flowName = (config.chineseName || (this.currentFlow && this.currentFlow.name) || '当前流程')
      this.$modal.confirm('确认根据「' + flowName + '」的流程名称和各节点参数生成前后端开发目录吗？目录将写入磁盘。').then(() => {
        this.dirGenerating = true
        return generateCustomDirectories(config.configId)
          .then(res => {
            const result = res && res.data ? res.data : {}
            this.dirResult = result
            this.dirDialog = true
            this.$modal.msgSuccess((res && res.msg) || '目录生成完成')
          })
          .catch(err => {
            this.$modal.msgError('生成目录失败：' + ((err && err.msg) || (err && err.message) || '接口异常'))
          })
          .finally(() => {
            this.dirGenerating = false
          })
      }).catch(() => {})
    },
    handleClear() {
      const config = this.activeCustomConfig
      if (!config || !config.configId) {
        this.$modal.msgWarning('当前流程还没有自定义配置')
        return
      }
      this.$modal.confirm('确认清除当前流程的自定义配置？该操作不可恢复。').then(() => {
        deleteCustomConfig(config.configId).then(() => {
          this.$modal.msgSuccess('已清除')
          this.customConfig = { config: null, nodes: [] }
        }).catch(err => {
          this.$modal.msgError('清除失败：' + ((err && err.msg) || (err && err.message) || '接口异常'))
        })
      }).catch(() => {})
    },
    handlePreviewChart() {
      this.$modal.msgInfo('流程图预览待接入，正式版将打开 bpmn-js 只读视图')
    },
    collectLeaves(list) {
      const out = []
      const walk = nodes => {
        nodes.forEach(node => {
          const children = node.children || []
          if (children.length) {
            walk(children)
          } else {
            out.push(node)
          }
        })
      }
      walk(list)
      return out
    },
    loadData() {
      this.loading = true
      this.loadError = ''
      return Promise.all([listCategory({}), listDefinitionOptions()])
        .then(res => {
          this.categoryTree = res[0].data || []
          this.procOptions = res[1].data || []
          return this.loadCategoryProcDefs(this.collectLeaves(this.categoryTree))
        })
        .then(() => {
          const leaves = this.collectLeaves(this.categoryTree)
          return this.preloadNodes(leaves)
        })
        .then(() => {
          const leaves = this.collectLeaves(this.categoryTree)
          const activeLeaf = leaves.find(item => item.categoryId === this.activeCategoryId)
          if (!activeLeaf) {
            const firstLeaf = leaves.length ? leaves[0] : null
            const firstFlows = this.boundFlowsOf(firstLeaf)
            this.activeCategoryId = firstLeaf ? firstLeaf.categoryId : null
            this.activeProcDefKey = firstFlows.length ? firstFlows[0].procDefKey : ''
            this.activeNodeKey = ''
          } else {
            const flows = this.boundFlowsOf(activeLeaf)
            if (!flows.some(item => item.procDefKey === this.activeProcDefKey)) {
              this.activeProcDefKey = flows.length ? flows[0].procDefKey : ''
              this.activeNodeKey = ''
            }
          }
        })
        .catch(err => {
          this.loadError = '流程目录加载失败：' + ((err && err.message) || '接口异常')
        })
        .finally(() => {
          this.loading = false
        })
    },
    /** 同步读取每个末级分类在「流程分类配置」中已关联的流程 */
    loadCategoryProcDefs(leaves) {
      const tasks = leaves.map(leaf =>
        listCategoryProcDefs(leaf.categoryId)
          .then(res => {
            this.$set(this.categoryProcDefs, leaf.categoryId, res.data || [])
          })
          .catch(() => {
            this.$set(this.categoryProcDefs, leaf.categoryId, [])
          })
      )
      return Promise.all(tasks)
    },
    // 只给已绑定且定义可用的流程预加载节点，避免无效请求
    preloadNodes(leaves) {
      const keys = {}
      leaves.forEach(leaf => {
        this.boundFlowsOf(leaf).forEach(item => {
          if (item.procDefKey) {
            keys[item.procDefKey] = true
          }
        })
      })
      const tasks = Object.keys(keys)
        .filter(key => this.procMap[key])
        .map(key => {
          const option = this.procMap[key]
          return listDiagramNodes({ procDefId: option.procDefId })
            .then(res => {
              this.$set(this.nodesCache, key, res.data || [])
              this.$set(this.nodesFailed, key, false)
            })
            .catch(() => {
              this.$set(this.nodesCache, key, [])
              this.$set(this.nodesFailed, key, true)
            })
        })
      return Promise.all(tasks)
    }
  }
}
</script>

<style scoped>
.node-config-page {
  height: calc(100vh - 84px);
  padding: 16px 20px;
  overflow: hidden;
  background: #f5f7fa;
}
.ncp-layout {
  display: flex;
  height: 100%;
  min-height: 0;
}

/* 左侧流程目录 */
.ncp-aside {
  display: flex;
  flex: 0 0 300px;
  flex-direction: column;
  width: 300px;
  height: 100%;
  margin-right: 16px;
  overflow: hidden;
  background: #fff;
  border: 1px solid #ebeef5;
  border-radius: 4px;
}
.ncp-aside-head {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 12px 16px 8px;
}
.ncp-aside-title {
  font-size: 14px;
  font-weight: 600;
  color: #303133;
}
.ncp-aside-count {
  font-size: 12px;
  color: #909399;
}
.ncp-aside-search {
  padding: 0 16px 12px;
}
.ncp-tree {
  flex: 1;
  min-height: 120px;
  padding: 0 8px 8px;
  overflow-y: auto;
}

/* 一级：分类 */
.ncp-cat-row {
  display: flex;
  align-items: center;
  padding: 7px 8px;
  cursor: pointer;
  border-radius: 4px;
  transition: background-color 0.2s;
}
.ncp-cat-row:hover {
  background: #f5f7fa;
}
.ncp-caret {
  flex: 0 0 auto;
  margin-right: 2px;
  font-size: 12px;
  color: #909399;
}
.ncp-flow-caret {
  cursor: pointer;
}
.ncp-flow-caret:hover {
  color: #409eff;
}
.ncp-caret--placeholder {
  visibility: hidden;
}
.ncp-cat-icon {
  flex: 0 0 auto;
  margin-right: 6px;
  font-size: 15px;
  color: #e6a23c;
}
.ncp-cat-row.is-hidden .ncp-cat-icon {
  color: #c0c4cc;
}
.ncp-cat-name {
  flex: 1;
  min-width: 0;
  overflow: hidden;
  font-size: 13px;
  font-weight: 600;
  line-height: 18px;
  color: #303133;
  text-overflow: ellipsis;
  white-space: nowrap;
}
.ncp-cat-row.is-hidden .ncp-cat-name {
  color: #c0c4cc;
}
.ncp-cat-count {
  flex: 0 0 auto;
  margin-left: 6px;
  font-size: 11px;
  color: #909399;
}
.ncp-hidden-tag {
  flex: 0 0 auto;
  padding: 0 4px;
  margin-left: 4px;
  font-size: 10px;
  line-height: 15px;
  color: #909399;
  background: #f4f4f5;
  border-radius: 2px;
}
.ncp-eye {
  flex: 0 0 auto;
  margin-left: 6px;
  font-size: 13px;
  color: #c0c4cc;
  cursor: pointer;
}
.ncp-eye:hover {
  color: #409eff;
}

/* 二级：流程 */
.ncp-flow-row {
  display: flex;
  align-items: center;
  padding: 7px 8px;
  cursor: pointer;
  border-radius: 4px;
  transition: background-color 0.2s;
}
.ncp-flow-row:hover {
  background: #f5f7fa;
}
.ncp-flow-row.is-active {
  background: #ecf5ff;
}
.ncp-flow-icon {
  flex: 0 0 auto;
  margin-right: 8px;
  font-size: 15px;
  color: #409eff;
}
.ncp-flow-row.is-hidden .ncp-flow-icon {
  color: #c0c4cc;
}
.ncp-flow-main {
  flex: 1;
  min-width: 0;
}
.ncp-flow-name {
  overflow: hidden;
  font-size: 13px;
  font-weight: 600;
  line-height: 18px;
  color: #303133;
  text-overflow: ellipsis;
  white-space: nowrap;
}
.ncp-flow-row.is-hidden .ncp-flow-name {
  color: #c0c4cc;
}
.ncp-flow-row.is-active .ncp-flow-name {
  color: #409eff;
}
.ncp-flow-sub {
  overflow: hidden;
  font-size: 11px;
  line-height: 16px;
  color: #909399;
  text-overflow: ellipsis;
  white-space: nowrap;
}
.ncp-flow-badge {
  flex: 0 0 auto;
  min-width: 20px;
  height: 18px;
  padding: 0 6px;
  margin-left: 6px;
  font-size: 11px;
  line-height: 18px;
  color: #909399;
  text-align: center;
  background: #f4f4f5;
  border-radius: 9px;
}

/* 未绑定流程 */
.ncp-flow-bind {
  flex: 0 0 auto;
  padding: 0;
  margin-left: 4px;
  font-size: 11px;
  line-height: 16px;
}

/* 三级：节点 */
.ncp-node-row {
  display: flex;
  align-items: center;
  padding: 5px 8px;
  cursor: pointer;
  border-radius: 4px;
  transition: background-color 0.2s;
}
.ncp-node-row:hover {
  background: #f5f7fa;
}
.ncp-node-row.is-active {
  background: #ecf5ff;
}
.ncp-node-index {
  flex: 0 0 20px;
  width: 20px;
  height: 18px;
  margin-right: 8px;
  font-size: 11px;
  line-height: 18px;
  color: #409eff;
  text-align: center;
  background: #ecf5ff;
  border-radius: 2px;
}
.ncp-node-index.is-start,
.ncp-node-index.is-end {
  color: #909399;
  background: #f4f4f5;
}
.ncp-node-index.is-condition {
  color: #e6a23c;
  background: #fdf6ec;
}
.ncp-node-index.is-auto {
  color: #67c23a;
  background: #f0f9eb;
}
.ncp-node-index.is-notify {
  color: #1677ff;
  background: #ecf5ff;
}
.ncp-node-name {
  flex: 1;
  min-width: 0;
  overflow: hidden;
  font-size: 13px;
  line-height: 20px;
  color: #606266;
  text-overflow: ellipsis;
  white-space: nowrap;
}
.ncp-node-row.is-active .ncp-node-name {
  font-weight: 600;
  color: #409eff;
}
.ncp-node-tag {
  flex: 0 0 auto;
  margin-left: 6px;
  font-size: 11px;
  color: #909399;
}
.ncp-node-tag.is-approval {
  color: #409eff;
}
.ncp-node-tag.is-condition {
  color: #e6a23c;
}
.ncp-node-tag.is-auto {
  color: #67c23a;
}
.ncp-node-tag.is-notify {
  color: #1677ff;
}
.ncp-empty {
  padding: 16px 8px;
  font-size: 12px;
  color: #909399;
  text-align: center;
}
.ncp-empty--page {
  padding-top: 40px;
}
.ncp-empty--page i {
  font-size: 22px;
}
.ncp-empty--page p {
  margin: 8px 0 0;
}
.ncp-aside-foot {
  flex: 0 0 auto;
  padding: 8px 16px;
  font-size: 11px;
  line-height: 16px;
  color: #909399;
  background: #fafafa;
  border-top: 1px solid #ebeef5;
}
.ncp-aside-foot i {
  margin-right: 4px;
}

/* 右侧主区 */
.ncp-main {
  display: flex;
  flex: 1;
  flex-direction: column;
  min-width: 0;
  height: 100%;
  overflow: hidden;
  background: #fff;
  border: 1px solid #ebeef5;
  border-radius: 4px;
}
.ncp-main-head {
  display: flex;
  flex: 0 0 auto;
  align-items: center;
  justify-content: space-between;
  padding: 12px 20px;
  border-bottom: 1px solid #ebeef5;
}
.ncp-crumb {
  display: flex;
  align-items: center;
  min-width: 0;
  font-size: 14px;
}
.ncp-crumb-path {
  flex: 0 0 auto;
  margin-right: 4px;
  font-size: 12px;
  color: #909399;
}
.ncp-crumb-flow {
  overflow: hidden;
  font-weight: 600;
  color: #303133;
  text-overflow: ellipsis;
  white-space: nowrap;
}
.ncp-crumb-sep {
  margin: 0 6px;
  font-size: 12px;
  color: #c0c4cc;
}
.ncp-crumb-node {
  overflow: hidden;
  color: #606266;
  text-overflow: ellipsis;
  white-space: nowrap;
}
.ncp-crumb-tag {
  margin-left: 8px;
}
.ncp-main-tools {
  display: flex;
  flex: 0 0 auto;
  align-items: center;
}
.ncp-proto-tip {
  margin-right: 12px;
  font-size: 12px;
  color: #e6a23c;
}
.ncp-proto-tip i {
  margin-right: 3px;
}

/* 流程顺序条 */
.ncp-steps {
  display: flex;
  flex: 0 0 auto;
  align-items: center;
  padding: 8px 20px;
  background: #fafafa;
  border-bottom: 1px solid #ebeef5;
}
.ncp-steps-label {
  flex: 0 0 auto;
  margin-right: 12px;
  font-size: 12px;
  color: #909399;
}
.ncp-steps-scroll {
  display: flex;
  flex: 1;
  align-items: center;
  min-width: 0;
  padding-bottom: 2px;
  overflow-x: auto;
}
.ncp-steps-empty {
  font-size: 12px;
  color: #909399;
}
.ncp-step {
  display: inline-flex;
  flex: 0 0 auto;
  align-items: center;
  height: 26px;
  padding: 0 10px;
  cursor: pointer;
  background: #fff;
  border: 1px solid #ebeef5;
  border-radius: 4px;
  transition: border-color 0.2s, color 0.2s;
}
.ncp-step:hover {
  border-color: #c6e2ff;
}
.ncp-step.is-active {
  color: #409eff;
  background: #ecf5ff;
  border-color: #409eff;
}
.ncp-step-no {
  margin-right: 6px;
  font-size: 11px;
  color: #909399;
}
.ncp-step-name {
  font-size: 12px;
  color: #606266;
  white-space: nowrap;
}
.ncp-step.is-active .ncp-step-no,
.ncp-step.is-active .ncp-step-name {
  color: #409eff;
}
.ncp-steps-sep {
  flex: 0 0 auto;
  margin: 0 6px;
  font-size: 12px;
  color: #c0c4cc;
}

/* 内容区 */
.ncp-content {
  flex: 1;
  min-height: 0;
  padding: 4px 20px 0;
  overflow-y: auto;
}
.ncp-placeholder {
  padding: 80px 0;
  color: #909399;
  text-align: center;
}
.ncp-placeholder i {
  font-size: 32px;
  color: #c0c4cc;
}
.ncp-placeholder p {
  margin: 12px 0 16px;
  font-size: 13px;
}

/* 绑定弹窗 */
.ncp-bind-name {
  color: #606266;
}
.ncp-bind-select {
  width: 100%;
}
.ncp-bind-tip {
  padding: 0 4px;
  font-size: 12px;
  line-height: 18px;
  color: #909399;
}

.ncp-bind-list {
  width: 100%;
  max-height: 180px;
  overflow-y: auto;
  border: 1px solid #e5e7eb;
  border-radius: 4px;
}

.ncp-bind-item {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 8px;
  padding: 6px 10px;
  font-size: 12px;
}

.ncp-bind-item + .ncp-bind-item {
  border-top: 1px solid #f0f1f3;
}

.ncp-bind-item-name {
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
  color: #303133;
}

.ncp-bind-empty {
  font-size: 12px;
  color: #909399;
}

/* 生成目录结果弹窗 */
.ncp-dir-summary {
  display: flex;
  flex-wrap: wrap;
  gap: 8px;
  margin-bottom: 12px;
}
.ncp-dir-path {
  margin-bottom: 12px;
  font-size: 13px;
  color: #606266;
}
.ncp-dir-path code {
  padding: 2px 6px;
  color: #0958d9;
  background: #f5f7fa;
  border-radius: 2px;
}
.ncp-dir-tree {
  max-height: 420px;
  overflow: auto;
  padding: 12px 16px;
  background: #fafafa;
  border: 1px solid #ebeef5;
  border-radius: 4px;
}
.ncp-dir-tree pre {
  margin: 0;
  font-size: 12px;
  line-height: 20px;
  color: #303133;
  white-space: pre;
}
</style>
