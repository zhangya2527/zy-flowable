<template>
  <div class="flow-cfg">
    <!-- 基本信息 -->
    <div class="cfg-block">
      <div class="cfg-head">
        <span class="cfg-bar" />
        <span class="cfg-title">流程基本信息</span>
        <span class="cfg-desc">对应原《流程配置界面》的「修改流程信息」</span>
      </div>

      <el-form ref="form" :model="form" label-width="160px" size="small" class="cfg-form">
        <el-row :gutter="32">
          <el-col :span="12">
            <el-form-item label="模型分类">
              <el-input v-model="form.modelCategory" disabled />
            </el-form-item>
            <el-form-item label="流程中文名称">
              <el-input v-model="form.chineseName" placeholder="请输入流程中文名称" />
            </el-form-item>
            <el-form-item label="流程英文名称">
              <el-input v-model="form.englishName" placeholder="用于生成目录名，如 TravelExpense" />
            </el-form-item>
            <el-form-item label="模版节点">
              <el-input v-model="form.templateNode" placeholder="请输入模版节点" />
            </el-form-item>
            <el-form-item label="上传业务流程图">
              <el-button size="small" icon="el-icon-upload2" @click="handleUpload">在线上传</el-button>
              <span v-if="form.flowChartFile" class="cfg-file">{{ form.flowChartFile }}</span>
              <span v-else class="cfg-file cfg-file--empty">未上传</span>
            </el-form-item>
          </el-col>

          <el-col :span="12">
            <el-form-item label="流程名称">
              <el-input v-model="form.flowKey" disabled />
            </el-form-item>
            <el-form-item label="起草角色策略">
              <el-radio-group v-model="form.draftStrategy">
                <el-radio label="self">起草人自行选择</el-radio>
                <el-radio label="main">默认为主职位起草</el-radio>
              </el-radio-group>
            </el-form-item>
            <el-form-item label="ViewFrom定制打印">
              <el-radio-group v-model="form.viewPrint">
                <el-radio label="1">已定制</el-radio>
                <el-radio label="0">未定制</el-radio>
              </el-radio-group>
            </el-form-item>
            <el-form-item label="重复审批跳过规则">
              <el-radio-group v-model="form.repeatSkip">
                <el-radio label="1">启用</el-radio>
                <el-radio label="0">禁用</el-radio>
              </el-radio-group>
            </el-form-item>
          </el-col>
        </el-row>
      </el-form>
    </div>

    <!-- 底部操作条 -->
    <div class="cfg-actions">
      <div class="cfg-actions-left">
        <el-button type="primary" size="small" @click="handleSubmit">提交</el-button>
        <el-button size="small" @click="handleClear">清除流程配置</el-button>
        <el-button size="small" icon="el-icon-folder-opened" :loading="dirGenerating" @click="handleGenerateDirs">生成自定义文件目录</el-button>
      </div>
    </div>
  </div>
</template>

<script>
export default {
  name: 'FlowConfigForm',
  props: {
    flow: {
      type: Object,
      required: true
    },
    config: {
      type: Object,
      default: () => ({})
    },
    dirGenerating: {
      type: Boolean,
      default: false
    }
  },
  data() {
    return {
      form: {}
    }
  },
  watch: {
    flow: {
      immediate: true,
      handler(flow) {
        this.reset(flow, this.config)
      }
    },
    config: {
      immediate: true,
      handler(config) {
        this.reset(this.flow, config)
      }
    }
  },
  methods: {
    reset(flow, custom) {
      const source = flow || {}
      const cfg = custom || {}
      this.form = {
        modelCategory: cfg.modelCategory || source.modelCategory || '',
        chineseName: cfg.chineseName || source.name || '',
        englishName: cfg.englishName || '',
        flowKey: source.flowKey || '',
        templateNode: cfg.templateNode || 'Start',
        draftStrategy: cfg.draftStrategy || 'self',
        viewPrint: cfg.customPrint || '0',
        repeatSkip: cfg.repeatSkip || '1',
        flowChartFile: cfg.flowChartFile || ''
      }
    },
    handleUpload() {
      this.$modal.msgInfo('业务流程图上传待接入')
    },
    buildPayload() {
      return {
        modelCategory: this.form.modelCategory,
        chineseName: this.form.chineseName,
        englishName: this.form.englishName,
        templateNode: this.form.templateNode,
        draftStrategy: this.form.draftStrategy,
        viewPrint: this.form.viewPrint,
        repeatSkip: this.form.repeatSkip,
        flowChartFile: this.form.flowChartFile
      }
    },
    handleSubmit() {
      this.$emit('save-config', this.buildPayload())
    },
    handleClear() {
      this.$emit('clear-config')
    },
    handleGenerateDirs() {
      this.$emit('generate-dirs')
    }
  }
}
</script>

<style scoped>
.flow-cfg {
  padding: 16px 0 0;
}
.cfg-block {
  padding: 16px;
  margin-bottom: 16px;
  background: #fff;
  border: 1px solid #ebeef5;
  border-radius: 4px;
}
.cfg-head {
  display: flex;
  align-items: center;
  padding-bottom: 12px;
  margin-bottom: 16px;
  border-bottom: 1px solid #f2f3f5;
}
.cfg-bar {
  width: 3px;
  height: 14px;
  margin-right: 8px;
  background: #409eff;
  border-radius: 2px;
}
.cfg-title {
  font-size: 14px;
  font-weight: 600;
  color: #303133;
}
.cfg-desc {
  margin-left: 8px;
  font-size: 12px;
  color: #909399;
}
.cfg-form {
  padding-right: 8px;
}
.cfg-form .el-form-item {
  margin-bottom: 12px;
}
.cfg-form /deep/ .el-form-item__label {
  padding-right: 12px;
  white-space: nowrap;
}
.cfg-file {
  margin-left: 8px;
  font-size: 12px;
  color: #606266;
}
.cfg-file--empty {
  color: #c0c4cc;
}
.cfg-actions {
  position: sticky;
  bottom: 0;
  z-index: 2;
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  padding: 12px 16px;
  margin: 0 -1px 0;
  background: #fff;
  border-top: 1px solid #ebeef5;
  row-gap: 10px;
}
.cfg-actions-left .el-button + .el-button {
  margin-left: 8px;
}
</style>
