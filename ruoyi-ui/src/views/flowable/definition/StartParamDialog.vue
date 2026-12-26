<template>
  <el-dialog
    title="发起流程"
    :visible.sync="visible"
    :width="dialogWidth"
    :top="dialogTop"
    custom-class="start-param-dialog"
    append-to-body
    :close-on-click-modal="false"
    @opened="handleOpened"
  >
    <div v-loading="loading" class="start-param">
      <el-alert
        v-for="(warning, index) in warnings"
        :key="'warn-' + index"
        :title="warning"
        type="warning"
        :closable="false"
        show-icon
        class="mb12"
      />

      <div class="param-head">
        <span class="proc-name">{{ processName || (procDef && procDef.name) || '当前流程' }}</span>
        <span v-if="!loading" class="proc-tip">
          已自动识别 {{ branchParams.length }} 个判定参数、{{ nodeParams.length }} 个节点参数
        </span>
      </div>

      <div class="param-layout" :class="{ 'is-mobile': isMobile }">
        <div class="form-pane">
          <!-- 流程主题：作为流程实例名称，方便在列表中区分每一次申请 -->
          <div class="subject-block">
            <div class="subject-label">
              <span class="required-mark">*</span>流程主题
            </div>
            <el-input
              v-model="subject"
              size="small"
              maxlength="100"
              show-word-limit
              placeholder="请输入本次申请的主题，如：张三 12 月差旅报销"
              @input="clearError('__subject')"
            />
            <div v-if="fieldErrors.__subject" class="field-error">{{ fieldErrors.__subject }}</div>
            <div class="subject-hint">将作为流程实例名称，可在「我的申请」「流程跟踪」中看到，便于区分同一流程的多次申请。</div>
          </div>

          <!-- 判定参数：决定流程走哪条分支，规则与阈值都可改 -->
          <template v-if="branchParams.length">
            <div class="section-title">
              判定参数
              <span class="section-tip">判定规则可改写，也可自定义阈值；修改后会自动推导本次取值</span>
            </div>

            <div v-for="item in branchParams" :key="item.key" class="judge-card">
              <div class="judge-head">
                <span class="judge-label">{{ item.label }}</span>
                <el-tag v-if="item.required" size="mini" type="warning" effect="plain">必填</el-tag>
                <span class="judge-key">{{ item.key }}</span>
              </div>

              <div class="judge-row">
                <span class="row-label">判定规则</span>
                <el-select
                  v-model="ruleConfig[item.key].operator"
                  size="small"
                  class="op-select"
                  @change="handleRuleChange(item)"
                >
                  <el-option
                    v-for="op in operatorOptions(item)"
                    :key="op.value"
                    :label="op.label"
                    :value="op.value"
                  />
                </el-select>
                <el-input
                  v-model="ruleConfig[item.key].threshold"
                  size="small"
                  class="threshold-input"
                  :placeholder="item.type === 'number' ? '如 500' : '判定阈值'"
                  @input="handleRuleChange(item)"
                />
                <span class="row-tip">流程图原条件：{{ originalCondition(item) }}</span>
              </div>
              <div v-if="fieldErrors[item.key + '.threshold']" class="field-error indent">
                {{ fieldErrors[item.key + '.threshold'] }}
              </div>

              <div class="judge-row">
                <span class="row-label">本次取值</span>
                <el-select
                  v-if="item.options && item.options.length"
                  v-model="formValues[item.key]"
                  size="small"
                  filterable
                  allow-create
                  default-first-option
                  placeholder="请选择或输入自定义值"
                  class="value-input"
                  @change="handleValueChange(item)"
                >
                  <el-option v-for="opt in item.options" :key="opt" :label="opt" :value="opt" />
                </el-select>
                <el-input
                  v-else
                  v-model="formValues[item.key]"
                  size="small"
                  class="value-input"
                  :placeholder="item.type === 'number' ? '请输入数字' : '请输入取值'"
                  clearable
                  @input="handleValueChange(item)"
                />
                <el-checkbox
                  v-model="autoSync[item.key]"
                  class="auto-sync"
                  @change="handleAutoSync(item)"
                >跟随规则自动取值</el-checkbox>
              </div>
              <div v-if="fieldErrors[item.key]" class="field-error indent">{{ fieldErrors[item.key] }}</div>

              <div class="judge-preview" :class="'preview-' + previewOf(item).type">
                <i :class="previewOf(item).icon" />
                <span>{{ previewOf(item).text }}</span>
              </div>

              <div class="judge-hint">
                <span v-if="item.gateway && item.gateway.name">判断节点「{{ item.gateway.name }}」</span>
                <span v-if="item.rules.length"> · 分支「{{ item.rules[0].flowName || item.key }}」</span>
                <span v-if="item.gateway && item.gateway.defaultFlowName"> · 默认分支「{{ item.gateway.defaultFlowName }}」</span>
              </div>
            </div>
          </template>

          <!-- 节点参数：保持原有表单式填写 -->
          <template v-if="nodeParams.length">
            <div class="section-title">节点参数</div>
            <el-form label-width="150px" size="small" class="node-form">
              <el-form-item v-for="item in nodeParams" :key="item.key" :label="item.label" :required="item.required">
                <el-select
                  v-if="item.options && item.options.length"
                  v-model="formValues[item.key]"
                  filterable
                  allow-create
                  default-first-option
                  placeholder="请选择或输入"
                  class="full-width"
                  @change="clearError(item.key)"
                >
                  <el-option v-for="opt in item.options" :key="opt" :label="opt" :value="opt" />
                </el-select>
                <el-input
                  v-else-if="item.type === 'number'"
                  v-model="formValues[item.key]"
                  placeholder="请输入数字"
                  clearable
                  @input="clearError(item.key)"
                />
                <el-switch
                  v-else-if="item.type === 'boolean'"
                  v-model="formValues[item.key]"
                  active-value="true"
                  inactive-value="false"
                />
                <el-input
                  v-else
                  v-model="formValues[item.key]"
                  placeholder="请输入"
                  clearable
                  maxlength="200"
                  @input="clearError(item.key)"
                />
                <div v-if="fieldErrors[item.key]" class="field-error">{{ fieldErrors[item.key] }}</div>
                <div v-else-if="item.hint" class="param-hint">{{ item.hint }}</div>
              </el-form-item>
            </el-form>
          </template>

          <div v-if="!loading && !params.length" class="empty-box">
            <i class="el-icon-document-checked empty-icon" />
            <div class="empty-text">该流程未声明启动参数，填写主题后可直接发起</div>
          </div>

          <el-alert
            v-if="submitError"
            :title="submitError"
            type="error"
            :closable="false"
            show-icon
            class="mt12"
          />
        </div>

        <!-- 只读审批路径预览 + 节点审批人设置 -->
        <aside class="preview-pane">
          <el-tabs v-model="asideTab" stretch class="aside-tabs">
            <el-tab-pane label="审批路径" name="path">
              <flow-path-preview
                :xml="xmlContent"
                :values="formValues"
                :narrow="isMobile"
                :assignee-overrides="assigneeOverrides"
              />
            </el-tab-pane>
            <el-tab-pane label="审批人设置" name="assignee" lazy>
              <flow-node-assignee
                ref="assigneePanel"
                :proc-def-id="procDefId"
                :deploy-id="(procDef && procDef.deploymentId) || ''"
                @change="handleAssigneeChange"
              />
            </el-tab-pane>
          </el-tabs>
        </aside>
      </div>
    </div>

    <div slot="footer" class="dialog-footer">
      <el-button class="reset-btn" @click="resetDefaults">恢复默认值</el-button>
      <el-button @click="close">取 消</el-button>
      <el-button type="primary" :loading="submitting" @click="submit">提交并发起</el-button>
    </div>
    <!--多重身份时的流程起草身份确认-->
    <flow-start-identity-dialog ref="startIdentityDialog" />
  </el-dialog>
</template>

<script>
import { definitionStart, readXml } from '@/api/flowable/definition'
import {
  extractFlowParams,
  buildStartPayload,
  suggestValueForRule,
  availableOperators,
  describeRule,
  matchesRule,
  evaluateCondition
} from '@/utils/flowParam'
import FlowPathPreview from './components/FlowPathPreview'
import FlowNodeAssignee from './components/FlowNodeAssignee'
import FlowStartIdentityDialog from '@/views/flowable/components/FlowStartIdentityDialog'
import { confirmFlowStartIdentity, START_IDENTITY_KEY } from '@/utils/flowStartIdentity'

const MAX_SUBJECT_LENGTH = 100

/** 小于该宽度时按移动端处理：弹窗收窄、预览默认收起 */
const MOBILE_BREAKPOINT = 900

function readViewportWidth () {
  if (typeof window === 'undefined') {
    return 1280
  }
  return window.innerWidth || document.documentElement.clientWidth || 1280
}

export default {
  name: 'StartParamDialog',
  components: { FlowPathPreview, FlowNodeAssignee, FlowStartIdentityDialog },
  props: {
    value: {
      type: Boolean,
      default: false
    },
    // 流程定义行数据：{ id, name, deploymentId }
    procDef: {
      type: Object,
      default: () => ({})
    },
    // 可直接传入 BPMN XML（不传则按 deploymentId 拉取）
    xml: {
      type: String,
      default: ''
    }
  },
  data () {
    return {
      loading: false,
      submitting: false,
      params: [],
      warnings: [],
      processName: '',
      // 流程主题
      subject: '',
      // 参数取值
      formValues: {},
      // 判定规则：key -> { operator, threshold }
      ruleConfig: {},
      // 是否跟随规则自动推导取值
      autoSync: {},
      // 字段级错误：key -> message
      fieldErrors: {},
      submitError: '',
      // 当前流程的 BPMN XML，用于只读审批路径预览
      xmlContent: '',
      // 右侧面板：审批路径 / 审批人设置
      asideTab: 'path',
      // 已保存的自定义审批人：nodeKey -> { type, text }
      assigneeOverrides: {},
      // 视口宽度，用于弹窗与预览的响应式布局
      viewportWidth: readViewportWidth()
    }
  },
  computed: {
    visible: {
      get () {
        return this.value
      },
      set (val) {
        this.$emit('input', val)
      }
    },
    procDefId () {
      return (this.procDef && this.procDef.id) || ''
    },
    isMobile () {
      return this.viewportWidth < MOBILE_BREAKPOINT
    },
    dialogWidth () {
      if (this.isMobile) {
        return '94%'
      }
      // 窄一点的桌面也留出边距，避免 1080px 固定宽度溢出
      return Math.min(1080, Math.round(this.viewportWidth * 0.94)) + 'px'
    },
    dialogTop () {
      return this.isMobile ? '4vh' : '7vh'
    },
    branchParams () {
      return this.params.filter(item => item.group === 'branch')
    },
    nodeParams () {
      return this.params.filter(item => item.group !== 'branch')
    }
  },
  watch: {
    value (val) {
      if (val) {
        this.load()
      } else {
        this.reset()
      }
    }
  },
  mounted () {
    window.addEventListener('resize', this.handleResize)
  },
  beforeDestroy () {
    window.removeEventListener('resize', this.handleResize)
  },
  methods: {
    /** 打开后加载流程图并自动填充参数 */
    load () {
      this.reset()
      // 打开时先清空上一次的预览，避免新流程加载期间还显示旧路径
      this.xmlContent = ''
      this.assigneeOverrides = {}
      this.loading = true
      const request = this.xml ? Promise.resolve({ data: this.xml }) : readXml(this.procDef.deploymentId)
      request.then(res => {
        const content = typeof res === 'string' ? res : (res && res.data) || ''
        this.xmlContent = content
        const result = extractFlowParams(content)
        this.processName = result.process.name
        this.params = result.params
        this.warnings = result.warnings
        this.applyDefaults()
        this.loading = false
        // 审批人面板已展开过时同步刷新节点信息，避免显示上一个流程的数据
        this.refreshAssigneePanel()
      }).catch(() => {
        this.loading = false
        this.xmlContent = ''
        this.warnings = ['流程图加载失败，未能自动识别参数，填写主题后可直接发起']
        this.applyDefaults()
        this.refreshAssigneePanel()
      })
    },
    handleResize () {
      this.viewportWidth = readViewportWidth()
    },
    /** 审批人面板保存后，把自定义审批人同步给路径预览 */
    handleAssigneeChange (overrides) {
      this.assigneeOverrides = overrides || {}
    },
    /** 节点信息随流程切换重新同步 */
    refreshAssigneePanel () {
      this.$nextTick(() => {
        const panel = this.$refs.assigneePanel
        if (panel && typeof panel.reload === 'function') {
          panel.reload()
        }
      })
    },
    /** 用识别结果初始化主题、判定规则与取值 */
    applyDefaults () {
      this.ruleConfig = this.buildRuleConfig(this.params)
      this.formValues = this.buildDefaultValues(this.params, this.ruleConfig)
      this.autoSync = this.buildAutoSync(this.params)
      this.subject = this.buildDefaultSubject()
      this.fieldErrors = {}
      this.submitError = ''
    },
    buildRuleConfig (params) {
      const config = {}
      ;(params || []).forEach(item => {
        if (item.group !== 'branch') {
          return
        }
        const rule = item.rules && item.rules.length ? item.rules[0] : null
        config[item.key] = rule
          ? { operator: rule.operator, threshold: rule.threshold }
          : { operator: '==', threshold: '' }
      })
      return config
    },
    /** 判定参数按「规则 → 取值」推导；节点参数保持为空等待用户填写 */
    buildDefaultValues (params, ruleConfig) {
      const values = {}
      ;(params || []).forEach(item => {
        if (item.group === 'branch') {
          const rule = (ruleConfig || {})[item.key] || {}
          const suggested = suggestValueForRule(rule.operator, rule.threshold, item.type)
          values[item.key] = this.normalizeValue(item, suggested === '' ? item.defaultValue : suggested)
          return
        }
        const empty = item.defaultValue === null || item.defaultValue === undefined || item.defaultValue === ''
        if (item.type === 'number') {
          // 保持空串，交由提交时的统一校验做数字转换
          values[item.key] = empty ? '' : Number(item.defaultValue)
        } else if (item.type === 'boolean') {
          values[item.key] = empty ? 'false' : String(item.defaultValue)
        } else {
          values[item.key] = empty ? '' : item.defaultValue
        }
      })
      return values
    },
    buildAutoSync (params) {
      const sync = {}
      ;(params || []).forEach(item => {
        if (item.group === 'branch') {
          sync[item.key] = true
        }
      })
      return sync
    },
    /** 主题默认值：流程名 - 发起人 - 日期时间 */
    buildDefaultSubject () {
      const procName = this.processName || (this.procDef && this.procDef.name) || '流程申请'
      const userName = this.currentUserName()
      const date = this.formatNow()
      return [procName, userName, date].filter(Boolean).join(' - ')
    },
    currentUserName () {
      try {
        const user = this.$store && this.$store.state && this.$store.state.user
        if (!user) {
          return ''
        }
        return user.nickName || user.name || ''
      } catch (e) {
        return ''
      }
    },
    formatNow () {
      const now = new Date()
      const pad = num => (num < 10 ? '0' + num : '' + num)
      return now.getFullYear() + '-' + pad(now.getMonth() + 1) + '-' + pad(now.getDate()) +
        ' ' + pad(now.getHours()) + ':' + pad(now.getMinutes())
    },
    normalizeValue (item, value) {
      if (value === '' || value === null || value === undefined) {
        return ''
      }
      if (item.type === 'number') {
        const num = Number(value)
        return Number.isNaN(num) ? '' : num
      }
      if (item.type === 'boolean') {
        return String(value)
      }
      return String(value)
    },
    operatorOptions (item) {
      return availableOperators(item.type)
    },
    originalCondition (item) {
      const rule = item.rules && item.rules[0]
      return rule ? rule.condition : '无条件（默认分支）'
    },
    /** 修改判定方式或阈值：校验阈值，并在开启自动同步时重新推导取值 */
    handleRuleChange (item) {
      const rule = this.ruleConfig[item.key] || {}
      const threshold = rule.threshold
      const invalidThreshold = threshold !== '' && threshold !== null && threshold !== undefined &&
        item.type === 'number' && Number.isNaN(Number(threshold))
      if (invalidThreshold) {
        this.$set(this.fieldErrors, item.key + '.threshold', '判定阈值必须是数字')
        return
      }
      this.clearError(item.key + '.threshold')
      if (this.autoSync[item.key]) {
        const suggested = suggestValueForRule(rule.operator, threshold, item.type)
        if (suggested !== '' && suggested !== null && suggested !== undefined) {
          this.$set(this.formValues, item.key, this.normalizeValue(item, suggested))
          this.clearError(item.key)
        }
      }
    },
    /** 用户手改取值：与自动推导值不同则视为手动覆盖，取消自动同步，避免被规则覆盖 */
    handleValueChange (item) {
      this.clearError(item.key)
      if (!this.autoSync[item.key]) {
        return
      }
      const rule = this.ruleConfig[item.key] || {}
      const suggested = suggestValueForRule(rule.operator, rule.threshold, item.type)
      if (String(this.formValues[item.key]) !== String(suggested)) {
        this.$set(this.autoSync, item.key, false)
      }
    },
    handleAutoSync (item) {
      if (!this.autoSync[item.key]) {
        return
      }
      const rule = this.ruleConfig[item.key] || {}
      const suggested = suggestValueForRule(rule.operator, rule.threshold, item.type)
      this.$set(this.formValues, item.key, this.normalizeValue(item, suggested))
      this.clearError(item.key)
    },
    /** 走向预览：当前取值是否满足自定义规则，以及按流程图实际会进入哪条分支 */
    previewOf (item) {
      const rule = this.ruleConfig[item.key] || {}
      const value = this.formValues[item.key]
      if (value === '' || value === null || value === undefined) {
        return { type: 'info', icon: 'el-icon-info', text: '尚未填写取值，暂无法判断流程走向' }
      }
      const met = matchesRule(value, rule.operator, rule.threshold, item.type)
      const ruleText = describeRule(rule.operator, rule.threshold)
      let rulePart = '取值 ' + value + ' 无法按「' + ruleText + '」判定'
      if (met === true) {
        rulePart = '取值 ' + value + ' 满足「' + ruleText + '」'
      } else if (met === false) {
        rulePart = '取值 ' + value + ' 不满足「' + ruleText + '」'
      }

      const matchedRule = (item.rules || []).find(ruleItem => {
        return evaluateCondition(ruleItem.condition, this.formValues) === true
      })
      let branchPart = ''
      if (matchedRule) {
        branchPart = '，按流程图将进入「' + (matchedRule.flowName || matchedRule.flowId || '条件分支') + '」'
      } else {
        const defaultFlowName = item.gateway && item.gateway.defaultFlowName
        const unknown = (item.rules || []).some(ruleItem => {
          return evaluateCondition(ruleItem.condition, this.formValues) === null
        })
        if (unknown) {
          branchPart = '，条件中包含未填写的参数，暂无法判断走向'
        } else if (defaultFlowName) {
          branchPart = '，按流程图将走默认分支「' + defaultFlowName + '」'
        } else {
          branchPart = '，按流程图不满足任何条件分支'
        }
      }

      let type = 'success'
      if (met === false) {
        type = 'warning'
      } else if (met === null) {
        type = 'info'
      }
      return {
        type,
        icon: type === 'success' ? 'el-icon-success' : (type === 'warning' ? 'el-icon-warning' : 'el-icon-info'),
        text: rulePart + branchPart
      }
    },
    clearError (key) {
      if (this.fieldErrors[key]) {
        this.$delete(this.fieldErrors, key)
      }
    },
    /** 统一校验：主题、判定规则、判定取值、节点参数 */
    validate () {
      const errors = {}
      const subject = String(this.subject || '').trim()
      if (!subject) {
        errors.__subject = '请填写流程主题'
      } else if (subject.length > MAX_SUBJECT_LENGTH) {
        errors.__subject = '流程主题不能超过 ' + MAX_SUBJECT_LENGTH + ' 个字符'
      }

      this.branchParams.forEach(item => {
        const rule = this.ruleConfig[item.key] || {}
        const threshold = rule.threshold
        if (threshold === '' || threshold === null || threshold === undefined) {
          errors[item.key + '.threshold'] = '请填写判定阈值'
        } else if (item.type === 'number' && Number.isNaN(Number(threshold))) {
          errors[item.key + '.threshold'] = '判定阈值必须是数字'
        }

        const value = this.formValues[item.key]
        if (value === '' || value === null || value === undefined) {
          errors[item.key] = '请填写' + item.label + '的取值'
        } else if (item.type === 'number' && Number.isNaN(Number(value))) {
          errors[item.key] = item.label + '必须是数字'
        }
      })

      this.nodeParams.forEach(item => {
        const value = this.formValues[item.key]
        const empty = value === '' || value === null || value === undefined
        if (empty) {
          if (item.required) {
            errors[item.key] = item.label + '不能为空'
          }
          return
        }
        if (item.type === 'number' && Number.isNaN(Number(value))) {
          errors[item.key] = item.label + '必须是数字'
        }
      })

      this.fieldErrors = errors
      return Object.keys(errors).map(key => errors[key])
    },
    handleOpened () {
      this.$nextTick(() => {
        this.fieldErrors = {}
      })
    },
    reset () {
      this.loading = false
      this.submitting = false
      this.params = []
      this.warnings = []
      this.processName = ''
      this.subject = ''
      this.formValues = {}
      this.ruleConfig = {}
      this.autoSync = {}
      this.fieldErrors = {}
      this.submitError = ''
      this.assigneeOverrides = {}
    },
    resetDefaults () {
      this.applyDefaults()
      if (this.$message && this.$message.info) {
        this.$message.info('已恢复为流程图默认规则与取值')
      }
    },
    close () {
      this.visible = false
    },
    /** 提交：校验 → 组装 variables（含流程主题）→ 调发起接口 */
    submit () {
      this.submitError = ''
      if (!this.procDefId) {
        this.submitError = '缺少流程定义信息，无法发起'
        return
      }
      const errors = this.validate()
      if (errors.length) {
        this.submitError = errors[0]
        return
      }
      const payload = buildStartPayload(this.params, this.formValues, { subject: this.subject })
      if (payload.errors.length) {
        this.submitError = payload.errors[0]
        return
      }
      return confirmFlowStartIdentity(this.$refs.startIdentityDialog).then(identity => {
        if (identity && identity.positionId != null) {
          payload.variables[START_IDENTITY_KEY] = identity.positionId
        }
        this.submitting = true
        return definitionStart(this.procDefId, payload.variables)
          .then(res => {
            this.$modal.msgSuccess((res && res.msg) || '流程发起成功')
            this.$emit('success', res)
            this.close()
          })
          .catch(err => {
            // 请求拦截器已弹出错误提示，这里只回显到弹窗内，保持可修改重试
            const message = (err && err.message) || (typeof err === 'string' ? err : '') || '流程发起失败，请稍后重试'
            this.submitError = message
            this.$emit('error', err)
          })
          .finally(() => {
            this.submitting = false
          })
      }).catch(() => {
        // 取消身份确认：终止发起，不提交数据
        this.submitting = false
      })
    }
  }
}
</script>

<style scoped>
.start-param {
  min-height: 80px;
}

/* 桌面端：左侧填写、右侧只读审批路径 */
.param-layout {
  display: flex;
  align-items: flex-start;
}
.form-pane {
  flex: 1 1 auto;
  min-width: 0;
  padding-right: 18px;
}
.preview-pane {
  position: sticky;
  top: 0;
  flex: 0 0 348px;
  width: 348px;
  max-height: 62vh;
  overflow-y: auto;
}
/* 右侧面板：审批路径 / 审批人设置 */
.aside-tabs ::v-deep .el-tabs__header {
  margin-bottom: 8px;
}
.aside-tabs ::v-deep .el-tabs__item {
  height: 32px;
  font-size: 12px;
  line-height: 32px;
}
.aside-tabs ::v-deep .el-tabs__nav-wrap::after {
  height: 1px;
}
.param-head {
  display: flex;
  align-items: baseline;
  margin-bottom: 12px;
}
.proc-name {
  font-size: 15px;
  font-weight: 600;
  color: #303133;
}
.proc-tip {
  margin-left: 10px;
  font-size: 12px;
  color: #909399;
}

/* 流程主题 */
.subject-block {
  padding: 12px 14px;
  margin-bottom: 16px;
  background: #f5f7fa;
  border: 1px solid #ebeef5;
  border-radius: 4px;
}
.subject-label {
  margin-bottom: 8px;
  font-size: 13px;
  color: #303133;
}
.required-mark {
  margin-right: 3px;
  color: #f56c6c;
}
.subject-hint {
  margin-top: 6px;
  font-size: 12px;
  color: #909399;
  line-height: 18px;
}

/* 分区标题 */
.section-title {
  margin: 18px 0 10px;
  padding-left: 8px;
  font-size: 13px;
  font-weight: 600;
  color: #303133;
  border-left: 3px solid #409eff;
  line-height: 16px;
}
.section-tip {
  margin-left: 8px;
  font-size: 12px;
  font-weight: normal;
  color: #909399;
}

/* 判定参数卡片 */
.judge-card {
  padding: 12px 14px;
  margin-bottom: 10px;
  background: #fff;
  border: 1px solid #e4e7ed;
  border-radius: 4px;
}
.judge-head {
  display: flex;
  align-items: center;
  margin-bottom: 10px;
}
.judge-label {
  font-size: 13px;
  font-weight: 600;
  color: #303133;
}
.judge-key {
  margin-left: 8px;
  font-size: 12px;
  color: #909399;
}
.judge-head .el-tag {
  margin-left: 8px;
}
.judge-row {
  display: flex;
  align-items: center;
  margin-bottom: 8px;
}
.row-label {
  width: 60px;
  flex: 0 0 60px;
  font-size: 12px;
  color: #606266;
}
.op-select {
  width: 110px;
  flex: 0 0 110px;
  margin-right: 8px;
}
.threshold-input {
  width: 130px;
  flex: 0 0 130px;
  margin-right: 10px;
}
.row-tip {
  flex: 1;
  min-width: 0;
  overflow: hidden;
  font-size: 12px;
  color: #909399;
  text-overflow: ellipsis;
  white-space: nowrap;
}
.value-input {
  width: 220px;
  flex: 0 0 220px;
}
.auto-sync {
  margin-left: 12px;
}
.judge-preview {
  display: flex;
  align-items: flex-start;
  padding: 6px 8px;
  margin-top: 4px;
  font-size: 12px;
  line-height: 18px;
  border-radius: 3px;
}
.judge-preview i {
  margin-right: 5px;
  font-size: 13px;
  line-height: 18px;
}
.preview-success {
  color: #529b2e;
  background: #f0f9eb;
}
.preview-warning {
  color: #b88230;
  background: #fdf6ec;
}
.preview-info {
  color: #606266;
  background: #f4f4f5;
}
.judge-hint {
  margin-top: 6px;
  font-size: 12px;
  color: #a8abb2;
  line-height: 18px;
}

/* 节点参数 */
.node-form {
  padding-top: 2px;
}
.param-hint {
  font-size: 12px;
  color: #909399;
  line-height: 18px;
}
.field-error {
  font-size: 12px;
  color: #f56c6c;
  line-height: 18px;
}
.field-error.indent {
  padding-left: 60px;
}
.full-width {
  width: 100%;
}
.empty-box {
  padding: 26px 0 18px;
  text-align: center;
}
.empty-icon {
  font-size: 34px;
  color: #67c23a;
}
.empty-text {
  margin-top: 8px;
  color: #606266;
}
.reset-btn {
  float: left;
}
.mb12 {
  margin-bottom: 12px;
}
.mt12 {
  margin-top: 12px;
}

/* 移动端：单列堆叠，预览收在表单上方，默认折叠 */
.param-layout.is-mobile {
  flex-direction: column;
}
.param-layout.is-mobile .form-pane {
  width: 100%;
  padding-right: 0;
}
.param-layout.is-mobile .preview-pane {
  position: static;
  order: -1;
  width: 100%;
  max-height: 52vh;
  margin-bottom: 12px;
}
.param-layout.is-mobile .judge-row {
  flex-wrap: wrap;
}
.param-layout.is-mobile .row-label {
  flex: 0 0 100%;
  width: auto;
  margin-bottom: 4px;
}
.param-layout.is-mobile .op-select {
  flex: 0 0 96px;
  width: 96px;
}
.param-layout.is-mobile .threshold-input {
  flex: 0 0 104px;
  width: 104px;
}
.param-layout.is-mobile .value-input {
  flex: 1 1 140px;
  width: auto;
}
.param-layout.is-mobile .auto-sync {
  margin-top: 6px;
  margin-left: 0;
}
.param-layout.is-mobile .row-tip {
  flex: 1 1 100%;
  margin-top: 4px;
  white-space: normal;
}
.param-layout.is-mobile .param-head {
  flex-wrap: wrap;
}
.param-layout.is-mobile .proc-tip {
  margin-left: 0;
  margin-top: 4px;
}
</style>

<style>
/* 弹窗挂载在 body 下，尺寸相关的样式放在非 scoped 里 */
.start-param-dialog .el-dialog__body {
  max-height: 72vh;
  overflow-y: auto;
}
.start-param-dialog .el-dialog__footer {
  padding-top: 10px;
}
@media (max-width: 900px) {
  .start-param-dialog .el-dialog__body {
    max-height: 78vh;
    padding: 12px;
  }
  .start-param-dialog .el-dialog__header {
    padding: 14px 14px 8px;
  }
  .start-param-dialog .el-dialog__footer {
    padding: 8px 12px 14px;
    text-align: center;
  }
  .start-param-dialog .el-dialog__footer .reset-btn {
    float: none;
    margin-bottom: 8px;
  }
}
</style>
