<template>
  <div class="flow-reference-panel">
    <div v-if="showHead" class="frp__head">
      <span class="frp__title">文件审批历史记录参考</span>
      <el-button v-if="showHistory" type="text" size="mini" @click="$emit('view-full')">查看完整流转记录</el-button>
    </div>

    <!-- 通用文件展示区：四个列表预览页共用同一组件与字段 -->
    <flow-file-list
      v-if="showFiles"
      :variables="variables"
      :form-json="formJson"
      :title="fileTitle"
      :empty-text="fileEmptyText"
    />

    <!-- 审批历史记录参考：只读，不参与表单校验与提交 -->
    <div v-if="showHistory" class="frp__history" :class="{ 'frp__history--flush': !showHead }">
      <div class="frp__history-head" :class="{ 'frp__history-head--detail': !showHead }">
        <div class="frp__subtitle" :class="{ 'frp__subtitle--detail': !showHead }">审批历史记录</div>
        <el-button
          v-if="!showHead"
          type="text"
          size="mini"
          class="frp__full-link"
          @click="$emit('view-full')"
        >查看完整流转记录</el-button>
      </div>
      <el-table
        :data="historyList"
        size="mini"
        border
        stripe
        v-loading="loading"
        empty-text="暂无审批历史记录"
      >
        <el-table-column label="操作人" min-width="120">
          <template slot-scope="scope">
            <span>{{ scope.row.assigneeName }}</span>
          </template>
        </el-table-column>
        <el-table-column label="操作节点" prop="taskName" min-width="130" show-overflow-tooltip />
        <el-table-column label="审批意见" min-width="200" show-overflow-tooltip>
          <template slot-scope="scope">
            <span>{{ scope.row.comment || '—' }}</span>
          </template>
        </el-table-column>
        <el-table-column label="审批结果" width="100" align="center">
          <template slot-scope="scope">
            <el-tag :type="scope.row.resultType" size="mini">{{ scope.row.result }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column label="审批日期" prop="finishTime" min-width="160" show-overflow-tooltip />
      </el-table>
    </div>
  </div>
</template>

<script>
import FlowFileList from '@/components/flow/FlowFileList'
import { buildHistoryReferenceList } from '@/utils/flowForm'

/**
 * 流程预览底部统一参考区
 *
 * 入参：
 * - variables / formJson  文件区数据来源
 * - records               流转记录（原始数据）
 * - loading               历史记录加载状态
 * - showFiles / showHistory / showHead 分区开关（showHead 控制大标题整行，默认 true 向后兼容）
 * 事件：
 * - view-full             点击「查看完整流转记录」
 */
export default {
  name: 'FlowReferencePanel',
  components: { FlowFileList },
  props: {
    variables: {
      type: Object,
      default: () => ({})
    },
    formJson: {
      type: Object,
      default: () => null
    },
    records: {
      type: Array,
      default: () => []
    },
    loading: {
      type: Boolean,
      default: false
    },
    showFiles: {
      type: Boolean,
      default: true
    },
    showHistory: {
      type: Boolean,
      default: true
    },
    showHead: {
      type: Boolean,
      default: true
    },
    fileTitle: {
      type: String,
      default: '相关文件'
    },
    fileEmptyText: {
      type: String,
      default: '暂无相关文件'
    }
  },
  computed: {
    historyList () {
      return buildHistoryReferenceList(this.records)
    }
  }
}
</script>

<style lang="scss" scoped>
/* 设计令牌：主色 #1677FF · 分割线 #F0F0F0 · 正文 14 / 辅助 12 */
.flow-reference-panel {
  margin: 16px 0 24px;
}

.frp__head {
  display: flex;
  align-items: center;
  justify-content: space-between;
  margin-bottom: 8px;
}

.frp__title {
  position: relative;
  padding-left: 11px;
  font-size: 14px;
  font-weight: 500;
  line-height: 22px;
  color: rgba(0, 0, 0, 0.88);

  &::before {
    content: '';
    position: absolute;
    left: 0;
    top: 4px;
    width: 3px;
    height: 14px;
    border-radius: 2px;
    background: #1677ff;
  }
}

.frp__history {
  margin-top: 4px;
  padding-top: 12px;
  border-top: 1px solid #f0f0f0;

  /* showHead=false 时历史区为面板首块，去掉顶部横线与多余留白，保持面板顶部干净 */
  &--flush {
    margin-top: 0;
    padding-top: 0;
    border-top: 0;
  }
}

.frp__history-head {
  margin-bottom: 8px;
}

.frp__history-head--detail {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 16px;
  margin-bottom: 16px;
}

.frp__subtitle {
  font-size: 12px;
  color: rgba(0, 0, 0, 0.65);
}

.frp__subtitle--detail {
  position: relative;
  padding-left: 11px;
  font-size: 16px;
  font-weight: 500;
  line-height: 24px;
  color: rgba(0, 0, 0, 0.88);

  &::before {
    content: '';
    position: absolute;
    left: 0;
    top: 5px;
    width: 3px;
    height: 14px;
    border-radius: 2px;
    background: #1677ff;
  }
}

.frp__full-link {
  padding: 0;
  font-size: 12px;
  color: #1677ff;
}

/* 「重新提交」结果标签：沿用页面蓝色主色，与「通过/驳回」区分 */
::v-deep .el-tag--primary {
  color: #1677ff;
  background: rgba(22, 119, 255, .08);
  border-color: rgba(22, 119, 255, .2);
}
</style>
