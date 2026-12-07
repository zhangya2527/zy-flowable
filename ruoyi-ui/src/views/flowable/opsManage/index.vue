<template>
  <div class="app-container ops-manage-page">
    <!-- 查询区：条件一行，按钮右对齐 -->
    <el-form :model="queryParams" ref="queryForm" :inline="true" size="small" label-width="108px" class="ops-query" :class="{ 'ops-query-collapsed': isMobile && !queryExpanded }">
      <el-form-item label="流程名称/主题" prop="name" class="ops-query-field">
        <el-input
          v-model="queryParams.name"
          placeholder="流程名称 / 主题关键字"
          clearable
          size="small"
          style="width: 220px"
          @keyup.enter.native="handleQuery"
        />
      </el-form-item>
      <el-form-item label="流程状态" prop="status" class="ops-query-field">
        <el-select v-model="queryParams.status" placeholder="全部状态" clearable size="small" style="width: 140px">
          <el-option label="进行中" value="running" />
          <el-option label="已完成" value="completed" />
        </el-select>
      </el-form-item>
      <el-form-item class="ops-query-actions">
        <el-button v-if="isMobile" size="small" type="text" class="ops-query-toggle" @click="queryExpanded = !queryExpanded">
          {{ queryExpanded ? '收起' : '展开' }}条件<i :class="queryExpanded ? 'el-icon-arrow-up' : 'el-icon-arrow-down'" />
        </el-button>
        <el-button type="primary" icon="el-icon-search" size="small" @click="handleQuery">搜索</el-button>
        <el-button icon="el-icon-refresh" size="small" @click="resetQuery">重置</el-button>
      </el-form-item>
    </el-form>

    <!-- 全部已发起流程实例 -->
    <el-table v-loading="loading" :data="list" border size="small" class="ops-table" row-key="procInsId">
      <el-table-column
        label="申请单号"
        align="right"
        prop="procInsId"
        width="140"
        class-name="ops-num-cell"
      >
        <template slot-scope="scope">
          <span :title="scope.row.procInsId">{{ scope.row.procInsId || '—' }}</span>
        </template>
      </el-table-column>
      <el-table-column label="流程主题" align="left" prop="procInstName" min-width="180" :show-overflow-tooltip="true">
        <template slot-scope="scope">
          <flow-subject-link :row="scope.row" />
        </template>
      </el-table-column>
      <el-table-column label="流程名" align="left" prop="procDefName" min-width="130" :show-overflow-tooltip="true" />
      <el-table-column label="申请者" align="center" prop="startUserName" width="100">
        <template slot-scope="scope">
          <span v-if="scope.row.startUserName">{{ scope.row.startUserName }}</span>
          <span v-else class="ops-placeholder">—</span>
        </template>
      </el-table-column>
      <el-table-column v-if="!isTablet" label="申请日期" align="right" prop="applyTime" width="160" class-name="ops-num-cell">
        <template slot-scope="scope">
          <span v-if="scope.row.applyTime || scope.row.createTime">{{ scope.row.applyTime || scope.row.createTime }}</span>
          <span v-else class="ops-placeholder">—</span>
        </template>
      </el-table-column>
      <el-table-column label="当前节点" align="center" prop="taskName" width="120">
        <template slot-scope="scope">
          <span v-if="scope.row.taskName">{{ scope.row.taskName }}</span>
          <span v-else class="ops-placeholder">—</span>
        </template>
      </el-table-column>
      <el-table-column label="状态" align="center" width="90">
        <template slot-scope="scope">
          <span class="ops-status" :class="isRunning(scope.row) ? 'ops-status-running' : 'ops-status-done'">
            {{ isRunning(scope.row) ? '进行中' : '已完成' }}
          </span>
        </template>
      </el-table-column>
      <el-table-column label="操作" align="center" width="170" fixed="right" class-name="small-padding fixed-width">
        <template slot-scope="scope">
          <el-button size="mini" type="text" icon="el-icon-tickets" @click="handleFlowChart(scope.row)">查看流程图</el-button>
          <el-button
            v-if="isRunning(scope.row)"
            v-hasPermi="['flowable:opsManage:changeAssignee']"
            size="mini"
            type="text"
            icon="el-icon-user"
            @click="openChange(scope.row)"
          >换人</el-button>
        </template>
      </el-table-column>
      <template slot="empty">
        <div class="ops-empty">
          <i class="el-icon-document"></i>
          <p class="ops-empty-title">暂无相关流程</p>
          <p class="ops-empty-sub">调整查询条件后再试</p>
        </div>
      </template>
    </el-table>

    <pagination
      v-show="total > 0"
      :total="total"
      :page.sync="queryParams.pageNum"
      :limit.sync="queryParams.pageSize"
      @pagination="getList"
    />

    <!-- 更换审批人 -->
    <el-dialog
      title="更换审批人"
      :visible.sync="dialogVisible"
      width="700px"
      append-to-body
      custom-class="ops-dialog"
      :close-on-click-modal="false"
      :close-on-press-escape="true"
      @closed="resetDialog"
      @opened="focusFirstField"
      @keydown.native="trapDialogFocus"
    >
      <div class="ops-dialog-body">
        <!-- 顶部回显：只读弱化 -->
        <div class="ops-meta">
          <div class="ops-meta-item">
            <span class="ops-meta-label">流程主题</span>
            <span class="ops-meta-value">{{ current.procInstName || '—' }}</span>
          </div>
          <div class="ops-meta-item">
            <span class="ops-meta-label">申请单号</span>
            <span class="ops-meta-value ops-meta-muted">{{ current.procInsId || '—' }}</span>
          </div>
        </div>

        <!-- 节点选择：按 sort 顺序，含当前节点与未来节点 -->
        <div class="ops-section">
          <div class="ops-section-title">
            选择节点
            <span class="ops-section-tip">仅可更换进行中或未到达的审批节点</span>
          </div>
          <el-table
            :data="nodes"
            border
            size="small"
            class="ops-node-table"
            max-height="260"
            :row-class-name="nodeRowClass"
            v-loading="nodeLoading"
          >
            <el-table-column label="节点名" prop="nodeName" min-width="110" :show-overflow-tooltip="true" />
            <el-table-column label="类型" prop="categoryLabel" width="72" align="center">
              <template slot-scope="scope">
                <span class="ops-secondary">{{ scope.row.categoryLabel || '—' }}</span>
              </template>
            </el-table-column>
            <el-table-column label="当前办理人" prop="assigneeText" min-width="110" :show-overflow-tooltip="true">
              <template slot-scope="scope">
                <span :class="scope.row.assigneeText ? '' : 'ops-placeholder'">{{ scope.row.assigneeText || '—' }}</span>
              </template>
            </el-table-column>
            <el-table-column label="状态" prop="statusText" width="84" align="center">
              <template slot-scope="scope">
                <span class="ops-node-status" :class="nodeStatusClass(scope.row.status)">{{ scope.row.statusText || '—' }}</span>
              </template>
            </el-table-column>
            <el-table-column label="选择" width="64" align="center">
              <template slot-scope="scope">
                <el-tooltip
                  :disabled="isNodeSelectable(scope.row)"
                  :content="nodeDisabledReason(scope.row)"
                  placement="top"
                  effect="dark"
                >
                  <span class="ops-radio-cell">
                    <el-radio
                      v-model="form.nodeKey"
                      :label="scope.row.nodeKey"
                      :disabled="!isNodeSelectable(scope.row)"
                      :aria-disabled="!isNodeSelectable(scope.row) ? 'true' : 'false'"
                    >&nbsp;</el-radio>
                  </span>
                </el-tooltip>
              </template>
            </el-table-column>
            <template slot="empty">
              <span class="ops-placeholder">暂无节点数据</span>
            </template>
          </el-table>
        </div>

        <!-- 新办理人与原因 -->
        <el-form :model="form" :rules="rules" ref="changeForm" size="small" label-width="88px" class="ops-change-form">
          <el-form-item label="新办理人" prop="newUserId">
            <el-select
              v-model="form.newUserId"
              class="ops-full-select"
              filterable
              remote
              clearable
              :remote-method="remoteUsers"
              :loading="userLoading"
              placeholder="输入姓名或账号搜索"
            >
              <el-option
                v-for="user in userOptions"
                :key="user.userId"
                :label="userLabel(user)"
                :value="user.userId"
              />
            </el-select>
          </el-form-item>
          <el-form-item label="变更原因" prop="reason">
            <el-input
              v-model="form.reason"
              type="textarea"
              :rows="3"
              maxlength="200"
              show-word-limit
              placeholder="请填写变更原因（2–200 字），将写入流程意见留痕"
              @blur="handleReasonBlur"
            />
          </el-form-item>
        </el-form>
      </div>

      <span slot="footer" class="ops-dialog-footer">
        <el-button size="small" @click="dialogVisible = false">取 消</el-button>
        <el-button type="primary" size="small" :loading="submitting" :disabled="submitting" @click="submitChange">确认换人</el-button>
      </span>
    </el-dialog>
  </div>
</template>

<script>
import { instanceList, opsNodes, changeAssignee } from '@/api/flowable/opsManage'
import { listAssigneeUsers } from '@/api/flowable/node'
import FlowSubjectLink from '../task/components/FlowSubjectLink'
import { openFlowPreview } from '../task/components/flowPreview'

export default {
  name: 'OpsManage',
  components: { FlowSubjectLink },
  data() {
    return {
      loading: true,
      total: 0,
      list: [],
      // 响应式：<768 查询折叠 + 表格卡片化，768–1280 隐藏申请日期列
      isMobile: false,
      isTablet: false,
      queryExpanded: false,
      queryParams: {
        pageNum: 1,
        pageSize: 10,
        name: null,
        status: null
      },
      // 换人弹窗
      dialogVisible: false,
      current: {},
      nodes: [],
      nodeLoading: false,
      userOptions: [],
      userLoading: false,
      submitting: false,
      form: { nodeKey: '', newUserId: undefined, reason: '' },
      rules: {
        newUserId: [{ required: true, message: '请选择新办理人', trigger: 'change' }],
        reason: [
          { required: true, message: '请填写变更原因', trigger: 'blur' },
          { min: 2, max: 200, message: '变更原因需为 2–200 个字符', trigger: 'blur' }
        ]
      }
    }
  },
  created() {
    this.getList()
  },
  mounted() {
    this.handleResize()
    window.addEventListener('resize', this.handleResize)
  },
  beforeDestroy() {
    window.removeEventListener('resize', this.handleResize)
  },
  methods: {
    /** 响应式断点：768 / 1280 */
    handleResize() {
      const width = window.innerWidth || document.documentElement.clientWidth
      this.isMobile = width < 768
      this.isTablet = width >= 768 && width < 1280
    },
    /** 查询全部已发起流程实例 */
    getList() {
      this.loading = true
      instanceList(this.queryParams)
        .then(res => {
          const data = (res && res.data) || {}
          this.list = data.records || []
          this.total = data.total || 0
        })
        .catch(() => {
          this.list = []
          this.total = 0
        })
        .finally(() => {
          this.loading = false
        })
    },
    /** 搜索 / 重置 */
    handleQuery() {
      this.queryParams.pageNum = 1
      this.getList()
    },
    resetQuery() {
      this.resetForm('queryForm')
      this.queryParams.status = null
      this.handleQuery()
    },
    /** 状态口径：后端 activeTask 表示是否存在活动任务 */
    isRunning(row) {
      return row && row.activeTask === true
    },
    /** 打开只读流程预览（复用流程主题链接的预览能力，含流程图） */
    handleFlowChart(row) {
      openFlowPreview(this.$router, row, this.$route.path)
    },
    /** 打开换人弹窗：每次重新拉取节点，并重置表单 */
    openChange(row) {
      this.current = row || {}
      this.nodes = []
      this.userOptions = []
      this.form = { nodeKey: '', newUserId: undefined, reason: '' }
      this.submitting = false
      this.dialogVisible = true
      this.loadNodes()
      this.remoteUsers('')
      this.$nextTick(() => {
        if (this.$refs.changeForm) {
          this.$refs.changeForm.clearValidate()
        }
      })
    },
    /** 拉取实例全部节点（当前 + 未来），保持后端 sort 顺序 */
    loadNodes() {
      const procInsId = this.current.procInsId
      if (!procInsId) {
        return
      }
      this.nodeLoading = true
      opsNodes(procInsId)
        .then(res => {
          // 按流程图顺序（sort）展示：当前节点 + 未来节点
          this.nodes = ((res && res.data) || []).slice().sort((a, b) => (a.sort || 0) - (b.sort || 0))
        })
        .catch(() => {
          this.nodes = []
        })
        .finally(() => {
          this.nodeLoading = false
        })
    },
    /** 候选办理人远程搜索 */
    remoteUsers(keyword) {
      this.userLoading = true
      return listAssigneeUsers({ keyword: keyword || '' })
        .then(res => {
          this.userOptions = (res && res.data) || []
        })
        .catch(() => {
          this.userOptions = []
        })
        .finally(() => {
          this.userLoading = false
        })
    },
    userLabel(user) {
      const nickName = user.nickName || user.userName || ''
      return user.userName && user.userName !== nickName
        ? nickName + '（' + user.userName + '）'
        : nickName
    },
    /** 可选：可配置节点 + 进行中 / 未来未到达 */
    isNodeSelectable(node) {
      return node && node.assignable === true && (node.status === 'active' || node.status === 'pending')
    },
    /** 禁用原因 */
    nodeDisabledReason(node) {
      if (!node || !node.assignable) {
        return '该节点不可换人'
      }
      if (node.status === 'completed' || node.status === 'skipped') {
        return '该节点已完成/已跳过，不可换人'
      }
      if (node.status !== 'active' && node.status !== 'pending') {
        return '该节点不可换人'
      }
      return ''
    },
    /** 禁用行灰显 */
    nodeRowClass({ row }) {
      return this.isNodeSelectable(row) ? '' : 'ops-node-disabled'
    },
    nodeStatusClass(status) {
      const map = {
        active: 'ops-node-status-active',
        pending: 'ops-node-status-pending',
        completed: 'ops-node-status-done',
        skipped: 'ops-node-status-skipped'
      }
      return map[status] || 'ops-node-status-pending'
    },
    /** 变更原因失焦校验 */
    handleReasonBlur() {
      if (this.$refs.changeForm) {
        this.$refs.changeForm.validateField('reason')
      }
    },
    /** 提交前二次确认 */
    submitChange() {
      if (this.submitting) {
        return
      }
      const node = this.nodes.find(item => item.nodeKey === this.form.nodeKey)
      if (!node) {
        this.$modal.msgWarning('请先选择要更换的节点')
        return
      }
      if (!this.isNodeSelectable(node)) {
        this.$modal.msgWarning('所选节点不可换人')
        return
      }
      if (!this.$refs.changeForm) {
        return
      }
      this.$refs.changeForm.validate(valid => {
        if (!valid) {
          return
        }
        const user = this.userOptions.find(item => String(item.userId) === String(this.form.newUserId))
        const newLabel = user ? this.userLabel(user) : String(this.form.newUserId)
        const oldLabel = node.assigneeText || '待认领'
        const message = [
          '流程主题：' + this.escapeHtml(this.current.procInstName || '—'),
          '申请单号：' + this.escapeHtml(this.current.procInsId || '—'),
          '节点：' + this.escapeHtml(node.nodeName || node.nodeKey),
          '办理人：' + this.escapeHtml(oldLabel) + ' → ' + this.escapeHtml(newLabel),
          '原因：' + this.escapeHtml(this.form.reason),
          '变更后：' + (node.status === 'pending' ? '节点到达时生效' : '立即生效')
        ].join('<br/>')
        this.$confirm(message, '更换审批人确认', {
          confirmButtonText: '确认换人',
          cancelButtonText: '再想想',
          type: 'warning',
          dangerouslyUseHTMLString: true
        })
          .then(() => {
            this.doSubmit()
          })
          .catch(() => {})
      })
    },
    /** 执行换人：loading + 防重复点击 */
    doSubmit() {
      if (this.submitting) {
        return
      }
      this.submitting = true
      changeAssignee({
        procInsId: this.current.procInsId,
        nodeKey: this.form.nodeKey,
        newAssignee: Number(this.form.newUserId),
        reason: this.form.reason
      })
        .then(res => {
          this.$modal.msgSuccess((res && res.msg) || '更换成功')
          this.dialogVisible = false
          this.getList()
        })
        .catch(err => {
          // 拦截器已提示业务错误时不重复弹窗，网络异常兜底提示
          const bizMsg = err && err.response && err.response.data && err.response.data.msg
          if (!bizMsg) {
            this.$modal.msgError('更换失败，请稍后重试')
          }
        })
        .finally(() => {
          this.submitting = false
        })
    },
    /** 弹窗关闭后清空所有选择，下次打开重新拉取 */
    resetDialog() {
      this.form = { nodeKey: '', newUserId: undefined, reason: '' }
      this.nodes = []
      this.userOptions = []
      this.current = {}
      this.submitting = false
      if (this.$refs.changeForm) {
        this.$refs.changeForm.clearValidate()
      }
    },
    /** 弹窗打开后聚焦新办理人，形成可预期的焦点顺序 */
    focusFirstField() {
      this.$nextTick(() => {
        const root = document.querySelector('.ops-dialog')
        if (!root) {
          return
        }
        const input = root.querySelector('.ops-change-form .el-select input')
        if (input) {
          input.focus()
        }
      })
    },
    /** 焦点陷阱：Tab / Shift+Tab 在弹窗内循环；Esc 关闭由 el-dialog 处理 */
    trapDialogFocus(event) {
      if (!event || event.key !== 'Tab') {
        return
      }
      const root = document.querySelector('.ops-dialog')
      if (!root) {
        return
      }
      const focusable = Array.prototype.slice.call(
        root.querySelectorAll('button:not([disabled]), input:not([disabled]), textarea:not([disabled]), [tabindex]:not([tabindex="-1"])')
      ).filter(el => el.offsetParent !== null)
      if (!focusable.length) {
        return
      }
      const first = focusable[0]
      const last = focusable[focusable.length - 1]
      if (event.shiftKey && document.activeElement === first) {
        event.preventDefault()
        last.focus()
      } else if (!event.shiftKey && document.activeElement === last) {
        event.preventDefault()
        first.focus()
      }
    },
    /** 二次确认内容转义，避免流程主题等用户输入注入 */
    escapeHtml(value) {
      return String(value == null ? '' : value)
        .replace(/&/g, '&amp;')
        .replace(/</g, '&lt;')
        .replace(/>/g, '&gt;')
        .replace(/"/g, '&quot;')
        .replace(/'/g, '&#39;')
    }
  }
}
</script>

<style lang="scss">
/* 页面卡片：白底、圆角 8、内距 24 */
.ops-manage-page {
  background: #fff;
  border-radius: 8px;
  padding: 24px;

  .ops-query {
    margin-bottom: 16px;
    .ops-query-actions {
      float: right;
    }
  }

  /* 企业蓝主色令牌：页面内主按钮与链接 */
  .el-button--primary {
    background-color: #1677ff;
    border-color: #1677ff;
    color: #fff;
    &:hover,
    &:focus {
      background-color: #4096ff;
      border-color: #4096ff;
    }
  }
  .el-link--primary {
    color: #1677ff;
    &:hover {
      color: #4096ff;
    }
  }

  .ops-table {
    th.el-table__cell,
    td.el-table__cell {
      border-color: #d9d9d9;
    }
    th.el-table__cell {
      background: #fafafa;
      color: rgba(0, 0, 0, 0.88);
      font-weight: 600;
    }
    td.el-table__cell {
      color: rgba(0, 0, 0, 0.88);
    }
  }

  /* 数字列右对齐、等宽数字 */
  .ops-num-cell {
    font-variant-numeric: tabular-nums;
    text-align: right;
  }

  .ops-placeholder {
    color: rgba(0, 0, 0, 0.45);
  }
  .ops-secondary {
    color: rgba(0, 0, 0, 0.65);
  }
  .ops-muted {
    color: rgba(0, 0, 0, 0.45);
  }

  .ops-status,
  .ops-node-status {
    display: inline-block;
    padding: 2px 8px;
    border-radius: 4px;
    font-size: 12px;
    line-height: 18px;
    white-space: nowrap;
  }
  .ops-status-running,
  .ops-node-status-active {
    background: #e6f4ff;
    color: #0958d9;
  }
  .ops-status-done,
  .ops-node-status-done {
    background: #f6ffed;
    color: #389e0d;
  }
  .ops-node-status-pending {
    background: #f5f5f5;
    color: #595959;
  }
  .ops-node-status-skipped {
    background: #f5f5f5;
    color: #8c8c8c;
  }

  .ops-empty {
    padding: 36px 0;
    text-align: center;
    color: rgba(0, 0, 0, 0.45);
    i {
      font-size: 42px;
      color: rgba(0, 0, 0, 0.25);
    }
    .ops-empty-title {
      margin: 12px 0 4px;
      font-size: 14px;
      color: rgba(0, 0, 0, 0.65);
    }
    .ops-empty-sub {
      margin: 0;
      font-size: 12px;
    }
  }
}

/* 弹窗挂载在 body 下，独立作用域 */
.ops-dialog {
  border-radius: 8px;

  .el-dialog__header {
    padding: 20px 24px 0;
    border-bottom: 1px solid #f0f0f0;
  }
  .el-dialog__title {
    font-size: 16px;
    color: rgba(0, 0, 0, 0.88);
  }
  .el-dialog__body {
    padding: 20px 24px;
  }
  .el-dialog__footer {
    padding: 12px 24px 20px;
    border-top: 1px solid #f0f0f0;
  }
  .el-button--primary {
    background-color: #1677ff;
    border-color: #1677ff;
    color: #fff;
    &:hover,
    &:focus {
      background-color: #4096ff;
      border-color: #4096ff;
    }
  }

  .ops-meta {
    padding: 12px 16px;
    background: #fafafa;
    border-radius: 8px;
    margin-bottom: 20px;
    .ops-meta-item {
      display: flex;
      align-items: center;
      line-height: 22px;
      font-size: 14px;
      & + .ops-meta-item {
        margin-top: 4px;
      }
    }
    .ops-meta-label {
      flex: 0 0 76px;
      color: rgba(0, 0, 0, 0.45);
    }
    .ops-meta-value {
      color: rgba(0, 0, 0, 0.88);
      word-break: break-all;
    }
    .ops-meta-muted {
      color: rgba(0, 0, 0, 0.45);
      font-variant-numeric: tabular-nums;
    }
  }

  .ops-section-title {
    margin-bottom: 10px;
    font-size: 14px;
    font-weight: 600;
    color: rgba(0, 0, 0, 0.88);
    .ops-section-tip {
      margin-left: 8px;
      font-size: 12px;
      font-weight: 400;
      color: rgba(0, 0, 0, 0.45);
    }
  }

  .ops-node-table {
    th.el-table__cell,
    td.el-table__cell {
      border-color: #d9d9d9;
    }
    th.el-table__cell {
      background: #fafafa;
      color: rgba(0, 0, 0, 0.88);
      font-weight: 600;
    }
    .ops-node-disabled {
      background: #fafafa !important;
      color: rgba(0, 0, 0, 0.45) !important;
      .ops-node-status {
        opacity: 0.6;
      }
    }
    .ops-radio-cell {
      display: inline-block;
      .el-radio.is-disabled {
        pointer-events: none;
      }
    }
  }

  .ops-change-form {
    margin-top: 20px;
    .ops-full-select {
      width: 100%;
    }
  }

  .ops-dialog-footer {
    display: block;
    text-align: right;
  }
}

/* 响应式：768–1280 隐藏申请日期列（列由 v-if 移除），弹窗适度收窄 */
@media (min-width: 768px) and (max-width: 1279px) {
  .ops-dialog {
    width: 90% !important;
  }
}

/* 响应式：<768 查询折叠 + 表格转卡片 */
@media (max-width: 767px) {
  .ops-manage-page {
    padding: 16px;

    .ops-query-collapsed .ops-query-field {
      display: none;
    }
    .ops-query-actions {
      float: none;
      text-align: right;
    }
    .ops-query-toggle {
      margin-right: 8px;
    }
  }

  .ops-table {
    .el-table__header-wrapper,
    .el-table__fixed-right,
    .el-table__fixed {
      display: none;
    }
    .el-table__body-wrapper {
      overflow: visible;
    }
    .el-table__body,
    .el-table__body tbody,
    .el-table__body tr,
    .el-table__body td {
      display: block;
      width: 100% !important;
    }
    .el-table__body tr {
      margin-bottom: 12px;
      border: 1px solid #d9d9d9;
      border-radius: 8px;
      overflow: hidden;
    }
    .el-table__body td.el-table__cell {
      border: 0;
      border-bottom: 1px solid #f0f0f0;
      padding: 8px 12px;
      text-align: left !important;
      .cell {
        display: inline-block;
        max-width: calc(100% - 84px);
        vertical-align: middle;
      }
      &::before {
        display: inline-block;
        width: 76px;
        color: rgba(0, 0, 0, 0.45);
        font-size: 12px;
        vertical-align: middle;
      }
    }
    .el-table__body td:nth-child(1)::before { content: '申请单号'; }
    .el-table__body td:nth-child(2)::before { content: '流程主题'; }
    .el-table__body td:nth-child(3)::before { content: '流程名'; }
    .el-table__body td:nth-child(4)::before { content: '申请者'; }
    .el-table__body td:nth-child(5)::before { content: '申请日期'; }
    .el-table__body td:nth-child(6)::before { content: '当前节点'; }
    .el-table__body td:nth-child(7)::before { content: '状态'; }
    .el-table__body td:nth-child(8)::before { content: '操作'; }
    .el-table__body tr:last-child td.el-table__cell {
      border-bottom: 0;
    }
  }

  .ops-dialog {
    width: 95% !important;
    .ops-meta-item {
      align-items: flex-start;
    }
    .ops-node-table {
      th.el-table__cell,
      td.el-table__cell {
        padding: 6px;
      }
    }
  }
}
</style>
