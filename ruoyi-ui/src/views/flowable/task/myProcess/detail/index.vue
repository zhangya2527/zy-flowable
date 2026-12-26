<template>
  <div class="app-container detail-page">
    <el-card class="box-card detail-shell">
      <!-- 通用头部信息：按原型审批头部布局，左侧展示当前流程中文名称 -->
      <el-row>
        <el-col :span="24">
          <flow-form-header
            :proc-ins-id="taskForm.procInsId"
            :deploy-id="taskForm.deployId"
            :subject="procInstName"
            approval-layout
          />
        </el-col>
      </el-row>
      <el-tabs  tab-position="top" v-model="activeName" @tab-click="handleClick">
        <!--审批信息-->
        <el-tab-pane label="审批信息" name="1">
          <el-col :span="24">
            <div class="form-section">
              <el-alert
                v-if="!hasFormJson"
                type="info"
                :closable="false"
                show-icon
                title="该流程未配置业务表单，暂无表单内容可展示；流转记录与流程图不受影响。"
                style="margin-bottom: 12px;"
              />
              <v-form-render v-if="hasFormJson" :key="formRenderKey" ref="vFormRef"/>
            </div>
            <!-- 统一底部参考区：文件 + 审批历史记录，四个入口共用同一实现 -->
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
          <el-col :span="24">
            <div class="block">
              <el-timeline>
                <el-timeline-item
                  v-for="(item,index ) in flowRecordList"
                  :key="index"
                  :icon="setIcon(item.finishTime)"
                  :color="setColor(item.finishTime)"
                >
                  <p style="font-weight: 700">{{item.taskName}}</p>
                  <el-card :body-style="{ padding: '10px' }">
                    <el-descriptions class="margin-top" :column="1" size="small" border>
                      <el-descriptions-item v-if="item.assigneeName" label-class-name="my-label">
                        <template slot="label"><i class="el-icon-user"></i>办理人</template>
                        {{item.assigneeName}}
                        <el-tag type="info" size="mini">{{item.deptName}}</el-tag>
                      </el-descriptions-item>
                      <el-descriptions-item v-if="item.candidate" label-class-name="my-label">
                        <template slot="label"><i class="el-icon-user"></i>候选办理</template>
                        {{item.candidate}}
                      </el-descriptions-item>
                      <el-descriptions-item label-class-name="my-label">
                        <template slot="label"><i class="el-icon-date"></i>接收时间</template>
                        {{item.createTime}}
                      </el-descriptions-item>
                      <el-descriptions-item v-if="item.finishTime" label-class-name="my-label">
                        <template slot="label"><i class="el-icon-date"></i>处理时间</template>
                        {{item.finishTime}}
                      </el-descriptions-item>
                      <el-descriptions-item v-if="item.duration"  label-class-name="my-label">
                        <template slot="label"><i class="el-icon-time"></i>耗时</template>
                        {{item.duration}}
                      </el-descriptions-item>
                      <el-descriptions-item v-if="item.comment" label-class-name="my-label">
                        <template slot="label"><i class="el-icon-tickets"></i>处理意见</template>
                        {{item.comment.comment}}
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
    </el-card>
  </div>
</template>

<script>
import {flowRecord} from "@/api/flowable/finished";
import {getProcessVariables, flowXmlAndNode} from "@/api/flowable/definition";
import BpmnViewer from '@/components/Process/viewer';
import FlowFormHeader from '@/views/flowable/components/FlowFormHeader';
import FlowReferencePanel from '@/components/flow/FlowReferencePanel';
import { normalizeFormJson } from '@/utils/flowForm';
import "@riophae/vue-treeselect/dist/vue-treeselect.css";

export default {
  name: "Record",
  components: {
    BpmnViewer,
    FlowFormHeader,
    FlowReferencePanel
  },
  props: {},
  data() {
    return {
      // 模型xml数据
      flowData: {},
      activeName: '1',
      // 查询参数
      queryParams: {},
      // 遮罩层
      loading: true,
      flowRecordList: [], // 流程流转数据
      historyLoading: false, // 审批历史参考区加载状态
      hasFormJson: false, // 流程变量中是否存在可渲染的表单 JSON
      formRenderKey: 0, // 表单渲染 key：强制重建，避免旧 widgetList 残留追加
      formRequestSeq: 0, // 表单请求序号：忽略过期响应，避免重复渲染
      flowLoading: false, // 流程图加载防重复
      formVariables: {}, // 流程变量：统一文件展示区的数据来源
      formJson: null, // 表单 JSON：用于识别上传字段
      procInstName: '', // 流程主题：列表跳转时带入，公共头部统一展示
      taskForm:{
        multiple: false,
        comment:"", // 意见内容
        procInsId: "", // 流程实例编号
        instanceId: "", // 流程实例编号
        deployId: "",  // 流程定义编号
        taskId: "" ,// 流程任务编号
        procDefId: "",  // 流程编号
      },
    };
  },
  created() {
    this.taskForm.deployId = this.$route.query && this.$route.query.deployId;
    this.taskForm.taskId  = this.$route.query && this.$route.query.taskId;
    this.taskForm.procInsId = this.$route.query && this.$route.query.procInsId;
    this.procInstName = (this.$route.query && this.$route.query.procInstName) || '';
    // 流程任务重获取变量表单
    this.processVariables( this.taskForm.taskId)
    this.getFlowRecordList(this.taskForm.procInsId, this.taskForm.deployId);
  },
  methods: {
    handleClick(tab, event) {
      if (!tab || tab.name !== '3' || this.flowLoading) {
        return;
      }
      this.flowLoading = true;
      flowXmlAndNode({procInsId:this.taskForm.procInsId,deployId:this.taskForm.deployId}).then(res => {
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
        return "#2bc418";
      } else {
        return "#b3bdbb";
      }
    },
    /** 流程流转记录 */
    getFlowRecordList(procInsId, deployId) {
      const that = this
      const params = {procInsId: procInsId, deployId: deployId}
      this.historyLoading = true;
      flowRecord(params).then(res => {
        that.flowRecordList = (res && res.data && res.data.flowList) || [];
        that.historyLoading = false;
      }).catch(res => {
        that.historyLoading = false;
        this.goBack();
      })
    },
    /** 获取流程变量内容 */
    processVariables(taskId) {
      if (!taskId) {
        return;
      }
      // 每次请求递增序号，只接受最后一次响应，避免切换流程时旧数据累加
      const seq = ++this.formRequestSeq;
      // 提交流程申请时填写的表单存入了流程变量中后续任务处理时需要展示
      getProcessVariables(taskId).then(res => {
        if (seq !== this.formRequestSeq) {
          return;
        }
        const variables = (res && res.data) ? res.data : {};
        // 保存原始变量与表单结构（文件区识别上传字段使用），渲染使用规范化副本
        const rawFormJson = variables.formJson;
        const renderJson = normalizeFormJson(rawFormJson);
        this.formVariables = variables;
        this.formJson = rawFormJson || null;
        this.hasFormJson = !!(renderJson && renderJson.formConfig &&
          Array.isArray(renderJson.widgetList) && renderJson.widgetList.length);
        // 强制重建渲染组件，避免复用实例时旧 widgetList 残留造成重复表单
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
            this.$nextTick(() => {
              if (seq === this.formRequestSeq && this.$refs.vFormRef) {
                this.$refs.vFormRef.disableForm();
              }
            });
          })
        })
      }).catch(() => {
        if (seq === this.formRequestSeq) {
          this.hasFormJson = false;
          this.formJson = null;
        }
      });
    },
    /** 返回页面 */
    goBack() {
      const query = this.$route.query || {};
      const from = query.from;
      // 独立弹窗中直接关闭窗口，不再依赖标签页组件
      if (query.standalone === '1') {
        window.close();
        // 若浏览器阻止关闭，退化为本窗口返回列表页
        setTimeout(() => {
          this.$router.push({ path: from || '/task/process', query: { t: Date.now() } });
        }, 300);
        return;
      }
      // 普通页面：关闭当前标签页并返回上个页面：带上来源路径时优先返回来源（如流程跟踪）
      const obj = { path: from || "/task/process", query: { t: Date.now()} };
      this.$tab.closeOpenPage(obj);
    },
  }
};
</script>
<style lang="scss" scoped>
.detail-page {
  padding: 24px;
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

/* 表单区卡片：与审批页/原型保持一致 */
.form-section {
  padding: 24px;
  border: 1px solid #f0f0f0;
  border-radius: 8px;
  background: #ffffff;
}

/* 审批历史记录卡片（组件本体被多个页面共用，只在详情页内套边框） */
.detail-shell ::v-deep .flow-reference-panel {
  margin: 16px 0 0;
  padding: 24px;
  border: 1px solid #f0f0f0;
  border-radius: 8px;
  background: #ffffff;
}

.detail-shell ::v-deep .frp__history .el-table {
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
</style>
