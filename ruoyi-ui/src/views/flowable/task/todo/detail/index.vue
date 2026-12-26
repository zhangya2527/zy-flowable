<template>
  <div class="app-container approval-page">
    <el-card class="box-card approval-card detail-shell">
      <!-- 通用头部信息：按原型审批头部布局，左侧展示当前流程中文名称 -->
      <el-row>
        <el-col :span="24">
          <flow-form-header
            :key="formHeaderKey"
            :proc-ins-id="taskForm.procInsId"
            :deploy-id="taskForm.deployId"
            :start-user="startUser"
            :subject="procInstName"
            :node-name="taskName || ''"
            approval-layout
          />
        </el-col>
      </el-row>
      <!-- 审批结果反馈：独立审批窗口中保留提示，不立即关闭 -->
      <el-row v-if="approvalFeedback">
        <el-col :span="24">
          <el-alert
            class="approval-feedback"
            :title="approvalFeedback"
            type="success"
            show-icon
            :closable="false"
          />
        </el-col>
      </el-row>
      <!-- 中止流程状态反馈：明确告知流程已中止、后续步骤不再执行 -->
      <el-row v-if="processAborted">
        <el-col :span="24">
          <el-alert
            class="approval-feedback"
            :title="abortFeedback || '流程已中止，后续步骤不再执行'"
            type="error"
            show-icon
            :closable="false"
          />
        </el-col>
      </el-row>
      <el-tabs tab-position="top" v-model="activeName" @tab-click="handleClick">
        <!--审批信息-->
        <el-tab-pane label="审批信息" name="1">
          <el-col :span="24">
            <!-- 业务表单区：统一浅色边框容器，仅包表单，不包审批意见/操作/参考区与弹窗 -->
            <div class="form-section">
              <el-alert
                v-if="!hasFormJson"
                class="form-empty-tip"
                type="info"
                :closable="false"
                show-icon
                title="该流程未配置业务表单，暂无表单内容可展示；审批操作与流转记录不受影响。"
              />
              <v-form-render v-if="hasFormJson" :key="formRenderKey" ref="vFormRef"/>
            </div>
            <!-- 通用审批意见模块：编辑填写 / 任务已处理时只读展示；驳回后填写申请与知会节点不展示 -->
            <div v-if="!isApplyNode && !isNotifyNode" class="approval-block">
              <div class="approval-block__title">审批意见</div>
              <div class="approval-opinion-wrapper">
                <approval-opinion
                  ref="approvalOpinionRef"
                  v-model="approvalOpinion"
                  :readonly="!taskAvailable || !canApprove"
                />
              </div>
            </div>
            <!-- 审批操作入口：知会节点仅保留「知会」「打印界面」；驳回后的填写界面仅保留「重新提交」「中止流程」「打印界面」 -->
            <div class="approval-block approval-actions">
              <div class="approval-block__title">审批操作</div>
              <div class="approval-actions__buttons">
                <template v-if="isNotifyNode">
                  <el-button type="primary" icon="el-icon-message" :disabled="!taskAvailable || !canApprove" :loading="notifying" @click="handleNotify">知 会</el-button>
                  <el-button plain icon="el-icon-printer" @click="handlePrint">打印界面</el-button>
                </template>
                <template v-else>
                  <el-button type="primary" icon="el-icon-check" :disabled="!taskAvailable || !canApprove" @click="handleComplete">{{ isApplyNode ? '重新提交' : '审 批' }}</el-button>
                  <el-button v-if="!isApplyNode" type="danger" plain icon="el-icon-close" :disabled="!taskAvailable || !canApprove" @click="handleReject">驳 回</el-button>
                  <el-button v-if="!isApplyNode" type="warning" plain icon="el-icon-back" :disabled="!taskAvailable || !canApprove" @click="handleReturn">退 回</el-button>
                  <el-button v-if="!isApplyNode" plain icon="el-icon-plus" :disabled="!taskAvailable" @click="handleAddSign">{{ canApprove ? '加 签' : '发表意见' }}</el-button>
                  <el-button v-if="!isApplyNode" plain icon="el-icon-sort" :disabled="!taskAvailable || !canApprove" @click="handleAssign">转 办</el-button>
                  <el-button
                    v-if="showAbortButton"
                    type="danger"
                    plain
                    icon="el-icon-circle-close"
                    :loading="aborting"
                    @click="handleAbortProcess"
                  >中止流程</el-button>
                  <el-button plain icon="el-icon-printer" @click="handlePrint">打印界面</el-button>
                </template>
              </div>
              <div v-if="!taskAvailable" class="approval-actions__tip">当前任务已处理或挂起，操作已禁用</div>
              <div v-else-if="!canApprove" class="approval-actions__tip">您是被邀请人，只能发表意见；流程仍由原办理人处理</div>
              <div v-else-if="isNotifyNode" class="approval-actions__tip">当前为知会节点，确认「已知会」后流程将继续流转，无需填写审批意见</div>
              <div v-else-if="isProxy" class="approval-actions__tip approval-actions__tip--proxy">您正在代 {{ proxyFromName || '授权人' }} 办理本任务，拥有与审批人一致的操作权限（审批 / 加签 / 转办 / 驳回 / 退回）</div>
              <div v-else-if="statusTip" class="approval-actions__tip">{{ statusTip }}</div>
            </div>

            <!-- 底部统一参考区：文件 + 审批历史记录，与四个列表预览页共用同一组件 -->
            <flow-reference-panel
              :variables="formVariables"
              :form-json="formJson"
              :records="flowRecordList"
              :loading="historyLoading"
              :show-files="false"
              :show-head="false"
              @view-full="activeName = '2'"
            />
          </el-col>
        </el-tab-pane>

        <!--流程流转记录-->
        <el-tab-pane label="流转记录" name="2">
          <!--flowRecordList-->
          <el-col :span="24">
            <div class="block">
              <el-timeline>
                <el-timeline-item
                  v-for="(item,index ) in flowRecordList"
                  :key="index"
                  :icon="setIcon(item.finishTime)"
                  :color="setColor(item.finishTime)"
                >
                  <p style="font-weight: 700">{{ item.taskName }}</p>
                  <el-card class="flow-record-card" :body-style="{ padding: '16px' }">
                    <el-descriptions class="margin-top" :column="1" size="small" border>
                      <el-descriptions-item v-if="item.assigneeName" label-class-name="my-label">
                        <template slot="label"><i class="el-icon-user"></i>办理人</template>
                        {{ item.assigneeName }}
                        <el-tag type="info" size="mini">{{ item.deptName }}</el-tag>
                      </el-descriptions-item>
                      <el-descriptions-item v-if="item.candidate" label-class-name="my-label">
                        <template slot="label"><i class="el-icon-user"></i>候选办理</template>
                        {{ item.candidate }}
                      </el-descriptions-item>
                      <el-descriptions-item label-class-name="my-label">
                        <template slot="label"><i class="el-icon-date"></i>接收时间</template>
                        {{ item.createTime }}
                      </el-descriptions-item>
                      <el-descriptions-item v-if="item.finishTime" label-class-name="my-label">
                        <template slot="label"><i class="el-icon-date"></i>处理时间</template>
                        {{ item.finishTime }}
                      </el-descriptions-item>
                      <el-descriptions-item v-if="item.duration" label-class-name="my-label">
                        <template slot="label"><i class="el-icon-time"></i>耗时</template>
                        {{ item.duration }}
                      </el-descriptions-item>
                      <el-descriptions-item v-if="item.comment" label-class-name="my-label">
                        <template slot="label"><i class="el-icon-tickets"></i>处理意见</template>
                        {{ item.comment.comment }}
                      </el-descriptions-item>
                    </el-descriptions>
                  </el-card>
                </el-timeline-item>
              </el-timeline>
            </div>
          </el-col>
        </el-tab-pane>
        <!--流程图-->
        <el-tab-pane label="流程图" name="3">
          <bpmn-viewer :flowData="flowData" :procInsId="taskForm.procInsId"/>
        </el-tab-pane>
      </el-tabs>
      <!--审批任务-->
      <el-dialog :title="completeTitle" :visible.sync="completeOpen" :width="completeDialogWidth" append-to-body>
        <!-- 驳回后重新提交：补充明确说明，避免无选人控件时出现空白确认框 -->
        <div v-if="isApplyNode" class="resubmit-confirm">
          <i class="el-icon-info"></i>
          <span>确认重新提交本次申请吗？提交后流程将回到部门负责人审批节点，原申请单号保持不变。</span>
        </div>
        <el-form ref="completeFormRef" :model="taskForm">
          <el-form-item prop="targetKey">
            <flow-user v-if="checkSendUser" :checkType="checkType" @handleUserSelect="handleUserSelect"></flow-user>
            <flow-role v-if="checkSendRole" @handleRoleSelect="handleRoleSelect"></flow-role>
          </el-form-item>
          <!-- 审批意见统一在表单信息区的通用审批意见模块中填写，此处不重复实现 -->
        </el-form>
        <span slot="footer" class="dialog-footer">
          <el-button @click="completeOpen = false">取 消</el-button>
          <el-button type="primary" @click="taskComplete">确 定</el-button>
        </span>
      </el-dialog>
      <!--退回流程-->
      <el-dialog :title="returnTitle" :visible.sync="returnOpen" width="40%" append-to-body>
        <el-form ref="taskForm" :model="taskForm" label-width="80px">
          <el-form-item label="退回节点" prop="targetKey">
            <el-radio-group v-model="taskForm.targetKey">
              <el-radio-button
                v-for="item in returnTaskList"
                :key="item.id"
                :label="item.id"
              >{{ item.name }}
              </el-radio-button>
            </el-radio-group>
          </el-form-item>
          <el-form-item label="退回意见" prop="comment"
                        :rules="[{ required: true, message: '请输入意见', trigger: 'blur' }]">
            <el-input style="width: 50%" type="textarea" v-model="taskForm.comment" placeholder="请输入意见"/>
          </el-form-item>
        </el-form>
        <span slot="footer" class="dialog-footer">
              <el-button @click="returnOpen = false">取 消</el-button>
              <el-button type="primary" @click="taskReturn">确 定</el-button>
          </span>
      </el-dialog>
      <!--驳回流程-->
      <el-dialog :title="rejectTitle" :visible.sync="rejectOpen" width="40%" append-to-body>
        <el-form ref="rejectForm" :model="rejectFormData" label-width="80px">
          <el-form-item label="驳回原因" prop="reason"
                        :rules="[{ required: true, message: '请输入驳回原因', trigger: 'blur' }]">
            <el-input style="width: 90%" type="textarea" :rows="3" v-model="rejectFormData.reason" placeholder="请输入驳回原因"/>
          </el-form-item>
        </el-form>
        <span slot="footer" class="dialog-footer">
            <el-button @click="rejectOpen = false">取 消</el-button>
            <el-button type="danger" @click="taskReject">确 定</el-button>
          </span>
      </el-dialog>

      <!--加签邀请 / 发表意见-->
      <el-dialog :title="canApprove ? '加签邀请' : '发表意见'" :visible.sync="addSignOpen" width="60%" append-to-body>
        <el-alert
          :title="canApprove
            ? '被邀请人可打开同一任务填写意见；任务始终保留在原办理人待办中，不会被替代。'
            : '您是被邀请人，提交的意见仅供原办理人参考；流程仍由原办理人继续处理。'"
          type="info" :closable="false" show-icon style="margin-bottom:12px" />
        <el-form ref="addSignFormRef" :model="addSignForm" label-width="90px">
          <el-form-item v-if="canApprove" label="加签人员">
            <flow-user check-type="multiple" @handleUserSelect="handleAddSignUserSelect" />
            <div class="addsign-selected" v-if="addSignUserNames.length">
              已选择：
              <el-tag v-for="name in addSignUserNames" :key="name" type="success" size="mini" class="addsign-tag">{{ name }}</el-tag>
            </div>
            <div class="addsign-tip">不选择人员时仅发表加签意见；受邀人也可通过此入口补充意见。</div>
          </el-form-item>
          <el-form-item label="加签意见" prop="comment"
                        :rules="[{ required: true, message: '请输入加签意见', trigger: 'blur' }]">
            <el-input type="textarea" :rows="3" v-model="addSignForm.comment" placeholder="请输入邀请说明或加签意见"/>
          </el-form-item>
        </el-form>
        <div class="addsign-list" v-if="addSignRecords.length > 0">
          <div class="addsign-item" v-for="(item, index) in addSignRecords" :key="index">
            <span class="addsign-meta">{{ item.createTime }}　{{ item.userName }}</span>
            <div class="addsign-content">{{ item.content }}</div>
          </div>
        </div>
        <div v-else class="addsign-empty">暂无加签记录</div>
        <span slot="footer" class="dialog-footer">
          <el-button @click="addSignOpen = false">关 闭</el-button>
          <el-button type="primary" :loading="addSignSaving" @click="submitAddSign">
            {{ canApprove && addSignUserIds.length > 0 ? '确认加签' : '发表意见' }}
          </el-button>
        </span>
      </el-dialog>

      <!--转办任务-->
      <el-dialog title="转办任务" :visible.sync="assignOpen" width="60%" append-to-body>
        <el-alert title="选择接收人后，当前任务将转由该用户办理，你将不再持有此待办。" type="warning" :closable="false" show-icon style="margin-bottom:12px" />
        <flow-user check-type="single" @handleUserSelect="handleAssignUserSelect" />
        <div class="assign-selected" v-if="assignUserName">
          已选择：<el-tag type="success">{{ assignUserName }}（{{ assignUserId }}）</el-tag>
        </div>
        <span slot="footer" class="dialog-footer">
          <el-button @click="assignOpen = false">取 消</el-button>
          <el-button type="warning" :loading="assigning" @click="submitAssign">确 定转办</el-button>
        </span>
      </el-dialog>
    </el-card>
  </div>
</template>

<script>
import {flowRecord} from "@/api/flowable/finished";
import FlowUser from '@/components/flow/User'
import FlowRole from '@/components/flow/Role'
import {flowXmlAndNode} from "@/api/flowable/definition";
import {
  complete,
  rejectTask,
  returnList,
  returnTask,
  getNextFlowNode,
  delegate,
  flowTaskForm,
  assignTask,
  addSign,
  addSignList,
  taskStatus,
  abortProcess
} from "@/api/flowable/todo";
import BpmnViewer from '@/components/Process/viewer';
import ApprovalOpinion from '@/components/flow/ApprovalOpinion';
import FlowReferencePanel from '@/components/flow/FlowReferencePanel';
import FlowFormHeader from '@/views/flowable/components/FlowFormHeader';
import { normalizeFormJson } from '@/utils/flowForm';
import { parseTime } from '@/utils/ruoyi';
import "@riophae/vue-treeselect/dist/vue-treeselect.css";

export default {
  name: "Record",
  components: {
    BpmnViewer,
    FlowUser,
    FlowRole,
    ApprovalOpinion,
    FlowReferencePanel,
    FlowFormHeader
  },
  props: {},
  data() {
    return {
      eventName: "click",
      // 流程数据
      flowData: {},
      activeName: '1',
      // 遮罩层
      loading: true,
      historyLoading: false, // 审批历史参考表格加载状态
      approvalFeedback: '', // 审批操作结果反馈（独立窗口中保留显示）
      statusTip: '', // 任务状态接口异常时的提示（不阻断审批操作）
      flowRecordList: [], // 流程流转数据
      hasFormJson: false, // 流程变量中是否存在可渲染的表单 JSON
      formRenderKey: 0, // 表单渲染组件唯一 key：强制重建，避免旧 widgetList 残留追加
      formRequestSeq: 0, // 表单请求序号：忽略过期响应，避免重复渲染
      flowLoading: false, // 流程图数据加载防重复
      rules: {}, // 表单校验
      taskForm: {
        returnTaskShow: false, // 是否展示回退表单
        delegateTaskShow: false, // 是否展示回退表单
        defaultTaskShow: true, // 默认处理
        comment: "", // 意见内容
        procInsId: "", // 流程实例编号
        instanceId: "", // 流程实例编号
        deployId: "",  // 流程定义编号
        taskId: "",// 流程任务编号
        procDefId: "",  // 流程编号
        targetKey: "",
        variables: {},
      },
      returnTaskList: [],  // 回退列表数据
      completeTitle: null,
      completeOpen: false,
      returnTitle: null,
      returnOpen: false,
      rejectOpen: false,
      rejectTitle: null,
      checkSendUser: false, // 是否展示人员选择模块
      checkSendRole: false,// 是否展示角色选择模块
      checkType: 'single', // 选择类型
      taskName: null, // 任务节点
      procInstName: '', // 流程主题：列表跳转时带入，公共头部统一展示
      startUser: null, // 发起人信息,
      multiInstanceVars: '', // 会签节点
      formJson: {},
      formVariables: {}, // 流程变量：底部统一文件区数据来源
      // 当前任务是否可操作（未处理、未挂起）
      taskAvailable: true,
      // 当前登录人是否为任务办理人：被加签邀请人只能发表意见，不能审批
      canApprove: true,
      // 是否为代办授权代理人（代理人拥有与审批人一致的操作权限）
      isProxy: false,
      proxyFromName: '',
      // 是否为发起/填写申请节点（驳回后重新填写）：隐藏审批意见模块，主按钮显示「重新提交」
      isApplyNode: false,
      // 是否为流程节点配置中的「知会节点」：审批操作区仅保留「知会」与「打印界面」
      isNotifyNode: false,
      notifying: false,
      // 流程运行/中止状态：中止流程按钮仅在驳回起始节点且流程运行中显示，中止后隐藏
      processRunning: true,
      processAborted: false,
      aborting: false,
      abortFeedback: '',
      formHeaderKey: 0,
      // 通用审批意见（编辑/只读共用一份数据）
      approvalOpinion: {
        conclusion: 'approve',
        comment: '',
        approver: '',
        approvalTime: ''
      },
      // 驳回
      rejectFormData: { reason: '' },
      // 加签邀请
      addSignOpen: false,
      addSignForm: { comment: '' },
      addSignUserIds: [],
      addSignUserNames: [],
      addSignRecords: [],
      addSignSaving: false,
      // 转办
      assignOpen: false,
      assignUserId: '',
      assignUserName: '',
      assigning: false
    };
  },
  computed: {
    /** 由流程主题链接打开的独立审批窗口 */
    isStandalone() {
      return !!(this.$route.query && this.$route.query.standalone === '1')
    },
    /** 中止流程按钮：仅流程被驳回到起始节点且仍在运行时显示；未运行或已中止不显示 */
    showAbortButton() {
      return this.isApplyNode && this.taskAvailable && this.processRunning && !this.processAborted;
    },
    /** 重新提交确认框无需大尺寸表单区时收窄宽度，其他审批弹窗保持原样 */
    completeDialogWidth() {
      return this.isApplyNode && !this.checkSendUser && !this.checkSendRole ? '460px' : '60%';
    }
  },
  created() {
    // 审批人/审批时间复用系统当前登录用户信息
    this.approvalOpinion.approver = this.$store.getters.nickName || this.$store.getters.name || '';
    this.approvalOpinion.approvalTime = parseTime(new Date());
    if (this.$route.query) {
      this.taskName = this.$route.query.taskName;
      this.procInstName = this.$route.query.procInstName || '';
      this.startUser = this.$route.query.startUser;
      this.taskForm.deployId = this.$route.query.deployId;
      this.taskForm.taskId = this.$route.query.taskId;
      this.taskForm.procInsId = this.$route.query.procInsId;
      this.taskForm.executionId = this.$route.query.executionId;
      this.taskForm.instanceId = this.$route.query.procInsId;
      // 流程任务获取变量信息
      if (this.taskForm.taskId) {
        this.getFlowTaskForm(this.taskForm.taskId);
        this.loadTaskStatus();
      }
      this.getFlowRecordList(this.taskForm.procInsId, this.taskForm.deployId);
    }
  },
  methods: {
    handleClick(tab, event) {
      if (!tab || tab.name !== '3' || this.flowLoading) {
        return;
      }
      this.flowLoading = true;
      flowXmlAndNode({procInsId: this.taskForm.procInsId, deployId: this.taskForm.deployId}).then(res => {
        this.flowData = res.data || {};
      }).catch(() => {
        this.flowData = {};
      }).finally(() => {
        this.flowLoading = false;
      });
    },
    setIcon(val) {
      if (val) {
        return "el-icon-check";
      } else {
        return "el-icon-time";
      }
    },
    setColor(val) {
      if (val) {
        return "#52C41A";
      } else {
        return "#D9D9D9";
      }
    },
    // 用户信息选中数据
    handleUserSelect(selection) {
      if (selection) {
        if (selection instanceof Array) {
          const selectVal = selection.map(item => item.userId.toString());
          if (this.multiInstanceVars) {
            this.$set(this.taskForm.variables, this.multiInstanceVars,  selectVal);
          } else {
            this.$set(this.taskForm.variables, "approval", selectVal.join(','));
          }
        } else {
          this.$set(this.taskForm.variables, "approval", selection.userId.toString());
        }
      }
    },
    // 角色信息选中数据
    handleRoleSelect(selection, roleName) {
      if (selection) {
        if (selection instanceof Array) {
          const selectVal = selection.map(item => item.roleId.toString());
          this.$set(this.taskForm.variables, "approval", selectVal.join(','));
        } else {
          this.$set(this.taskForm.variables, "approval", selection);
        }
      }
    },
    /** 流程流转记录 */
    getFlowRecordList(procInsId, deployId) {
      const that = this
      const params = {procInsId: procInsId, deployId: deployId}
      this.historyLoading = true;
      flowRecord(params).then(res => {
        that.flowRecordList = res.data.flowList;
        that.applyReadonlyOpinion();
        that.historyLoading = false;
      }).catch(res => {
        that.historyLoading = false;
        this.goBack();
      })
    },
    /** 流程节点表单 */
    getFlowTaskForm(taskId) {
      if (!taskId) {
        return;
      }
      // 每次请求递增序号，切换任务或重复点击时只接受最后一次响应，避免状态累加
      const seq = ++this.formRequestSeq;
      flowTaskForm({ taskId: taskId }).then(res => {
        if (seq !== this.formRequestSeq) {
          return;
        }
        const variables = (res && res.data) ? res.data : {};
        // 提交回写使用原始表单 JSON，渲染使用规范化副本，避免修改流程业务数据
        const rawFormJson = variables.formJson;
        const renderJson = normalizeFormJson(rawFormJson);
        this.hasFormJson = !!(renderJson && renderJson.formConfig && Array.isArray(renderJson.widgetList) && renderJson.widgetList.length);
        this.formJson = rawFormJson || null;
        this.formVariables = variables;
        // 重建渲染组件，确保复用实例时旧 widgetList 不会残留造成重复渲染
        this.formRenderKey += 1;
        if (!this.hasFormJson) {
          return;
        }
        this.$nextTick(() => {
          const render = this.$refs.vFormRef;
          if (!render || seq !== this.formRequestSeq) {
            return;
          }
          render.setFormJson(renderJson);
          this.$nextTick(() => {
            if (seq !== this.formRequestSeq || !this.$refs.vFormRef) {
              return;
            }
            this.$refs.vFormRef.setFormData(variables);
          });
        });
      }).catch(() => {
        if (seq === this.formRequestSeq) {
          this.hasFormJson = false;
          this.formJson = null;
        }
      });
    },
    /** 委派任务 */
    handleDelegate() {
      this.taskForm.delegateTaskShow = true;
      this.taskForm.defaultTaskShow = false;
    },
    /** 返回页面：独立审批窗口直接关闭，普通标签页沿用原有返回逻辑 */
    goBack() {
      if (this.isStandalone) {
        const from = this.$route.query && this.$route.query.from;
        window.close();
        // 浏览器阻止关闭时退回来源列表
        setTimeout(() => {
          this.$router.push({ path: from || '/flowable/task/todo', query: { t: Date.now() } });
        }, 300);
        return;
      }
      const obj = { path: "/task/todo", query: { t: Date.now()} };
      this.$tab.closeOpenPage(obj);
    },
    /**
     * 审批操作完成后的统一反馈：
     * - 独立窗口保留在当前页显示结果，并刷新审批状态与历史记录
     * - 普通标签页沿用原来的提示后返回列表行为
     */
    finishWithFeedback(message) {
      this.$modal.msgSuccess(message);
      this.refreshApprovalInfo();
      if (this.isStandalone) {
        this.approvalFeedback = message + '，可点击右上角「关闭」退出审批窗口';
        return;
      }
      this.goBack();
    },
    /** 加载任务状态，控制操作按钮是否可用 */
    loadTaskStatus() {
      if (!this.taskForm.taskId) {
        return;
      }
      taskStatus(this.taskForm.taskId).then(res => {
        this.taskAvailable = !!(res.data && res.data.available);
        this.canApprove = !!(res.data && res.data.canApprove);
        this.isProxy = !!(res.data && res.data.isProxy);
        this.proxyFromName = (res.data && res.data.proxyFromName) || '';
        this.isApplyNode = !!(res.data && res.data.isApplyNode);
        this.isNotifyNode = !!(res.data && res.data.isNotifyNode);
        this.processAborted = !!(res.data && res.data.aborted);
        this.processRunning = res.data ? (res.data.processRunning !== false) : this.processRunning;
        if (this.processAborted) {
          this.abortFeedback = '流程已中止，后续步骤不再执行';
          this.formHeaderKey += 1;
        }
        if (!this.taskAvailable || !this.canApprove) {
          this.applyReadonlyOpinion();
        }
      }).catch(() => {
        // 状态查询失败不直接禁用操作：列表进入的本身就是待办任务，
        // 保留入口并在提交时由后端做最终校验，避免误判导致按钮不可用。
        this.taskAvailable = true;
        this.canApprove = true;
        this.statusTip = '任务状态查询暂不可用，可继续操作；提交时以服务端校验为准';
      });
    },
    /** 任务已处理时，用流转记录中的审批意见填充只读展示 */
    applyReadonlyOpinion() {
      if ((this.taskAvailable && this.canApprove) || !this.flowRecordList.length) {
        return;
      }
      const record = this.flowRecordList.find(item => item.taskId === this.taskForm.taskId && item.comment);
      this.approvalOpinion = record ? {
        conclusion: record.comment.type === '3' ? 'reject' : 'approve',
        comment: record.comment.comment || '',
        approver: record.assigneeName || this.approvalOpinion.approver,
        approvalTime: record.finishTime || this.approvalOpinion.approvalTime
      } : {
        conclusion: '',
        comment: '',
        approver: this.approvalOpinion.approver,
        approvalTime: this.approvalOpinion.approvalTime
      };
    },
    /** 刷新审批信息 */
    refreshApprovalInfo() {
      this.getFlowRecordList(this.taskForm.procInsId, this.taskForm.deployId);
      this.loadTaskStatus();
    },
    /** 打开驳回弹窗 */
    handleReject() {
      if (!this.canApprove) {
        this.$modal.msgError("您是被邀请人，只能发表意见，不能驳回流程");
        return;
      }
      this.rejectFormData.reason = '';
      this.rejectOpen = true;
      this.rejectTitle = "驳回流程";
    },
    /** 提交驳回 */
    taskReject() {
      this.$refs["rejectForm"].validate(valid => {
        if (!valid) {
          return;
        }
        if (!this.taskAvailable || !this.canApprove) {
          this.$modal.msgError(this.canApprove ? "当前任务已处理或挂起，不能驳回" : "您是被邀请人，只能发表意见，不能驳回流程");
          return;
        }
        const payload = Object.assign({}, this.taskForm, { comment: this.rejectFormData.reason });
        // 与通用审批意见模块保持数据一致
        this.approvalOpinion.conclusion = 'reject';
        this.approvalOpinion.comment = this.rejectFormData.reason;
        rejectTask(payload).then(res => {
          this.rejectOpen = false;
          this.finishWithFeedback(res.msg || "驳回成功");
        });
      });
    },
    /** 打开加签弹窗 */
    handleAddSign() {
      this.addSignForm.comment = '';
      this.addSignUserIds = [];
      this.addSignUserNames = [];
      this.addSignOpen = true;
      if (this.$refs.addSignFormRef) {
        this.$refs.addSignFormRef.clearValidate();
      }
      this.loadAddSignList();
    },
    /** 加签人员多选回调 */
    handleAddSignUserSelect(selection) {
      const list = Array.isArray(selection) ? selection : (selection ? [selection] : []);
      this.addSignUserIds = list.map(item => item.userId.toString());
      this.addSignUserNames = list.map(item => item.nickName || item.userName);
    },
    /** 加载加签记录 */
    loadAddSignList() {
      addSignList(this.taskForm.procInsId).then(res => {
        this.addSignRecords = res.data || [];
      });
    },
    /** 提交加签：有选人则邀请，无选人则仅发表加签意见 */
    submitAddSign() {
      this.$refs["addSignFormRef"].validate(valid => {
        if (!valid) {
          return;
        }
        if (!this.taskAvailable) {
          this.$modal.msgError("当前任务已处理或挂起，不能发表意见");
          return;
        }
        this.addSignSaving = true;
        addSign({
          taskId: this.taskForm.taskId,
          instanceId: this.taskForm.procInsId,
          // 被邀请人只能发表意见，不能二次邀请他人
          candidateUsers: this.canApprove ? this.addSignUserIds : [],
          comment: this.addSignForm.comment
        }).then(res => {
          this.addSignSaving = false;
          const message = res.msg || (this.canApprove ? "加签成功" : "意见已保存");
          this.$modal.msgSuccess(message);
          this.addSignForm.comment = '';
          this.addSignUserIds = [];
          this.addSignUserNames = [];
          this.$refs["addSignFormRef"].clearValidate();
          this.loadAddSignList();
          this.refreshApprovalInfo();
          if (this.isStandalone) {
            this.approvalFeedback = message + '，可点击右上角「关闭」退出审批窗口';
          }
        }).catch(() => {
          this.addSignSaving = false;
        });
      });
    },
    /** 打开转办弹窗 */
    handleAssign() {
      if (!this.canApprove) {
        this.$modal.msgError("您是被邀请人，只能发表意见，不能转办任务");
        return;
      }
      this.assignUserId = '';
      this.assignUserName = '';
      this.assignOpen = true;
    },
    /** 转办对象选中回调 */
    handleAssignUserSelect(selection) {
      if (selection && selection.userId) {
        this.assignUserId = selection.userId.toString();
        this.assignUserName = selection.nickName || selection.userName;
      } else {
        this.assignUserId = '';
        this.assignUserName = '';
      }
    },
    /** 提交转办 */
    submitAssign() {
      if (!this.assignUserId) {
        this.$modal.msgError("请选择转办对象");
        return;
      }
      if (!this.taskAvailable || !this.canApprove) {
        this.$modal.msgError(this.canApprove ? "当前任务已处理或挂起，不能转办" : "您是被邀请人，只能发表意见，不能转办任务");
        return;
      }
      this.assigning = true;
      assignTask({
        taskId: this.taskForm.taskId,
        assignee: this.assignUserId
      }).then(res => {
        this.assigning = false;
        this.assignOpen = false;
        this.finishWithFeedback(res.msg || "转办成功");
      }).catch(() => {
        this.assigning = false;
      });
    },
    /** 可退回任务列表 */
    handleReturn() {
      this.returnOpen = true;
      this.returnTitle = "退回流程";
      returnList(this.taskForm).then(res => {
        this.returnTaskList = res.data;
      })
    },
    /** 提交退回任务 */
    taskReturn() {
      this.$refs["taskForm"].validate(valid => {
        if (valid) {
          returnTask(this.taskForm).then(res => {
            this.finishWithFeedback(res.msg || "退回成功");
          });
        }
      });
    },
    /** 取消回退任务按钮 */
    cancelTask() {
      this.taskForm.returnTaskShow = false;
      this.taskForm.defaultTaskShow = true;
      this.returnTaskList = [];
    },
    /** 委派任务 */
    submitDeleteTask() {
      this.$refs["taskForm"].validate(valid => {
        if (valid) {
          delegate(this.taskForm).then(response => {
            this.$modal.msgSuccess(response.msg);
            this.goBack();
          });
        }
      });
    },
    /** 取消回退任务按钮 */
    cancelDelegateTask() {
      this.taskForm.delegateTaskShow = false;
      this.taskForm.defaultTaskShow = true;
      this.returnTaskList = [];
    },
    /** 中止流程：先弹出确认框，用户确认后立即终止当前流程；重复点击与服务端重复调用均安全 */
    handleAbortProcess() {
      if (this.aborting || this.processAborted || !this.showAbortButton) {
        return;
      }
      this.$modal.confirm('确认中止当前流程吗？中止后流程将立即终止、后续步骤不再执行，且不可恢复。')
        .then(() => {
          this.doAbortProcess();
        })
        .catch(() => {});
    },
    /** 执行中止流程请求（确认后二次校验状态，避免确认期间流程状态变化） */
    doAbortProcess() {
      if (this.aborting || this.processAborted || !this.showAbortButton) {
        return;
      }
      this.aborting = true;
      abortProcess({
        taskId: this.taskForm.taskId,
        instanceId: this.taskForm.procInsId,
        comment: '流程已中止'
      }).then(res => {
        this.processAborted = true;
        this.processRunning = false;
        this.taskAvailable = false;
        this.canApprove = false;
        this.abortFeedback = (res && res.msg) ? (res.msg + '，后续步骤不再执行') : '流程已中止，后续步骤不再执行';
        this.formHeaderKey += 1;
        this.getFlowRecordList(this.taskForm.procInsId, this.taskForm.deployId);
        this.loadTaskStatus();
      }).catch(() => {
        // 中止失败后刷新服务端状态，若已被他人中止则按已中止态展示
        this.loadTaskStatus();
      }).finally(() => {
        this.aborting = false;
      });
    },
    /** 知会节点：确认已知会，以独立意见类型写入「已知会」并流转到下一节点 */
    handleNotify() {
      if (this.notifying) {
        return;
      }
      if (!this.taskAvailable || !this.canApprove) {
        this.$modal.msgError(this.canApprove ? "当前任务已处理或挂起，不能知会" : "您是被邀请人，只能发表意见，不能办理知会");
        return;
      }
      this.notifying = true;
      const payload = Object.assign({}, this.taskForm, { comment: '已知会' });
      complete(payload).then(res => {
        this.finishWithFeedback(res.msg || '已知会');
      }).catch(() => {
        this.refreshApprovalInfo();
      }).finally(() => {
        this.notifying = false;
      });
    },
    /** 打印界面：调用浏览器打印，打印样式会隐藏导航与操作按钮 */
    handlePrint() {
      window.print();
    },
    /** 加载审批任务弹框（审批意见统一由通用模块校验） */
    handleComplete() {
      if (!this.taskAvailable || !this.canApprove) {
        this.$modal.msgError(this.canApprove ? "当前任务已处理或挂起，不能审批" : "您是被邀请人，只能发表意见，不能审批流程");
        return;
      }
      // 驳回后填写申请界面不展示审批意见模块，默认意见「申请人重新提交」，按重新提交流转回审批节点
      if (this.isApplyNode) {
        this.approvalOpinion.conclusion = 'approve';
        this.approvalOpinion.comment = '申请人重新提交';
        this.taskForm.comment = '申请人重新提交';
        this.completeOpen = true;
        this.completeTitle = "重新提交确认";
        this.submitForm();
        return;
      }
      this.$refs.approvalOpinionRef.validate(valid => {
        if (!valid) {
          this.$modal.msgError("请先填写完整的审批结论与审批意见");
          return;
        }
        this.taskForm.comment = this.approvalOpinion.comment;
        // 结论为驳回时无需选择下一步办理人
        if (this.approvalOpinion.conclusion === 'reject') {
          this.checkSendUser = false;
          this.checkSendRole = false;
          this.completeOpen = true;
          this.completeTitle = "审批确认（驳回）";
        } else {
          this.completeOpen = true;
          this.completeTitle = this.isApplyNode ? "重新提交确认" : "流程审批";
          this.submitForm();
        }
      });
    },
    /** 用户审批任务：根据审批结论走同意或驳回接口 */
    taskComplete() {
      if (!this.taskAvailable || !this.canApprove) {
        this.$modal.msgError(this.canApprove ? "当前任务已处理或挂起，不能审批" : "您是被邀请人，只能发表意见，不能审批流程");
        return;
      }
      const isReject = this.approvalOpinion.conclusion === 'reject';
      if (!isReject) {
        if (!this.taskForm.variables && this.checkSendUser) {
          this.$modal.msgError("请选择流程接收人员!");
          return;
        }
        if (!this.taskForm.variables && this.checkSendRole) {
          this.$modal.msgError("请选择流程接收角色组!");
          return;
        }
      }
      this.taskForm.comment = this.approvalOpinion.comment;
      if (!this.taskForm.comment && !this.isApplyNode) {
        this.$modal.msgError("请输入审批意见!");
        return;
      }
      const payload = Object.assign({}, this.taskForm, { comment: this.approvalOpinion.comment });
      const request = isReject ? rejectTask : complete;
      request(payload).then(response => {
        this.completeOpen = false;
        this.finishWithFeedback(response.msg || (isReject ? "驳回成功" : (this.isApplyNode ? "重新提交成功" : "审批成功")));
      });
    },
    /** 申请流程表单数据提交 */
    submitForm() {
      // 根据当前任务或者流程设计配置的下一步节点 todo 暂时未涉及到考虑网关、表达式和多节点情况
      const params = {taskId: this.taskForm.taskId}
      getNextFlowNode(params).then(res => {
        if (this.hasFormJson && this.$refs.vFormRef) {
          this.$refs.vFormRef.getFormData().then(formData => {
            Object.assign(this.taskForm.variables, formData);
            // 回写原始表单 JSON，保留流程设计数据，不因渲染层去重而改动业务数据
            if (this.formJson) {
              this.taskForm.variables.formJson = this.formJson;
            }
          }).catch(() => {
            // 表单数据读取失败时不阻断审批流程
          })
        }
        const data = res.data;
        if (data) {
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
          }
        }
      })
    },
    // 动态绑定操作按钮的点击事件
    handleButtonClick(method) {
      this[method]();
    }
  },
};
</script>
<style lang="scss" scoped>
/* 企业设计令牌：主色 #1677FF · 文本 .88/.65/.45 · 边框 #F0F0F0 · 间距 8 倍数 · 圆角 ≤8 */

/* 统一浅色边框容器令牌：表单区 / 审批意见 / 审批操作 / 参考面板共用
   仅边框 + hover 变色，不加新阴影（宿主 el-card 已有阴影，叠加会发灰） */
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

.approval-page {
  padding: 24px;
}

.box-card {
  width: 100%;
  margin-bottom: 24px;
  border: 1px solid #f0f0f0;
  border-radius: 8px;
  box-shadow: 0 1px 2px 0 rgba(0, 0, 0, 0.03), 0 1px 6px -1px rgba(0, 0, 0, 0.02);

  ::v-deep .el-card__header {
    padding: 16px 24px;
    border-bottom: 1px solid #f0f0f0;
  }

  ::v-deep .el-card__body {
    padding: 24px;
  }
}

/* 详情页壳层：去掉外层卡片，页面由公共头部卡片 + Tab + 内容卡片组成（对齐原型） */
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

/* 卡片头部：标题 + 任务节点 + 关闭按钮 */
.approval-card-header {
  display: flex;
  align-items: center;
  justify-content: space-between;

  &__left {
    display: flex;
    align-items: center;
    gap: 12px;
    min-width: 0;
  }

  &__title {
    position: relative;
    padding-left: 12px;
    font-size: 16px;
    font-weight: 500;
    line-height: 24px;
    color: rgba(0, 0, 0, 0.88);

    &::before {
      content: '';
      position: absolute;
      left: 0;
      top: 4px;
      width: 3px;
      height: 16px;
      border-radius: 2px;
      background: #1677ff;
    }

    .el-icon-document {
      margin-right: 8px;
      color: #1677ff;
    }
  }

  &__node {
    padding: 2px 8px;
    font-size: 12px;
    line-height: 20px;
    color: #0958d9;
    background: #e6f4ff;
    border-radius: 2px;
  }

  &__close {
    flex: none;
  }
}

.approval-feedback {
  margin-bottom: 16px;
}

/* 业务表单区：令牌 24px 内距（表单内容较多，略宽于意见/操作块） */
.form-section {
  @include section-frame(24px);

  /* 包进容器后去掉框内底部多余留白，间距由容器 padding 承担 */
  .form-empty-tip {
    margin-bottom: 0;
  }
}

/* 统一区块标题：审批意见 / 审批操作 */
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

.el-tag + .el-tag {
  margin-left: 10px;
}

/* 流转记录描述列表标签：对齐表头灰阶，去掉黄绿色块 */
::v-deep .my-label {
  background: #fafafa;
  color: rgba(0, 0, 0, 0.65);
}

.flow-record-card {
  ::v-deep .el-descriptions-item__label {
    font-weight: 500;
    width: 96px;
  }
}

/* 审批历史参考面板：仅在审批页内套边框容器，组件本体被四个列表预览页共用，不改动 */
.approval-page ::v-deep .flow-reference-panel {
  @include section-frame(24px);
}

/* 审批历史参考表：表头灰阶、行高 46、状态标签语义色 */
.approval-page ::v-deep .frp__history .el-table {
  font-size: 14px;
  line-height: 1.5;

  th.el-table__cell {
    height: 47px;
    background: #fafafa;
    color: rgba(0, 0, 0, 0.88);
    font-weight: 500;
  }

  td.el-table__cell {
    height: 46px;
    color: rgba(0, 0, 0, 0.88);
  }
}

.addsign-list {
  margin-top: 10px;
  max-height: 240px;
  overflow-y: auto;
  border-top: 1px solid #ebeef5;
}

.addsign-item {
  padding: 10px 0;
  border-bottom: 1px solid #f0f2f5;
}

.addsign-meta {
  font-size: 12px;
  color: #909399;
}

.addsign-content {
  margin-top: 4px;
  font-size: 14px;
  color: #303133;
  white-space: pre-wrap;
}

.addsign-empty {
  margin-top: 10px;
  padding: 20px;
  text-align: center;
  color: #909399;
  font-size: 13px;
  border-top: 1px solid #ebeef5;
}

.addsign-selected {
  margin-top: 8px;
  font-size: 13px;
  color: #606266;
}

.addsign-tag + .addsign-tag {
  margin-left: 6px;
}

.addsign-tip {
  margin-top: 6px;
  font-size: 12px;
  color: #909399;
}

.assign-selected {
  margin-top: 12px;
  font-size: 13px;
  color: #606266;
}

/* 审批意见表单：公共组件样式在审批页内的统一对齐
   外框令牌由 .approval-block 提供，删除原 border-top 避免框内横线叠加 */
.approval-opinion-wrapper {
  /* 块 padding 已提供呼吸空间，去掉分隔线后不再需要额外上下留白 */
  padding: 0;

  ::v-deep .approval-opinion {
    .opinion-row {
      font-size: 14px;
      line-height: 22px;
    }

    .opinion-label {
      color: rgba(0, 0, 0, 0.65);
    }

    .opinion-value,
    .opinion-static {
      color: rgba(0, 0, 0, 0.88);
    }

    .el-form-item__label {
      color: rgba(0, 0, 0, 0.65);
    }
  }
}

/* textarea 聚焦：主色边框 + 半透明外圈；保留 Element UI 原生 focus 阴影，不写 outline:none */
::v-deep .el-textarea__inner:focus {
  border-color: #1677ff;
  outline: 2px solid rgba(22, 119, 255, .16);
}

.approval-actions__buttons {
  display: flex;
  flex-wrap: wrap;
  gap: 8px;
}

.approval-actions__tip {
  margin-top: 8px;
  font-size: 12px;
  color: rgba(0, 0, 0, 0.45);
}

.approval-actions__tip--proxy {
  color: #1677ff;
  background: rgba(22, 119, 255, .06);
  border: 1px solid rgba(22, 119, 255, .2);
  border-radius: 4px;
  padding: 6px 10px;
}

/* 弹窗统一：标题 16/500、底部按钮右对齐 */
.approval-page ::v-deep .el-dialog__title {
  font-size: 16px;
  font-weight: 500;
}

.approval-page ::v-deep .el-dialog__body {
  padding: 24px;
}

/* 重新提交确认提示：浅蓝信息条，内容简明、与页面主色一致 */
.resubmit-confirm {
  display: flex;
  align-items: flex-start;
  gap: 8px;
  padding: 12px 14px;
  margin-bottom: 16px;
  background: rgba(22, 119, 255, .06);
  border: 1px solid rgba(22, 119, 255, .2);
  border-radius: 6px;
  color: rgba(0, 0, 0, .88);
  font-size: 14px;
  line-height: 1.6;

  i {
    color: #1677ff;
    font-size: 16px;
    margin-top: 2px;
    flex-shrink: 0;
  }
}

/* 沿用项目 900px 断点：窄屏下表单区 padding 收敛，不改栅格 */
@media (max-width: 900px) {
  .form-section {
    padding: 16px;
  }
}

</style>

<!-- 打印界面：全局打印样式，隐藏导航、侧栏与操作按钮，完整呈现表单与审批历史 -->
<style lang="scss">
@media print {
  body {
    background: #fff !important;
  }
  .navbar,
  .sidebar-container,
  .tags-view-container,
  .el-dialog__wrapper,
  .el-loading-mask,
  .approval-actions__buttons,
  .approval-actions__tip,
  .approval-feedback,
  .approval-page .el-tabs__header {
    display: none !important;
  }
  .app-main,
  .main-container,
  .app-wrapper {
    margin: 0 !important;
    padding: 0 !important;
    height: auto !important;
    overflow: visible !important;
  }
  .approval-page,
  .approval-card,
  .approval-page .el-card {
    border: 0 !important;
    box-shadow: none !important;
    padding: 0 !important;
  }
  .approval-page .el-tabs__content {
    overflow: visible !important;
  }
}
</style>
