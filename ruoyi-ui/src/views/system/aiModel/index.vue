<template>
  <div class="app-container">
    <el-form :model="queryParams" ref="queryForm" size="small" :inline="true" v-show="showSearch" label-width="82px">
      <el-form-item label="配置名称" prop="configName">
        <el-input
          v-model="queryParams.configName"
          placeholder="请输入配置名称"
          clearable
          style="width: 200px"
          @keyup.enter.native="handleQuery"
        />
      </el-form-item>
      <el-form-item label="平台类型" prop="platform">
        <el-select v-model="queryParams.platform" placeholder="全部平台" clearable style="width: 180px">
          <el-option
            v-for="dict in dict.type.sys_ai_platform"
            :key="dict.value"
            :label="dict.label"
            :value="dict.value"
          />
        </el-select>
      </el-form-item>
      <el-form-item label="用途" prop="modelType">
        <el-select v-model="queryParams.modelType" placeholder="全部用途" clearable style="width: 140px">
          <el-option label="对话" value="chat" />
          <el-option label="图片识别" value="vision" />
        </el-select>
      </el-form-item>
      <el-form-item label="状态" prop="status">
        <el-select v-model="queryParams.status" placeholder="全部状态" clearable style="width: 140px">
          <el-option label="正常" value="0" />
          <el-option label="停用" value="1" />
        </el-select>
      </el-form-item>
      <el-form-item>
        <el-button type="primary" icon="el-icon-search" size="mini" @click="handleQuery">搜索</el-button>
        <el-button icon="el-icon-refresh" size="mini" @click="resetQuery">重置</el-button>
      </el-form-item>
    </el-form>

    <el-alert
      type="info"
      :closable="false"
      show-icon
      class="mb8"
      title="密钥加密保存、页面仅展示脱敏值；「对话」用途的默认配置供 AI 生成流程图使用，「图片识别」用途的配置供弹窗上传图片识别文字使用，两者互不干扰。"
    />

    <el-row :gutter="10" class="mb8">
      <el-col :span="1.5">
        <el-button
          type="primary"
          plain
          icon="el-icon-plus"
          size="mini"
          @click="handleAdd"
          v-hasPermi="['system:aiModel:add']"
        >新增</el-button>
      </el-col>
      <el-col :span="1.5">
        <el-button
          type="success"
          plain
          icon="el-icon-edit"
          size="mini"
          :disabled="single"
          @click="handleUpdate"
          v-hasPermi="['system:aiModel:edit']"
        >修改</el-button>
      </el-col>
      <el-col :span="1.5">
        <el-button
          type="danger"
          plain
          icon="el-icon-delete"
          size="mini"
          :disabled="multiple"
          @click="handleDelete"
          v-hasPermi="['system:aiModel:remove']"
        >删除</el-button>
      </el-col>
      <right-toolbar :showSearch.sync="showSearch" @queryTable="getList"></right-toolbar>
    </el-row>

    <el-table v-loading="loading" :data="configList" @selection-change="handleSelectionChange">
      <el-table-column type="selection" width="50" align="center" />
      <el-table-column label="配置名称" align="center" prop="configName" :show-overflow-tooltip="true" min-width="120" />
      <el-table-column label="平台类型" align="center" prop="platform" width="110">
        <template slot-scope="scope">
          <dict-tag :options="dict.type.sys_ai_platform" :value="scope.row.platform" />
        </template>
      </el-table-column>
      <el-table-column label="用途" align="center" width="100">
        <template slot-scope="scope">
          <el-tag v-if="scope.row.modelType === 'vision'" type="warning" size="mini">图片识别</el-tag>
          <el-tag v-else type="info" size="mini">对话</el-tag>
        </template>
      </el-table-column>
      <el-table-column label="接口地址" align="center" prop="baseUrl" :show-overflow-tooltip="true" min-width="200" />
      <el-table-column label="模型" align="center" prop="model" :show-overflow-tooltip="true" width="140" />
      <el-table-column label="API 密钥" align="center" width="160">
        <template slot-scope="scope">
          <span class="key-mask">{{ scope.row.keyMask || '未设置' }}</span>
        </template>
      </el-table-column>
      <el-table-column label="默认" align="center" width="80">
        <template slot-scope="scope">
          <el-tag v-if="scope.row.isDefault === 'Y'" type="success" size="mini">默认</el-tag>
          <span v-else class="text-muted">-</span>
        </template>
      </el-table-column>
      <el-table-column label="状态" align="center" width="90">
        <template slot-scope="scope">
          <el-switch
            v-model="scope.row.status"
            active-value="0"
            inactive-value="1"
            @change="handleStatusChange(scope.row)"
            v-hasPermi="['system:aiModel:edit']"
          />
          <span v-if="!hasPermi" class="status-text">{{ scope.row.status === '0' ? '正常' : '停用' }}</span>
        </template>
      </el-table-column>
      <el-table-column label="更新时间" align="center" prop="updateTime" width="160">
        <template slot-scope="scope">
          <span>{{ parseTime(scope.row.updateTime || scope.row.createTime) }}</span>
        </template>
      </el-table-column>
      <el-table-column label="操作" align="center" width="200" class-name="small-padding fixed-width">
        <template slot-scope="scope">
          <el-button
            size="mini"
            type="text"
            icon="el-icon-edit"
            @click="handleUpdate(scope.row)"
            v-hasPermi="['system:aiModel:edit']"
          >编辑</el-button>
          <el-button
            size="mini"
            type="text"
            icon="el-icon-connection"
            :loading="testing[scope.row.configId]"
            @click="handleTest(scope.row)"
            v-hasPermi="['system:aiModel:edit']"
          >测试</el-button>
          <el-button
            size="mini"
            type="text"
            icon="el-icon-delete"
            @click="handleDelete(scope.row)"
            v-hasPermi="['system:aiModel:remove']"
          >删除</el-button>
        </template>
      </el-table-column>
    </el-table>

    <pagination
      v-show="total > 0"
      :total="total"
      :page.sync="queryParams.pageNum"
      :limit.sync="queryParams.pageSize"
      @pagination="getList"
    />

    <!-- 新增 / 编辑配置 -->
    <el-dialog :title="title" :visible.sync="open" width="640px" append-to-body @closed="handleDialogClosed">
      <el-form ref="form" :model="form" :rules="rules" label-width="100px">
        <el-form-item label="配置名称" prop="configName">
          <el-input v-model="form.configName" placeholder="例如：DeepSeek 生产密钥" maxlength="100" show-word-limit />
        </el-form-item>
        <el-form-item label="平台类型" prop="platform">
          <el-select v-model="form.platform" placeholder="请选择平台" style="width: 100%" @change="handlePlatformChange">
            <el-option
              v-for="dict in dict.type.sys_ai_platform"
              :key="dict.value"
              :label="dict.label"
              :value="dict.value"
            />
          </el-select>
        </el-form-item>
        <el-form-item label="用途" prop="modelType">
          <el-radio-group v-model="form.modelType" @change="handleModelTypeChange">
            <el-radio label="chat">对话（生成流程图）</el-radio>
            <el-radio label="vision">图片识别（提取文字）</el-radio>
          </el-radio-group>
          <div class="form-tip">图片识别需选用支持 image_url 的视觉模型，如 qwen-vl-max、glm-4v-plus、gpt-4o。</div>
        </el-form-item>
        <el-form-item label="接口地址" prop="baseUrl">
          <el-input v-model="form.baseUrl" placeholder="例如：https://api.deepseek.com/v1" maxlength="255" />
          <div class="form-tip">OpenAI 兼容协议，一般填到 /v1 层级；系统会自动拼接 /chat/completions。</div>
        </el-form-item>
        <el-form-item label="模型名称" prop="model">
          <el-input v-model="form.model" :placeholder="form.modelType === 'vision' ? '例如：qwen-vl-max' : '例如：deepseek-chat'" maxlength="100" />
        </el-form-item>
        <el-form-item label="API 密钥" prop="apiKey">
          <el-input
            v-model="form.apiKey"
            type="password"
            show-password
            autocomplete="new-password"
            :placeholder="form.configId ? '留空表示不修改当前密钥' : '请输入平台颁发的 API Key'"
            maxlength="1000"
          />
          <div class="form-tip" v-if="form.configId">
            当前密钥：<span class="key-mask">{{ form.keyMask || '未知' }}</span>，如需更换请直接输入新密钥。
          </div>
        </el-form-item>
        <el-row>
          <el-col :span="12">
            <el-form-item label="超时时间" prop="timeout">
              <el-input-number v-model="form.timeout" :min="10" :max="600" :step="10" controls-position="right" style="width: 100%" />
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="状态" prop="status">
              <el-radio-group v-model="form.status">
                <el-radio label="0">正常</el-radio>
                <el-radio label="1">停用</el-radio>
              </el-radio-group>
            </el-form-item>
          </el-col>
        </el-row>
        <el-form-item v-if="form.modelType !== 'vision'" label="设为默认" prop="isDefault">
          <el-switch v-model="form.isDefault" active-value="Y" inactive-value="N" />
          <span class="form-tip inline">开启后 AI 生成流程图使用该配置；全局只有一条默认对话配置。</span>
        </el-form-item>
        <el-form-item v-else label="默认标记">
          <span class="form-tip">图片识别配置独立于默认对话配置，无需设为默认；启用后自动用于图片文字识别。</span>
        </el-form-item>
        <el-form-item label="备注" prop="remark">
          <el-input v-model="form.remark" type="textarea" :rows="2" placeholder="用途说明、额度提醒等" maxlength="500" show-word-limit />
        </el-form-item>
      </el-form>
      <div slot="footer" class="dialog-footer">
        <el-button type="primary" :loading="submitLoading" @click="submitForm">确 定</el-button>
        <el-button @click="open = false">取 消</el-button>
      </div>
    </el-dialog>
  </div>
</template>

<script>
import {
  listAiModel,
  getAiModel,
  addAiModel,
  updateAiModel,
  delAiModel,
  changeAiModelStatus,
  testAiModel
} from "@/api/system/aiModel";
import { checkPermi } from "@/utils/permission";

/** 各平台常用地址与模型，选择平台后自动填充，减少手填错误 */
const PLATFORM_PRESET = {
  deepseek: { baseUrl: "https://api.deepseek.com/v1", model: "deepseek-chat", vision: "" },
  openai: { baseUrl: "https://api.openai.com/v1", model: "gpt-4o-mini", vision: "gpt-4o" },
  qwen: { baseUrl: "https://dashscope.aliyuncs.com/compatible-mode/v1", model: "qwen-plus", vision: "qwen-vl-max" },
  moonshot: { baseUrl: "https://api.moonshot.cn/v1", model: "moonshot-v1-8k", vision: "" },
  zhipu: { baseUrl: "https://open.bigmodel.cn/api/paas/v4", model: "glm-4-flash", vision: "glm-4v-plus" },
  custom: { baseUrl: "", model: "", vision: "" }
};

export default {
  name: "AiModelConfig",
  dicts: ["sys_ai_platform"],
  data() {
    return {
      // 遮罩层
      loading: true,
      // 提交中
      submitLoading: false,
      // 选中数组
      ids: [],
      // 非单个禁用
      single: true,
      // 非多个禁用
      multiple: true,
      // 显示搜索条件
      showSearch: true,
      // 总条数
      total: 0,
      // 表格数据
      configList: [],
      // 测试中的行
      testing: {},
      // 弹窗
      title: "",
      open: false,
      // 查询参数
      queryParams: {
        pageNum: 1,
        pageSize: 10,
        configName: null,
        platform: null,
        modelType: null,
        status: null
      },
      // 表单参数
      form: {},
      // 表单校验
      rules: {
        configName: [
          { required: true, message: "配置名称不能为空", trigger: "blur" },
          { max: 100, message: "配置名称不能超过100个字符", trigger: "blur" }
        ],
        platform: [{ required: true, message: "请选择平台类型", trigger: "change" }],
        modelType: [{ required: true, message: "请选择用途", trigger: "change" }],
        baseUrl: [
          { required: true, message: "接口地址不能为空", trigger: "blur" },
          {
            pattern: /^https?:\/\/[^\s]+$/i,
            message: "请输入以 http:// 或 https:// 开头的完整地址",
            trigger: "blur"
          }
        ],
        model: [{ required: true, message: "模型名称不能为空", trigger: "blur" }],
        apiKey: [{ required: true, message: "请输入 API 密钥", trigger: "blur" }],
        timeout: [{ type: "number", min: 10, max: 600, message: "超时时间需在 10 ~ 600 秒之间", trigger: "blur" }]
      }
    };
  },
  computed: {
    hasPermi() {
      return checkPermi(["system:aiModel:edit"]);
    }
  },
  created() {
    this.getList();
  },
  methods: {
    /** 查询列表 */
    getList() {
      this.loading = true;
      listAiModel(this.queryParams)
        .then((res) => {
          this.configList = res.rows;
          this.total = res.total;
        })
        .finally(() => {
          this.loading = false;
        });
    },
    /** 搜索 */
    handleQuery() {
      this.queryParams.pageNum = 1;
      this.getList();
    },
    /** 重置 */
    resetQuery() {
      this.resetForm("queryForm");
      this.handleQuery();
    },
    /** 多选 */
    handleSelectionChange(selection) {
      this.ids = selection.map((item) => item.configId);
      this.single = selection.length !== 1;
      this.multiple = !selection.length;
    },
    /** 重置表单 */
    reset() {
      this.form = {
        configId: null,
        configName: null,
        platform: "deepseek",
        modelType: "chat",
        baseUrl: PLATFORM_PRESET.deepseek.baseUrl,
        model: PLATFORM_PRESET.deepseek.model,
        apiKey: null,
        keyMask: null,
        timeout: 120,
        isDefault: "N",
        status: "0",
        remark: null
      };
      this.rules.apiKey[0].required = true;
      this.resetForm("form");
    },
    /** 新增 */
    handleAdd() {
      this.reset();
      this.open = true;
      this.title = "新增大模型配置";
    },
    /** 修改 */
    handleUpdate(row) {
      this.reset();
      const configId = row.configId || this.ids[0];
      getAiModel(configId).then((res) => {
        this.form = res.data || {};
        // 密钥不回显，编辑时留空即保持原值
        this.form.apiKey = null;
        this.rules.apiKey[0].required = false;
        this.open = true;
        this.title = "修改大模型配置";
      });
    },
    /** 平台切换时填充默认地址与模型 */
    handlePlatformChange(platform) {
      const preset = PLATFORM_PRESET[platform];
      if (!preset) {
        return;
      }
      const allPresetUrls = Object.values(PLATFORM_PRESET).map((item) => item.baseUrl);
      if (!this.form.baseUrl || allPresetUrls.includes(this.form.baseUrl)) {
        this.form.baseUrl = preset.baseUrl;
      }
      const allPresetModels = Object.values(PLATFORM_PRESET).flatMap((item) =>
        [item.model, item.vision].filter(Boolean)
      );
      if (!this.form.model || allPresetModels.includes(this.form.model)) {
        this.form.model = (this.form.modelType === "vision" && preset.vision) ? preset.vision : preset.model;
      }
    },
    /** 用途切换：把模型名换成对应用途的推荐值 */
    handleModelTypeChange(modelType) {
      const preset = PLATFORM_PRESET[this.form.platform];
      if (preset) {
        const recommended = modelType === "vision" ? preset.vision : preset.model;
        if (recommended) {
          this.form.model = recommended;
        }
      }
      if (modelType === "vision") {
        this.form.isDefault = "N";
      }
    },
    /** 提交 */
    submitForm() {
      this.$refs["form"].validate((valid) => {
        if (!valid) {
          return;
        }
        const data = Object.assign({}, this.form);
        // 停用或图片识别用途的配置不作为默认
        if (data.status === "1" || data.modelType === "vision") {
          data.isDefault = "N";
        }
        data.apiKey = data.apiKey ? data.apiKey.trim() : "";
        if (data.apiKey) {
          data.apiKey = data.apiKey.replace(/\s/g, "");
        }
        this.submitLoading = true;
        const request = data.configId ? updateAiModel(data) : addAiModel(data);
        request
          .then((res) => {
            this.$modal.msgSuccess(data.configId ? "修改成功" : "新增成功");
            this.open = false;
            this.getList();
          })
          .finally(() => {
            this.submitLoading = false;
          });
      });
    },
    /** 删除 */
    handleDelete(row) {
      const configIds = row.configId ? [row.configId] : this.ids;
      this.$modal
        .confirm('确认删除配置"' + (row.configName || configIds.join(",")) + '"吗？删除后使用该密钥的功能将回落到其它配置。')
        .then(() => delAiModel(configIds.join(",")))
        .then(() => {
          this.getList();
          this.$modal.msgSuccess("删除成功");
        })
        .catch(() => {});
    },
    /** 状态切换 */
    handleStatusChange(row) {
      const text = row.status === "0" ? "启用" : "停用";
      changeAiModelStatus(row.configId, row.status)
        .then(() => {
          this.$modal.msgSuccess(text + "成功");
          this.getList();
        })
        .catch(() => {
          row.status = row.status === "0" ? "1" : "0";
        });
    },
    /** 测试连通性 */
    handleTest(row) {
      this.$set(this.testing, row.configId, true);
      testAiModel(row.configId)
        .then((res) => {
          const data = res.data || {};
          const message = data.message || res.msg || "测试完成";
          if (data.success) {
            this.$modal.msgSuccess(message + (data.elapsed ? "（耗时 " + data.elapsed + "ms）" : ""));
          } else {
            this.$modal.msgError(message);
          }
        })
        .catch(() => {})
        .finally(() => {
          this.$set(this.testing, row.configId, false);
        });
    },
    /** 弹窗关闭后清理表单状态 */
    handleDialogClosed() {
      this.reset();
    }
  }
};
</script>

<style scoped>
.mb8 {
  margin-bottom: 8px;
}
.key-mask {
  font-family: Consolas, Monaco, monospace;
  color: #606266;
  letter-spacing: 0.5px;
}
.text-muted {
  color: #c0c4cc;
}
.status-text {
  margin-left: 6px;
  font-size: 12px;
  color: #909399;
}
.form-tip {
  font-size: 12px;
  color: #909399;
  line-height: 18px;
}
.form-tip.inline {
  margin-left: 10px;
}
</style>
