<template>
  <el-dialog
    title="流程起草身份确认"
    :visible.sync="visible"
    width="640px"
    append-to-body
    :close-on-click-modal="false"
    :close-on-press-escape="false"
    :before-close="handleCancel"
    class="start-identity-dialog"
  >
    <div class="identity-warning">
      【敬告】请正确选择流程起草角色，错选隶属公司或部门会导致流程找错审批人,影响您单据的正常审批工作!
    </div>

    <div class="identity-body">
      <div class="identity-current">
        当前识别到的发起身份：<strong>{{ currentLabel }}</strong>
      </div>
      <el-radio-group v-model="selectedPositionId" class="identity-options">
        <div v-for="item in identities" :key="item.positionId" class="identity-option-row">
          <el-radio :label="item.positionId">
            <span>{{ item.identityLabel }}</span>
            <span v-if="item.isDefault" class="identity-default-tag">【默认职位】</span>
          </el-radio>
        </div>
      </el-radio-group>
    </div>

    <div slot="footer" class="identity-footer">
      <el-button type="primary" :loading="loading" @click="handleConfirm">确 定</el-button>
      <el-button @click="handleCancel">取 消</el-button>
    </div>

    <div class="identity-tips">
      <p>温馨提示：</p>
      <ol>
        <li>系统检测到您拥有多重角色身份,需要选择流程起草角色进行流程创建.</li>
        <li>【默认职位】是您的主要职位,其它均为兼任职位.</li>
        <li>具体专业事务请选择正确的归口公司及归口部门职位角色.</li>
        <li>若您选错起草角色,会造成单据找错审批人,将会影响您的工作,务必谨慎!</li>
      </ol>
    </div>
  </el-dialog>
</template>

<script>
/**
 * 流程起草身份确认弹窗。
 * 通过 confirm(identities) 返回 Promise：确认时 resolve 所选身份，取消时 reject(Error('cancel'))。
 */
export default {
  name: 'FlowStartIdentityDialog',
  data() {
    return {
      visible: false,
      loading: false,
      identities: [],
      selectedPositionId: null,
      currentLabel: '',
      resolvePromise: null,
      rejectPromise: null
    }
  },
  beforeDestroy() {
    this.rejectPending()
  },
  methods: {
    confirm(identities) {
      this.rejectPending()
      return new Promise((resolve, reject) => {
        this.identities = Array.isArray(identities) ? identities : []
        const current = this.identities.find(item => item.isDefault) || this.identities[0]
        this.selectedPositionId = current ? current.positionId : null
        this.currentLabel = current ? current.identityLabel : ''
        this.resolvePromise = resolve
        this.rejectPromise = reject
        this.visible = true
      })
    },
    handleConfirm() {
      if (this.selectedPositionId == null) {
        this.$modal.msgWarning('请选择流程起草身份')
        return
      }
      const chosen = this.identities.find(item => item.positionId === this.selectedPositionId)
      if (!chosen) {
        this.$modal.msgWarning('请选择有效的流程起草身份')
        return
      }
      this.visible = false
      const resolve = this.resolvePromise
      this.resolvePromise = null
      this.rejectPromise = null
      if (resolve) {
        resolve(chosen)
      }
    },
    handleCancel(done) {
      this.visible = false
      if (typeof done === 'function') {
        done()
      }
      this.rejectPending()
    },
    rejectPending() {
      const reject = this.rejectPromise
      this.resolvePromise = null
      this.rejectPromise = null
      if (reject) {
        reject(new Error('cancel'))
      }
    }
  }
}
</script>

<style lang="scss" scoped>
.identity-warning {
  color: #f56c6c;
  font-weight: 700;
  font-size: 14px;
  line-height: 1.7;
  padding: 10px 14px;
  margin-bottom: 16px;
  border-radius: 4px;
  background: #fef0f0;
}

.identity-body {
  padding: 8px 12px 16px;
  border-top: 1px solid #ebeef5;
  border-bottom: 1px solid #ebeef5;
}

.identity-current {
  margin: 10px 0 14px;
  font-size: 14px;
  color: #303133;
  strong {
    color: #1677ff;
  }
}

.identity-options {
  display: block;
  width: 100%;
}

.identity-option-row {
  padding: 7px 10px;
  border-radius: 4px;
  &:hover {
    background: #f5f7fa;
  }
}

.identity-default-tag {
  margin-left: 8px;
  color: #409eff;
  font-weight: 600;
}

.identity-footer {
  text-align: center;
  padding-top: 4px;
  padding-bottom: 12px;
}

.identity-tips {
  border-top: 1px solid #ebeef5;
  padding: 12px 8px 4px;
  color: #1677ff;
  font-size: 13px;
  font-weight: 600;
  p {
    margin: 0 0 6px;
  }
  ol {
    margin: 0;
    padding-left: 22px;
    line-height: 1.9;
  }
}
</style>
