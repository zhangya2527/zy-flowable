<template>
  <div class="node-cfg">
    <div class="node-cfg-head">
      <span class="node-cfg-name">{{ node.name }}</span>
      <el-tag size="mini" effect="plain" :type="categoryTagType">{{ node.categoryLabel }}</el-tag>
      <span class="node-cfg-meta">节点别名 {{ node.alias }}</span>
      <span class="node-cfg-meta">第 {{ node.sort }} 步 / 共 {{ flow.nodes.length }} 步</span>
    </div>

    <el-tabs v-model="activeTab" class="node-tabs">
      <!-- 更改节点信息 -->
      <el-tab-pane label="更改节点信息" name="base">
        <el-form ref="form" :model="form" label-width="160px" size="small" class="cfg-form">
          <el-row :gutter="32">
            <el-col :span="12">
              <el-form-item label="流程名称">
                <el-input v-model="form.flowName" disabled />
              </el-form-item>
              <el-form-item label="自定义代码">
                <el-select v-model="form.customCode" class="cfg-select">
                  <el-option label="是" value="1" />
                  <el-option label="否" value="0" />
                </el-select>
              </el-form-item>
              <el-form-item label="自定义界面名称">
                <el-input v-model="form.customPageName" placeholder="请输入自定义界面名称" />
              </el-form-item>
              <el-form-item label="节点别名">
                <el-input v-model="form.alias" placeholder="请输入节点别名" />
              </el-form-item>
              <el-form-item label="排序">
                <el-input v-model="form.sort" class="cfg-input-num" />
                <span class="cfg-tip">与流程图顺序一致，用于列表展示</span>
              </el-form-item>
              <el-form-item label="是否申请人">
                <el-select v-model="form.isApplicant" class="cfg-select">
                  <el-option label="是" value="1" />
                  <el-option label="否" value="0" />
                </el-select>
              </el-form-item>
              <el-form-item label="节点类型">
                <el-select v-model="form.nodeType" class="cfg-select" placeholder="请选择">
                  <el-option label="---- 无 ----" value="" />
                  <el-option label="会签" value="countersign" />
                  <el-option label="或签" value="or" />
                </el-select>
              </el-form-item>
              <el-form-item label="是否允许重复跳过">
                <el-select v-model="form.allowRepeatSkip" class="cfg-select">
                  <el-option label="是" value="1" />
                  <el-option label="否" value="0" />
                </el-select>
              </el-form-item>
              <el-form-item label="节点类别">
                <el-select v-model="form.nodeCategory" class="cfg-select">
                  <el-option label="开始节点" value="start" />
                  <el-option label="审批节点" value="approval" />
                  <el-option label="条件节点" value="condition" />
                  <el-option label="结束节点" value="end" />
                </el-select>
              </el-form-item>
              <el-form-item label="是否允许自动处理">
                <el-select v-model="form.allowAuto" class="cfg-select">
                  <el-option label="是" value="1" />
                  <el-option label="否" value="0" />
                </el-select>
              </el-form-item>
              <el-form-item label="表单定制打印">
                <el-radio-group v-model="form.formPrint">
                  <el-radio label="0">无</el-radio>
                  <el-radio label="1">有</el-radio>
                </el-radio-group>
              </el-form-item>
            </el-col>

            <el-col :span="12">
              <el-form-item label="节点名称">
                <el-input :value="node.name" disabled />
              </el-form-item>
              <el-form-item label="自定义页面">
                <el-select v-model="form.customPage" class="cfg-select">
                  <el-option label="是" value="1" />
                  <el-option label="否" value="0" />
                </el-select>
              </el-form-item>
              <el-form-item label="自定义代码名称">
                <el-input v-model="form.customCodeName" placeholder="请输入自定义代码名称" />
              </el-form-item>
              <el-form-item label="描述">
                <el-input v-model="form.description" placeholder="请输入节点描述" />
              </el-form-item>
              <el-form-item label="发短信">
                <el-select v-model="form.sendSms" class="cfg-select">
                  <el-option label="是" value="1" />
                  <el-option label="否" value="0" />
                </el-select>
              </el-form-item>
              <el-form-item label="节点参数">
                <el-input v-model="form.params" placeholder="如 approveObj20" />
                <span class="cfg-tip">默认同步流程图节点ID，多个参数用「,」号拼接</span>
              </el-form-item>
              <el-form-item label="审批期限">
                <el-input v-model="form.deadline" class="cfg-input-num" placeholder="如 48H" />
                <span class="cfg-tip">格式："XXXXDXHXXM"，"X"为数字</span>
              </el-form-item>
              <el-form-item label="是否存在发起操作">
                <el-select v-model="form.hasStartAction" class="cfg-select">
                  <el-option label="是" value="1" />
                  <el-option label="否" value="0" />
                </el-select>
              </el-form-item>
              <el-form-item label="有无暂存">
                <el-radio-group v-model="form.hasDraft">
                  <el-radio label="0">无</el-radio>
                  <el-radio label="1">有</el-radio>
                </el-radio-group>
              </el-form-item>
              <el-form-item label="节点是否纳入效率考核">
                <el-radio-group v-model="form.inEfficiency">
                  <el-radio label="1">是</el-radio>
                  <el-radio label="0">否</el-radio>
                </el-radio-group>
              </el-form-item>
            </el-col>
          </el-row>
        </el-form>

        <div class="node-actions">
          <el-button type="primary" size="small" @click="handleSubmit">提交</el-button>
          <el-button type="danger" size="small" plain @click="handleDelete">删除该节点</el-button>
          <el-button size="small" :loading="generating" @click="handleGeneratePage">生成自定义代码</el-button>
        </div>
      </el-tab-pane>

      <!-- 审批类型配置 -->
      <el-tab-pane label="审批类型配置" name="approval">
        <div class="tab-toolbar">
          <span class="tab-tip">同一节点可配置多条审批规则，按顺序匹配；点击「新增配置」添加一条</span>
          <el-button size="mini" type="primary" plain icon="el-icon-plus" @click="openApprovalDialog(-1)">新增配置</el-button>
        </div>
        <el-table :data="form.approvalConfigs" border size="small" class="tab-table" empty-text="暂无审批配置，点击右上角「新增配置」添加">
          <el-table-column label="序号" type="index" width="60" align="center" />
          <el-table-column label="审批类型" width="150" align="center">
            <template slot-scope="scope">
              <el-tag size="mini" effect="plain">{{ approvalTypeName(scope.row.approvalType) }}</el-tag>
            </template>
          </el-table-column>
          <el-table-column label="审批规则类型" prop="ruleTypeName" min-width="140" />
          <el-table-column label="审批对象" min-width="220">
            <template slot-scope="scope">
              <span :class="{ 'tab-muted': !approvalSummary(scope.row) }">{{ approvalSummary(scope.row) || '未指定' }}</span>
            </template>
          </el-table-column>
          <el-table-column label="发起类型" min-width="160">
            <template slot-scope="scope">
              <span :class="{ 'tab-muted': !scope.row.startType }">{{ scope.row.startType || '-' }}</span>
            </template>
          </el-table-column>
          <el-table-column label="操作" width="120" align="center">
            <template slot-scope="scope">
              <el-button type="text" size="mini" @click="openApprovalDialog(scope.$index)">编辑</el-button>
              <el-button type="text" size="mini" class="tab-danger" @click="removeApproval(scope.$index)">删除</el-button>
            </template>
          </el-table-column>
        </el-table>
        <div class="node-actions">
          <el-button type="primary" size="small" @click="handleSubmit">提交</el-button>
        </div>
      </el-tab-pane>
    </el-tabs>

    <!-- 审批配置弹窗 -->
    <el-dialog
      :title="approvalEditIndex >= 0 ? '编辑审批配置' : '新增审批配置'"
      :visible.sync="approvalDialogVisible"
      width="720px"
      append-to-body
      :close-on-click-modal="false"
      class="approval-dialog"
    >
      <el-form ref="approvalForm" :model="approvalDraft" label-width="130px" size="small" class="cfg-form">
        <el-form-item label="审批类型">
          <el-radio-group v-model="approvalDraft.approvalType">
            <el-radio label="single">单人审批</el-radio>
            <el-radio label="countersign">会签（全部通过）</el-radio>
            <el-radio label="or">或签（一人通过）</el-radio>
          </el-radio-group>
        </el-form-item>
        <el-form-item v-if="approvalDraft.approvalType === 'countersign'" label="会签通过率">
          <el-select v-model="approvalDraft.passRate" class="cfg-select">
            <el-option label="100%（全部通过）" value="100" />
            <el-option label="70%" value="70" />
            <el-option label="50%" value="50" />
          </el-select>
        </el-form-item>
        <el-form-item label="审批规则类型">
          <el-select v-model="approvalDraft.ruleType" class="cfg-select" @change="handleRuleTypeChange">
            <el-option label="指定到岗位" value="position" />
            <el-option label="具体到人" value="person" />
            <el-option label="部门分管副总" value="deptVice" />
            <el-option label="自定义参与者" value="custom" />
          </el-select>
        </el-form-item>

        <template v-if="approvalDraft.ruleType === 'position'">
          <el-form-item label="审批职位">
            <el-input v-model="approvalDraft.targetName" class="cfg-input-dialog" placeholder="请输入或选择审批职位" />
            <el-button size="mini" class="cfg-pick-btn" @click="handlePick('position')">选择职位</el-button>
          </el-form-item>
          <el-form-item label="发起类型">
            <el-radio-group v-model="approvalDraft.startType">
              <el-radio label="部门发起">部门发起</el-radio>
              <el-radio label="公司发起">公司发起</el-radio>
              <el-radio label="针对所有公司,所有部门">针对所有公司,所有部门</el-radio>
            </el-radio-group>
          </el-form-item>
        </template>

        <template v-else-if="approvalDraft.ruleType === 'person'">
          <el-form-item label="审批人">
            <el-input v-model="approvalDraft.targetName" class="cfg-input-dialog" placeholder="请输入或选择审批人" />
            <el-button size="mini" class="cfg-pick-btn" @click="handlePick('person')">选人</el-button>
          </el-form-item>
          <el-form-item label="发起类型">
            <el-radio-group v-model="approvalDraft.startType">
              <el-radio label="个人发起">个人发起</el-radio>
              <el-radio label="部门发起">部门发起</el-radio>
              <el-radio label="公司发起">公司发起</el-radio>
              <el-radio label="针对所有公司,所有部门">针对所有公司,所有部门</el-radio>
            </el-radio-group>
          </el-form-item>
        </template>

        <template v-else-if="approvalDraft.ruleType === 'deptVice'">
          <el-form-item label="审批部门组">
            <el-select v-model="approvalDraft.deptGroup" class="cfg-select">
              <el-option label="-不设定-" value="" />
              <el-option label="集团总部" value="集团总部" />
              <el-option label="财务部" value="财务部" />
              <el-option label="行政部" value="行政部" />
              <el-option label="人力资源部" value="人力资源部" />
            </el-select>
          </el-form-item>
        </template>

        <template v-else-if="approvalDraft.ruleType === 'custom'">
          <el-form-item label="当前节点">
            <span class="cfg-node-text">{{ node.name }}（{{ node.categoryLabel }}）</span>
          </el-form-item>
        </template>

        <el-form-item label="超时提醒">
          <el-input v-model="approvalDraft.remindHours" class="cfg-input-num" placeholder="小时" />
          <el-checkbox-group v-model="approvalDraft.remindWay" class="cfg-checkbox-group">
            <el-checkbox label="站内信" />
            <el-checkbox label="短信" />
            <el-checkbox label="邮件" />
          </el-checkbox-group>
        </el-form-item>
      </el-form>
      <span slot="footer" class="dialog-footer">
        <el-button size="small" @click="approvalDialogVisible = false">取 消</el-button>
        <el-button type="primary" size="small" @click="saveApproval">保 存</el-button>
      </span>
    </el-dialog>
  </div>
</template>

<script>
import { fieldDemoList } from '../helper'

export default {
  name: 'NodeConfigForm',
  props: {
    node: {
      type: Object,
      required: true
    },
    flow: {
      type: Object,
      required: true
    },
    generating: {
      type: Boolean,
      default: false
    }
  },
  data() {
    return {
      activeTab: 'base',
      form: {},
      fields: [],
      approvalDialogVisible: false,
      approvalEditIndex: -1,
      approvalDraft: {}
    }
  },
  computed: {
    categoryTagType() {
      const map = { start: 'info', approval: 'primary', condition: 'warning', end: 'info' }
      return map[this.node.category] || 'info'
    }
  },
  watch: {
    node: {
      immediate: true,
      handler(node) {
        this.reset(node)
      }
    }
  },
  methods: {
    reset(node) {
      const info = (node && node.info) || {}
      this.form = JSON.parse(JSON.stringify(info))
      this.form.flowName = (node && node.info && node.info.flowName) || (this.flow ? this.flow.flowKey : '')
      // 兼容历史节点数据：新增的名称字段缺失时补空值，保证输入双向绑定生效
      this.$set(this.form, 'customCodeName', this.form.customCodeName || '')
      this.$set(this.form, 'customPageName', this.form.customPageName || '')
      const configs = info.approvalConfigs
      if (Array.isArray(configs) && configs.length) {
        this.form.approvalConfigs = JSON.parse(JSON.stringify(configs))
      } else {
        const ruleType = info.assigneeScope === 'user' ? 'person' : 'position'
        this.form.approvalConfigs = [{
          approvalType: info.approvalType || 'single',
          passRate: info.passRate || '100',
          ruleType: ruleType,
          ruleTypeName: this.approvalRuleTypeName(ruleType),
          targetName: (info.assigneeNames || [])[0] || '',
          startType: '针对所有公司,所有部门',
          deptGroup: '',
          remindHours: info.remindHours || '',
          remindWay: (info.remindWay || []).slice()
        }]
      }
      this.fields = Array.isArray(info.fields) && info.fields.length
        ? JSON.parse(JSON.stringify(info.fields))
        : JSON.parse(JSON.stringify(fieldDemoList))
    },
    buildPayload() {
      const form = this.form || {}
      return {
        nodeKey: this.node.alias,
        alias: form.alias,
        customCode: form.customCode,
        customCodeName: form.customCodeName,
        customPage: form.customPage,
        customPageName: form.customPageName,
        nodeCategory: form.nodeCategory,
        description: form.description,
        sort: form.sort,
        formPrint: form.formPrint,
        params: form.params,
        children: form.children || [],
        approvalConfigs: form.approvalConfigs || [],
        fields: this.fields || [],
        basic: {
          isApplicant: form.isApplicant,
          nodeType: form.nodeType,
          allowRepeatSkip: form.allowRepeatSkip,
          allowAuto: form.allowAuto,
          sendSms: form.sendSms,
          deadline: form.deadline,
          hasStartAction: form.hasStartAction,
          hasDraft: form.hasDraft,
          inEfficiency: form.inEfficiency
        }
      }
    },
    handleSubmit() {
      this.$emit('save-node', this.buildPayload())
    },
    handleDelete() {
      this.$emit('delete-node', { nodeKey: this.node.alias })
    },
    handleGeneratePage() {
      this.$emit('generate-page', { nodeKey: this.node.alias })
    },
    approvalTypeName(type) {
      const map = { single: '单人审批', countersign: '会签（全部通过）', or: '或签（一人通过）' }
      return map[type] || '单人审批'
    },
    approvalRuleTypeName(type) {
      const map = { position: '指定到岗位', person: '具体到人', deptVice: '部门分管副总', custom: '自定义参与者' }
      return map[type] || ''
    },
    approvalSummary(row) {
      if (row.ruleType === 'deptVice') {
        return row.deptGroup ? '审批部门组：' + row.deptGroup : ''
      }
      if (row.ruleType === 'custom') {
        return '当前节点：' + this.node.name
      }
      return row.targetName || ''
    },
    openApprovalDialog(index) {
      this.approvalEditIndex = index
      if (index >= 0) {
        this.approvalDraft = JSON.parse(JSON.stringify(this.form.approvalConfigs[index]))
      } else {
        this.approvalDraft = {
          approvalType: 'single',
          passRate: '100',
          ruleType: 'position',
          targetName: '',
          startType: '',
          deptGroup: '',
          remindHours: '',
          remindWay: ['站内信']
        }
      }
      this.approvalDialogVisible = true
    },
    handleRuleTypeChange() {
      this.approvalDraft.startType = ''
      this.approvalDraft.targetName = ''
      this.approvalDraft.deptGroup = ''
    },
    handlePick(type) {
      this.$modal.msgInfo(type === 'position'
        ? '职位选择待接入，可直接输入职位名称'
        : '人员选择待接入，可直接输入审批人')
    },
    removeApproval(index) {
      this.form.approvalConfigs.splice(index, 1)
      this.$modal.msgSuccess('已删除该条审批配置')
    },
    saveApproval() {
      const draft = this.approvalDraft
      if (!draft.ruleType) {
        this.$modal.msgWarning('请选择审批规则类型')
        return
      }
      if ((draft.ruleType === 'position' || draft.ruleType === 'person') && !draft.targetName) {
        this.$modal.msgWarning(draft.ruleType === 'position' ? '请填写审批职位' : '请填写审批人')
        return
      }
      const item = JSON.parse(JSON.stringify(draft))
      item.ruleTypeName = this.approvalRuleTypeName(draft.ruleType)
      if (this.approvalEditIndex >= 0) {
        this.$set(this.form.approvalConfigs, this.approvalEditIndex, item)
      } else {
        this.form.approvalConfigs.push(item)
      }
      this.approvalDialogVisible = false
      this.$modal.msgSuccess('已保存审批配置')
    }
  }
}
</script>

<style scoped>
.node-cfg {
  padding-top: 8px;
}
.node-cfg-head {
  display: flex;
  align-items: center;
  padding-bottom: 8px;
}
.node-cfg-name {
  margin-right: 8px;
  font-size: 14px;
  font-weight: 600;
  color: #303133;
}
.node-cfg-meta {
  margin-left: 12px;
  font-size: 12px;
  color: #909399;
}
.node-tabs /deep/ .el-tabs__header {
  margin-bottom: 16px;
}
.node-tabs /deep/ .el-tabs__item {
  height: 40px;
  font-size: 13px;
  line-height: 40px;
}
.cfg-form {
  padding-right: 8px;
}
.cfg-form .el-form-item {
  margin-bottom: 16px;
}
.cfg-form /deep/ .el-form-item__label {
  padding-right: 12px;
  white-space: nowrap;
}
.cfg-select {
  width: 180px;
}
.cfg-input-num {
  width: 120px;
}
.cfg-input-dialog {
  width: 300px;
}
.cfg-pick-btn {
  margin-left: 8px;
}
.cfg-node-text {
  font-size: 13px;
  color: #606266;
}
.cfg-tip {
  margin-left: 8px;
  font-size: 12px;
  color: #909399;
}
.cfg-checkbox-group {
  display: inline-block;
  margin-left: 12px;
  vertical-align: middle;
}
.node-actions {
  padding: 16px 0 8px;
  border-top: 1px solid #f2f3f5;
}
.node-actions .el-button + .el-button {
  margin-left: 8px;
}
.tab-toolbar {
  display: flex;
  align-items: center;
  justify-content: space-between;
  margin-bottom: 12px;
}
.tab-tip {
  font-size: 12px;
  color: #909399;
}
.tab-table {
  margin-bottom: 8px;
}
.tab-danger {
  color: #f56c6c;
}
.tab-muted {
  color: #c0c4cc;
}
.approval-dialog /deep/ .el-form-item {
  margin-bottom: 16px;
}
</style>
