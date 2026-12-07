<template>
  <div class="fp-panel" :class="{ 'is-narrow': narrow }">
    <div class="fp-panel-head">
      <div class="fp-panel-title">
        <i class="el-icon-share" />
        <span>审批路径</span>
        <el-tag v-if="!error" size="mini" type="info" effect="plain">{{ summaryText }}</el-tag>
      </div>
      <el-button type="text" size="mini" class="fp-toggle" @click="toggle">
        {{ expanded ? '收起' : '展开' }}
        <i :class="expanded ? 'el-icon-arrow-up' : 'el-icon-arrow-down'" />
      </el-button>
    </div>

    <div v-show="expanded" class="fp-panel-body">
      <div v-if="error" class="fp-empty">
        <i class="el-icon-warning-outline" />
        <p>{{ error }}</p>
        <span>仍可正常填写参数并发起流程</span>
      </div>

      <template v-else>
        <div class="fp-status" :class="'status-' + status.type">
          <i :class="statusIcon" />
          <span>{{ status.text }}</span>
        </div>

        <div class="fp-canvas">
          <flow-path-steps
            :steps="tree.steps"
            :path="path"
            :values="values"
            :role-map="roleMap"
            :assignee-overrides="assigneeOverrides"
            :depth="0"
          />
        </div>

        <div class="fp-legend">
          <span><i class="fp-dot dot-start" />开始</span>
          <span><i class="fp-dot dot-task" />审批</span>
          <span><i class="fp-dot dot-gateway" />条件</span>
          <span><i class="fp-dot dot-end" />结束</span>
          <em>点击节点查看详情</em>
        </div>
      </template>
    </div>
  </div>
</template>

<script>
import { roleList } from '@/api/flowable/definition'
import {
  parseFlowPath,
  buildPathTree,
  resolveActivePath,
  describePathStatus
} from '@/utils/flowPath'
import FlowPathSteps from './FlowPathSteps'

/** 角色 key → 角色名称，同一页面只请求一次 */
let roleCache = null
let rolePromise = null

function loadRoleMap () {
  if (roleCache) {
    return Promise.resolve(roleCache)
  }
  if (rolePromise) {
    return rolePromise
  }
  if (typeof roleList !== 'function') {
    return Promise.resolve({})
  }
  rolePromise = Promise.resolve(roleList({}))
    .then(res => {
      const list = (res && res.data) || []
      const map = {}
      list.forEach(role => {
        if (role && role.roleKey) {
          map[role.roleKey] = role.roleName || role.roleKey
        }
      })
      roleCache = map
      rolePromise = null
      return map
    })
    .catch(() => {
      rolePromise = null
      return {}
    })
  return rolePromise
}

export default {
  name: 'FlowPathPreview',
  components: { FlowPathSteps },
  props: {
    // BPMN XML，变化时重新解析
    xml: {
      type: String,
      default: ''
    },
    // 当前表单取值，用于推算实际走向
    values: {
      type: Object,
      default: () => ({})
    },
    // 窄屏（移动端）默认收起
    narrow: {
      type: Boolean,
      default: false
    },
    // 已保存的自定义审批人：nodeKey -> { type, text }
    assigneeOverrides: {
      type: Object,
      default: () => ({})
    }
  },
  data () {
    return {
      graph: null,
      tree: { steps: [], taskCount: 0, gatewayCount: 0 },
      path: { nodeIds: new Set(), flowIds: new Set(), decisions: {}, unknown: {}, known: false },
      roleMap: {},
      error: '',
      expanded: true
    }
  },
  computed: {
    status () {
      return describePathStatus(this.graph, this.path)
    },
    statusIcon () {
      if (this.status.type === 'success') {
        return 'el-icon-success'
      }
      if (this.status.type === 'warning') {
        return 'el-icon-warning'
      }
      return 'el-icon-info'
    },
    activeTaskCount () {
      return this.countActiveTasks(this.tree.steps, new Set())
    },
    summaryText () {
      if (!this.tree.taskCount) {
        return '无需人工审批'
      }
      const base = '共 ' + this.tree.taskCount + ' 个审批节点'
      if (!this.path.known) {
        return base
      }
      return base + ' · 本次经过 ' + this.activeTaskCount + ' 个'
    }
  },
  watch: {
    xml: {
      immediate: true,
      handler () {
        this.parse()
      }
    },
    values: {
      deep: true,
      handler () {
        this.refreshPath()
      }
    },
    narrow: {
      immediate: true,
      handler (val) {
        this.expanded = !val
      }
    }
  },
  created () {
    this.expanded = !this.narrow
  },
  methods: {
    parse () {
      const graph = parseFlowPath(this.xml)
      this.graph = graph
      this.error = graph.error
      this.tree = buildPathTree(graph)
      this.refreshPath()
      if (graph.nodes.some(node => node.candidateGroups)) {
        loadRoleMap().then(map => {
          this.roleMap = map || {}
        }).catch(() => {})
      }
    },
    refreshPath () {
      this.path = resolveActivePath(this.graph, this.values || {})
    },
    toggle () {
      this.expanded = !this.expanded
    },
    /** 统计本次真正会经过的审批节点数量（按节点 id 去重） */
    countActiveTasks (steps, seen) {
      let count = 0
      ;(steps || []).forEach(step => {
        if (step.type === 'node') {
          const isTask = step.node.type === 'userTask' || step.node.type === 'manualTask'
          if (isTask && this.path.nodeIds.has(step.node.id) && !seen.has(step.node.id)) {
            seen.add(step.node.id)
            count++
          }
          return
        }
        if (step.type === 'branch') {
          step.branches.forEach(branch => {
            count += this.countActiveTasks(branch.steps, seen)
          })
        }
      })
      return count
    }
  }
}
</script>

<style scoped>
.fp-panel {
  display: flex;
  flex-direction: column;
  height: 100%;
  background: #fafbfc;
  border: 1px solid #ebeef5;
  border-radius: 6px;
}
.fp-panel-head {
  display: flex;
  flex: 0 0 auto;
  align-items: center;
  justify-content: space-between;
  padding: 9px 12px;
  background: #fff;
  border-bottom: 1px solid #ebeef5;
  border-radius: 6px 6px 0 0;
  position: sticky;
  top: 0;
  z-index: 2;
}
.fp-panel-title {
  display: flex;
  align-items: center;
  min-width: 0;
  font-size: 13px;
  font-weight: 600;
  color: #303133;
}
.fp-panel-title > i {
  margin-right: 6px;
  color: #409eff;
}
.fp-panel-title .el-tag {
  margin-left: 8px;
  font-weight: normal;
}
.fp-toggle {
  flex: 0 0 auto;
  padding: 0;
  font-size: 12px;
}
.fp-panel-body {
  flex: 1;
  min-height: 0;
  padding: 10px 12px 6px;
  overflow-y: auto;
}

.fp-status {
  display: flex;
  align-items: flex-start;
  padding: 6px 8px;
  margin-bottom: 8px;
  font-size: 12px;
  line-height: 17px;
  border-radius: 4px;
}
.fp-status i {
  margin-right: 5px;
  line-height: 17px;
}
.status-success {
  color: #529b2e;
  background: #f0f9eb;
}
.status-warning {
  color: #b88230;
  background: #fdf6ec;
}
.status-info {
  color: #606266;
  background: #f4f4f5;
}

.fp-canvas {
  padding: 2px 0 6px;
}

.fp-empty {
  padding: 26px 10px;
  color: #909399;
  text-align: center;
}
.fp-empty i {
  font-size: 30px;
  color: #c0c4cc;
}
.fp-empty p {
  margin: 8px 0 4px;
  font-size: 13px;
  color: #606266;
}
.fp-empty span {
  font-size: 12px;
  color: #a8abb2;
}

.fp-legend {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  padding-top: 8px;
  margin-top: 4px;
  font-size: 11px;
  color: #909399;
  border-top: 1px dashed #ebeef5;
}
.fp-legend > span {
  display: inline-flex;
  align-items: center;
  margin-right: 10px;
}
.fp-legend em {
  margin-left: auto;
  font-style: normal;
  color: #c0c4cc;
}
.fp-dot {
  display: inline-block;
  width: 6px;
  height: 6px;
  margin-right: 4px;
  border-radius: 50%;
}
.dot-start {
  background: #67c23a;
}
.dot-task {
  background: #409eff;
}
.dot-gateway {
  background: #e6a23c;
}
.dot-end {
  background: #909399;
}
</style>
