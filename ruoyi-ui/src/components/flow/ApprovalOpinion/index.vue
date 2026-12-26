<template>
  <div class="approval-opinion">
    <!-- 只读展示：流转记录、已办任务等场景复用 -->
    <div v-if="readonly" class="opinion-view">
      <div class="opinion-row">
        <span class="opinion-label">审批结论</span>
        <el-tag v-if="inner.conclusion" :type="inner.conclusion === 'reject' ? 'danger' : 'success'" size="mini">
          {{ conclusionText }}
        </el-tag>
        <span v-else class="opinion-value">—</span>
      </div>
      <div class="opinion-row">
        <span class="opinion-label">审批意见</span>
        <span class="opinion-value opinion-comment">{{ inner.comment || '—' }}</span>
      </div>
      <div class="opinion-row" v-if="showMeta">
        <span class="opinion-label">审批人</span>
        <span class="opinion-value">{{ inner.approver || '—' }}</span>
        <span class="opinion-label opinion-label-second">审批时间</span>
        <span class="opinion-value">{{ inner.approvalTime || '—' }}</span>
      </div>
    </div>

    <!-- 编辑填写：审批场景复用 -->
    <el-form v-else ref="opinionForm" :model="inner" :rules="computedRules" :label-width="labelWidth" size="small">
      <el-form-item label="审批结论" prop="conclusion">
        <el-radio-group v-model="inner.conclusion" @change="emitChange">
          <el-radio label="approve">同意</el-radio>
          <el-radio label="reject">驳回</el-radio>
        </el-radio-group>
      </el-form-item>
      <el-form-item label="审批意见" prop="comment">
        <el-input
          type="textarea"
          :rows="3"
          v-model="inner.comment"
          :placeholder="commentPlaceholder"
          @input="emitChange"
        />
      </el-form-item>
      <el-form-item v-if="showMeta" label="审批人">
        <span class="opinion-static">{{ inner.approver || '—' }}</span>
      </el-form-item>
      <el-form-item v-if="showMeta" label="审批时间">
        <span class="opinion-static">{{ inner.approvalTime || '—' }}</span>
      </el-form-item>
    </el-form>
  </div>
</template>

<script>
/**
 * 通用审批意见表单模块
 * - v-model 绑定 { conclusion: 'approve'|'reject', comment, approver, approvalTime }
 * - readonly=true 时切换为只读展示
 * - 通过 ref 调用 validate(cb) / clearValidate() / reset() 接入外部校验与提交流程
 */
export default {
  name: 'ApprovalOpinion',
  props: {
    value: {
      type: Object,
      default: () => ({})
    },
    readonly: {
      type: Boolean,
      default: false
    },
    // 审批结论、审批意见是否必填
    required: {
      type: Boolean,
      default: true
    },
    commentRequired: {
      type: Boolean,
      default: true
    },
    // 审批意见输入框占位提示（驳回后重新填写场景可改为选填提示）
    commentPlaceholder: {
      type: String,
      default: '请输入审批意见'
    },
    // 是否展示审批人/审批时间（系统已有信息由父组件传入）
    showMeta: {
      type: Boolean,
      default: true
    },
    labelWidth: {
      type: String,
      default: '90px'
    }
  },
  data() {
    return {
      inner: {
        conclusion: 'approve',
        comment: '',
        approver: '',
        approvalTime: ''
      }
    }
  },
  computed: {
    conclusionText() {
      if (this.inner.conclusion === 'reject') return '驳回'
      if (this.inner.conclusion === 'approve') return '同意'
      return ''
    },
    computedRules() {
      const rules = {}
      if (this.required) {
        rules.conclusion = [{ required: true, message: '请选择审批结论', trigger: 'change' }]
      }
      if (this.commentRequired) {
        rules.comment = [{ required: true, message: '请输入审批意见', trigger: 'blur' }]
      }
      return rules
    }
  },
  watch: {
    value: {
      handler(val) {
        const next = Object.assign({}, this.inner, val || {})
        if (JSON.stringify(next) !== JSON.stringify(this.inner)) {
          this.inner = next
        }
      },
      immediate: true,
      deep: true
    }
  },
  methods: {
    emitChange() {
      this.$emit('input', Object.assign({}, this.inner))
    },
    /** 供外部表单提交前调用，与 el-form 校验保持一致 */
    validate(callback) {
      if (this.readonly || !this.$refs.opinionForm) {
        if (typeof callback === 'function') callback(true)
        return true
      }
      return this.$refs.opinionForm.validate(callback)
    },
    clearValidate() {
      if (this.$refs.opinionForm) {
        this.$refs.opinionForm.clearValidate()
      }
    },
    reset() {
      this.inner = { conclusion: 'approve', comment: '', approver: this.inner.approver, approvalTime: this.inner.approvalTime }
      this.emitChange()
      this.clearValidate()
    }
  }
}
</script>

<style lang="scss" scoped>
.approval-opinion {
  width: 100%;
}

.opinion-view {
  border: 1px solid #ebeef5;
  border-radius: 4px;
  padding: 12px 16px;
  background: #fafafa;
}

.opinion-row {
  display: flex;
  align-items: flex-start;
  min-height: 28px;
  line-height: 28px;
  font-size: 13px;
}

.opinion-label {
  flex: 0 0 68px;
  color: #909399;
}

.opinion-label-second {
  margin-left: 32px;
}

.opinion-value {
  flex: 1;
  color: #303133;
  word-break: break-all;
}

.opinion-comment {
  white-space: pre-wrap;
}

.opinion-static {
  color: #606266;
  font-size: 13px;
}
</style>
