<template>
  <el-dialog
    title="流程接口 API 文档与在线测试"
    :visible.sync="visible"
    width="82%"
    top="4vh"
    append-to-body
    :close-on-click-modal="false"
  >
    <div class="api-doc-wrapper">
      <el-row :gutter="14">
        <el-col :span="4">
          <div class="api-side-menu">
            <div class="api-side-title">接口列表</div>
            <div
              v-for="op in operations"
              :key="op.key"
              class="api-side-item"
              :class="{ active: currentKey === op.key }"
              @click="selectOperation(op.key)"
            >
              <i :class="op.icon"></i><span>{{ op.title }}</span>
            </div>
            <div class="api-side-tip">
              所有接口均需先登录系统，并携带当前账号的 Token 调用；下方“在线测试”会自动带上你当前的登录 Token。
            </div>
          </div>
        </el-col>

        <el-col :span="20">
          <el-alert :title="current.desc" type="info" :closable="false" show-icon class="api-desc" />

          <!-- 接口信息 -->
          <div class="api-section">
            <div class="api-section-title">接口信息</div>
            <div class="api-info-grid">
              <div class="api-info-item">
                <span class="api-info-label">请求方法</span>
                <el-tag type="success" size="mini">{{ current.method }}</el-tag>
              </div>
              <div class="api-info-item">
                <span class="api-info-label">接口路径</span>
                <code>{{ current.path }}</code>
                <el-button type="text" icon="el-icon-document-copy" @click="copyText(current.path)">复制</el-button>
              </div>
              <div class="api-info-item">
                <span class="api-info-label">前端调用地址</span>
                <code>{{ browserUrl }}</code>
                <el-button type="text" icon="el-icon-document-copy" @click="copyText(browserUrl)">复制</el-button>
              </div>
              <div class="api-info-item">
                <span class="api-info-label">后端直连地址</span>
                <code>{{ directUrl }}</code>
                <el-button type="text" icon="el-icon-document-copy" @click="copyText(directUrl)">复制</el-button>
              </div>
              <div class="api-info-item">
                <span class="api-info-label">认证方式</span>
                <code>Authorization: Bearer {token}</code>
              </div>
            </div>
          </div>

          <!-- 请求参数 -->
          <div class="api-section">
            <div class="api-section-title">请求参数</div>
            <el-table :data="current.params" border size="mini">
              <el-table-column label="参数名" prop="name" width="130" />
              <el-table-column label="位置" prop="location" width="80" align="center" />
              <el-table-column label="类型" prop="type" width="120" />
              <el-table-column label="必填" width="70" align="center">
                <template slot-scope="scope">
                  <span :class="scope.row.required ? 'required' : ''">{{ scope.row.required ? '是' : '否' }}</span>
                </template>
              </el-table-column>
              <el-table-column label="说明" prop="desc" />
            </el-table>
          </div>

          <!-- 返回结果 -->
          <div class="api-section">
            <div class="api-section-title">返回结果说明</div>
            <el-table :data="current.returnFields" border size="mini">
              <el-table-column label="字段" prop="name" width="130" />
              <el-table-column label="类型" prop="type" width="120" />
              <el-table-column label="说明" prop="desc" />
            </el-table>
            <div class="api-code-label">返回示例</div>
            <pre class="api-code">{{ current.responseExample }}</pre>
          </div>

          <!-- 调用示例 -->
          <div class="api-section">
            <div class="api-section-title">调用示例</div>
            <el-tabs v-model="exampleTab" type="card">
              <el-tab-pane label="cURL" name="curl">
                <pre class="api-code">{{ current.curlExample }}</pre>
                <el-button type="text" icon="el-icon-document-copy" class="copy-example" @click="copyText(current.curlExample)">复制代码</el-button>
              </el-tab-pane>
              <el-tab-pane label="JavaScript" name="js">
                <pre class="api-code">{{ current.jsExample }}</pre>
                <el-button type="text" icon="el-icon-document-copy" class="copy-example" @click="copyText(current.jsExample)">复制代码</el-button>
              </el-tab-pane>
            </el-tabs>
          </div>

          <!-- 在线测试 -->
          <div class="api-section api-test-section">
            <div class="api-section-title">
              在线测试
              <span class="api-section-sub">参数填写后点击“发送请求”，响应结果会显示在下方</span>
            </div>

            <el-form size="small" label-width="100px" class="api-test-form">
              <el-row v-if="currentKey === 'start'">
                <el-col :span="24">
                  <el-form-item label="流程定义ID" required>
                    <el-input v-model="testForm.procDefId" placeholder="形如 flow_leave:1:xxxx（流程定义列表返回数据中的 id 字段）" />
                  </el-form-item>
                </el-col>
                <el-col :span="24">
                  <el-form-item label="流程变量">
                    <el-input type="textarea" :rows="3" v-model="testForm.startVariables" placeholder='JSON 对象，如 {"title":"请假申请","days":3}' />
                  </el-form-item>
                </el-col>
              </el-row>

              <el-row v-else-if="currentKey === 'complete'">
                <el-col :span="12">
                  <el-form-item label="任务ID" required>
                    <el-input v-model="testForm.taskId" placeholder="待办任务中的 taskId" />
                  </el-form-item>
                </el-col>
                <el-col :span="12">
                  <el-form-item label="流程实例ID">
                    <el-input v-model="testForm.instanceId" placeholder="流程实例ID" />
                  </el-form-item>
                </el-col>
                <el-col :span="24">
                  <el-form-item label="审批意见">
                    <el-input v-model="testForm.comment" placeholder="如：同意" />
                  </el-form-item>
                </el-col>
                <el-col :span="24">
                  <el-form-item label="流程变量">
                    <el-input type="textarea" :rows="2" v-model="testForm.approveVariables" placeholder='JSON 对象，如 {"amount":1000}' />
                  </el-form-item>
                </el-col>
              </el-row>

              <el-row v-else-if="currentKey === 'stop'">
                <el-col :span="24">
                  <el-form-item label="流程实例ID" required>
                    <el-input v-model="testForm.instanceId" placeholder="要结束的流程实例ID" />
                  </el-form-item>
                </el-col>
                <el-col :span="24">
                  <el-form-item label="结束原因">
                    <el-input v-model="testForm.comment" placeholder="如：撤销申请" />
                  </el-form-item>
                </el-col>
              </el-row>

              <el-row v-else-if="currentKey === 'assign'">
                <el-col :span="24">
                  <el-form-item label="任务ID" required>
                    <el-input v-model="testForm.taskId" placeholder="要转办的任务ID" />
                  </el-form-item>
                </el-col>
                <el-col :span="24">
                  <el-form-item label="转办给" required>
                    <el-input v-model="testForm.assignee" placeholder="接收人的用户ID" />
                  </el-form-item>
                </el-col>
              </el-row>

              <el-row v-else-if="currentKey === 'addSign'">
                <el-col :span="24">
                  <el-form-item label="环节定义ID" required>
                    <el-input v-model="testForm.defId" placeholder="多实例用户任务的节点定义ID（activityId）" />
                  </el-form-item>
                </el-col>
                <el-col :span="24">
                  <el-form-item label="流程实例ID" required>
                    <el-input v-model="testForm.instanceId" placeholder="流程实例ID（将作为父执行流）" />
                  </el-form-item>
                </el-col>
                <el-col :span="24">
                  <el-form-item label="加签变量">
                    <el-input type="textarea" :rows="2" v-model="testForm.signVariables" placeholder='JSON 对象，如 {"assignee":"1"}' />
                  </el-form-item>
                </el-col>
              </el-row>

              <el-row v-else-if="currentKey === 'inviteSign'">
                <el-col :span="24">
                  <el-form-item label="任务ID" required>
                    <el-input v-model="testForm.taskId" placeholder="当前待办任务ID" />
                  </el-form-item>
                </el-col>
                <el-col :span="24">
                  <el-form-item label="流程实例ID">
                    <el-input v-model="testForm.instanceId" placeholder="流程实例ID" />
                  </el-form-item>
                </el-col>
                <el-col :span="24">
                  <el-form-item label="受邀人ID" required>
                    <el-input v-model="testForm.inviteUserIds" placeholder="多个用户ID用逗号分隔，如 2,3" />
                  </el-form-item>
                </el-col>
                <el-col :span="24">
                  <el-form-item label="加签意见" required>
                    <el-input type="textarea" :rows="2" v-model="testForm.inviteComment" placeholder="邀请说明或加签意见" />
                  </el-form-item>
                </el-col>
              </el-row>
            </el-form>

            <div class="api-test-actions">
              <el-button type="primary" size="small" icon="el-icon-position" :loading="sending" @click="sendRequest">发送请求</el-button>
              <el-button size="small" icon="el-icon-refresh" @click="response = null">清空结果</el-button>
            </div>

            <div v-if="response" class="api-response">
              <div class="api-response-head">
                <el-tag :type="response.ok ? 'success' : 'danger'" size="mini">HTTP {{ response.status }}</el-tag>
                <span class="api-response-time">耗时 {{ response.time }} ms</span>
              </div>
              <pre class="api-code api-response-body">{{ response.body }}</pre>
            </div>
          </div>
        </el-col>
      </el-row>
    </div>

    <div slot="footer" class="dialog-footer">
      <el-button size="small" @click="visible = false">关 闭</el-button>
    </div>
  </el-dialog>
</template>

<script>
import axios from 'axios'
import { getToken } from '@/utils/auth'

// 独立的请求实例：自动携带登录 Token，且不受全局“防重复提交/消息弹窗”干扰，便于原样展示响应
const testHttp = axios.create({
  baseURL: process.env.VUE_APP_BASE_API,
  timeout: 15000
})
testHttp.interceptors.request.use(config => {
  const token = getToken()
  if (token) {
    config.headers['Authorization'] = 'Bearer ' + token
  }
  config.headers['Content-Type'] = 'application/json;charset=utf-8'
  return config
})

export default {
  name: 'ApiDocDialog',
  props: {
    value: {
      type: Boolean,
      default: false
    }
  },
  data() {
    return {
      currentKey: 'start',
      exampleTab: 'curl',
      sending: false,
      response: null,
      testForm: {
        procDefId: '',
        startVariables: '{\n  "title": "请假申请",\n  "days": 3\n}',
        taskId: '',
        instanceId: '',
        comment: '同意',
        approveVariables: '{}',
        assignee: '',
        defId: '',
        signVariables: '{\n  "assignee": "1"\n}',
        inviteUserIds: '',
        inviteComment: ''
      },
      operations: [
        {
          key: 'start',
          title: '流程发起',
          icon: 'el-icon-video-play',
          method: 'POST',
          path: '/flowable/definition/start/{procDefId}',
          desc: '根据流程定义 ID 发起一个新流程实例。请求体中的变量会作为流程变量写入；系统自动写入发起人变量 initiator。',
          params: [
            { name: 'procDefId', location: 'path', type: 'String', required: true, desc: '流程定义ID，形如 flow_leave:1:xxxx，取自 /flowable/definition/list 返回数据的 id 字段' },
            { name: 'variables', location: 'body', type: 'Object(JSON)', required: false, desc: '流程变量 JSON 对象，例如 {"title":"请假申请","days":3}；后端会自动补充 initiator' }
          ],
          returnFields: [
            { name: 'code', type: 'Integer', desc: '业务状态码，200 表示成功' },
            { name: 'msg', type: 'String', desc: '结果描述，成功为“流程启动成功”' }
          ],
          responseExample: '{\n  "code": 200,\n  "msg": "流程启动成功"\n}',
          curlExample: 'curl -X POST \'http://localhost:8080/flowable/definition/start/{procDefId}\' \\\n  -H \'Authorization: Bearer {token}\' \\\n  -H \'Content-Type: application/json\' \\\n  -d \'{"title":"请假申请","days":3}\'',
          jsExample: 'fetch(\'/dev-api/flowable/definition/start/{procDefId}\', {\n  method: \'POST\',\n  headers: {\n    \'Content-Type\': \'application/json\',\n    \'Authorization\': \'Bearer \' + token\n  },\n  body: JSON.stringify({ title: \'请假申请\', days: 3 })\n}).then(res => res.json()).then(console.log)'
        },
        {
          key: 'complete',
          title: '审批任务',
          icon: 'el-icon-edit-outline',
          method: 'POST',
          path: '/flowable/task/complete',
          desc: '办理当前待办任务，任务完成后流程自动流转到下一节点；若任务处于委托状态则先归还再办理。',
          params: [
            { name: 'taskId', location: 'body', type: 'String', required: true, desc: '待办任务ID，取自 /flowable/task/todoList 返回数据的 taskId' },
            { name: 'instanceId', location: 'body', type: 'String', required: false, desc: '流程实例ID，用于记录审批意见' },
            { name: 'comment', location: 'body', type: 'String', required: false, desc: '审批意见，如“同意”' },
            { name: 'variables', location: 'body', type: 'Object(JSON)', required: false, desc: '办理时附加的流程变量，例如 {"amount":1000}' }
          ],
          returnFields: [
            { name: 'code', type: 'Integer', desc: '业务状态码，200 表示成功' },
            { name: 'msg', type: 'String', desc: '结果描述；任务不存在时返回“任务不存在”' }
          ],
          responseExample: '{\n  "code": 200,\n  "msg": "操作成功"\n}',
          curlExample: 'curl -X POST \'http://localhost:8080/flowable/task/complete\' \\\n  -H \'Authorization: Bearer {token}\' \\\n  -H \'Content-Type: application/json\' \\\n  -d \'{"taskId":"25001","instanceId":"20001","comment":"同意","variables":{}}\'',
          jsExample: 'fetch(\'/dev-api/flowable/task/complete\', {\n  method: \'POST\',\n  headers: {\n    \'Content-Type\': \'application/json\',\n    \'Authorization\': \'Bearer \' + token\n  },\n  body: JSON.stringify({\n    taskId: \'25001\',\n    instanceId: \'20001\',\n    comment: \'同意\',\n    variables: {}\n  })\n}).then(res => res.json()).then(console.log)'
        },
        {
          key: 'stop',
          title: '结束流程',
          icon: 'el-icon-circle-close',
          method: 'POST',
          path: '/flowable/task/stopProcess',
          desc: '取消/结束指定流程实例。实现上将当前所有活动执行流跳转到结束节点，流程历史保留为已完成。',
          params: [
            { name: 'instanceId', location: 'body', type: 'String', required: true, desc: '要结束的流程实例ID' },
            { name: 'comment', location: 'body', type: 'String', required: false, desc: '结束原因，如“撤销申请”' }
          ],
          returnFields: [
            { name: 'code', type: 'Integer', desc: '业务状态码，200 表示成功' },
            { name: 'msg', type: 'String', desc: '结果描述；流程未启动或已完成时返回错误提示' }
          ],
          responseExample: '{\n  "code": 200,\n  "msg": "操作成功"\n}',
          curlExample: 'curl -X POST \'http://localhost:8080/flowable/task/stopProcess\' \\\n  -H \'Authorization: Bearer {token}\' \\\n  -H \'Content-Type: application/json\' \\\n  -d \'{"instanceId":"20001","comment":"撤销申请"}\'',
          jsExample: 'fetch(\'/dev-api/flowable/task/stopProcess\', {\n  method: \'POST\',\n  headers: {\n    \'Content-Type\': \'application/json\',\n    \'Authorization\': \'Bearer \' + token\n  },\n  body: JSON.stringify({\n    instanceId: \'20001\',\n    comment: \'撤销申请\'\n  })\n}).then(res => res.json()).then(console.log)'
        },
        {
          key: 'assign',
          title: '转办任务',
          icon: 'el-icon-right',
          method: 'POST',
          path: '/flowable/task/assignTask',
          desc: '将当前任务的办理人直接改为他人，原办理人不再持有该任务。任务节点不变，流程停留在该节点等待新办理人处理。',
          params: [
            { name: 'taskId', location: 'body', type: 'String', required: true, desc: '要转办的任务ID' },
            { name: 'assignee', location: 'body', type: 'String', required: true, desc: '接收人的用户ID，转办后该用户成为任务办理人' }
          ],
          returnFields: [
            { name: 'code', type: 'Integer', desc: '业务状态码，200 表示成功' },
            { name: 'msg', type: 'String', desc: '结果描述，成功为“操作成功”' }
          ],
          responseExample: '{\n  "code": 200,\n  "msg": "操作成功"\n}',
          curlExample: 'curl -X POST \'http://localhost:8080/flowable/task/assignTask\' \\\n  -H \'Authorization: Bearer {token}\' \\\n  -H \'Content-Type: application/json\' \\\n  -d \'{"taskId":"25001","assignee":"2"}\'',
          jsExample: 'fetch(\'/dev-api/flowable/task/assignTask\', {\n  method: \'POST\',\n  headers: {\n    \'Content-Type\': \'application/json\',\n    \'Authorization\': \'Bearer \' + token\n  },\n  body: JSON.stringify({\n    taskId: \'25001\',\n    assignee: \'2\'\n  })\n}).then(res => res.json()).then(console.log)'
        },
        {
          key: 'addSign',
          title: '多实例加签',
          icon: 'el-icon-user-solid',
          method: 'POST',
          path: '/flowable/task/addMultiInstanceExecution',
          desc: '对多实例（会签/或签）节点追加一个办理人，新增一条运行任务，流程继续等待各实例完成。仅适用于多实例用户任务节点。',
          params: [
            { name: 'defId', location: 'body', type: 'String', required: true, desc: '多实例用户任务的节点定义ID（activityId），即 BPMN 中该 userTask 的 id' },
            { name: 'instanceId', location: 'body', type: 'String', required: true, desc: '流程实例ID，内部作为父执行流ID使用' },
            { name: 'variables', location: 'body', type: 'Object(JSON)', required: false, desc: '新实例执行流的局部变量，通常传 {"assignee":"用户ID"} 指定加签办理人' }
          ],
          returnFields: [
            { name: 'code', type: 'Integer', desc: '业务状态码，200 表示成功' },
            { name: 'msg', type: 'String', desc: '结果描述，成功为“加签成功”' }
          ],
          responseExample: '{\n  "code": 200,\n  "msg": "加签成功"\n}',
          curlExample: 'curl -X POST \'http://localhost:8080/flowable/task/addMultiInstanceExecution\' \\\n  -H \'Authorization: Bearer {token}\' \\\n  -H \'Content-Type: application/json\' \\\n  -d \'{"defId":"usertask1","instanceId":"20001","variables":{"assignee":"2"}}\'',
          jsExample: 'fetch(\'/dev-api/flowable/task/addMultiInstanceExecution\', {\n  method: \'POST\',\n  headers: {\n    \'Content-Type\': \'application/json\',\n    \'Authorization\': \'Bearer \' + token\n  },\n  body: JSON.stringify({\n    defId: \'usertask1\',\n    instanceId: \'20001\',\n    variables: { assignee: \'2\' }\n  })\n}).then(res => res.json()).then(console.log)'
        },
        {
          key: 'inviteSign',
          title: '邀请加签',
          icon: 'el-icon-user',
          method: 'POST',
          path: '/flowable/task/addSign',
          desc: '征询意见：邀请若干用户作为当前任务的候选人，受邀人可在自己的待办中打开同一任务填写意见。任务始终保留在原办理人身上，受邀人不能审批/驳回/转办，意见写完后流程仍回到原办理人待办。不会新增流程节点；受邀人已是候选人则自动跳过。',
          params: [
            { name: 'taskId', location: 'body', type: 'String', required: true, desc: '当前待办任务ID' },
            { name: 'instanceId', location: 'body', type: 'String', required: false, desc: '流程实例ID' },
            { name: 'candidateUsers', location: 'body', type: 'Array[String]', required: false, desc: '受邀人用户ID数组，如 ["2","3"]；不传表示仅发表加签意见' },
            { name: 'comment', location: 'body', type: 'String', required: true, desc: '邀请说明或加签意见，会写入流程评论（类型8）' }
          ],
          returnFields: [
            { name: 'code', type: 'Integer', desc: '业务状态码，200 表示成功' },
            { name: 'msg', type: 'String', desc: '结果描述，成功为“加签成功，已邀请 N 人”' }
          ],
          responseExample: `{
  "code": 200,
  "msg": "加签成功，已邀请 2 人"
}`,
          curlExample: `curl -X POST 'http://localhost:8080/flowable/task/addSign' \\
  -H 'Authorization: Bearer {token}' \\
  -H 'Content-Type: application/json' \\
  -d '{"taskId":"25001","instanceId":"20001","candidateUsers":["2","3"],"comment":"请帮忙看看"}'`,
          jsExample: `fetch('/dev-api/flowable/task/addSign', {
  method: 'POST',
  headers: {
    'Content-Type': 'application/json',
    'Authorization': 'Bearer ' + token
  },
  body: JSON.stringify({
    taskId: '25001',
    instanceId: '20001',
    candidateUsers: ['2', '3'],
    comment: '请帮忙看看'
  })
}).then(res => res.json()).then(console.log)`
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
    current() {
      return this.operations.find(item => item.key === this.currentKey) || this.operations[0]
    },
    resolvedPath() {
      return this.current.path.replace('{procDefId}', this.testForm.procDefId || '{procDefId}')
    },
    browserUrl() {
      return process.env.VUE_APP_BASE_API + this.resolvedPath
    },
    directUrl() {
      return 'http://' + window.location.hostname + ':8080' + this.resolvedPath
    }
  },
  methods: {
    selectOperation(key) {
      this.currentKey = key
      this.response = null
    },
    parseJsonObject(text, label) {
      if (!text || !text.trim()) {
        return {}
      }
      try {
        const parsed = JSON.parse(text)
        if (parsed === null || typeof parsed !== 'object' || Array.isArray(parsed)) {
          throw new Error('必须是 JSON 对象')
        }
        return parsed
      } catch (e) {
        throw new Error(label + ' 不是合法的 JSON 对象：' + e.message)
      }
    },
    buildRequest() {
      if (this.currentKey === 'start') {
        if (!this.testForm.procDefId) {
          throw new Error('请填写流程定义ID')
        }
        return {
          url: '/flowable/definition/start/' + this.testForm.procDefId,
          method: 'post',
          data: this.parseJsonObject(this.testForm.startVariables, '流程变量')
        }
      }
      if (this.currentKey === 'complete') {
        if (!this.testForm.taskId) {
          throw new Error('请填写任务ID')
        }
        return {
          url: '/flowable/task/complete',
          method: 'post',
          data: {
            taskId: this.testForm.taskId,
            instanceId: this.testForm.instanceId || undefined,
            comment: this.testForm.comment || undefined,
            variables: this.parseJsonObject(this.testForm.approveVariables, '流程变量')
          }
        }
      }
      if (this.currentKey === 'stop') {
        if (!this.testForm.instanceId) {
          throw new Error('请填写流程实例ID')
        }
        return {
          url: '/flowable/task/stopProcess',
          method: 'post',
          data: {
            instanceId: this.testForm.instanceId,
            comment: this.testForm.comment || undefined
          }
        }
      }
      if (this.currentKey === 'assign') {
        if (!this.testForm.taskId) {
          throw new Error('请填写任务ID')
        }
        if (!this.testForm.assignee) {
          throw new Error('请填写转办接收人的用户ID')
        }
        return {
          url: '/flowable/task/assignTask',
          method: 'post',
          data: {
            taskId: this.testForm.taskId,
            assignee: this.testForm.assignee
          }
        }
      }
      if (this.currentKey === 'inviteSign') {
        if (!this.testForm.taskId) {
          throw new Error('请填写任务ID')
        }
        if (!this.testForm.inviteUserIds) {
          throw new Error('请填写受邀人用户ID')
        }
        if (!this.testForm.inviteComment) {
          throw new Error('请填写加签意见')
        }
        return {
          url: '/flowable/task/addSign',
          method: 'post',
          data: {
            taskId: this.testForm.taskId,
            instanceId: this.testForm.instanceId || undefined,
            candidateUsers: this.testForm.inviteUserIds.split(',').map(s => s.trim()).filter(Boolean),
            comment: this.testForm.inviteComment
          }
        }
      }
      if (!this.testForm.defId) {
        throw new Error('请填写环节定义ID')
      }
      if (!this.testForm.instanceId) {
        throw new Error('请填写流程实例ID')
      }
      return {
        url: '/flowable/task/addMultiInstanceExecution',
        method: 'post',
        data: {
          defId: this.testForm.defId,
          instanceId: this.testForm.instanceId,
          variables: this.parseJsonObject(this.testForm.signVariables, '加签变量')
        }
      }
    },
    sendRequest() {
      let config
      try {
        config = this.buildRequest()
      } catch (e) {
        this.$message.error(e.message)
        return
      }
      this.sending = true
      this.response = null
      const start = new Date().getTime()
      testHttp(config).then(res => {
        this.response = {
          status: 200,
          time: new Date().getTime() - start,
          ok: res.code === 200 || res.code === undefined,
          body: JSON.stringify(res, null, 2)
        }
      }).catch(err => {
        const resp = err.response
        this.response = {
          status: resp ? resp.status : '—',
          time: new Date().getTime() - start,
          ok: false,
          body: resp
            ? JSON.stringify(resp.data, null, 2)
            : JSON.stringify({ error: err.message || '请求失败，请检查后端服务是否已启动' }, null, 2)
        }
      }).finally(() => {
        this.sending = false
      })
    },
    copyText(text) {
      const ta = document.createElement('textarea')
      ta.value = text
      ta.style.position = 'fixed'
      ta.style.opacity = '0'
      document.body.appendChild(ta)
      ta.select()
      try {
        document.execCommand('copy')
        this.$message.success('已复制到剪贴板')
      } catch (e) {
        this.$message.error('复制失败，请手动选择文本')
      }
      document.body.removeChild(ta)
    }
  }
}
</script>

<style scoped>
.api-doc-wrapper {
  padding: 2px;
}
.api-side-menu {
  border: 1px solid #ebeef5;
  border-radius: 4px;
  overflow: hidden;
}
.api-side-title {
  background: #f5f7fa;
  padding: 10px 14px;
  font-size: 13px;
  font-weight: 600;
  color: #303133;
}
.api-side-item {
  padding: 12px 14px;
  font-size: 13px;
  color: #606266;
  cursor: pointer;
  border-top: 1px solid #ebeef5;
}
.api-side-item:hover {
  background: #f5f7fa;
}
.api-side-item.active {
  background: #ecf5ff;
  color: #409eff;
  font-weight: 600;
  border-left: 3px solid #409eff;
  padding-left: 11px;
}
.api-side-item i {
  margin-right: 8px;
}
.api-side-tip {
  padding: 12px 14px;
  font-size: 12px;
  color: #909399;
  background: #fdfdfe;
  border-top: 1px solid #ebeef5;
  line-height: 1.7;
}
.api-desc {
  margin-bottom: 16px;
}
.api-section {
  margin-bottom: 16px;
}
.api-section-title {
  font-size: 14px;
  font-weight: 600;
  color: #303133;
  margin-bottom: 10px;
  padding-left: 8px;
  border-left: 3px solid #409eff;
}
.api-section-sub {
  font-size: 12px;
  font-weight: 400;
  color: #909399;
  margin-left: 10px;
}
.api-info-grid {
  border: 1px solid #ebeef5;
  border-radius: 4px;
}
.api-info-item {
  display: flex;
  align-items: flex-start;
  padding: 8px 12px;
  border-bottom: 1px solid #ebeef5;
  font-size: 12px;
}
.api-info-item:last-child {
  border-bottom: none;
}
.api-info-label {
  width: 100px;
  flex-shrink: 0;
  color: #909399;
}
.api-info-item code {
  color: #303133;
  background: #f5f7fa;
  padding: 2px 6px;
  border-radius: 3px;
  word-break: break-all;
}
.required {
  color: #f56c6c;
}
.api-code-label {
  font-size: 12px;
  color: #909399;
  margin-top: 10px;
}
.api-code {
  background: #f5f7fa;
  border: 1px solid #ebeef5;
  border-radius: 4px;
  padding: 10px 12px;
  margin: 6px 0 0;
  font-size: 12px;
  line-height: 1.6;
  color: #303133;
  white-space: pre-wrap;
  word-break: break-all;
  font-family: Consolas, Monaco, monospace;
}
.copy-example {
  margin-top: 4px;
}
.api-test-form {
  background: #fafafa;
  border: 1px solid #ebeef5;
  border-radius: 4px;
  padding: 14px 14px 0;
}
.api-test-actions {
  margin-top: 12px;
}
.api-response {
  margin-top: 12px;
  border: 1px solid #ebeef5;
  border-radius: 4px;
  overflow: hidden;
}
.api-response-head {
  display: flex;
  align-items: center;
  gap: 10px;
  padding: 8px 12px;
  background: #f5f7fa;
  border-bottom: 1px solid #ebeef5;
}
.api-response-time {
  font-size: 12px;
  color: #909399;
}
.api-response-body {
  border: none;
  border-radius: 0;
  margin: 0;
}
</style>
