<template>
  <el-dialog
    title="AI 流程图"
    :visible.sync="visible"
    width="900px"
    append-to-body
    :close-on-click-modal="false"
    custom-class="ai-flow-dialog"
    @closed="handleClosed"
  >
    <div
      v-loading="loading"
      element-loading-text="AI 正在理解描述并生成流程图，请稍候…"
      element-loading-background="rgba(255, 255, 255, 0.75)"
    >
      <el-steps :active="stepActive" simple class="ai-steps">
        <el-step title="描述需求" icon="el-icon-edit-outline"></el-step>
        <el-step title="确认流程" icon="el-icon-s-check"></el-step>
        <el-step title="进入设计" icon="el-icon-set-up"></el-step>
      </el-steps>

      <!-- 第一步：输入描述 -->
      <div v-if="stage === 'input'">
        <el-alert v-if="statusLoaded && !configured" type="error" :closable="false" show-icon
                  title="尚未配置大模型 API Key，AI 功能暂不可用"
                  class="mb12">
          <div class="ai-tip">
            请前往「系统管理 → 大模型配置」新增一条密钥配置并设为默认，保存后回到本页面重试。
            <el-button type="text" size="mini" class="ai-link" @click="goConfig">去配置</el-button>
          </div>
        </el-alert>

        <el-alert type="info" :closable="false" show-icon>
          <template slot="title">用一段话描述业务流程，AI 会自动生成包含「填写申请」发起节点、审批节点与判断分支的流程图</template>
          <div class="ai-tip">建议包含：谁发起 → 经过哪些审批环节 → 判断条件（金额 / 天数 / 类型）→ 各分支分别去哪里；审批驳回会自动退回「填写申请」节点由申请人重新提交，无需在描述中设计驳回分支</div>
        </el-alert>

        <!-- 图片识别入口：独立于现有表单与上传流程，仅把识别结果填入下方描述框 -->
        <div class="ai-ocr-bar">
          <el-upload
            ref="ocrUpload"
            class="ai-ocr-uploader"
            action="#"
            :auto-upload="false"
            :show-file-list="false"
            :on-change="handleOcrChange"
            accept=".png,.jpg,.jpeg,.bmp,.webp"
            :disabled="ocrLoading"
          >
            <el-button
              type="primary"
              plain
              size="mini"
              icon="el-icon-picture-outline"
              :loading="ocrLoading"
              :disabled="ocrLoading"
            >{{ ocrLoading ? '识别中…' : '上传图片识别填入' }}</el-button>
          </el-upload>
          <span class="ai-ocr-tip">上传流程说明截图，自动提取文字填入描述框，可继续编辑</span>
        </div>

        <el-input
          class="mt12"
          type="textarea"
          :rows="7"
          v-model="text"
          maxlength="1000"
          show-word-limit
          :disabled="ocrLoading"
          placeholder="例如：员工提交请假申请，3 天以内由部门主管审批；超过 3 天需部门经理审批后，再由人事备案。审批不通过则退回申请人重新提交。"
        />

        <div class="ai-examples">
          <span class="ai-examples__label">试试：</span>
          <el-tag
            v-for="(item, index) in examples"
            :key="index"
            size="small"
            type="info"
            effect="plain"
            class="ai-examples__tag"
            @click="useExample(item)"
          >{{ item.title }}</el-tag>
        </div>

        <el-form label-width="80px" size="small" class="mt12">
          <el-form-item label="流程分类">
            <el-select v-model="category" clearable placeholder="由 AI 自动判断，也可手动指定" style="width: 240px">
              <el-option
                v-for="dict in dict.type.sys_process_category"
                :key="dict.value"
                :label="dict.label"
                :value="dict.value"
              ></el-option>
            </el-select>
          </el-form-item>
        </el-form>
      </div>

      <!-- 第二步：AI 追问 -->
      <div v-else-if="stage === 'questions'">
        <el-alert type="warning" :closable="false" show-icon
                  title="当前描述还不足以画出完整流程，请补充下面几点"></el-alert>

        <ul class="ai-questions">
          <li v-for="(item, index) in questions" :key="index">
            <span class="ai-questions__index">{{ index + 1 }}</span>{{ item }}
          </li>
        </ul>

        <div v-if="result.summary" class="ai-summary">
          <i class="el-icon-info"></i> AI 当前的理解：{{ result.summary }}
        </div>

        <el-input
          class="mt12"
          type="textarea"
          :rows="4"
          v-model="supplement"
          maxlength="500"
          show-word-limit
          placeholder="请针对上面的问题补充说明，例如：超过 3 天由部门经理审批，再由人事备案；不通过退回申请人。"
        />
      </div>

      <!-- 第三步：确认流程 -->
      <div v-else>
        <el-alert v-if="warnings.length" type="warning" :closable="false" show-icon>
          <template slot="title">已生成流程图，有 {{ warnings.length }} 处建议在设计器中确认</template>
          <div v-for="(item, index) in warnings" :key="index" class="ai-warn-item">· {{ item }}</div>
        </el-alert>
        <el-alert v-else type="success" :closable="false" show-icon
                  title="已生成流程图，确认后将自动进入流程设计器"></el-alert>

        <el-alert type="info" :closable="false" show-icon class="mt12">
          <template slot="title">已内置「填写申请」发起节点，支持驳回到申请者</template>
          <div class="ai-tip">新发起时自动跳过该节点直达首个审批；审批驳回时退回到「填写申请」，由申请人重新提交且保留原申请单号，驳回后还可中止流程。</div>
        </el-alert>

        <el-descriptions class="mt12" :column="3" size="small" border>
          <el-descriptions-item label="流程名称">{{ result.name }}</el-descriptions-item>
          <el-descriptions-item label="流程标识">{{ result.key }}</el-descriptions-item>
          <el-descriptions-item label="流程分类">{{ result.category }}</el-descriptions-item>
        </el-descriptions>

        <div v-if="result.summary" class="ai-summary mt12">
          <i class="el-icon-info"></i> {{ result.summary }}
        </div>

        <div class="ai-preview">
          <div class="ai-preview__col">
            <div class="ai-preview__title">节点（{{ nodes.length }}）</div>
            <el-table :data="nodes" size="mini" border height="220">
              <el-table-column label="类型" width="76" align="center">
                <template slot-scope="scope">
                  <el-tag size="mini" :type="typeTag(scope.row)">{{ typeLabel(scope.row) }}</el-tag>
                </template>
              </el-table-column>
              <el-table-column label="名称" prop="name" show-overflow-tooltip />
              <el-table-column label="办理人" width="110" show-overflow-tooltip>
                <template slot-scope="scope">{{ assigneeText(scope.row) }}</template>
              </el-table-column>
            </el-table>
          </div>
          <div class="ai-preview__col">
            <div class="ai-preview__title">流转与分支（{{ flows.length }}）</div>
            <el-table :data="flows" size="mini" border height="220">
              <el-table-column label="从" width="104" show-overflow-tooltip>
                <template slot-scope="scope">{{ nodeName(scope.row.from) }}</template>
              </el-table-column>
              <el-table-column label="到" width="104" show-overflow-tooltip>
                <template slot-scope="scope">{{ nodeName(scope.row.to) }}</template>
              </el-table-column>
              <el-table-column label="条件" show-overflow-tooltip>
                <template slot-scope="scope">
                  <span v-if="scope.row.condition" class="ai-cond">{{ scope.row.condition }}</span>
                  <span v-else class="ai-cond ai-cond--default">默认</span>
                  <span v-if="scope.row.name" class="ai-cond-name">{{ scope.row.name }}</span>
                </template>
              </el-table-column>
            </el-table>
          </div>
        </div>

        <el-collapse class="mt12">
          <el-collapse-item title="查看生成的 BPMN XML" name="xml">
            <pre class="ai-xml">{{ result.bpmnXml }}</pre>
          </el-collapse-item>
        </el-collapse>
      </div>
    </div>

    <div slot="footer" class="dialog-footer">
      <template v-if="stage === 'input'">
        <el-button @click="visible = false">取 消</el-button>
        <el-button type="primary" icon="el-icon-magic-stick" :loading="loading" @click="handleGenerate">
          AI 生成流程图
        </el-button>
      </template>
      <template v-else-if="stage === 'questions'">
        <el-button @click="backToInput">修改描述</el-button>
        <el-button type="primary" icon="el-icon-chat-dot-round" :loading="loading" @click="handleSupplement">
          补充并重新生成
        </el-button>
      </template>
      <template v-else>
        <el-button @click="backToInput">重新描述</el-button>
        <el-button icon="el-icon-refresh" :loading="loading" @click="handleGenerate">重新生成</el-button>
        <el-button type="success" icon="el-icon-set-up" @click="handleConfirm">确认并进入设计器</el-button>
      </template>
    </div>
  </el-dialog>
</template>

<script>
import { generateFlowByAi, getAiFlowStatus, recognizeImageText, getAiOcrStatus } from '@/api/flowable/ai'

export default {
  name: 'AiFlowDialog',
  dicts: ['sys_process_category'],
  props: {
    value: {
      type: Boolean,
      default: false
    }
  },
  data() {
    return {
      stage: 'input',
      text: '',
      supplement: '',
      category: null,
      loading: false,
      configured: true,
      statusLoaded: false,
      // 图片识别
      ocrLoading: false,
      ocrConfigured: true,
      ocrAllowCallback: true,
      history: [],
      result: {
        sufficient: false,
        questions: [],
        summary: '',
        name: '',
        key: '',
        category: '',
        nodes: [],
        flows: [],
        bpmnXml: '',
        warnings: []
      },
      examples: [
        {
          title: '请假审批（按天数分支）',
          text: '员工提交请假申请，3 天以内由部门主管审批；超过 3 天需部门经理审批，再由人事备案。审批不通过退回申请人重新提交。'
        },
        {
          title: '费用报销（按金额分支）',
          text: '员工提交费用报销单，金额不超过 5000 元由部门主管审批后财务出纳付款；超过 5000 元需部门经理和财务经理依次审批，再出纳付款。'
        },
        {
          title: '采购申请（多级审批）',
          text: '部门提交采购申请，部门经理先审批；金额大于 10000 元需要总经理审批，通过后由采购专员执行采购并结束流程。'
        }
      ]
    }
  },
  computed: {
    visible: {
      get() {
        return this.value
      },
      set(val) {
        this.$emit('input', val)
      }
    },
    stepActive() {
      if (this.stage === 'input') return 0
      if (this.stage === 'questions') return 0
      return 1
    },
    nodes() {
      return this.result.nodes || []
    },
    flows() {
      return this.result.flows || []
    },
    questions() {
      return this.result.questions || []
    },
    warnings() {
      return this.result.warnings || []
    }
  },
  watch: {
    value(val) {
      if (val) {
        this.resetForm()
        this.loadStatus()
        this.loadOcrStatus()
      }
    }
  },
  methods: {
    resetForm() {
      this.stage = 'input'
      this.text = ''
      this.supplement = ''
      this.history = []
      this.ocrLoading = false
      this.ocrAllowCallback = true
      if (this.$refs.ocrUpload) {
        this.$refs.ocrUpload.clearFiles()
      }
      this.result = {
        sufficient: false,
        questions: [],
        summary: '',
        name: '',
        key: '',
        category: '',
        nodes: [],
        flows: [],
        bpmnXml: '',
        warnings: []
      }
    },
    handleClosed() {
      this.loading = false
      // 弹窗关闭后丢弃迟到的识别回调，避免写入已关闭的界面
      this.ocrAllowCallback = false
      this.ocrLoading = false
    },
    loadStatus() {
      getAiFlowStatus().then(res => {
        this.configured = !!(res.data && res.data.configured)
        this.statusLoaded = true
      }).catch(() => {
        this.statusLoaded = true
      })
    },
    /** 查询图片识别能力状态 */
    loadOcrStatus() {
      getAiOcrStatus().then(res => {
        this.ocrConfigured = !!(res.data && res.data.configured)
      }).catch(() => {
        this.ocrConfigured = false
      })
    },
    /** 图片识别：文件校验 → 覆盖确认 → 调用识别 → 填入描述框 */
    handleOcrChange(file) {
      const raw = file && file.raw ? file.raw : null
      // 清空组件文件列表，便于重复选择同一张图片
      if (this.$refs.ocrUpload) {
        this.$refs.ocrUpload.clearFiles()
      }
      if (!raw) return

      // 1. 格式与大小校验
      const allowed = ['image/png', 'image/jpeg', 'image/jpg', 'image/bmp', 'image/webp']
      if (allowed.indexOf(raw.type) < 0) {
        this.$modal.msgWarning('仅支持 PNG / JPG / BMP / WebP 图片')
        return
      }
      if (raw.size > 8 * 1024 * 1024) {
        this.$modal.msgWarning('图片不能超过 8MB，请压缩后重试')
        return
      }
      if (!this.ocrConfigured) {
        this.$modal.msgWarning('尚未配置图片识别模型，请前往「系统管理 → 大模型配置」新增「图片识别」用途的配置')
        return
      }

      // 2. 已有内容时确认覆盖；取消则直接返回，原文保持不变且不发请求
      const doRecognize = () => {
        this.ocrAllowCallback = true
        this.ocrLoading = true
        recognizeImageText(raw).then(text => {
          if (!this.ocrAllowCallback) return
          const value = (text || '').trim()
          if (!value) {
            this.$modal.msgWarning('未识别到文字，请更换更清晰的图片，或手动输入需求')
            return
          }
          const limited = value.length > 1000 ? value.slice(0, 1000) : value
          this.text = limited
          this.$modal.msgSuccess(value.length > 1000 ? '识别成功，已填入前 1000 字，可继续编辑' : '识别成功，已填入描述，可继续编辑')
        }).catch(err => {
          if (!this.ocrAllowCallback) return
          const msg = err && err.msg ? err.msg : '图片识别失败，请稍后重试或手动输入需求'
          this.$modal.msgError(msg)
        }).finally(() => {
          this.ocrLoading = false
        })
      }

      if ((this.text || '').trim()) {
        this.$modal.confirm('当前描述框已有内容，识别结果将覆盖原文，是否继续？').then(doRecognize).catch(() => {})
      } else {
        doRecognize()
      }
    },
    /** 跳转到独立的密钥配置页面 */
    goConfig() {
      this.visible = false
      this.$tab.openPage('大模型配置', '/system/aiModel')
    },
    useExample(item) {
      this.text = item.text
    },
    backToInput() {
      this.stage = 'input'
    },
    /** 调用 AI 生成（首轮描述 / 追问后的补充都走这里） */
    handleGenerate() {
      const text = (this.text || '').trim()
      if (!text) {
        this.$modal.msgWarning('请先输入流程描述')
        return
      }
      this.request(text)
    },
    handleSupplement() {
      const supplement = (this.supplement || '').trim()
      if (!supplement) {
        this.$modal.msgWarning('请先补充说明')
        return
      }
      this.request('补充说明：' + supplement)
    },
    request(text) {
      this.loading = true
      generateFlowByAi({
        text: text,
        history: this.history,
        category: this.category
      }).then(res => {
        const data = res.data || {}
        this.result = Object.assign({}, this.result, data)
        // 记录上下文，便于追问后继续生成
        this.history.push({ role: 'user', content: text })
        this.history.push({ role: 'assistant', content: this.buildAssistantMessage(data) })

        if (data.sufficient && data.bpmnXml) {
          this.stage = 'preview'
          this.loading = false
          this.$modal.msgSuccess('流程图已生成')
        } else {
          this.stage = 'questions'
          this.supplement = ''
          this.loading = false
        }
      }).catch(() => {
        this.loading = false
      })
    },
    buildAssistantMessage(data) {
      if (!data.sufficient) {
        return '信息不足，追问：' + (data.questions || []).join('；')
      }
      const names = (data.nodes || []).map(item => item.name).join('、')
      return '已生成流程「' + (data.name || '') + '」，节点：' + names + '。'
    },
    /** 确认后把 XML 带到流程设计器 */
    handleConfirm() {
      if (!this.result.bpmnXml) {
        this.$modal.msgWarning('尚未生成流程图，请先生成')
        return
      }
      const draft = {
        xml: this.result.bpmnXml,
        name: this.result.name,
        key: this.result.key,
        category: this.result.category
      }
      try {
        sessionStorage.setItem('AI_FLOW_DRAFT', JSON.stringify(draft))
      } catch (e) {
        this.$modal.msgError('浏览器存储不可用，无法携带流程图到设计器')
        return
      }
      this.visible = false
      this.$router.push({ path: '/flowable/definition/model', query: { draft: Date.now() } })
    },
    typeLabel(node) {
      if (node.type === 'userTask' && node.assigneeType === 'initiator') return '填写申请'
      const map = { start: '开始', userTask: '审批', exclusiveGateway: '判断', end: '结束' }
      return map[node.type] || node.type
    },
    typeTag(node) {
      if (node.type === 'userTask' && node.assigneeType === 'initiator') return 'success'
      const map = { start: 'success', userTask: '', exclusiveGateway: 'warning', end: 'info' }
      return map[node.type] || ''
    },
    assigneeText(node) {
      if (node.type !== 'userTask') return '-'
      const type = node.assigneeType
      if (type === 'initiator') return '发起人'
      if (!node.assigneeValue) return '待配置'
      if (type === 'role') return '角色：' + node.assigneeValue
      if (type === 'user') return '人员：' + node.assigneeValue
      return node.assigneeValue
    },
    nodeName(id) {
      const node = (this.result.nodes || []).find(item => item.id === id)
      return node ? node.name : id
    }
  }
}
</script>

<style lang="scss" scoped>
.ai-steps {
  margin-bottom: 16px;
}

.ai-tip {
  margin-top: 4px;
  font-size: 12px;
  line-height: 18px;
  color: #909399;
}

.ai-examples {
  margin-top: 10px;
  display: flex;
  flex-wrap: wrap;
  align-items: center;

  &__label {
    font-size: 12px;
    color: #909399;
    margin-right: 8px;
  }

  &__tag {
    margin: 0 8px 6px 0;
    cursor: pointer;
  }
}

.ai-questions {
  margin: 12px 0 0;
  padding: 0;
  list-style: none;

  li {
    display: flex;
    align-items: flex-start;
    padding: 8px 12px;
    margin-bottom: 8px;
    background: #fdf6ec;
    border-radius: 4px;
    font-size: 13px;
    color: #606266;
    line-height: 20px;
  }

  &__index {
    flex: none;
    width: 18px;
    height: 18px;
    margin-right: 8px;
    margin-top: 1px;
    border-radius: 50%;
    background: #e6a23c;
    color: #fff;
    font-size: 12px;
    line-height: 18px;
    text-align: center;
  }
}

.ai-summary {
  padding: 8px 12px;
  background: #f4f4f5;
  border-radius: 4px;
  font-size: 12px;
  color: #606266;
  line-height: 18px;
}

.ai-warn-item {
  font-size: 12px;
  line-height: 18px;
}

.ai-preview {
  display: flex;
  gap: 12px;
  margin-top: 12px;

  &__col {
    flex: 1;
    min-width: 0;
  }

  &__title {
    font-size: 13px;
    font-weight: 600;
    color: #303133;
    margin-bottom: 6px;
  }
}

.ai-cond {
  color: #e6a23c;
  font-family: Consolas, Monaco, monospace;

  &--default {
    color: #909399;
  }
}

.ai-cond-name {
  margin-left: 6px;
  color: #909399;
}

.ai-xml {
  margin: 0;
  padding: 10px;
  max-height: 260px;
  overflow: auto;
  background: #f8f8f8;
  border-radius: 4px;
  font-size: 12px;
  line-height: 18px;
  color: #606266;
}

.ai-ocr-bar {
  display: flex;
  align-items: center;
  gap: 8px;
  margin-top: 12px;
}

.ai-ocr-tip {
  font-size: 12px;
  color: #909399;
  line-height: 18px;
}

.mt12 {
  margin-top: 12px;
}

.mb12 {
  margin-bottom: 12px;
}
</style>
