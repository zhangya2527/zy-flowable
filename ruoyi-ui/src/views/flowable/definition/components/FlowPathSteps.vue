<template>
  <div class="fp-steps" :class="['fp-depth-' + Math.min(depth, 4), { 'fp-root': depth === 0 }]">
    <template v-for="(step, index) in steps">
      <!-- 普通节点 -->
      <div v-if="step.type === 'node'" :key="'node-' + index" class="fp-step">
        <flow-path-node
          :node="step.node"
          :values="values"
          :role-map="roleMap"
          :assignee-overrides="assigneeOverrides"
          :active="isActive(step.node)"
          :dim="isDim(step.node)"
        />
      </div>

      <!-- 分支（网关） -->
      <div v-else-if="step.type === 'branch'" :key="'branch-' + index" class="fp-step fp-step-branch">
        <div class="fp-gateway">
          <span class="fp-gateway-icon"><i :class="gatewayMeta(step.node).icon" /></span>
          <span class="fp-gateway-name">{{ step.node.name }}</span>
          <el-tag v-if="gatewayTip(step.node)" size="mini" type="warning" effect="plain">{{ gatewayTip(step.node) }}</el-tag>
          <span class="fp-gateway-tip">按条件进入其中一条</span>
        </div>
        <div class="fp-branches">
          <div
            v-for="(branch, branchIndex) in step.branches"
            :key="branchIndex"
            class="fp-branch"
            :class="branchClass(step.node, branch)"
          >
            <div class="fp-branch-head">
              <span class="fp-branch-name">{{ branch.name || ('分支 ' + (branchIndex + 1)) }}</span>
              <el-tag v-if="branch.isDefault" size="mini" effect="plain">默认</el-tag>
              <el-tag v-if="branchClass(step.node, branch) === 'is-active'" size="mini" type="success">将进入</el-tag>
              <span v-if="branch.condition" class="fp-branch-cond" :title="branch.condition">{{ prettyCondition(branch.condition) }}</span>
            </div>
            <flow-path-steps
              v-if="branch.steps && branch.steps.length"
              :steps="branch.steps"
              :path="path"
              :values="values"
              :role-map="roleMap"
              :assignee-overrides="assigneeOverrides"
              :depth="depth + 1"
            />
            <div v-else class="fp-branch-empty">该分支直接进入后续节点</div>
          </div>
        </div>
      </div>

      <!-- 回环提示 -->
      <div v-else :key="'merge-' + index" class="fp-merge">
        <i class="el-icon-back" />
        <span>返回「{{ step.node.name }}」</span>
        <em>流程回环，不再重复展开</em>
      </div>
    </template>
  </div>
</template>

<script>
import { nodeTypeMeta } from '@/utils/flowPath'
import FlowPathNode from './FlowPathNode'

export default {
  name: 'FlowPathSteps',
  components: { FlowPathNode },
  props: {
    steps: {
      type: Array,
      default: () => []
    },
    path: {
      type: Object,
      default: () => ({ nodeIds: new Set(), decisions: {}, unknown: {}, known: false })
    },
    values: {
      type: Object,
      default: () => ({})
    },
    roleMap: {
      type: Object,
      default: () => ({})
    },
    assigneeOverrides: {
      type: Object,
      default: () => ({})
    },
    depth: {
      type: Number,
      default: 0
    }
  },
  methods: {
    isActive (node) {
      return !!(this.path && this.path.nodeIds && this.path.nodeIds.has(node.id))
    },
    isDim (node) {
      const ids = this.path && this.path.nodeIds
      return !!(ids && ids.size && !ids.has(node.id))
    },
    /** 分支状态：is-active 本次会走，is-dim 本次不会走，空串 无法判断 */
    branchClass (gateway, branch) {
      const decisions = (this.path && this.path.decisions) || {}
      if (!Object.prototype.hasOwnProperty.call(decisions, gateway.id)) {
        return ''
      }
      const decision = decisions[gateway.id]
      if (decision === '' || decision === null || decision === undefined) {
        return ''
      }
      const picked = Array.isArray(decision) ? decision : [decision]
      return picked.indexOf(branch.flowId) >= 0 ? 'is-active' : 'is-dim'
    },
    /** 网关无法判定的原因，用于提示标签 */
    gatewayTip (gateway) {
      const state = ((this.path && this.path.unknown) || {})[gateway.id]
      if (!state) {
        return ''
      }
      return state === 'unknown' ? '条件未填全' : '无匹配分支'
    },
    gatewayMeta (node) {
      return nodeTypeMeta(node.type)
    },
    /** 去掉 ${} 包裹，条件文本更好读 */
    prettyCondition (condition) {
      return String(condition || '')
        .replace(/^\s*\$\{/, '')
        .replace(/\}\s*$/, '')
        .trim()
    }
  }
}
</script>

<style scoped>
.fp-steps {
  position: relative;
}
.fp-step {
  position: relative;
}
.fp-root > .fp-step:first-child .fp-node::before {
  display: none;
}

/* 分支 */
.fp-step-branch {
  margin: 8px 0;
}
.fp-gateway {
  display: flex;
  align-items: center;
  padding: 6px 8px;
  font-size: 12px;
  background: #fdf6ec;
  border: 1px dashed #f3d19e;
  border-radius: 6px;
}
.fp-gateway-icon {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  width: 20px;
  height: 20px;
  margin-right: 7px;
  color: #e6a23c;
}
.fp-gateway-name {
  font-weight: 600;
  color: #b88230;
}
.fp-gateway .el-tag {
  margin-left: 6px;
}
.fp-gateway-tip {
  margin-left: auto;
  padding-left: 8px;
  font-size: 11px;
  color: #c8a06a;
  white-space: nowrap;
}
.fp-branches {
  padding-left: 6px;
  margin-top: 4px;
  border-left: 1px dashed #e4e7ed;
}
.fp-branch {
  padding: 6px 0 4px 8px;
  margin: 4px 0 4px 4px;
  border-left: 3px solid #dcdfe6;
  border-radius: 0 4px 4px 0;
  transition: background 0.2s, border-color 0.2s, opacity 0.2s;
}
.fp-branch.is-active {
  background: #f6fbf1;
  border-left-color: #67c23a;
}
.fp-branch.is-dim {
  opacity: 0.55;
}
.fp-branch-head {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  margin-bottom: 2px;
}
.fp-branch-name {
  font-size: 12px;
  font-weight: 600;
  color: #606266;
}
.fp-branch-head .el-tag {
  margin-left: 6px;
}
.fp-branch-cond {
  width: 100%;
  margin-top: 3px;
  overflow: hidden;
  font-family: Menlo, Consolas, monospace;
  font-size: 11px;
  color: #a8abb2;
  text-overflow: ellipsis;
  white-space: nowrap;
}
.fp-branch-empty {
  padding: 4px 0;
  font-size: 11px;
  color: #c0c4cc;
}
.fp-merge {
  display: flex;
  align-items: center;
  padding: 4px 8px;
  margin: 6px 0;
  font-size: 11px;
  color: #909399;
  background: #f4f4f5;
  border-radius: 4px;
}
.fp-merge i {
  margin-right: 4px;
}
.fp-merge em {
  margin-left: 6px;
  font-style: normal;
  color: #c0c4cc;
}

/* 分支内缩进逐层减小，避免手机上被挤成一条线 */
.fp-depth-2 .fp-branches,
.fp-depth-3 .fp-branches,
.fp-depth-4 .fp-branches {
  padding-left: 2px;
}
.fp-depth-2 .fp-branch,
.fp-depth-3 .fp-branch,
.fp-depth-4 .fp-branch {
  padding-left: 4px;
  margin-left: 0;
}
</style>
