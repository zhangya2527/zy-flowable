<template>
  <div class="app-container tree-sidebar-manage-wrap">
    <tree-panel
      title="组织机构"
      :tree-data="orgTreeOptions"
      search-placeholder="请输入公司 / 部门 / 职位 / 人员"
      storage-key="dept-sidebar-width"
      :defaultExpandAll="false"
      :default-expanded-keys="defaultExpandedOrgKeys"
      @node-click="handleNodeClick"
      @refresh="getOrgTree"
      ref="deptTreeRef"
    >
      <template #node="{ node, data }">
        <i :class="orgNodeIcon(data)" class="node-icon" />
        <span class="node-label" :title="node.label">{{ node.label }}</span>
      </template>
    </tree-panel>
    <div class="tree-sidebar-content">
      <div class="content-inner">
        <el-form :model="queryParams" ref="queryForm" size="small" :inline="true" v-show="showSearch" label-width="68px">
          <el-form-item label="员工工号" prop="userName">
            <el-input v-model="queryParams.userName" placeholder="请输入员工工号" clearable style="width: 240px" @keyup.enter.native="handleQuery" />
          </el-form-item>
          <el-form-item label="员工姓名" prop="nickName">
            <el-input v-model="queryParams.nickName" placeholder="请输入员工姓名" clearable style="width: 240px" @keyup.enter.native="handleQuery" />
          </el-form-item>
          <el-form-item label="英文名称" prop="enName">
            <el-input v-model="queryParams.enName" placeholder="请输入英文名称" clearable style="width: 240px" @keyup.enter.native="handleQuery" />
          </el-form-item>
          <el-form-item label="企业微信id" prop="wecomId">
            <el-input v-model="queryParams.wecomId" placeholder="请输入企业微信id" clearable style="width: 240px" @keyup.enter.native="handleQuery" />
          </el-form-item>
          <el-form-item label="手机号码" prop="phonenumber">
            <el-input v-model="queryParams.phonenumber" placeholder="请输入手机号码" clearable style="width: 240px" @keyup.enter.native="handleQuery" />
          </el-form-item>
          <el-form-item label="状态" prop="status">
            <el-select v-model="queryParams.status" placeholder="用户状态" clearable style="width: 240px">
              <el-option v-for="dict in dict.type.sys_normal_disable" :key="dict.value" :label="dict.label" :value="dict.value" />
            </el-select>
          </el-form-item>
          <el-form-item label="创建时间">
            <el-date-picker v-model="dateRange" style="width: 240px" value-format="yyyy-MM-dd" type="daterange" range-separator="-" start-placeholder="开始日期" end-placeholder="结束日期"></el-date-picker>
          </el-form-item>
          <el-form-item>
            <el-button type="primary" icon="el-icon-search" size="mini" @click="handleQuery">搜索</el-button>
            <el-button icon="el-icon-refresh" size="mini" @click="resetQuery">重置</el-button>
          </el-form-item>
        </el-form>

        <el-row :gutter="10" class="mb8">
          <el-col :span="1.5">
            <el-button type="primary" plain icon="el-icon-plus" size="mini" @click="handleAdd" v-hasPermi="['system:user:add']">新增</el-button>
          </el-col>
          <el-col :span="1.5">
            <el-button type="success" plain icon="el-icon-edit" size="mini" :disabled="single" @click="handleUpdate" v-hasPermi="['system:user:edit']">修改</el-button>
          </el-col>
          <el-col :span="1.5">
            <el-button type="danger" plain icon="el-icon-delete" size="mini" :disabled="multiple" @click="handleDelete" v-hasPermi="['system:user:remove']">删除</el-button>
          </el-col>
          <el-col :span="1.5">
            <el-button type="info" plain icon="el-icon-upload2" size="mini" @click="handleImport" v-hasPermi="['system:user:import']">导入</el-button>
          </el-col>
          <el-col :span="1.5">
            <el-button type="warning" plain icon="el-icon-download" size="mini" @click="handleExport" v-hasPermi="['system:user:export']">导出</el-button>
          </el-col>
          <el-col :span="1.5">
            <el-button class="sync-api-trigger" plain icon="el-icon-link" size="mini" @click="openSyncApi">同步接口</el-button>
          </el-col>
          <right-toolbar :showSearch.sync="showSearch" @queryTable="getList" :columns="columns"></right-toolbar>
        </el-row>

        <el-table v-loading="loading" :data="userList" @selection-change="handleSelectionChange">
          <el-table-column type="selection" width="50" align="center" />
          <el-table-column label="用户编号" align="center" key="userId" prop="userId" v-if="columns.userId.visible" />
          <el-table-column label="员工工号" align="center" key="userName" v-if="columns.userName.visible" :show-overflow-tooltip="true">
            <template slot-scope="scope">
              <a class="link-type" style="cursor:pointer" @click="handleViewData(scope.row)">{{ scope.row.userName }}</a>
            </template>
          </el-table-column>
          <el-table-column label="员工姓名" align="center" key="nickName" prop="nickName" v-if="columns.nickName.visible" :show-overflow-tooltip="true" />
          <el-table-column label="英文名称" align="center" key="enName" prop="enName" v-if="columns.enName.visible" :show-overflow-tooltip="true" />
          <el-table-column label="企业微信id" align="center" key="wecomId" prop="wecomId" v-if="columns.wecomId.visible" :show-overflow-tooltip="true" />
          <el-table-column label="部门" align="center" key="deptName" prop="dept.deptName" v-if="columns.deptName.visible" :show-overflow-tooltip="true" />
          <el-table-column label="默认职位" align="center" key="defaultPositionName" v-if="columns.defaultPositionName.visible" :show-overflow-tooltip="true">
            <template slot-scope="scope">
              <span>{{ defaultPositionName(scope.row) }}</span>
            </template>
          </el-table-column>
          <el-table-column label="手机号码" align="center" key="phonenumber" prop="phonenumber" v-if="columns.phonenumber.visible" width="120" />
          <el-table-column label="状态" align="center" key="status" v-if="columns.status.visible">
            <template slot-scope="scope">
              <el-switch v-model="scope.row.status" active-value="0" inactive-value="1" @change="handleStatusChange(scope.row)"></el-switch>
            </template>
          </el-table-column>
          <el-table-column label="创建时间" align="center" prop="createTime" v-if="columns.createTime.visible" width="160">
            <template slot-scope="scope">
              <span>{{ parseTime(scope.row.createTime) }}</span>
            </template>
          </el-table-column>
          <el-table-column label="操作" align="center" width="160" class-name="small-padding fixed-width">
            <template slot-scope="scope" v-if="scope.row.userId !== 1">
              <el-button size="mini" type="text" icon="el-icon-edit" @click="handleUpdate(scope.row)" v-hasPermi="['system:user:edit']">修改</el-button>
              <el-button size="mini" type="text" icon="el-icon-delete" @click="handleDelete(scope.row)" v-hasPermi="['system:user:remove']">删除</el-button>
              <el-dropdown size="mini" @command="(command) => handleCommand(command, scope.row)" v-hasPermi="['system:user:resetPwd', 'system:user:edit']">
                <el-button size="mini" type="text" icon="el-icon-d-arrow-right">更多</el-button>
                <el-dropdown-menu slot="dropdown">
                  <el-dropdown-item command="handleResetPwd" icon="el-icon-key" v-hasPermi="['system:user:resetPwd']">重置密码</el-dropdown-item>
                  <el-dropdown-item command="handleAuthRole" icon="el-icon-circle-check" v-hasPermi="['system:user:edit']">分配角色</el-dropdown-item>
                </el-dropdown-menu>
              </el-dropdown>
            </template>
          </el-table-column>
        </el-table>
        <pagination v-show="total > 0" :total="total" :page.sync="queryParams.pageNum" :limit.sync="queryParams.pageSize" @pagination="getList" />
      </div>
    </div>

    <!-- 添加或修改用户配置对话框 -->
    <el-dialog :title="title" :visible.sync="open" width="760px" append-to-body class="user-edit-dialog">
      <el-form ref="form" :model="form" :rules="rules" label-width="100px">
        <el-row>
          <el-col :span="12">
            <el-form-item label="员工姓名" prop="nickName">
              <el-input v-model="form.nickName" placeholder="请输入员工姓名" maxlength="30" />
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="手机号码" prop="phonenumber">
              <el-input v-model="form.phonenumber" placeholder="请输入手机号码" maxlength="11" />
            </el-form-item>
          </el-col>
        </el-row>
        <el-row>
          <el-col :span="24">
            <el-form-item label="归属部门" prop="orgNodeId">
              <treeselect v-model="form.orgNodeId" :options="orgTreeOptions" :show-count="true" placeholder="请选择归属部门" @select="handleOrgNodeSelect" />
            </el-form-item>
          </el-col>
        </el-row>
        <el-row>
          <el-col :span="12">
            <el-form-item label="邮箱" prop="email">
              <el-input v-model="form.email" placeholder="请输入邮箱" maxlength="50" />
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="企业微信id" prop="wecomId">
              <el-input v-model="form.wecomId" placeholder="请输入企业微信id" maxlength="64" />
            </el-form-item>
          </el-col>
        </el-row>
        <el-row>
          <el-col :span="12">
            <el-form-item v-if="form.userId == undefined" label="员工工号" prop="userName">
              <el-input v-model="form.userName" placeholder="请输入员工工号" maxlength="30" />
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item v-if="form.userId == undefined" label="用户密码" prop="password" :rules="pwdValidator">
              <el-input v-model="form.password" placeholder="请输入用户密码" type="password" maxlength="20" show-password />
            </el-form-item>
          </el-col>
        </el-row>
        <el-row>
          <el-col :span="12">
            <el-form-item label="用户性别">
              <el-select v-model="form.sex" placeholder="请选择性别">
                <el-option v-for="dict in dict.type.sys_user_sex" :key="dict.value" :label="dict.label" :value="dict.value"></el-option>
              </el-select>
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="状态">
              <el-radio-group v-model="form.status">
                <el-radio v-for="dict in dict.type.sys_normal_disable" :key="dict.value" :label="dict.value">{{ dict.label }}</el-radio>
              </el-radio-group>
            </el-form-item>
          </el-col>
        </el-row>
        <el-row>
          <el-col :span="24">
            <el-form-item label="默认职位" prop="defaultPositionId">
              <el-select
                v-model="form.defaultPositionId"
                filterable
                clearable
                popper-class="user-position-select-popper"
                :filter-method="handlePositionKeyword"
                :placeholder="userPositionOptions.length ? '请选择默认职位 / 输入关键词检索' : '暂无已配置职位，请先在职位管理中配置人员'"
              >
                <el-option
                  v-for="item in visiblePositionOptions"
                  :key="item.positionId"
                  :label="item.positionName"
                  :value="item.positionId"
                  :disabled="item.status == 1"
                >
                  <span>{{ item.positionName }}</span>
                  <span v-if="form.defaultPositionId === item.positionId" class="position-default-badge">默认</span>
                  <span v-if="positionOrgLabel(item)" class="position-option-tip">{{ positionOrgLabel(item) }}</span>
                </el-option>
              </el-select>
            </el-form-item>
          </el-col>
        </el-row>
        <el-row>
          <el-col :span="24">
            <el-form-item label="角色">
              <el-select v-model="form.roleIds" multiple placeholder="请选择角色">
                <el-option v-for="item in roleOptions" :key="item.roleId" :label="item.roleName" :value="item.roleId" :disabled="item.status == 1"></el-option>
              </el-select>
            </el-form-item>
          </el-col>
        </el-row>
        <el-row>
          <el-col :span="24">
            <el-form-item label="备注">
              <el-input v-model="form.remark" type="textarea" placeholder="请输入内容"></el-input>
            </el-form-item>
          </el-col>
        </el-row>
      </el-form>
      <div slot="footer" class="dialog-footer">
        <el-button type="primary" @click="submitForm">确 定</el-button>
        <el-button @click="cancel">取 消</el-button>
      </div>
    </el-dialog>

    <!-- 用户详情抽屉 -->
    <user-view-drawer ref="userViewRef" />
    <!-- 用户导入对话框 -->
    <excel-import-dialog ref="importUserRef" title="用户导入" action="/system/user/importData" template-action="/system/user/importTemplate" template-file-name="user_template" update-support-label="是否更新已经存在的用户数据" @success="getList" />
    <!-- 同步接口对话框 -->
    <sync-api-dialog :visible.sync="syncApiOpen" />
  </div>
</template>

<script>
import { listUser, getUser, delUser, addUser, updateUser, resetUserPwd, changeUserStatus, userOrgTree } from "@/api/system/user"
import { configuredPositionSelect } from "@/api/system/position"
import Treeselect from "@riophae/vue-treeselect"
import "@riophae/vue-treeselect/dist/vue-treeselect.css"
import TreePanel from "@/components/TreePanel"
import ExcelImportDialog from "@/components/ExcelImportDialog"
import UserViewDrawer from "./view"
import passwordRule from "@/utils/passwordRule"
import SyncApiDialog from "./components/SyncApiDialog"

export default {
  name: "User",
  mixins: [passwordRule],
  dicts: ['sys_normal_disable', 'sys_user_sex'],
  components: { Treeselect, TreePanel, ExcelImportDialog, UserViewDrawer, SyncApiDialog },
  data() {
    return {
      // 遮罩层
      loading: true,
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
      // 用户表格数据
      userList: null,
      // 弹出层标题
      title: "",
      // 左侧组织机构树（与最新组织树结构一致）
      orgTreeOptions: [],
      defaultExpandedOrgKeys: [],
      // 是否显示弹出层
      open: false,
      // 是否显示同步接口对话框
      syncApiOpen: false,
      // 默认密码
      initPassword: undefined,
      // 日期范围
      dateRange: [],
      // 默认职位选项全集（来源：职位管理 → 配置人员 已绑定人员的职位，供列表列名称回显）
      positionOptions: [],
      // 当前编辑用户在职位管理中已配置的职位（默认职位下拉候选）
      userPositionOptions: [],
      // 职位关键词检索
      positionKeyword: '',
      // 角色选项
      roleOptions: [],
      // 表单参数
      form: {},
      // 查询参数
      queryParams: {
        pageNum: 1,
        pageSize: 10,
        userName: undefined,
        nickName: undefined,
        enName: undefined,
        empNo: undefined,
        wecomId: undefined,
        phonenumber: undefined,
        status: undefined,
        deptId: undefined,
        orgNodeId: undefined,
        userId: undefined
      },
      // 列信息
      columns: {
        userId: { label: '用户编号', visible: true },
        userName: { label: '员工工号', visible: true },
        nickName: { label: '员工姓名', visible: true },
        enName: { label: '英文名称', visible: true },
        wecomId: { label: '企业微信id', visible: true },
        deptName: { label: '部门', visible: true },
        defaultPositionName: { label: '默认职位', visible: true },
        phonenumber: { label: '手机号码', visible: true },
        status: { label: '状态', visible: true },
        createTime: { label: '创建时间', visible: true }
      },
      // 表单校验
      rules: {
        userName: [
          { required: true, message: "员工工号不能为空", trigger: "blur" },
          { min: 2, max: 20, message: '员工工号长度必须介于 2 和 20 之间', trigger: 'blur' }
        ],
        nickName: [
          { required: true, message: "员工姓名不能为空", trigger: "blur" }
        ],
        wecomId: [
          { max: 64, message: '企业微信id长度不能超过 64 个字符', trigger: 'blur' }
        ],
        email: [
          {
            type: "email",
            message: "请输入正确的邮箱地址",
            trigger: ["blur", "change"]
          }
        ],
        phonenumber: [
          {
            pattern: /^1[3|4|5|6|7|8|9][0-9]\d{8}$/,
            message: "请输入正确的手机号码",
            trigger: "blur"
          }
        ]
      }
    }
  },
  computed: {
    /** 默认职位下拉候选：仅当前用户在「职位管理 → 配置人员」中已配置的职位，叠加关键词检索 */
    visiblePositionOptions() {
      const kw = (this.positionKeyword || '').trim().toLowerCase()
      if (!kw) return this.userPositionOptions
      return this.userPositionOptions.filter(p => {
        const text = [p.positionName, p.parentName, p.parentNameSnapshot, p.deptName, p.companyName, p.remark]
          .filter(Boolean).join(' ').toLowerCase()
        return text.includes(kw)
      })
    }
  },
  created() {
    this.getList()
    this.getOrgTree()
    this.getPositionOptions()
    this.getConfigKey("sys.user.initPassword").then(response => {
      this.initPassword = response.msg
    })
  },
  methods: {
    /** 查询用户列表 */
    getList() {
      this.loading = true
      listUser(this.addDateRange(this.queryParams, this.dateRange)).then(response => {
        this.userList = response.rows
        this.total = response.total
        this.loading = false
      })
    },
    /** 查询左侧组织机构树（与最新组织树结构完全一致，顶部增加「全部员工」入口） */
    getOrgTree() {
      userOrgTree().then(response => {
        const tree = response.data || []
        this.orgTreeOptions = [
          { id: 'all', label: '全部员工', type: 'all', level: 0, selectable: true, children: [] },
          ...tree
        ]
        this.defaultExpandedOrgKeys = tree.filter(n => n.level === 1).map(n => n.id)
      })
    },
    // 组织树节点图标：全部/公司/部门/职位/人员分层区分
    orgNodeIcon(data) {
      switch (data.type) {
        case 'all': return 'el-icon-user-solid'
        case 'company': return 'el-icon-office-building'
        case 'dept': return 'el-icon-folder'
        case 'position': return 'el-icon-document'
        case 'user': return 'el-icon-user'
        default:
          return data.children && data.children.length ? 'el-icon-folder' : 'el-icon-document'
      }
    },
    /** 加载默认职位列表全集（仅「职位管理 → 配置人员」中配置过人员的职位，用于列表名称回显） */
    getPositionOptions() {
      return configuredPositionSelect().then(response => {
        this.positionOptions = response.data || []
      })
    },
    /** 加载当前编辑用户已配置的职位（默认职位下拉候选） */
    loadUserPositionOptions(userId) {
      this.positionKeyword = ''
      if (userId == null) {
        this.userPositionOptions = []
        return Promise.resolve()
      }
      return configuredPositionSelect(userId).then(response => {
        const options = response.data || []
        this.userPositionOptions = options
        if (this.form.defaultPositionId != null && options.length && !options.some(p => p.positionId === this.form.defaultPositionId)) {
          this.$set(this.form, 'defaultPositionId', undefined)
        }
      }).catch(() => {
        this.userPositionOptions = []
      })
    },
    // 默认职位选项右侧：当前职位对应的公司与部门
    positionOrgLabel(item) {
      if (!item) return ''
      return [item.companyName, item.deptName].filter(Boolean).join(' / ')
    },
    // 用户列表默认职位展示名称
    defaultPositionName(row) {
      if (!row || row.defaultPositionId == null) return ''
      const item = this.positionOptions.find(p => p.positionId === row.defaultPositionId)
      return item ? item.positionName : ''
    },
    // 默认职位关键词实时模糊检索（Element UI filter-method 回调）
    handlePositionKeyword(query) {
      this.positionKeyword = query || ''
    },
    // 表单「归属部门」选择最新组织树节点：同步映射旧 dept_id 以兼容数据范围权限
    handleOrgNodeSelect(node) {
      if (!node) return
      if (node.queryDeptId) {
        this.form.deptId = node.queryDeptId
      } else if (!this.form.userId) {
        this.form.deptId = undefined
      }
    },
    findOrgNode(nodes, id) {
      for (const node of nodes || []) {
        if (node.id === id) return node
        const hit = this.findOrgNode(node.children, id)
        if (hit) return hit
      }
      return null
    },
    findOrgNodeByLegacyDeptId(nodes, deptId) {
      for (const node of nodes || []) {
        if (node.queryDeptId === deptId) return node.id
        const hit = this.findOrgNodeByLegacyDeptId(node.children, deptId)
        if (hit) return hit
      }
      return undefined
    },
    // 节点单击事件：按最新组织树节点及其子树筛选用户列表；「全部员工」清空组织筛选
    handleNodeClick(data) {
      if (data.id === 'all') {
        this.queryParams.orgNodeId = undefined
        this.queryParams.deptId = undefined
        this.queryParams.userId = undefined
      } else {
        this.queryParams.orgNodeId = data.id
        this.queryParams.deptId = undefined
        this.queryParams.userId = undefined
      }
      this.handleQuery()
    },
    // 用户状态修改
    handleStatusChange(row) {
      let text = row.status === "0" ? "启用" : "停用"
      this.$modal.confirm('确认要"' + text + '""' + row.userName + '"用户吗？').then(function() {
        return changeUserStatus(row.userId, row.status)
      }).then(() => {
        this.$modal.msgSuccess(text + "成功")
      }).catch(function() {
        row.status = row.status === "0" ? "1" : "0"
      })
    },
    // 取消按钮
    cancel() {
      this.open = false
      this.reset()
    },
    // 表单重置
    reset() {
      this.form = {
        userId: undefined,
        deptId: undefined,
        orgNodeId: undefined,
        defaultPositionId: undefined,
        userName: undefined,
        nickName: undefined,
        wecomId: undefined,
        password: undefined,
        phonenumber: undefined,
        email: undefined,
        sex: undefined,
        status: "0",
        remark: undefined,
        postIds: [],
        roleIds: []
      }
      this.positionKeyword = ''
      this.userPositionOptions = []
      this.resetForm("form")
    },
    /** 搜索按钮操作 */
    handleQuery() {
      this.queryParams.pageNum = 1
      this.getList()
    },
    /** 重置按钮操作 */
    resetQuery() {
      this.dateRange = []
      this.resetForm("queryForm")
      this.queryParams.deptId = undefined
      this.queryParams.orgNodeId = undefined
      this.queryParams.userId = undefined
      this.$refs.deptTreeRef.setCurrentKey(null)
      this.handleQuery()
    },
    // 多选框选中数据
    handleSelectionChange(selection) {
      this.ids = selection.map(item => item.userId)
      this.single = selection.length != 1
      this.multiple = !selection.length
    },
    // 更多操作触发
    handleCommand(command, row) {
      switch (command) {
        case "handleResetPwd":
          this.handleResetPwd(row)
          break
        case "handleAuthRole":
          this.handleAuthRole(row)
          break
        default:
          break
      }
    },
    /** 新增按钮操作 */
    handleAdd() {
      this.reset()
      getUser().then(response => {
        this.postOptions = response.posts
        this.roleOptions = response.roles
        this.open = true
        this.title = "添加用户"
        this.form.password = this.initPassword
      })
    },
    /** 修改按钮操作 */
    handleUpdate(row) {
      this.reset()
      const userId = row.userId || this.ids
      getUser(userId).then(response => {
        this.form = response.data
        if (!this.form.orgNodeId && this.form.deptId) {
          this.$set(this.form, "orgNodeId", this.findOrgNodeByLegacyDeptId(this.orgTreeOptions, this.form.deptId))
        }
        this.postOptions = response.posts
        this.roleOptions = response.roles
        this.$set(this.form, "postIds", response.postIds)
        this.$set(this.form, "defaultPositionId", response.data.defaultPositionId || undefined)
        this.$set(this.form, "roleIds", response.roleIds)
        this.open = true
        this.title = "修改用户"
        this.form.password = ""
        this.loadUserPositionOptions(Array.isArray(userId) ? userId[0] : userId)
      })
    },
    /** 重置密码按钮操作 */
    handleResetPwd(row) {
      this.$prompt(`请输入「${row.userName}」的新密码`, "重置密码", {
        confirmButtonText: "确定",
        cancelButtonText: "取消",
        closeOnClickModal: false,
        inputValidator: this.pwdPromptValidator
      }).then(({ value }) => {
        resetUserPwd(row.userId, value).then(() => {
          this.$modal.msgSuccess("修改成功，新密码是：" + value)
        })
      }).catch(() => {})
    },
    /** 分配角色操作 */
    handleAuthRole(row) {
      const userId = row.userId
      this.$router.push("/system/user-auth/role/" + userId)
    },
    /** 提交按钮 */
    submitForm() {
      this.$refs["form"].validate(valid => {
        if (valid) {
          if (this.form.userId != undefined) {
            updateUser(this.form).then(() => {
              this.$modal.msgSuccess("修改成功")
              this.open = false
              this.getList()
            })
          } else {
            addUser(this.form).then(() => {
              this.$modal.msgSuccess("新增成功")
              this.open = false
              this.getList()
            })
          }
        }
      })
    },
    /** 删除按钮操作 */
    handleDelete(row) {
      const userIds = row.userId || this.ids
      this.$modal.confirm('是否确认删除用户编号为"' + userIds + '"的数据项？').then(function() {
        return delUser(userIds)
      }).then(() => {
        this.getList()
        this.$modal.msgSuccess("删除成功")
      }).catch(() => {})
    },
    /** 导出按钮操作 */
    handleExport() {
      this.download('system/user/export', {
        ...this.queryParams
      }, `user_${new Date().getTime()}.xlsx`)
    },
    /** 详情按钮操作 */
    handleViewData(row) {
      this.$refs.userViewRef.open(row.userId)
    },
    /** 导入按钮操作 */
    handleImport() {
      this.$refs.importUserRef.open()
    },
    /** 同步接口按钮操作 */
    openSyncApi() {
      this.syncApiOpen = true
    }
  }
}
</script>

<style scoped lang="scss">
/* 同步接口次按钮：白底 #D9D9D9 边框，hover 转 #1677FF（覆盖全局 #1890ff） */
.sync-api-trigger.el-button--default.is-plain {
  color: rgba(0, 0, 0, 0.88);
  background-color: #fff;
  border-color: #d9d9d9;
  font-weight: 400;

  &:hover,
  &:focus {
    color: #1677ff;
    background-color: #fff;
    border-color: #1677ff;
  }
}

/* 左侧组织机构树四层图标配色（仅用户管理页生效） */
.tree-sidebar-manage-wrap {
  ::v-deep .el-icon-office-building.node-icon {
    color: #409eff !important;
  }
  ::v-deep .el-icon-folder.node-icon {
    color: #f5a623 !important;
  }
  ::v-deep .el-icon-user.node-icon {
    color: #909399 !important;
  }
}

/* 用户表单选择框加宽：归属部门树、职位、角色均整行显示 */
.user-edit-dialog {
  ::v-deep .el-form-item__content {
    .el-select,
    .vue-treeselect {
      width: 100%;
    }
    .vue-treeselect__control {
      min-height: 32px;
      width: 100%;
    }
    .vue-treeselect__single-value,
    .vue-treeselect__placeholder {
      line-height: 30px;
    }
  }
}

/* 默认职位下拉项右侧：公司 / 部门 */
.position-option-tip {
  float: right;
  margin-left: 12px;
  color: #909399;
  font-size: 12px;
  max-width: 460px;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}
/* 当前用户的默认职位标记 */
.position-default-badge {
  display: inline-block;
  margin-left: 8px;
  padding: 0 6px;
  border-radius: 3px;
  background: #409EFF;
  color: #fff;
  font-size: 11px;
  line-height: 18px;
  vertical-align: middle;
}
</style>

<style lang="scss">
/* 默认职位下拉弹层加宽，便于阅读职位名与公司/部门 */
.user-position-select-popper {
  min-width: 680px !important;
}
</style>
