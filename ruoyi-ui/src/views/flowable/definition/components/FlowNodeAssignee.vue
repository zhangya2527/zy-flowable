<template>
  <div class="fna">
    <div class="fna-head">
      <span class="fna-title">
        <i class="el-icon-user-solid" />
        审批人设置
      </span>
      <span class="fna-summary">{{ summaryText }}</span>
      <el-button
        type="text"
        size="mini"
        icon="el-icon-refresh"
        :disabled="loading"
        @click="reload"
      >刷新</el-button>
    </div>

    <!-- 获取失败：保留重试入口，不影响按流程图原有配置发起 -->
    <div v-if="error" class="fna-error">
      <i class="el-icon-warning-outline" />
      <div class="fna-error-main">
        <p>{{ error }}</p>
        <span>节点信息获取失败，可重试；流程仍可按流程图默认办理人发起</span>
      </div>
      <el-button size="mini" type="primary" plain @click="reload">重试</el-button>
    </div>

    <div
      v-else
      v-loading="loading"
      element-loading-text="正在同步节点信息"
      class="fna-body"
    >
      <div v-if="!loading && !nodes.length" class="fna-empty">
        <i class="el-icon-document" />
        <p>当前流程没有可设置审批人的节点</p>
      </div>

      <template v-else>
        <!-- 节点列表：顺序与流程图一致 -->
        <ul class="fna-list">
          <li
            v-for="(node, index) in nodes"
            :key="node.nodeKey"
            class="fna-item"
            :class="{ 'is-current': node.nodeKey === currentKey }"
            @click="selectNode(node)"
          >
            <span class="fna-index">{{ index + 1 }}</span>
            <span class="fna-item-main">
              <span class="fna-item-name">
                <span class="fna-item-text">{{ node.nodeName }}</span>
                <el-tag v-if="node.configured" size="mini" type="success" effect="plain">自定义</el-tag>
                <el-tag v-else-if="!node.assigneeText" size="mini" type="warning" effect="plain">未设置</el-tag>
                <el-tag v-if="node.status === 'active'" size="mini" type="primary" effect="plain">处理中</el-tag>
                <el-tag v-else-if="node.status === 'completed'" size="mini" type="info" effect="plain">已通过</el-tag>
              </span>
              <span class="fna-item-sub" :class="{ 'is-missing': !node.assigneeText }">
                {{ node.assigneeText || '暂未指定审批人，流程可能无人可办' }}
              </span>
            </span>
            <i class="fna-item-arrow el-icon-arrow-right" />
          </li>
        </ul>

        <!-- 当前节点审批人编辑 -->
        <div v-if="current" class="fna-editor">
          <div class="fna-editor-title">
            <span class="fna-editor-name">为「{{ current.nodeName }}」设置审批人</span>
            <el-tag v-if="dirty" size="mini" type="warning" effect="plain">未保存</el-tag>
          </div>

          <el-radio-group v-model="draft.type" size="mini" class="fna-types" @change="handleTypeChange">
            <el-radio-button label="initiator">发起人</el-radio-button>
            <el-radio-button label="user">指定人员</el-radio-button>
            <el-radio-button label="role">候选角色</el-radio-button>
          </el-radio-group>

          <div class="fna-type-tip">
            <template v-if="draft.type === 'user'">直接指派给所选人员，待办里会显示具体办理人；选多人时由他们认领。</template>
            <template v-else-if="draft.type === 'role'">该角色只有一名成员时自动指派给他；有多名成员时任务为「待认领」，角色成员可在待办里认领。</template>
            <template v-else-if="draft.type === 'initiator'">由流程发起人本人办理。</template>
            <template v-else>请选择审批人类型；未设置时节点沿用流程图里的原有办理人，可能出现"待认领"。</template>
          </div>

          <div v-if="draft.type === 'user'" class="fna-field">
            <el-select
              v-model="draft.value"
              class="fna-select"
              size="small"
              multiple
              filterable
              remote
              clearable
              :remote-method="loadUsers"
              :loading="userLoading"
              placeholder="搜索姓名或账号，选择审批人"
            >
              <el-option
                v-for="user in userOptions"
                :key="user.userId"
                :label="userLabel(user)"
                :value="String(user.userId)"
              />
            </el-select>
          </div>

          <div v-else-if="draft.type === 'role'" class="fna-field">
            <el-select
              v-model="draft.value"
              class="fna-select"
              size="small"
              multiple
              filterable
              clearable
              :loading="roleLoading"
              placeholder="选择候选角色"
            >
              <el-option
                v-for="role in roleOptions"
                :key="role.roleKey"
                :label="role.roleName + '（' + role.roleKey + '）'"
                :value="role.roleKey"
              />
            </el-select>
          </div>

          <div v-else class="fna-tip">该节点由流程发起人本人办理</div>

          <div v-if="draftError" class="fna-field-error">{{ draftError }}</div>

          <div class="fna-actions">
            <el-button type="primary" size="mini" :loading="saving" @click="save">保存审批人</el-button>
            <el-button
              size="mini"
              :disabled="!current.configured || resetting"
              :loading="resetting"
              @click="reset"
            >恢复默认</el-button>
          </div>

          <div class="fna-hint">
            流程图默认：{{ current.modelAssignee || '未配置办理人' }}；保存后对之后产生的待办生效
          </div>
        </div>
      </template>
    </div>
  </div>
</template>

<script>
import {
  listFlowNodes,
  saveNodeAssignee,
  resetNodeAssignee,
  listAssigneeUsers,
  listAssigneeRoles
} from '@/api/flowable/node'

const TYPE_INITIATOR = 'initiator'
const TYPE_USER = 'user'
const TYPE_ROLE = 'role'

function splitValue (value) {
  if (!value) {
    return []
  }
  return String(value)
    .split(',')
    .map(item => item.trim())
    .filter(item => !!item)
}

export default {
  name: 'FlowNodeAssignee',
  props: {
    procDefId: {
      type: String,
      default: ''
    },
    deployId: {
      type: String,
      default: ''
    }
  },
  data () {
    return {
      loading: false,
      error: '',
      nodes: [],
      currentKey: '',
      saving: false,
      resetting: false,
      userLoading: false,
      roleLoading: false,
      userOptions: [],
      roleOptions: [],
      draft: { type: TYPE_USER, value: [] },
      draftError: '',
      // 用于丢弃过期请求，避免快速切换流程时旧数据覆盖新数据
      requestSeq: 0
    }
  },
  computed: {
    current () {
      if (!this.currentKey) {
        return null
      }
      return this.nodes.find(node => node.nodeKey === this.currentKey) || null
    },
    customCount () {
      return this.nodes.filter(node => node.configured).length
    },
    summaryText () {
      if (this.error) {
        return '节点信息不可用'
      }
      if (this.loading && !this.nodes.length) {
        return '正在同步…'
      }
      return '共 ' + this.nodes.length + ' 个审批节点 · 已自定义 ' + this.customCount + ' 个'
    },
    /** 当前节点已保存的状态，用于判断是否有未保存修改 */
    savedState () {
      const node = this.current
      if (!node) {
        return null
      }
      if (node.configured && node.assigneeType) {
        return { type: node.assigneeType, value: splitValue(node.assigneeValue).join(',') }
      }
      return { type: this.defaultTypeOf(node), value: '' }
    },
    dirty () {
      const saved = this.savedState
      if (!saved) {
        return false
      }
      const value = this.draft.type === TYPE_INITIATOR ? '' : (this.draft.value || []).join(',')
      return this.draft.type !== saved.type || value !== saved.value
    }
  },
  watch: {
    procDefId () {
      this.reload()
    },
    deployId () {
      this.reload()
    }
  },
  created () {
    this.loadRoles()
    this.loadUsers('')
    this.reload()
  },
  methods: {
    /** 同步获取节点信息：每次都重新拉取，保证与当前流程一致 */
    reload () {
      if (!this.procDefId && !this.deployId) {
        this.nodes = []
        this.currentKey = ''
        this.error = '缺少流程定义信息，无法获取节点'
        return Promise.resolve()
      }
      const seq = ++this.requestSeq
      this.loading = true
      this.error = ''
      return listFlowNodes({ procDefId: this.procDefId, deployId: this.deployId })
        .then(res => {
          if (seq !== this.requestSeq) {
            return
          }
          const list = (res && res.data) || []
          this.nodes = list
          const exists = list.some(node => node.nodeKey === this.currentKey)
          this.currentKey = exists ? this.currentKey : ((list[0] && list[0].nodeKey) || '')
          this.buildDraft()
          this.emitChange()
        })
        .catch(err => {
          if (seq !== this.requestSeq) {
            return
          }
          this.nodes = []
          this.currentKey = ''
          this.error = (err && err.message) || '节点信息获取失败，请稍后重试'
        })
        .finally(() => {
          if (seq === this.requestSeq) {
            this.loading = false
          }
        })
    },
    /** 未配置审批人时，根据流程图默认办理人给出一个合理的初始类型 */
    defaultTypeOf (node) {
      const model = (node && node.modelAssignee) || ''
      if (model.indexOf('发起人') >= 0) {
        return TYPE_INITIATOR
      }
      if (model.indexOf('候选角色') >= 0) {
        return TYPE_ROLE
      }
      return TYPE_USER
    },
    buildDraft () {
      this.draftError = ''
      const node = this.current
      if (!node) {
        this.draft = { type: TYPE_USER, value: [] }
        return
      }
      if (node.configured && node.assigneeType) {
        this.draft = {
          type: node.assigneeType,
          value: node.assigneeType === TYPE_INITIATOR ? [] : splitValue(node.assigneeValue)
        }
        return
      }
      this.draft = { type: this.defaultTypeOf(node), value: [] }
    },
    selectNode (node) {
      if (!node || node.nodeKey === this.currentKey) {
        return
      }
      if (this.dirty) {
        this.$confirm('当前节点的审批人修改尚未保存，切换后将丢失，是否继续？', '提示', {
          type: 'warning',
          confirmButtonText: '放弃修改',
          cancelButtonText: '留在当前节点'
        }).then(() => {
          this.switchTo(node)
        }).catch(() => {})
        return
      }
      this.switchTo(node)
    },
    switchTo (node) {
      this.currentKey = node.nodeKey
      this.buildDraft()
    },
    handleTypeChange () {
      this.draftError = ''
      this.draft.value = []
      if (this.draft.type === TYPE_ROLE && !this.roleOptions.length) {
        this.loadRoles()
      }
    },
    userLabel (user) {
      const nickName = user.nickName || user.userName || ''
      return user.userName && user.userName !== nickName
        ? nickName + '（' + user.userName + '）'
        : nickName
    },
    loadUsers (keyword) {
      this.userLoading = true
      return listAssigneeUsers({ keyword: keyword || '' })
        .then(res => {
          this.userOptions = (res && res.data) || []
        })
        .catch(() => {
          // 用户列表加载失败不影响查看已有配置
        })
        .finally(() => {
          this.userLoading = false
        })
    },
    loadRoles () {
      this.roleLoading = true
      return listAssigneeRoles()
        .then(res => {
          this.roleOptions = (res && res.data) || []
        })
        .catch(() => {})
        .finally(() => {
          this.roleLoading = false
        })
    },
    /** 保存审批人：为空时明确拦截，不向后端发无效请求 */
    save () {
      const node = this.current
      if (!node) {
        return Promise.resolve()
      }
      this.draftError = ''
      if (this.draft.type !== TYPE_INITIATOR && !(this.draft.value || []).length) {
        this.draftError = this.draft.type === TYPE_USER
          ? '请选择审批人，审批人不能为空'
          : '请选择候选角色，候选角色不能为空'
        return Promise.resolve()
      }
      this.saving = true
      return saveNodeAssignee({
        procDefId: this.procDefId,
        deployId: this.deployId,
        nodeKey: node.nodeKey,
        assigneeType: this.draft.type,
        assigneeValue: this.draft.type === TYPE_INITIATOR ? '' : this.draft.value.join(',')
      }).then(res => {
        const saved = (res && res.data) || null
        if (saved) {
          const index = this.nodes.findIndex(item => item.nodeKey === node.nodeKey)
          if (index >= 0) {
            this.$set(this.nodes, index, Object.assign({}, this.nodes[index], saved))
          }
        }
        this.buildDraft()
        this.emitChange()
        if (this.$modal && this.$modal.msgSuccess) {
          this.$modal.msgSuccess((res && res.msg) || '审批人已保存')
        }
      }).catch(err => {
        this.draftError = (err && err.message) || '审批人保存失败，请重试'
      }).finally(() => {
        this.saving = false
      })
    },
    reset () {
      const node = this.current
      if (!node || !node.configured) {
        return Promise.resolve()
      }
      return this.$confirm('恢复后该节点将按流程图默认办理人流转，是否继续？', '提示', {
        type: 'warning'
      }).then(() => {
        this.resetting = true
        return resetNodeAssignee({
          procDefId: this.procDefId,
          deployId: this.deployId,
          nodeKey: node.nodeKey
        }).then(res => {
          const index = this.nodes.findIndex(item => item.nodeKey === node.nodeKey)
          if (index >= 0) {
            this.$set(this.nodes, index, Object.assign({}, this.nodes[index], {
              configured: false,
              assigneeType: '',
              assigneeValue: '',
              assigneeText: this.nodes[index].modelAssignee || ''
            }))
          }
          this.buildDraft()
          this.emitChange()
          if (this.$modal && this.$modal.msgSuccess) {
            this.$modal.msgSuccess((res && res.msg) || '已恢复为流程图默认办理人')
          }
        }).catch(err => {
          this.draftError = (err && err.message) || '恢复默认失败，请重试'
        }).finally(() => {
          this.resetting = false
        })
      }).catch(() => {})
    },
    /** 把已保存的审批人同步给审批路径预览，节点详情里能直接看到自定义审批人 */
    emitChange () {
      const overrides = {}
      this.nodes.forEach(node => {
        if (node.configured && node.assigneeText) {
          overrides[node.nodeKey] = { type: node.assigneeType, text: node.assigneeText }
        }
      })
      this.$emit('change', overrides)
    }
  }
}
</script>

<style scoped>
.fna {
  display: flex;
  flex-direction: column;
  height: 100%;
  min-height: 0;
}
.fna-head {
  display: flex;
  flex: 0 0 auto;
  align-items: center;
  padding: 8px 10px;
  background: #fff;
  border-bottom: 1px solid #ebeef5;
}
.fna-title {
  display: flex;
  align-items: center;
  font-size: 13px;
  font-weight: 600;
  color: #303133;
}
.fna-title i {
  margin-right: 5px;
  color: #409eff;
}
.fna-summary {
  flex: 1;
  min-width: 0;
  margin-left: 8px;
  overflow: hidden;
  font-size: 11px;
  color: #909399;
  text-overflow: ellipsis;
  white-space: nowrap;
}
.fna-body {
  flex: 1;
  min-height: 120px;
  padding: 8px 10px 10px;
  overflow-y: auto;
}

/* 错误 */
.fna-error {
  display: flex;
  align-items: flex-start;
  padding: 12px 10px;
  margin: 10px;
  color: #f56c6c;
  background: #fef0f0;
  border-radius: 4px;
}
.fna-error > i {
  margin-top: 2px;
  margin-right: 6px;
}
.fna-error-main {
  flex: 1;
  min-width: 0;
}
.fna-error-main p {
  margin: 0 0 3px;
  font-size: 12px;
  line-height: 18px;
  word-break: break-all;
}
.fna-error-main span {
  font-size: 11px;
  color: #c45656;
}

/* 节点列表 */
.fna-list {
  padding: 0;
  margin: 0 0 8px;
  list-style: none;
}
.fna-item {
  display: flex;
  align-items: center;
  padding: 7px 8px;
  margin-bottom: 6px;
  cursor: pointer;
  background: #fff;
  border: 1px solid #ebeef5;
  border-radius: 5px;
  transition: border-color 0.2s, box-shadow 0.2s;
}
.fna-item:hover {
  border-color: #c6e2ff;
}
.fna-item.is-current {
  border-color: #409eff;
  box-shadow: 0 0 0 2px rgba(64, 158, 255, 0.1);
}
.fna-index {
  display: inline-flex;
  flex: 0 0 18px;
  align-items: center;
  justify-content: center;
  width: 18px;
  height: 18px;
  margin-right: 7px;
  font-size: 11px;
  color: #409eff;
  background: #ecf5ff;
  border-radius: 50%;
}
.fna-item-main {
  display: flex;
  flex: 1;
  flex-direction: column;
  min-width: 0;
}
.fna-item-name {
  display: flex;
  align-items: center;
  min-width: 0;
}
.fna-item-text {
  overflow: hidden;
  font-size: 12px;
  font-weight: 600;
  color: #303133;
  text-overflow: ellipsis;
  white-space: nowrap;
}
.fna-item-name .el-tag {
  flex: 0 0 auto;
  margin-left: 5px;
}
.fna-item-sub {
  margin-top: 2px;
  overflow: hidden;
  font-size: 11px;
  color: #909399;
  text-overflow: ellipsis;
  white-space: nowrap;
}
.fna-item-sub.is-missing {
  color: #e6a23c;
}
.fna-item-arrow {
  flex: 0 0 auto;
  margin-left: 4px;
  font-size: 12px;
  color: #c0c4cc;
}

/* 编辑区 */
.fna-editor {
  padding: 9px 10px 10px;
  background: #fff;
  border: 1px solid #ebeef5;
  border-radius: 5px;
}
.fna-editor-title {
  display: flex;
  align-items: center;
  margin-bottom: 8px;
}
.fna-editor-name {
  flex: 1;
  min-width: 0;
  overflow: hidden;
  font-size: 12px;
  font-weight: 600;
  color: #303133;
  text-overflow: ellipsis;
  white-space: nowrap;
}
.fna-types {
  display: flex;
  margin-bottom: 8px;
}
.fna-types ::v-deep .el-radio-button__inner {
  padding: 5px 9px;
  font-size: 12px;
}
.fna-field {
  margin-bottom: 6px;
}
.fna-select {
  width: 100%;
}
.fna-tip {
  padding: 7px 9px;
  margin-bottom: 6px;
  font-size: 11px;
  color: #606266;
  background: #f4f4f5;
  border-radius: 4px;
}
.fna-type-tip {
  padding: 6px 9px;
  margin: 6px 0 10px;
  font-size: 11px;
  line-height: 1.5;
  color: #909399;
  background: #f8f8f9;
  border-left: 2px solid #dcdfe6;
  border-radius: 2px;
}
.fna-field-error {
  margin: 4px 0 6px;
  font-size: 11px;
  line-height: 16px;
  color: #f56c6c;
}
.fna-actions {
  display: flex;
  align-items: center;
  margin-top: 2px;
}
.fna-hint {
  padding-top: 7px;
  margin-top: 8px;
  font-size: 11px;
  line-height: 16px;
  color: #a8abb2;
  word-break: break-all;
  border-top: 1px dashed #ebeef5;
}
.fna-empty {
  padding: 24px 8px;
  color: #909399;
  text-align: center;
}
.fna-empty i {
  font-size: 26px;
  color: #c0c4cc;
}
.fna-empty p {
  margin: 6px 0 0;
  font-size: 12px;
}
</style>
