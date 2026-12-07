<template>
  <el-link
    v-if="row.procInstName"
    type="primary"
    :underline="false"
    class="flow-subject-link"
    @click="handleDetail"
  >{{ row.procInstName }}</el-link>
  <span v-else class="flow-subject-empty">—</span>
</template>

<script>
import { openFlowPreview, openFlowApproval } from './flowPreview'

/**
 * 流程主题超链接：
 * - 默认打开只读流程预览（表单信息 / 流转记录 / 流程图）
 * - 待办任务列表传 approval=true 时打开带审批操作的待办详情页
 */
export default {
  name: 'FlowSubjectLink',
  props: {
    row: {
      type: Object,
      required: true
    },
    // 待办任务列表：打开审批页而不是只读预览页
    approval: {
      type: Boolean,
      default: false
    }
  },
  methods: {
    handleDetail() {
      if (this.approval) {
        openFlowApproval(this.$router, this.row, this.$route.path)
      } else {
        openFlowPreview(this.$router, this.row, this.$route.path)
      }
    }
  }
}
</script>

<style scoped>
.flow-subject-link {
  font-size: 14px;
}
.flow-subject-empty {
  color: #c0c4cc;
}
</style>
