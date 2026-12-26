<template>
  <div class="app-container apply-page">
    <!-- 与审批详情页共用同一套外壳：透明 detail-shell + 满宽内容，视觉风格统一 -->
    <el-card class="box-card detail-shell">
      <!-- 通用头部：与审批页同一 approval 布局，发起页主题为可编辑输入 -->
      <el-row>
        <el-col :span="24">
          <flow-form-header
            :deploy-id="deployId"
            :editable-subject="true"
            :subject.sync="processSubject"
            approval-layout
          />
        </el-col>
      </el-row>
      <el-tabs tab-position="top" v-model="activeName" @tab-click="handleClick">
        <!--申请信息-->
        <el-tab-pane label="申请信息" name="1">
          <!--初始化流程加载表单信息-->
          <el-col :span="24">
            <div class="form-section">
              <el-alert
                v-if="!formAvailable"
                class="form-empty-tip"
                type="info"
                :closable="false"
                show-icon
                title="该流程尚未配置业务表单，暂时无法提交；请联系管理员为流程挂载主表单后再发起。"
              />
              <v-form-render v-else :form-data="formRenderData" ref="vFormRef" @formChange="handleFormChange"/>
            </div>
            <!-- 操作区：与审批页 approval-block 同款卡片，按钮位置/样式统一 -->
            <div class="approval-block">
              <div class="approval-block__title">申请操作</div>
              <div class="approval-actions__buttons">
                <el-button type="primary" icon="el-icon-check" :disabled="!formAvailable" @click="submitForm">提 交</el-button>
                <el-button plain icon="el-icon-refresh" :disabled="!formAvailable" @click="resetForm">重 置</el-button>
              </div>
            </div>
          </el-col>
        </el-tab-pane>
        <!--流程图-->
        <el-tab-pane label="流程图" name="2">
          <el-col :span="24">
            <div class="flow-view form-section">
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
          </el-col>
        </el-tab-pane>
      </el-tabs>
      <!--流程起草身份确认（多重身份时弹出）-->
      <flow-start-identity-dialog ref="startIdentityDialog" />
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
import {definitionStart, flowXmlAndNode, readXml, customVariables} from "@/api/flowable/definition";
import BpmnViewer from '@/components/Process/viewer';
import FlowPathPreview from '@/views/flowable/definition/components/FlowPathPreview';
import {flowFormData} from "@/api/flowable/process";
import {getNextFlowNodeByStart} from "@/api/flowable/todo";
import FlowUser from '@/components/flow/User'
import FlowRole from '@/components/flow/Role'
import FlowFormHeader from '@/views/flowable/components/FlowFormHeader'
import FlowStartIdentityDialog from '@/views/flowable/components/FlowStartIdentityDialog'
import { PROCESS_SUBJECT_KEY } from '@/utils/flowParam'
import { confirmFlowStartIdentity, START_IDENTITY_KEY } from '@/utils/flowStartIdentity'

export default {
  name: "Record",
  components: {
    BpmnViewer,
    FlowPathPreview,
    FlowUser,
    FlowRole,
    FlowFormHeader,
    FlowStartIdentityDialog,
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
      backendVars: {}, // 后端自动注入的判断条件变量（如 company），仅用于审批路径预览
      flowViewMode: 'path',
      formRefreshTimer: null,
      submitting: false
    };
  },
  created() {
    this.deployId = this.$route.query && this.$route.query.deployId;
    // 初始化表单
    this.procDefId  = this.$route.query && this.$route.query.procDefId;
    // this.getNextFlowNodeByStart(this.deployId);
    this.getFlowFormData(this.deployId);
    this.loadFlowXml();
    this.loadBackendVars();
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
    /** 拉取后端自定义判断条件变量，供审批路径按真实发起公司等条件高亮 */
    loadBackendVars() {
      customVariables().then(res => {
        this.backendVars = (res && res.data) || {};
        this.formValues = Object.assign({}, this.backendVars, this.formValues);
      }).catch(() => {
        this.backendVars = {};
      });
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
        this.formValues = Object.assign({}, this.backendVars, data || {});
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
    /** 申请流程表单数据提交：先校验并确认起草身份，再二次确认后执行发起 */
    submitForm() {
      if (!this.formAvailable || this.submitting) {
        if (!this.formAvailable) {
          this.$modal.msgError('该流程未配置业务表单，暂无法提交');
        }
        return;
      }
      this.$refs.vFormRef.getFormData().then(formData => {
        // 流程主题作为保留变量提交，后端写入流程实例名称，不污染业务表单数据
        const submitData = Object.assign({}, formData);
        const subject = String(this.processSubject || '').trim();
        if (subject) {
          submitData[PROCESS_SUBJECT_KEY] = subject;
        }
        confirmFlowStartIdentity(this.$refs.startIdentityDialog).then(identity => {
          if (identity && identity.positionId != null) {
            submitData[START_IDENTITY_KEY] = identity.positionId;
          }
          this.$modal.confirm('确认提交本次申请吗？提交后流程将按配置进入后续审批节点，请确认所填信息无误。')
            .then(() => {
              this.doSubmitForm(formData, submitData, identity);
            })
            .catch(() => {});
        }).catch(() => {
          // 取消身份确认：终止发起，不提交任何数据
        });
      }).catch(error => {
        // this.$modal.msgError(error)
      })
    },
    /** 执行申请提交（确认后二次校验状态，避免重复触发） */
    doSubmitForm(formData, submitData, identity) {
      if (this.submitting || !this.procDefId) {
        return;
      }
      this.submitting = true;
      // 按所选起草身份计算后端条件变量，保证下一步预测与实际启动口径一致
      const varsRequest = (identity && identity.positionId != null)
        ? customVariables(identity.positionId)
        : Promise.resolve({ data: this.backendVars });
      varsRequest.then(res => {
        const startVars = (res && res.data) || this.backendVars;
        getNextFlowNodeByStart({deploymentId: this.deployId, variables: Object.assign({}, startVars, formData)}).then(res => {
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
            this.submitting = false;
          } else {
            const param = {
              formJson:  this.formJson,
            }
            // 复制对象的属性值给新的对象（含流程主题保留变量）
            Object.assign(param, submitData);
            // 启动流程并将表单数据加入流程变量
            definitionStart(this.procDefId, param).then(res => {
              this.$modal.msgSuccess(res.msg);
              this.goBack();
            }).catch(() => {
              this.submitting = false;
            })
          }
        } else {
          this.submitting = false;
        }
      }).catch(() => {
        this.submitting = false;
      })
      }).catch(() => {
        this.submitting = false;
      });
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
/* 与审批详情页同一套设计令牌：主色 #1677FF · 边框 #F0F0F0 · 圆角 ≤8 · 间距 8 倍数 */
@mixin section-frame($pad: 16px) {
  padding: $pad;
  border: 1px solid #f0f0f0;
  border-radius: 8px;
  background: #ffffff;
  transition: border-color .2s;

  &:hover {
    border-color: #d9d9d9;
  }
}

.apply-page {
  padding: 24px;
}

/* 外壳：透明 detail-shell，页面由公共头部卡片 + Tab + 内容卡片组成（对齐审批页） */
.box-card.detail-shell {
  max-width: 1200px;
  margin: 0 auto 24px;
  border: none;
  background: transparent;
  box-shadow: none;

  ::v-deep .el-card__body {
    padding: 0;
  }
}

/* 业务表单区：与审批页 form-section 同规格 */
.form-section {
  @include section-frame(24px);

  .form-empty-tip {
    margin-bottom: 0;
  }
}

/* 操作区卡片：与审批页 approval-block 同规格 */
.approval-block {
  @include section-frame(16px);
  margin-top: 24px;
}

.approval-block__title {
  position: relative;
  margin-bottom: 20px;
  padding-left: 12px;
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

.approval-actions__buttons {
  display: flex;
  flex-wrap: wrap;
  gap: 12px;
}

/* 流程图标签页：审批路径 / 原流程图（容器已套 form-section，内部只留头行间距） */
.flow-view {
  padding: 0;
}
.flow-view-head {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  margin-bottom: 16px;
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
