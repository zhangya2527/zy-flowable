<template>
  <div class="app-container">
    <el-card class="box-card" >
      <div slot="header" class="clearfix">
        <span class="el-icon-document">发起任务</span>
        <el-button style="float: right;" size="mini" type="danger" @click="goBack">关闭</el-button>
      </div>
      <!-- 通用头部信息：发起公司 / 发起部门 / 发起人 / 发起日期 -->
      <!-- 通用头部信息：宽度与下方表单区（span=16 offset=4）保持一致 -->
      <el-row>
        <el-col :span="16" :offset="4">
          <flow-form-header
            :deploy-id="deployId"
            :editable-subject="true"
            :subject.sync="processSubject"
          />
        </el-col>
      </el-row>
      <el-tabs  tab-position="top" v-model="activeName"  @tab-click="handleClick">
        <!--表单信息-->
        <el-tab-pane label="表单信息" name="1">
          <!--初始化流程加载表单信息-->
          <el-col :span="16" :offset="4">
            <el-alert
              v-if="!formAvailable"
              type="info"
              :closable="false"
              show-icon
              title="该流程尚未配置业务表单，暂时无法提交；请联系管理员为流程挂载主表单后再发起。"
              style="margin-bottom: 12px;"
            />
            <v-form-render v-else :form-data="formRenderData" ref="vFormRef" @formChange="handleFormChange"/>
            <div style="margin-left:15%;margin-bottom: 20px;font-size: 14px;">
              <el-button type="primary" :disabled="!formAvailable" @click="submitForm">提 交</el-button>
              <el-button type="primary" :disabled="!formAvailable" @click="resetForm">重 置</el-button>
            </div>
          </el-col>
        </el-tab-pane>
        <!--流程图-->
        <el-tab-pane label="流程图" name="2">
          <div class="flow-view">
            <div class="flow-view-head">
              <el-radio-group v-model="flowViewMode" size="mini" @change="handleFlowViewChange">
                <el-radio-button label="path">审批路径</el-radio-button>
                <el-radio-button label="diagram">原流程图</el-radio-button>
              </el-radio-group>
              <span class="flow-view-tip">只读预览：展示节点顺序、办理人与分支条件</span>
            </div>
            <flow-path-preview v-if="flowViewMode === 'path'" :xml="flowXml" :values="formValues"/>
            <bpmn-viewer v-else :flowData="flowData"/>
          </div>
        </el-tab-pane>
      </el-tabs>
      <!--选择流程接收人-->
      <el-dialog :title="taskTitle" :visible.sync="taskOpen" width="65%" append-to-body>
        <flow-user v-if="checkSendUser" :checkType="checkType"  @handleUserSelect="handleUserSelect"/>
        <flow-role v-if="checkSendRole" @handleRoleSelect="handleRoleSelect"/>
        <span slot="footer" class="dialog-footer">
          <el-button @click="taskOpen = false">取 消</el-button>
          <el-button type="primary" @click="submitTask">提 交</el-button>
        </span>
      </el-dialog>
    </el-card>
  </div>
</template>

<script>
import {definitionStart, flowXmlAndNode, readXml} from "@/api/flowable/definition";
import BpmnViewer from '@/components/Process/viewer';
import FlowPathPreview from '@/views/flowable/definition/components/FlowPathPreview';
import {flowFormData} from "@/api/flowable/process";
import {getNextFlowNodeByStart} from "@/api/flowable/todo";
import FlowUser from '@/components/flow/User'
import FlowRole from '@/components/flow/Role'
import FlowFormHeader from '@/views/flowable/components/FlowFormHeader'
import { PROCESS_SUBJECT_KEY } from '@/utils/flowParam'

export default {
  name: "Record",
  components: {
    BpmnViewer,
    FlowPathPreview,
    FlowUser,
    FlowRole,
    FlowFormHeader,
  },
  props: {},
  data() {
    return {
      // 模型xml数据
      flowData: {},
      activeName: '1', // 切换tab标签
      // 查询参数
      queryParams: {
        deptId: undefined
      },
      // 遮罩层
      loading: true,
      deployId: "",  // 流程定义编号
      procDefId: "",  // 流程实例编号
      formRenderData: {},
      variables: [], // 流程变量数据
      taskTitle: null,
      taskOpen: false,
      checkSendUser: false, // 是否展示人员选择模块
      checkSendRole: false,// 是否展示角色选择模块
      checkType: '', // 选择类型
      checkValues: null, // 选中任务接收人员数据
      formData: {}, // 填写的表单数据,
      processSubject: '', // 流程主题，提交后作为流程实例名称保存
      multiInstanceVars: '', // 会签节点
      formJson: {}, // 表单json
      formAvailable: true, // 流程是否已配置业务表单
      // 流程图预览：XML、当前表单取值、展示模式
      flowXml: '',
      formValues: {},
      flowViewMode: 'path',
      formRefreshTimer: null
    };
  },
  created() {
    this.deployId = this.$route.query && this.$route.query.deployId;
    // 初始化表单
    this.procDefId  = this.$route.query && this.$route.query.procDefId;
    // this.getNextFlowNodeByStart(this.deployId);
    this.getFlowFormData(this.deployId);
    this.loadFlowXml();
  },
  beforeDestroy() {
    if (this.formRefreshTimer) {
      clearTimeout(this.formRefreshTimer);
    }
  },
  methods: {
    handleClick(tab, event) {
      if (tab.name === '2'){
        // 切到流程图时用最新表单值刷新走向高亮
        this.refreshFormValues();
        if (this.flowViewMode === 'diagram') {
          this.loadFlowData();
        }
      }
    },
    /** 切换到原流程图时重新加载，确保 bpmn-viewer 重新挂载后能拿到数据 */
    handleFlowViewChange(mode) {
      if (mode === 'diagram') {
        this.loadFlowData();
      }
    },
    loadFlowData() {
      if (!this.deployId) {
        return;
      }
      flowXmlAndNode({deployId:this.deployId}).then(res => {
        this.flowData = res.data || {};
      })
    },
    /** 拉取流程 XML，供审批路径只读预览使用 */
    loadFlowXml() {
      if (!this.deployId) {
        return;
      }
      readXml(this.deployId).then(res => {
        this.flowXml = typeof res === 'string' ? res : (res && res.data) || '';
      }).catch(() => {
        this.flowXml = '';
      })
    },
    /** 表单变化后同步预览取值（做防抖，避免每次输入都读取） */
    handleFormChange() {
      if (this.formRefreshTimer) {
        clearTimeout(this.formRefreshTimer);
      }
      this.formRefreshTimer = setTimeout(() => {
        this.formRefreshTimer = null;
        this.refreshFormValues();
      }, 200);
    },
    refreshFormValues() {
      const formRef = this.$refs.vFormRef;
      if (!formRef || typeof formRef.getFormData !== 'function') {
        return;
      }
      formRef.getFormData().then(data => {
        this.formValues = data || {};
      }).catch(() => {});
    },
    /** 流程表单数据 */
    getFlowFormData(deployId) {
      const params = {deployId: deployId}
      flowFormData(params).then(res => {
        // 流程过程中不存在初始化表单 直接读取的流程变量中存储的表单值
        this.$nextTick(() => {
          // 回显数据
          this.$refs.vFormRef.setFormJson(res.data);
          this.formJson = res.data;
          this.formAvailable = true;
        })
      }).catch(err => {
        const message = (err && (err.msg || err.message)) || '';
        // 未配置业务表单时保留页面（可查看头部信息与流程图），仅禁用提交；其他异常仍返回列表
        if (message.indexOf('请先配置流程表单') > -1) {
          this.formAvailable = false;
          return;
        }
        this.goBack();
      })
    },
    /** 返回页面 */
    goBack() {
      // 关闭当前标签页并返回上个页面
      const obj = { path: "/task/process", query: { t: Date.now()} };
      this.$tab.closeOpenPage(obj);
    },
    /** 申请流程表单数据提交 */
    submitForm() {
      if (!this.formAvailable) {
        this.$modal.msgError('该流程未配置业务表单，暂无法提交');
        return;
      }
      this.$refs.vFormRef.getFormData().then(formData => {
        // 流程主题作为保留变量提交，后端写入流程实例名称，不污染业务表单数据
        const submitData = Object.assign({}, formData);
        const subject = String(this.processSubject || '').trim();
        if (subject) {
          submitData[PROCESS_SUBJECT_KEY] = subject;
        }
        // 根据当前任务或者流程设计配置的下一步节点 todo 暂时未涉及到考虑网关、表达式和多节点情况
        getNextFlowNodeByStart({deploymentId: this.deployId, variables: formData}).then(res => {
          const data = res.data;
          if (data) {
            this.formData = submitData;
            if (data.dataType === 'dynamic') {
              if (data.type === 'assignee') { // 指定人员
                this.checkSendUser = true;
                this.checkType = "single";
              } else if (data.type === 'candidateUsers') {  // 候选人员(多个)
                this.checkSendUser = true;
                this.checkType = "multiple";
              } else if (data.type === 'candidateGroups') { // 指定组(所属角色接收任务)
                this.checkSendRole = true;
              } else { // 会签
                // 流程设计指定的 elementVariable 作为会签人员列表
                this.multiInstanceVars = data.vars;
                this.checkSendUser = true;
                this.checkType = "multiple";
              }
              this.taskOpen = true;
              this.taskTitle = "选择任务接收";
            } else {
              if (this.procDefId) {
                const param = {
                  formJson:  this.formJson,
                }
                // 复制对象的属性值给新的对象（含流程主题保留变量）
                Object.assign(param, submitData);
                // 启动流程并将表单数据加入流程变量
                definitionStart(this.procDefId, param).then(res => {
                  this.$modal.msgSuccess(res.msg);
                  this.goBack();
                })
              }
            }
          }
        })
      }).catch(error => {
        // this.$modal.msgError(error)
      })
    },
    /** 重置表单 */
    resetForm() {
      this.processSubject = '';
      if (!this.$refs.vFormRef) {
        return;
      }
      this.$refs.vFormRef.resetForm();
    },
    /** 提交流程 */
    submitTask() {
      if (!this.checkValues && this.checkSendUser){
        this.$modal.msgError("请选择任务接收!");
        return;
      }
      if (!this.checkValues && this.checkSendRole){
        this.$modal.msgError("请选择流程接收角色组!");
        return;
      }
      if (this.formData) {
        const param = {
          formJson:  this.formJson,
        }
        // 复制对象的属性值给新的对象
        Object.assign(param, this.formData);
        if (this.multiInstanceVars) {
          this.$set(param, this.multiInstanceVars, this.checkValues);
        } else {
          this.$set(param, "approval", this.checkValues);
        }
        // 启动流程并将表单数据加入流程变量
        definitionStart(this.procDefId, param).then(res => {
          this.$modal.msgSuccess(res.msg);
          this.goBack();
        })
      }
    },
    // 用户信息选中数据
    handleUserSelect(selection) {
      if (selection) {
        if (selection instanceof Array) {
          const selectVal = selection.map(item => item.userId);
          if (this.multiInstanceVars) {
            this.checkValues = selectVal;
          } else {
            this.checkValues = selectVal.join(',');
          }
        } else {
          this.checkValues = selection.userId;
        }
      }
    },
    // 角色信息选中数据
    handleRoleSelect(selection) {
      if (selection) {
        if (selection instanceof Array) {
          const selectVal = selection.map(item => item.roleId);
          this.checkValues = selectVal.join(',')
        } else {
          this.checkValues = selection;
        }
      }
    },
  }
};
</script>
<style lang="scss" scoped>
.test-form {
  margin: 15px auto;
  width: 800px;
  padding: 15px;
}

.clearfix:before,
.clearfix:after {
  display: table;
  content: "";
}
.clearfix:after {
  clear: both
}

.box-card {
  width: 100%;
  margin-bottom: 20px;
}

.el-tag + .el-tag {
  margin-left: 10px;
}

.my-label {
  background: #E1F3D8;
}

/* 流程图标签页：审批路径 / 原流程图 */
.flow-view {
  padding: 4px 0 12px;
}
.flow-view-head {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  margin-bottom: 10px;
}
.flow-view-tip {
  margin-left: 10px;
  font-size: 12px;
  color: #909399;
}
@media (max-width: 900px) {
  .flow-view-tip {
    flex-basis: 100%;
    margin-top: 6px;
    margin-left: 0;
  }
}
</style>
