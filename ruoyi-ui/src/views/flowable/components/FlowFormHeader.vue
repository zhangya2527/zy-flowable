<template>
  <!-- 流程单据通用头部：详情页按原型布局；发起页沿用原流程主题输入布局 -->
  <div v-loading="loading" class="flow-form-header" :class="{ 'is-compact': compact, 'is-approval': approvalLayout }">
    <template v-if="approvalLayout">
      <div class="ffh__approval-top">
        <div class="ffh__brand" :title="processNameText">
          <span class="ffh__brand-mark">流</span>
          <span class="ffh__brand-name">{{ processNameText }}</span>
        </div>
        <div class="ffh__applicant">
          <div class="ffh__applicant-row">
            <span class="ffh__applicant-k">申请公司：</span>
            <span class="ffh__applicant-v" :title="companyText">{{ companyText }}</span>
          </div>
          <div class="ffh__applicant-row">
            <span class="ffh__applicant-k">申请流水号：</span>
            <span class="ffh__applicant-v">{{ procInsNo }}</span>
          </div>
          <div class="ffh__applicant-row">
            <span class="ffh__applicant-k">申请人：</span>
            <span class="ffh__applicant-v" :title="applicantText">{{ applicantText }}</span>
          </div>
          <div class="ffh__applicant-row">
            <span class="ffh__applicant-k">申请时间：</span>
            <span class="ffh__applicant-v">{{ dateOnlyText }}</span>
          </div>
          <div class="ffh__applicant-row">
            <span class="ffh__applicant-k">申请部门：</span>
            <span class="ffh__applicant-v" :title="deptText">{{ deptText }}</span>
          </div>
        </div>
      </div>
      <div class="ffh__subject-line">
        <span class="ffh__subject-k">主题：</span>
        <!-- 发起页沿用同一头部布局，但主题为可编辑输入；详情页保持只读文本 -->
        <el-input
          v-if="editableSubject"
          :value="subject"
          size="small"
          maxlength="100"
          show-word-limit
          class="ffh__subject-input"
          placeholder="请输入本次申请主题，便于在列表中区分每次申请"
          @input="$emit('update:subject', $event)"
        />
        <span v-else class="ffh__subject-v" :title="subjectText">{{ subjectText || '—' }}</span>
        <span v-if="nodeText || statusText" class="ffh__subject-meta">
          <span v-if="nodeText" class="ffh__node-tag">当前节点：{{ nodeText }}</span>
          <span
            v-if="statusText"
            class="status-tag"
            :class="'status-tag--' + statusKey"
          >{{ statusText }}</span>
        </span>
      </div>
      <div v-if="loadError" class="ffh__error" :title="loadError">
        <i class="el-icon-warning-outline"></i>
      </div>
    </template>

    <template v-else>
      <div class="ffh__main">
        <div class="ffh__badge">
          <i :class="icon"></i>
        </div>
        <div class="ffh__title-box">
          <div class="ffh__title">
            {{ title || info.procDefName || '流程单据' }}
            <span
              v-if="statusText"
              class="status-tag"
              :class="'status-tag--' + statusKey"
            >{{ statusText }}</span>
          </div>
          <div class="ffh__meta">
            <span class="ffh__no">单号：{{ info.procInsId || '提交后生成' }}</span>
            <span v-if="info.version" class="ffh__ver">版本：v{{ info.version }}</span>
            <span v-if="info.currentTaskNames" class="ffh__node">当前节点：{{ info.currentTaskNames }}</span>
          </div>
        </div>
      </div>

      <div class="ffh__fields">
        <div class="ffh__field">
          <span class="ffh__label">发起公司</span>
          <span class="ffh__value" :title="companyText">{{ companyText }}</span>
        </div>
        <div v-if="showDept" class="ffh__field">
          <span class="ffh__label">发起部门</span>
          <span class="ffh__value" :title="deptText">{{ deptText }}</span>
        </div>
        <div v-if="identityText" class="ffh__field ffh__field--identity">
          <span class="ffh__label">发起身份</span>
          <span class="ffh__value" :title="identityText">{{ identityText }}</span>
        </div>
        <div class="ffh__field">
          <span class="ffh__label">发起人</span>
          <span class="ffh__value" :title="userText">{{ userText }}</span>
        </div>
        <div class="ffh__field">
          <span class="ffh__label">发起日期</span>
          <span class="ffh__value" :title="dateText">{{ dateText }}</span>
        </div>
        <!-- 流程主题统一在公共头部维护：详情页只读展示，发起页使用下方输入框 -->
        <div v-if="!editableSubject && subjectText" class="ffh__field ffh__field--subject">
          <span class="ffh__label">流程主题</span>
          <span class="ffh__value" :title="subjectText">{{ subjectText }}</span>
        </div>
      </div>

      <!-- 发起页专属：流程主题输入，作为流程实例名称保存 -->
      <div v-if="editableSubject" class="ffh__subject-row">
        <span class="ffh__label">流程主题</span>
        <el-input
          :value="subject"
          size="small"
          maxlength="100"
          show-word-limit
          class="ffh__subject-input"
          placeholder="请输入本次申请主题，便于在列表中区分每次申请"
          @input="$emit('update:subject', $event)"
        />
      </div>

      <div v-if="loadError" class="ffh__error" :title="loadError">
        <i class="el-icon-warning-outline"></i>
      </div>
    </template>
  </div>
</template>

<script>
import { getProcInsInfo } from '@/api/flowable/process';
import { parseTime } from '@/utils/ruoyi';

export default {
  name: 'FlowFormHeader',
  props: {
    // 流程实例ID：详情页（审批/已办/我发起）传
    procInsId: {
      type: String,
      default: ''
    },
    // 部署ID：发起页传（此时还没有流程实例）
    deployId: {
      type: String,
      default: ''
    },
    // 兜底流程名称（接口未返回时使用）
    title: {
      type: String,
      default: ''
    },
    // 兜底发起人（列表页跳转时带过来的 startUser）
    startUser: {
      type: String,
      default: ''
    },
    // 是否展示“发起部门”一栏
    showDept: {
      type: Boolean,
      default: true
    },
    // 紧凑模式：用于弹窗内或空间受限场景
    compact: {
      type: Boolean,
      default: false
    },
    icon: {
      type: String,
      default: 'el-icon-document'
    },
    // 发起页传入：可编辑的流程主题，使用 .sync 双向绑定
    subject: {
      type: String,
      default: ''
    },
    // 仅发起页开启，详情页保持只读头部
    editableSubject: {
      type: Boolean,
      default: false
    },
    // 详情页采用原型审批头部布局；发起页 false，保持原布局
    approvalLayout: {
      type: Boolean,
      default: false
    },
    // 当前任务节点名称（审批页传入，用于头部右侧展示）
    nodeName: {
      type: String,
      default: ''
    }
  },
  data() {
    return {
      loading: false,
      loadError: '',
      info: {}
    };
  },
  computed: {
    /** 审批头部品牌位：展示当前流程中文名称（接口未返回时回退到 title 兜底） */
    processNameText() {
      return this.title || this.info.procDefName || '';
    },
    companyText() {
      return this.info.startCompanyName || '—';
    },
    deptText() {
      return this.info.startDeptName || '—';
    },
    identityText() {
      return this.info.startIdentity || '';
    },
    userText() {
      const name = this.info.startUserName || this.startUser || '';
      if (!name) {
        return '—';
      }
      const account = this.info.startUserAccount;
      return account && account !== name ? `${name}（${account}）` : name;
    },
    dateText() {
      return this.info.startTime ? parseTime(this.info.startTime, '{y}-{m}-{d} {h}:{i}') : '—';
    },
    /** 审批头部：申请时间只展示日期，与原型一致 */
    dateOnlyText() {
      return this.info.startTime ? parseTime(this.info.startTime, '{y}-{m}-{d}') : '—';
    },
    /** 审批头部：申请人展示「姓名(账号)」 */
    applicantText() {
      const name = this.info.startUserName || this.startUser || '';
      if (!name) {
        return '—';
      }
      const account = this.info.startUserAccount;
      return account && account !== name ? `${name}(${account})` : name;
    },
    /** 审批头部：申请流水号优先取流程实例信息，接口未返回时用路由传入值兜底 */
    procInsNo() {
      return this.info.procInsId || this.procInsId || '—';
    },
    /** 当前节点：审批页显式传入优先，其次取流程实例信息 */
    nodeText() {
      return this.nodeName || this.info.currentTaskNames || '';
    },
    /** 流程主题：详情/审批页从流程实例信息读取，发起页由 subject prop 提供可编辑值 */
    subjectText() {
      const value = this.subject || this.info.procInstName || this.info.processSubject || this.info.subject || '';
      return String(value || '').trim();
    },
    statusText() {
      return this.info.statusText || '';
    },
    /** 状态语义：对齐设计令牌的状态标签色（浅底 + 深字） */
    statusKey() {
      switch (this.info.status) {
        case 'running':
          return 'warning';
        case 'draft':
          return 'warning';
        case 'completed':
          return 'success';
        case 'terminated':
          return 'error';
        default:
          return 'default';
      }
    }
  },
  watch: {
    procInsId() {
      this.load();
    },
    deployId() {
      this.load();
    }
  },
  created() {
    this.load();
  },
  methods: {
    load() {
      const procInsId = this.procInsId;
      const deployId = this.deployId;
      if (!procInsId && !deployId) {
        this.loadError = '缺少流程实例ID与部署ID';
        return;
      }
      this.loading = true;
      this.loadError = '';
      getProcInsInfo({ procInsId: procInsId || undefined, deployId: deployId || undefined })
        .then(res => {
          this.info = (res && res.data) || {};
        })
        .catch(err => {
          // 头部信息属于辅助信息，失败时降级展示兜底字段，不阻断页面
          this.info = {};
          this.loadError = (err && err.message) || '头部信息加载失败';
        })
        .finally(() => {
          this.loading = false;
        });
    }
  }
};
</script>

<style lang="scss" scoped>
/* 设计令牌来自 enterprise-ui-optimizer/references/design-tokens.md
   主色 #1677FF · 分割线 #F0F0F0 · 卡片圆角 8 · 卡片内距 24 · shadow-card */
.flow-form-header {
  position: relative;
  display: flex;
  align-items: center;
  justify-content: space-between;
  flex-wrap: wrap;
  gap: 16px 24px;
  margin-bottom: 16px;
  padding: 16px 24px;
  border: 1px solid #f0f0f0;
  border-radius: 8px;
  background: #ffffff;
  box-shadow: 0 1px 2px 0 rgba(0, 0, 0, 0.03), 0 1px 6px -1px rgba(0, 0, 0, 0.02);
  /* 统一浅色边框容器：保留原有边框/阴影/竖条，仅补 hover 变色 */
  transition: border-color .2s;

  &:hover {
    border-color: #d9d9d9;
  }

  &::before {
    content: '';
    position: absolute;
    left: 0;
    top: 0;
    bottom: 0;
    width: 3px;
    border-radius: 8px 0 0 8px;
    background: #1677ff;
  }
}

.ffh__main {
  display: flex;
  align-items: center;
  min-width: 260px;
  flex: 1 1 280px;
}

.ffh__badge {
  display: flex;
  align-items: center;
  justify-content: center;
  width: 40px;
  height: 40px;
  margin-right: 12px;
  border-radius: 8px;
  background: #e6f4ff;
  color: #1677ff;
  font-size: 20px;
  flex: none;
}

.ffh__title-box {
  min-width: 0;
}

.ffh__title {
  display: flex;
  align-items: center;
  font-size: 16px;
  font-weight: 500;
  line-height: 24px;
  color: rgba(0, 0, 0, 0.88);
}

/* 状态标签：浅底 + 深字 + 同色点，圆角 2，字号 12 */
.status-tag {
  display: inline-flex;
  align-items: center;
  height: 20px;
  margin-left: 8px;
  padding: 0 8px;
  font-size: 12px;
  line-height: 20px;
  border-radius: 2px;

  &::before {
    content: '';
    width: 6px;
    height: 6px;
    margin-right: 4px;
    border-radius: 50%;
    background: currentColor;
  }

  &--success {
    background: #f6ffed;
    color: #389e0d;
  }

  &--warning {
    background: #fffbe6;
    color: #d48806;
  }

  &--error {
    background: #fff1f0;
    color: #cf1322;
  }

  &--default {
    background: #f5f5f5;
    color: rgba(0, 0, 0, 0.65);
  }
}

.ffh__meta {
  display: flex;
  flex-wrap: wrap;
  gap: 4px 12px;
  margin-top: 4px;
  font-size: 12px;
  line-height: 20px;
  color: rgba(0, 0, 0, 0.45);
}

.ffh__fields {
  display: flex;
  flex-wrap: wrap;
  gap: 8px 24px;
  /* 头部卡与表单区同宽后容器变窄（约 640），收窄字段最小宽与间距，
     让 4 个字段在 2/3 宽度下仍能排成一行 */
  flex: 0 1 auto;
}

.ffh__field {
  display: flex;
  align-items: baseline;
  min-width: 132px;
  font-size: 14px;
  line-height: 22px;
}

.ffh__label {
  margin-right: 8px;
  flex: none;
  color: rgba(0, 0, 0, 0.65);
}

.ffh__value {
  max-width: 220px;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
  color: rgba(0, 0, 0, 0.88);
}

/* 流程主题通常较长，允许比普通字段更宽的展示空间 */
.ffh__field--subject .ffh__value {
  max-width: 320px;
}

/* 发起页流程主题：与头部字段同一套标签/间距/字号 */
.ffh__subject-row {
  display: flex;
  align-items: center;
  width: 100%;
  gap: 8px;
  padding-top: 12px;
  border-top: 1px solid #f0f0f0;
}

.ffh__subject-input {
  width: 360px;
  max-width: calc(100% - 88px);
}

.ffh__error {
  position: absolute;
  right: 8px;
  top: 8px;
  color: #faad14;
  font-size: 14px;
  cursor: help;
}

/* 详情页审批头部：品牌 / 返回 / 申请信息 + 独立主题行（对齐原型布局） */
.flow-form-header.is-approval {
  display: block;
  padding: 16px 24px;

  &::before {
    display: none;
  }
}

.ffh__approval-top {
  display: flex;
  align-items: flex-start;
  justify-content: space-between;
  gap: 24px;
}

.ffh__brand {
  display: inline-flex;
  align-items: center;
  gap: 8px;
  flex: 0 1 auto;
  min-width: 0;
  font-size: 20px;
  font-weight: 600;
  line-height: 1.4;
  color: rgba(0, 0, 0, 0.88);
  white-space: nowrap;
}

.ffh__brand-name {
  min-width: 0;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.ffh__brand-mark {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  width: 28px;
  height: 28px;
  flex: none;
  border-radius: 4px;
  background: #1677ff;
  color: #ffffff;
  font-size: 12px;
  font-weight: 600;
}

.ffh__applicant {
  display: flex;
  flex-direction: column;
  gap: 4px;
  min-width: 260px;
  font-size: 12px;
  line-height: 1.4;
}

.ffh__applicant-row {
  display: grid;
  grid-template-columns: 76px minmax(0, 1fr);
  gap: 8px;
}

.ffh__applicant-k {
  color: #1677ff;
  text-align: right;
}

.ffh__applicant-v {
  color: rgba(0, 0, 0, 0.88);
  word-break: break-all;
}

.ffh__subject-line {
  display: flex;
  align-items: flex-start;
  gap: 8px;
  margin-top: 16px;
  padding-top: 16px;
  border-top: 1px solid #f0f0f0;
  font-size: 14px;
  line-height: 1.5;
}

.ffh__subject-k {
  flex: none;
  color: #1677ff;
  font-weight: 600;
}

.ffh__subject-v {
  min-width: 0;
  color: rgba(0, 0, 0, 0.88);
  word-break: break-all;
}

/* 审批头部内的可编辑主题：发起页沿用同一布局，输入框与行内文字对齐 */
.is-approval .ffh__subject-input {
  width: 420px;
  max-width: 100%;
}

.ffh__subject-meta {
  display: flex;
  align-items: center;
  gap: 8px;
  flex: none;
  margin-left: auto;
}

.ffh__node-tag {
  padding: 2px 8px;
  border-radius: 2px;
  background: #e6f4ff;
  color: #0958d9;
  font-size: 12px;
  line-height: 20px;
  white-space: nowrap;
}

.is-approval .status-tag {
  margin-left: 0;
}

/* 紧凑模式：弹窗、窄容器 */
.is-compact {
  padding: 12px 16px;
  margin-bottom: 12px;

  .ffh__badge {
    width: 32px;
    height: 32px;
    margin-right: 8px;
    font-size: 16px;
  }

  .ffh__title {
    font-size: 14px;
    font-weight: 500;
  }

  .ffh__fields {
    gap: 4px 24px;
  }

  .ffh__field {
    min-width: 144px;
    font-size: 12px;
    line-height: 20px;
  }

  .ffh__subject-input {
    width: 240px;
  }
}

@media (max-width: 900px) {
  .flow-form-header {
    align-items: flex-start;
  }

  .ffh__fields {
    width: 100%;
  }

  .ffh__approval-top {
    flex-wrap: wrap;
  }

  .ffh__applicant {
    width: 100%;
  }

  .ffh__subject-line {
    flex-wrap: wrap;
  }

  .ffh__subject-meta {
    margin-left: 0;
    width: 100%;
  }
}
</style>
