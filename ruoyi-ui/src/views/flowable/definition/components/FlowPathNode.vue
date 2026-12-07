<template>
  <div
    class="fp-node"
    :class="[kindClass, { 'is-active': active, 'is-dim': dim, 'is-start': isStart, 'is-end': isEnd }]"
  >
    <div class="fp-node-head" role="button" tabindex="0" @click="toggle" @keyup.enter="toggle">
      <span class="fp-node-icon">
        <i :class="meta.icon" />
      </span>
      <span class="fp-node-main">
        <span class="fp-node-title">
          <span class="fp-node-name">{{ node.name }}</span>
          <el-tag v-if="active && !isStart && !isEnd" size="mini" type="success" effect="dark">本次经过</el-tag>
          <el-tag v-if="assignees.custom" size="mini" type="success" effect="plain">自定义</el-tag>
          <el-tag v-if="isStart" size="mini" effect="plain">起点</el-tag>
          <el-tag v-if="isEnd" size="mini" effect="plain">终点</el-tag>
        </span>
        <span v-if="subtitle" class="fp-node-sub" :class="{ 'is-missing': assignees.missing }">
          {{ subtitle }}
        </span>
      </span>
      <i class="fp-node-caret" :class="detailOpen ? 'el-icon-arrow-up' : 'el-icon-arrow-down'" />
    </div>

    <div v-if="detailOpen" class="fp-node-detail">
      <div class="fp-detail-row">
        <span class="fp-detail-key">节点类型</span>
        <span class="fp-detail-value">{{ meta.label }}（{{ node.type }}）</span>
      </div>
      <div class="fp-detail-row">
        <span class="fp-detail-key">节点标识</span>
        <span class="fp-detail-value fp-mono">{{ node.id }}</span>
      </div>
      <div v-if="assignees.items.length" class="fp-detail-row">
        <span class="fp-detail-key">办理人</span>
        <span class="fp-detail-value">
          <span v-for="(item, index) in assignees.items" :key="index" class="fp-assignee-chip" :class="'chip-' + item.type">
            <i :class="assigneeIcon(item.type)" />{{ item.text }}
          </span>
        </span>
      </div>
      <div v-if="node.documentation" class="fp-detail-row">
        <span class="fp-detail-key">节点说明</span>
        <span class="fp-detail-value">{{ node.documentation }}</span>
      </div>
      <div v-if="node.formProperties && node.formProperties.length" class="fp-detail-block">
        <div class="fp-detail-key">节点表单字段</div>
        <div class="fp-field-list">
          <span
            v-for="field in node.formProperties"
            :key="field.id"
            class="fp-field"
            :class="{ 'is-required': field.required }"
          >
            {{ field.name }}
            <i v-if="field.required" class="fp-field-required">*</i>
            <em class="fp-field-type">{{ field.type }}</em>
          </span>
        </div>
      </div>
      <el-alert
        v-if="assignees.missing"
        title="该节点未配置办理人 / 候选角色，流程流转到这里可能无人可办"
        type="warning"
        :closable="false"
        show-icon
        class="fp-node-alert"
      />
    </div>
  </div>
</template>

<script>
import { nodeTypeMeta, resolveAssignees } from '@/utils/flowPath'

const ASSIGNEE_ICONS = {
  initiator: 'el-icon-user',
  assignee: 'el-icon-user-solid',
  user: 'el-icon-user',
  role: 'el-icon-s-custom',
  expression: 'el-icon-s-operation',
  custom: 'el-icon-setting'
}

export default {
  name: 'FlowPathNode',
  props: {
    node: {
      type: Object,
      required: true
    },
    values: {
      type: Object,
      default: () => ({})
    },
    roleMap: {
      type: Object,
      default: () => ({})
    },
    // 已保存的自定义审批人：nodeKey -> { type, text }
    assigneeOverrides: {
      type: Object,
      default: () => ({})
    },
    active: {
      type: Boolean,
      default: false
    },
    dim: {
      type: Boolean,
      default: false
    }
  },
  data () {
    return {
      detailOpen: false
    }
  },
  computed: {
    meta () {
      return nodeTypeMeta(this.node.type)
    },
    kindClass () {
      return 'kind-' + this.meta.kind
    },
    isStart () {
      return this.node.type === 'startEvent'
    },
    isEnd () {
      return this.node.type === 'endEvent'
    },
    assignees () {
      const override = (this.assigneeOverrides || {})[this.node.id]
      const base = resolveAssignees(this.node, this.values, this.roleMap)
      if (!override || !override.text) {
        return base
      }
      // 节点审批人已在「审批人设置」中保存，优先展示配置结果
      return {
        items: [{ type: 'custom', label: '自定义审批人', text: override.text }],
        text: override.text,
        missing: false,
        custom: true
      }
    },
    subtitle () {
      if (this.isStart) {
        return '发起人：当前登录用户'
      }
      if (this.isEnd) {
        return '流程结束'
      }
      if (this.meta.kind === 'gateway') {
        return '按条件判断流向'
      }
      if (this.meta.kind === 'task' && this.node.type !== 'userTask' && this.node.type !== 'manualTask') {
        return this.assignees.text || '由系统自动处理'
      }
      return this.assignees.text || '未指定办理人'
    }
  },
  methods: {
    toggle () {
      this.detailOpen = !this.detailOpen
      this.$emit('toggle', this.node.id, this.detailOpen)
    },
    assigneeIcon (type) {
      return ASSIGNEE_ICONS[type] || 'el-icon-user'
    }
  }
}
</script>

<style scoped>
.fp-node {
  position: relative;
  margin: 8px 0;
  background: #fff;
  border: 1px solid #e4e7ed;
  border-radius: 6px;
  transition: border-color 0.2s, box-shadow 0.2s, opacity 0.2s;
}
.fp-node::before {
  content: '';
  position: absolute;
  top: -9px;
  left: 18px;
  height: 8px;
  border-left: 1px dashed #c0c4cc;
}
.fp-node-head {
  display: flex;
  align-items: center;
  padding: 9px 10px;
  cursor: pointer;
  outline: none;
}
.fp-node-icon {
  display: flex;
  flex: 0 0 24px;
  align-items: center;
  justify-content: center;
  width: 24px;
  height: 24px;
  margin-right: 9px;
  font-size: 13px;
  color: #409eff;
  background: #ecf5ff;
  border-radius: 50%;
}
.fp-node-main {
  display: flex;
  flex: 1;
  flex-direction: column;
  min-width: 0;
}
.fp-node-title {
  display: flex;
  align-items: center;
  min-width: 0;
}
.fp-node-name {
  overflow: hidden;
  font-size: 13px;
  font-weight: 600;
  color: #303133;
  text-overflow: ellipsis;
  white-space: nowrap;
}
.fp-node-title .el-tag {
  flex: 0 0 auto;
  margin-left: 6px;
}
.fp-node-sub {
  margin-top: 3px;
  overflow: hidden;
  font-size: 12px;
  color: #909399;
  text-overflow: ellipsis;
  white-space: nowrap;
}
.fp-node-sub.is-missing {
  color: #e6a23c;
}
.fp-node-caret {
  flex: 0 0 auto;
  margin-left: 6px;
  font-size: 12px;
  color: #c0c4cc;
}

/* 类型配色 */
.kind-start .fp-node-icon {
  color: #529b2e;
  background: #f0f9eb;
}
.kind-end .fp-node-icon {
  color: #909399;
  background: #f4f4f5;
}
.kind-event .fp-node-icon {
  color: #b88230;
  background: #fdf6ec;
}

/* 激活 / 弱化 */
.fp-node.is-active {
  border-color: #67c23a;
  box-shadow: 0 0 0 2px rgba(103, 194, 58, 0.12);
}
.fp-node.is-active::before {
  border-left-color: #67c23a;
}
.fp-node.is-active .fp-node-icon {
  color: #fff;
  background: #67c23a;
}
.fp-node.is-dim {
  opacity: 0.55;
}
.fp-node.is-dim .fp-node-name {
  font-weight: normal;
}

/* 详情 */
.fp-node-detail {
  padding: 8px 10px 10px 43px;
  border-top: 1px dashed #ebeef5;
}
.fp-detail-row {
  display: flex;
  margin-top: 6px;
  font-size: 12px;
  line-height: 18px;
}
.fp-detail-key {
  flex: 0 0 62px;
  color: #909399;
}
.fp-detail-value {
  flex: 1;
  min-width: 0;
  color: #303133;
  word-break: break-all;
}
.fp-mono {
  font-family: Menlo, Consolas, monospace;
  font-size: 11px;
}
.fp-detail-block {
  margin-top: 8px;
  font-size: 12px;
}
.fp-detail-block .fp-detail-key {
  margin-bottom: 5px;
}
.fp-field-list {
  display: flex;
  flex-wrap: wrap;
}
.fp-field {
  display: inline-flex;
  align-items: center;
  padding: 2px 7px;
  margin: 0 6px 6px 0;
  font-size: 12px;
  color: #606266;
  background: #f4f4f5;
  border-radius: 3px;
}
.fp-field.is-required {
  color: #b88230;
  background: #fdf6ec;
}
.fp-field-required {
  margin-left: 2px;
  font-style: normal;
  color: #f56c6c;
}
.fp-field-type {
  margin-left: 5px;
  font-size: 11px;
  font-style: normal;
  color: #a8abb2;
}
.fp-assignee-chip {
  display: inline-flex;
  align-items: center;
  padding: 1px 6px;
  margin: 0 4px 4px 0;
  font-size: 12px;
  color: #409eff;
  background: #ecf5ff;
  border-radius: 3px;
}
.fp-assignee-chip i {
  margin-right: 3px;
}
.chip-role {
  color: #b88230;
  background: #fdf6ec;
}
.chip-initiator {
  color: #529b2e;
  background: #f0f9eb;
}
.chip-custom {
  color: #409eff;
  background: #ecf5ff;
}
.fp-node-alert {
  margin-top: 8px;
}
.fp-node-alert ::v-deep .el-alert__title {
  font-size: 12px;
  line-height: 18px;
}
</style>
