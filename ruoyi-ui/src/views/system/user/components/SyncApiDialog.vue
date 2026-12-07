<template>
  <div class="sync-api-root">
    <el-dialog
      title="同步接口配置"
      :visible.sync="dialogVisible"
      width="640px"
      custom-class="sync-api-dialog"
      :close-on-click-modal="false"
      :before-close="handleBeforeClose"
      @closed="handleClosed"
    >
      <el-steps :active="activeStep" align-center finish-status="success" class="sync-steps">
        <el-step title="获取 Token" :aria-current="activeStep === 0 ? 'step' : undefined" />
        <el-step title="调用接口" :aria-current="activeStep === 1 ? 'step' : undefined" />
      </el-steps>

      <!-- 第一步：获取 Token -->
      <div v-show="activeStep === 0" class="sync-step-panel">
        <div class="sync-field">
          <label class="sync-label" for="sync-token-url">请求地址<span class="sync-required" aria-hidden="true">*</span></label>
          <el-input
            id="sync-token-url"
            v-model.trim="form.tokenUrl"
            placeholder="请输入获取 Token 的请求地址，如 https://example.com/api/token"
            :class="{ 'sync-input-error': errors.tokenUrl }"
            :aria-required="true"
            :aria-invalid="!!errors.tokenUrl"
            @blur="handleTokenUrlBlur"
          />
          <div v-if="errors.tokenUrl" class="sync-field-error" role="alert">{{ errors.tokenUrl }}</div>
        </div>

        <div class="sync-field sync-field-inline">
          <label class="sync-label" for="sync-token-method">请求方式</label>
          <el-select id="sync-token-method" v-model="form.tokenMethod" placeholder="请选择" @change="handleTokenMethodChange">
            <el-option label="GET" value="GET" />
            <el-option label="POST" value="POST" />
          </el-select>
        </div>

        <div v-if="form.tokenMethod === 'POST'" class="sync-field">
          <label class="sync-label" for="sync-token-body">请求体<span class="sync-optional">（可选，JSON 格式）</span></label>
          <el-input
            id="sync-token-body"
            v-model="form.tokenBody"
            type="textarea"
            :rows="4"
            placeholder='例如：{"client_id": "10002", "code": "xxx", "grant_type": "authorization_code"}'
            :class="{ 'sync-input-error': errors.tokenBody }"
            :aria-invalid="!!errors.tokenBody"
            @input="handleTokenBodyInput"
            @blur="validateTokenBody"
          />
          <div v-if="errors.tokenBody" class="sync-field-error" role="alert">{{ errors.tokenBody }}</div>
        </div>

        <el-alert
          v-if="tokenError"
          type="error"
          :title="tokenError.title"
          :closable="false"
          show-icon
          role="alert"
          class="sync-alert"
        >
          <div class="sync-alert-detail">
            <span>{{ tokenError.detail }}</span>
            <el-button type="text" class="sync-retry" @click="fetchToken">重试</el-button>
          </div>
        </el-alert>

        <div class="sync-field">
          <label class="sync-label" for="sync-token-text">Token</label>
          <el-input
            id="sync-token-text"
            v-model.trim="tokenText"
            type="textarea"
            :rows="3"
            placeholder="获取成功后自动填入，也可手动修改"
          />
        </div>
      </div>

      <!-- 第二步：调用接口 -->
      <div v-show="activeStep === 1" class="sync-step-panel">
        <div class="sync-token-echo">
          <span class="sync-token-echo-label">已获取 Token</span>
          <span class="sync-token-echo-value" :title="tokenText">{{ maskedToken || '（空）' }}</span>
        </div>

        <div class="sync-field">
          <label class="sync-label" for="sync-api-url">目标接口地址<span class="sync-required" aria-hidden="true">*</span></label>
          <el-input
            id="sync-api-url"
            v-model.trim="form.apiUrl"
            placeholder="请输入目标接口地址，如 https://example.com/api/sync"
            :class="{ 'sync-input-error': errors.apiUrl }"
            :aria-required="true"
            :aria-invalid="!!errors.apiUrl"
            @blur="validateUrl('apiUrl')"
          />
          <div v-if="errors.apiUrl" class="sync-field-error" role="alert">{{ errors.apiUrl }}</div>
        </div>

        <div class="sync-field sync-field-inline">
          <label class="sync-label" for="sync-method">请求方式</label>
          <el-select id="sync-method" v-model="form.method" placeholder="请选择">
            <el-option label="GET" value="GET" />
            <el-option label="POST" value="POST" />
          </el-select>
        </div>

        <div v-if="form.method === 'POST'" class="sync-field">
          <label class="sync-label" for="sync-body">请求体<span class="sync-optional">（可选，JSON 格式）</span></label>
          <el-input
            id="sync-body"
            v-model="form.body"
            type="textarea"
            :rows="4"
            placeholder='例如：{"name": "张三", "age": 18}'
            :class="{ 'sync-input-error': errors.body }"
            :aria-invalid="!!errors.body"
            @blur="validateBody"
          />
          <div v-if="errors.body" class="sync-field-error" role="alert">{{ errors.body }}</div>
        </div>

        <el-alert
          v-if="invokeError"
          type="error"
          :title="invokeError.title"
          :closable="false"
          show-icon
          role="alert"
          class="sync-alert"
        >
          <div class="sync-alert-detail">
            <span>{{ invokeError.detail }}</span>
            <el-button type="text" class="sync-retry" @click="invokeApi">重试</el-button>
          </div>
        </el-alert>

        <div v-if="invokeResult !== null" class="sync-result">
          <div class="sync-result-title">返回结果</div>
          <pre class="sync-result-body">{{ formattedResult }}</pre>
        </div>
      </div>

      <div slot="footer" class="sync-footer">
        <template v-if="activeStep === 0">
          <el-button
            type="primary"
            :loading="tokenLoading"
            :disabled="tokenLoading"
            @click="fetchToken"
          >获取 Token</el-button>
          <el-button
            :disabled="!tokenText || tokenLoading"
            @click="activeStep = 1"
          >下一步</el-button>
        </template>
        <template v-else>
          <el-button :disabled="invokeLoading" @click="prevStep">上一步</el-button>
          <el-button
            type="primary"
            :loading="invokeLoading"
            :disabled="invokeLoading"
            @click="invokeApi"
          >下一步（发起调用）</el-button>
        </template>
      </div>
    </el-dialog>
  </div>
</template>

<script>
import request from '@/utils/request'

const STORAGE_KEY = 'sync_api_config'
const TOKEN_TIMEOUT = 15000
const API_TIMEOUT = 30000

export default {
  name: 'SyncApiDialog',
  props: {
    // 与父组件 :visible.sync 配合
    visible: {
      type: Boolean,
      default: false
    }
  },
  data() {
    return {
      activeStep: 0,
      // 需要持久化的地址配置（token 绝不放入此对象）
      form: {
        tokenUrl: '',
        tokenMethod: 'GET',
        tokenBody: '',
        apiUrl: '',
        method: 'GET',
        body: ''
      },
      tokenText: '',
      // 请求体是否被用户手动编辑过（独立于 form，避免 deep watch 语义混淆）
      tokenBodyDirty: false,
      tokenLoading: false,
      invokeLoading: false,
      tokenError: null,
      invokeError: null,
      invokeResult: null,
      errors: {
        tokenUrl: '',
        tokenBody: '',
        apiUrl: '',
        body: ''
      }
    }
  },
  computed: {
    dialogVisible: {
      get() {
        return this.visible
      },
      set(val) {
        this.$emit('update:visible', val)
      }
    },
    // 第二步只读回显：token 截断显示，弱化样式
    maskedToken() {
      const t = this.tokenText || ''
      if (t.length <= 20) return t
      return t.slice(0, 8) + '...' + t.slice(-4)
    },
    formattedResult() {
      const r = this.invokeResult
      if (typeof r === 'string') return r
      try {
        return JSON.stringify(r, null, 2)
      } catch (e) {
        return String(r)
      }
    }
  },
  watch: {
    visible(val) {
      if (val) {
        this.loadConfig()
        this.resetSession()
      }
    },
    // 地址配置实时写回 localStorage（不含 token）
    form: {
      handler() {
        this.saveConfig()
      },
      deep: true
    }
  },
  methods: {
    /** 供父组件通过 ref 调用（与 :visible.sync 二选一） */
    open() {
      this.$emit('update:visible', true)
    },
    /** 关闭时清空会话态，保留地址配置 */
    resetSession() {
      this.activeStep = 0
      this.tokenText = ''
      this.tokenError = null
      this.invokeError = null
      this.invokeResult = null
      this.tokenLoading = false
      this.invokeLoading = false
      this.errors = { tokenUrl: '', tokenBody: '', apiUrl: '', body: '' }
    },
    handleBeforeClose(done) {
      this.resetSession()
      done()
    },
    handleClosed() {
      this.resetSession()
    },
    /** 打开时回填地址配置 */
    loadConfig() {
      try {
        const raw = localStorage.getItem(STORAGE_KEY)
        if (!raw) return
        const cfg = JSON.parse(raw)
        this.form.tokenUrl = typeof cfg.tokenUrl === 'string' ? cfg.tokenUrl : ''
        this.form.tokenMethod = cfg.tokenMethod === 'POST' ? 'POST' : 'GET'
        this.form.tokenBody = typeof cfg.tokenBody === 'string' ? cfg.tokenBody : ''
        this.tokenBodyDirty = !!cfg.tokenBodyDirty
        this.form.apiUrl = typeof cfg.apiUrl === 'string' ? cfg.apiUrl : ''
        this.form.method = cfg.method === 'POST' ? 'POST' : 'GET'
        this.form.body = typeof cfg.body === 'string' ? cfg.body : ''
      } catch (e) {
        // 配置损坏时忽略，使用默认值
      }
    },
    /** 仅持久化地址配置，token 绝不写入 localStorage */
    saveConfig() {
      try {
        localStorage.setItem(STORAGE_KEY, JSON.stringify({
          tokenUrl: this.form.tokenUrl || '',
          tokenMethod: this.form.tokenMethod === 'POST' ? 'POST' : 'GET',
          tokenBody: typeof this.form.tokenBody === 'string' ? this.form.tokenBody : '',
          tokenBodyDirty: !!this.tokenBodyDirty,
          apiUrl: this.form.apiUrl || '',
          method: this.form.method || 'GET',
          body: this.form.body || ''
        }))
      } catch (e) {
        // 隐私模式等禁用 localStorage 时忽略
      }
    },
    isValidUrl(str) {
      try {
        const u = new URL(str)
        return u.protocol === 'http:' || u.protocol === 'https:'
      } catch (e) {
        return false
      }
    },
    validateUrl(field) {
      const value = this.form[field] || ''
      if (!value) {
        this.errors[field] = '请输入请求地址'
        return false
      }
      if (!this.isValidUrl(value)) {
        this.errors[field] = '请输入有效的 http/https 地址'
        return false
      }
      this.errors[field] = ''
      return true
    },
    validateBody() {
      const body = this.form.body || ''
      if (!body.trim()) {
        this.errors.body = ''
        return true
      }
      try {
        JSON.parse(body)
        this.errors.body = ''
        return true
      } catch (e) {
        this.errors.body = '请求体不是有效的 JSON 格式'
        return false
      }
    },
    /** 第一步请求体校验（与第二步 validateBody 同款；用 $set 以兼容 resetSession 的对象替换） */
    validateTokenBody() {
      const body = this.form.tokenBody || ''
      if (!body.trim()) {
        this.$set(this.errors, 'tokenBody', '')
        return true
      }
      try {
        JSON.parse(body)
        this.$set(this.errors, 'tokenBody', '')
        return true
      } catch (e) {
        this.$set(this.errors, 'tokenBody', '请求体不是有效的 JSON 格式')
        return false
      }
    },
    /** 请求地址失焦：先校验地址，再尝试把 query 参数自动填充到 POST 请求体 */
    handleTokenUrlBlur() {
      this.validateUrl('tokenUrl')
      this.tryAutofillTokenBody()
    },
    /** 请求方式切到 POST 时尝试填充；切 GET 仅隐藏请求体，不清空也不解析 */
    handleTokenMethodChange(val) {
      if (val === 'POST') {
        this.tryAutofillTokenBody()
      }
    },
    /** 用户手动编辑请求体即置脏；清空（''）视为放弃保护，可作为重新解析入口 */
    handleTokenBodyInput() {
      this.tokenBodyDirty = !!this.form.tokenBody
      this.saveConfig()
    },
    /** 解析 URL 中首个 ? 后的 query 参数为 JSON 字符串；无参数/非法 URL 返回 '' */
    parseQueryToJson(url) {
      try {
        const parsed = new URL(url)
        if (!parsed.search || parsed.search.length <= 1) return ''
        // 用 searchParams：自动还原 '+' 为空格、%XX 按 UTF-8 解码，# fragment 不计入 query，
        // 首个 ? 之后的后续 '?' 留在值中
        const obj = Object.create(null)
        parsed.searchParams.forEach((value, key) => {
          if (Object.prototype.hasOwnProperty.call(obj, key)) {
            const prev = obj[key]
            if (Array.isArray(prev)) {
              prev.push(value)
            } else {
              obj[key] = [prev, value]
            }
          } else {
            obj[key] = value
          }
        })
        if (!Object.keys(obj).length) return ''
        return JSON.stringify(obj, null, 2)
      } catch (e) {
        // 非法地址或解析异常时静默跳过，不覆盖请求体
        return ''
      }
    },
    /** POST 且请求体未被用户编辑且 URL 含参数时，自动填充请求体 */
    tryAutofillTokenBody() {
      if (this.form.tokenMethod !== 'POST') return
      if (this.tokenBodyDirty) return
      const json = this.parseQueryToJson(this.form.tokenUrl || '')
      if (!json) return
      this.form.tokenBody = json
      this.tokenBodyDirty = false
      this.$set(this.errors, 'tokenBody', '')
      this.saveConfig()
    },
    /** data.token → data.access_token → token → access_token → data.data.token → data.data.access_token */
    extractToken(response) {
      let body = response && response.data
      if (typeof body === 'string') {
        const text = body.trim()
        try {
          body = JSON.parse(text)
        } catch (e) {
          // 纯文本 token（JWT 等）直接使用；否则视为无效 JSON
          if (/^[A-Za-z0-9._~+/-]+={0,2}$/.test(text) && text.length > 8) {
            return text
          }
          const err = new Error('响应不是有效 JSON')
          err.code = 'INVALID_JSON'
          throw err
        }
      }
      const d = body || {}
      const candidates = [
        d.token,
        d.access_token,
        response && response.token,
        response && response.access_token,
        d.data && d.data.token,
        d.data && d.data.access_token
      ]
      for (const c of candidates) {
        if (typeof c === 'string' && c.trim()) return c.trim()
      }
      return ''
    },
    /** 错误分类：网络 / 超时 / 401 / 403 / 4xx / 5xx / 无 token / JSON 解析失败 */
    classifyError(error, timeoutMs) {
      // 将代理透传的目标错误响应体格式化为可读文本（最多 300 字符）
      const formatServerBody = (body) => {
        let text = ''
        if (body && typeof body === 'object') {
          const keys = ['error_description', 'error', 'msg', 'message', 'detail']
          for (const k of keys) {
            if (typeof body[k] === 'string' && body[k].trim()) {
              text = body[k].trim()
              break
            }
          }
          if (!text) {
            try {
              text = JSON.stringify(body)
            } catch (e) {
              text = String(body)
            }
          }
        } else if (typeof body === 'string') {
          text = body.trim()
        }
        if (!text) return ''
        return text.length > 300 ? text.slice(0, 300) + '…' : text
      }
      const serverDetail = error && error.serverBody ? formatServerBody(error.serverBody) : ''
      const withServerDetail = (baseDetail) => serverDetail
        ? '目标服务返回：' + serverDetail + '\n' + baseDetail
        : baseDetail
      if (error && error.code === 'INVALID_JSON') {
        return { title: '响应不是有效 JSON', detail: '请确认请求地址返回的是 JSON 格式数据。' }
      }
      if (error && (error.code === 'ECONNABORTED' || /timeout/i.test(error.message || ''))) {
        return {
          title: '请求超时（' + (timeoutMs / 1000) + 's）',
          detail: '目标服务响应超时，请稍后重试或联系接口提供方。'
        }
      }
      const status = error && error.response && error.response.status
      if (status === 401) {
        return { title: '认证失败，token 可能已过期，请重新获取', detail: withServerDetail('HTTP 401，请返回第一步重新获取 Token。') }
      }
      if (status === 403) {
        return { title: '无权限访问该接口', detail: withServerDetail('HTTP 403，请检查权限或联系接口提供方。') }
      }
      if (status >= 400 && status < 500) {
        return { title: '请求错误（状态码 ' + status + '）', detail: withServerDetail('请检查请求地址、参数与请求方式。') }
      }
      if (status >= 500) {
        return { title: '服务异常（状态码 ' + status + '）', detail: withServerDetail('目标服务返回错误，请稍后重试。') }
      }
      return {
        title: '网络连接失败，请检查地址与网络',
        detail: '请确认地址可访问。HTTPS 自签名证书浏览器无法绕过；若为跨域请求，需由目标服务开启 CORS。'
      }
    },
    /** 统一经后端代理转发外部请求：RuoYi request 自动携带系统 token / baseURL；
     *  代理约定始终 code=200，不触发全局错误弹窗；包装成 axios response 形态，复用现有提取/结果逻辑。 */
    async callProxy(payload) {
      const res = await request.post('/syncapi/proxy', payload, {
        timeout: (payload.timeoutMs || 30000) + 5000,
        headers: { repeatSubmit: false }
      })
      const d = res && res.data
      if (!d || d.ok === false) {
        const err = new Error((d && d.error) || '网络连接失败')
        if (/超时|timeout/i.test(err.message)) err.code = 'ECONNABORTED'
        throw err
      }
      if (d.status >= 400) {
        const err = new Error('HTTP ' + d.status)
        err.response = { status: d.status }
        err.serverBody = d.body   // 新增：透传目标错误响应体
        throw err
      }
      // 包装成 axios response 形态，让现有 extractToken / invokeResult 逻辑零改动
      return { data: d.body }
    },
    /** 第一步：获取 Token（经后端代理，15s 超时；GET / POST 可选，POST 不携带 Authorization） */
    async fetchToken() {
      if (this.tokenLoading) return
      if (!this.validateUrl('tokenUrl')) return
      let body
      if (this.form.tokenMethod === 'POST') {
        const raw = this.form.tokenBody || ''
        if (raw.trim()) {
          try {
            body = JSON.parse(raw)
          } catch (e) {
            this.$set(this.errors, 'tokenBody', '请求体不是有效的 JSON 格式')
            return
          }
        } else {
          body = {}
        }
      }
      this.$set(this.errors, 'tokenBody', '')
      this.tokenLoading = true
      this.tokenError = null
      try {
        // 第一步是换取 token，headers 传空对象，严禁携带 Authorization
        const response = await this.callProxy({
          url: this.form.tokenUrl,
          method: this.form.tokenMethod,
          body: this.form.tokenMethod === 'POST' ? body : null,
          headers: {},
          timeoutMs: TOKEN_TIMEOUT
        })
        const token = this.extractToken(response)
        if (!token) {
          this.tokenError = {
            title: '未在响应中找到 token 字段，请检查返回结构',
            detail: '支持 data.token、data.access_token、token、access_token 及 data.data 下的字段。'
          }
          return
        }
        this.tokenText = token
        // 重新获取成功后清空第二步调用结果
        this.invokeResult = null
        this.invokeError = null
      } catch (error) {
        this.tokenError = this.classifyError(error, TOKEN_TIMEOUT)
      } finally {
        this.tokenLoading = false
      }
    },
    /** 回退到第一步 */
    prevStep() {
      this.activeStep = 0
    },
    /** 第二步：携带 Bearer Token 调用目标接口（经后端代理，30s 超时） */
    async invokeApi() {
      if (this.invokeLoading) return
      if (!this.validateUrl('apiUrl')) return
      if (this.form.method === 'POST' && !this.validateBody()) return
      if (!this.tokenText || !this.tokenText.trim()) {
        this.invokeError = { title: '未获取到 Token', detail: '请先在第一步获取或填写 Token。' }
        return
      }
      this.invokeLoading = true
      this.invokeError = null
      this.invokeResult = null
      try {
        // headers 透传给目标接口，由后端代理转发；系统 token 由 request.js 自动携带，两者不冲突
        const headers = { Authorization: 'Bearer ' + this.tokenText.trim() }
        let body = null
        if (this.form.method === 'POST') {
          body = this.form.body && this.form.body.trim() ? JSON.parse(this.form.body) : {}
        }
        const response = await this.callProxy({
          url: this.form.apiUrl,
          method: this.form.method,
          body,
          headers,
          timeoutMs: API_TIMEOUT
        })
        this.invokeResult = response && response.data !== undefined ? response.data : response
      } catch (error) {
        this.invokeError = this.classifyError(error, API_TIMEOUT)
      } finally {
        this.invokeLoading = false
      }
    }
  }
}
</script>

<style lang="scss" scoped>
.sync-api-root {
  ::v-deep .sync-api-dialog {
    border-radius: 8px;
    box-shadow: none;
    overflow: hidden;

    .el-dialog__header {
      padding: 24px 24px 0;
      .el-dialog__title {
        font-size: 16px;
        font-weight: 400;
        color: rgba(0, 0, 0, 0.88);
      }
      .el-dialog__headerbtn {
        top: 20px;
        right: 20px;
      }
    }
    .el-dialog__body {
      padding: 24px;
      font-size: 14px;
      color: rgba(0, 0, 0, 0.88);
    }
    .el-dialog__footer {
      padding: 0 24px 24px;
    }

    .el-button--primary {
      background-color: #1677ff;
      border-color: #1677ff;
      font-weight: 400;
      &:hover,
      &:focus {
        background-color: #4096ff;
        border-color: #4096ff;
      }
      &:active {
        background-color: #0958d9;
        border-color: #0958d9;
      }
      &.is-disabled,
      &.is-disabled:hover {
        background-color: #1677ff;
        border-color: #1677ff;
        opacity: 0.5;
      }
    }
    .el-button--default {
      font-weight: 400;
      color: rgba(0, 0, 0, 0.88);
      border-color: #d9d9d9;
      &:hover,
      &:focus {
        color: #1677ff;
        border-color: #1677ff;
        background-color: #fff;
      }
    }
  }

  .sync-steps {
    margin-bottom: 24px;
    ::v-deep .el-step__title {
      font-size: 14px;
      font-weight: 400;
    }
    ::v-deep .el-step__title.is-process,
    ::v-deep .el-step__head.is-process {
      color: #1677ff;
    }
    ::v-deep .el-step__head.is-process {
      border-color: #1677ff;
    }
    ::v-deep .el-step__title.is-finish,
    ::v-deep .el-step__head.is-finish {
      color: #1677ff;
    }
  }

  .sync-step-panel {
    min-height: 180px;
  }

  .sync-field {
    margin-bottom: 20px;
  }
  .sync-field-inline {
    display: flex;
    align-items: center;
    .sync-label {
      margin-bottom: 0;
      margin-right: 16px;
    }
  }
  .sync-label {
    display: block;
    margin-bottom: 8px;
    font-size: 14px;
    color: rgba(0, 0, 0, 0.88);
  }
  .sync-required {
    margin-left: 2px;
    color: #ff4d4f;
  }
  .sync-optional {
    margin-left: 4px;
    font-size: 12px;
    color: rgba(0, 0, 0, 0.45);
  }
  .sync-field-error {
    margin-top: 6px;
    font-size: 12px;
    color: #ff4d4f;
  }

  ::v-deep .sync-input-error .el-input__inner,
  ::v-deep .sync-input-error .el-textarea__inner {
    border-color: #ff4d4f;
    &:focus {
      border-color: #ff4d4f;
    }
  }

  .sync-alert {
    margin-bottom: 20px;
  }
  .sync-alert-detail {
    font-size: 12px;
    line-height: 20px;
    color: rgba(0, 0, 0, 0.65);
  }
  .sync-alert-detail span {
    word-break: break-all;
    white-space: pre-wrap;
  }
  .sync-retry {
    margin-left: 8px;
    padding: 0;
    font-size: 12px;
    color: #1677ff;
  }

  .sync-token-echo {
    display: flex;
    align-items: center;
    margin-bottom: 20px;
    padding: 12px 16px;
    background: #fafafa;
    border: 1px solid #f0f0f0;
    border-radius: 8px;
  }
  .sync-token-echo-label {
    flex: none;
    margin-right: 16px;
    font-size: 12px;
    color: rgba(0, 0, 0, 0.45);
  }
  .sync-token-echo-value {
    font-size: 12px;
    color: rgba(0, 0, 0, 0.65);
    font-family: Menlo, Consolas, monospace;
    word-break: break-all;
  }

  .sync-result {
    margin-top: 4px;
  }
  .sync-result-title {
    margin-bottom: 8px;
    font-size: 14px;
    color: rgba(0, 0, 0, 0.88);
  }
  .sync-result-body {
    margin: 0;
    padding: 16px;
    max-height: 220px;
    overflow: auto;
    background: #fafafa;
    border: 1px solid #f0f0f0;
    border-radius: 8px;
    font-family: Menlo, Consolas, monospace;
    font-size: 12px;
    line-height: 20px;
    color: rgba(0, 0, 0, 0.88);
    white-space: pre-wrap;
    word-break: break-all;
  }

  .sync-footer {
    text-align: right;
  }
}
</style>
