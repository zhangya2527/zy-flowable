<template>
  <div class="app-container">
    <el-form :model="queryParams" ref="queryForm" size="small" :inline="true" v-show="showSearch" label-width="90px">
      <el-form-item label="职位名" prop="positionName">
        <el-input
          v-model="queryParams.positionName"
          placeholder="请输入职位名"
          clearable
          style="width: 130px"
          @keyup.enter.native="handleQuery"
        />
      </el-form-item>
      <el-form-item label="上级职位" prop="parentName">
        <el-input
          v-model="queryParams.parentName"
          placeholder="请输入上级职位"
          clearable
          style="width: 130px"
          @keyup.enter.native="handleQuery"
        />
      </el-form-item>
      <el-form-item label="部门名称" prop="deptName">
        <el-input
          v-model="queryParams.deptName"
          placeholder="请输入部门名称"
          clearable
          style="width: 130px"
          @keyup.enter.native="handleQuery"
        />
      </el-form-item>
      <el-form-item label="公司名称" prop="companyName">
        <el-input
          v-model="queryParams.companyName"
          placeholder="请输入公司名称"
          clearable
          style="width: 160px"
          @keyup.enter.native="handleQuery"
        />
      </el-form-item>
      <el-form-item label="对应员工" prop="employeeNames">
        <el-input
          v-model="queryParams.employeeNames"
          placeholder="请输入员工姓名"
          clearable
          style="width: 140px"
          @keyup.enter.native="handleQuery"
        />
      </el-form-item>
      <el-form-item label="是否为虚拟" prop="isVirtual">
        <el-select v-model="queryParams.isVirtual" placeholder="全部" clearable style="width: 100px">
          <el-option label="是" value="1" />
          <el-option label="否" value="0" />
        </el-select>
      </el-form-item>
      <el-form-item>
        <el-button type="primary" icon="el-icon-search" size="mini" @click="handleQuery">查询</el-button>
        <el-button icon="el-icon-refresh" size="mini" @click="resetQuery">重置</el-button>
      </el-form-item>
    </el-form>

    <el-row :gutter="10" class="mb8">
      <el-col :span="1.5">
        <el-button
          type="primary"
          plain
          icon="el-icon-plus"
          size="mini"
          @click="handleAdd"
          v-hasPermi="['system:position:add']"
        >添加</el-button>
      </el-col>
      <el-col :span="1.5">
        <el-button
          type="danger"
          plain
          icon="el-icon-delete"
          size="mini"
          :disabled="multiple"
          @click="handleDelete"
          v-hasPermi="['system:position:remove']"
        >批量删除</el-button>
      </el-col>
      <el-col :span="1.5">
        <el-button
          icon="el-icon-refresh"
          size="mini"
          @click="getList"
        >刷新</el-button>
      </el-col>
      <right-toolbar :showSearch.sync="showSearch" @queryTable="getList" />
    </el-row>

    <el-table
      v-loading="loading"
      :data="positionList"
      border
      @selection-change="handleSelectionChange"
    >
      <el-table-column type="selection" width="46" align="center" />
      <el-table-column label="职位名" prop="positionName" min-width="150" />
      <el-table-column label="上级职位" prop="parentName" min-width="120">
        <template slot-scope="scope">
          <span>{{ scope.row.parentName || '-' }}</span>
        </template>
      </el-table-column>
      <el-table-column label="部门名称" prop="deptName" min-width="130">
        <template slot-scope="scope">
          <span>{{ scope.row.deptName || '-' }}</span>
        </template>
      </el-table-column>
      <el-table-column label="公司名称" prop="companyName" min-width="240">
        <template slot-scope="scope">
          <span>{{ scope.row.companyName || '-' }}</span>
        </template>
      </el-table-column>
      <el-table-column label="对应员工" prop="employeeNames" min-width="150">
        <template slot-scope="scope">
          <span>{{ scope.row.employeeNames || '-' }}</span>
        </template>
      </el-table-column>
      <el-table-column label="是否为虚拟" prop="isVirtual" width="100" align="center">
        <template slot-scope="scope">
          <el-tag size="mini" :type="scope.row.isVirtual === '1' ? 'warning' : 'info'" effect="plain">
            {{ scope.row.isVirtual === '1' ? '是' : '否' }}
          </el-tag>
        </template>
      </el-table-column>
      <el-table-column label="操作" width="220" align="center" class-name="small-padding fixed-width">
        <template slot-scope="scope">
          <el-button
            type="text"
            size="mini"
            @click="handleConfigUsers(scope.row)"
            v-hasPermi="['system:position:user']"
          >配置人员</el-button>
          <el-button
            type="text"
            size="mini"
            icon="el-icon-edit"
            @click="handleUpdate(scope.row)"
            v-hasPermi="['system:position:edit']"
          >编辑</el-button>
          <el-button
            type="text"
            size="mini"
            icon="el-icon-delete"
            class="text-danger"
            @click="handleDelete(scope.row)"
            v-hasPermi="['system:position:remove']"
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

    <!-- 添加或修改职位弹窗 -->
    <el-dialog :title="title" :visible.sync="open" width="620px" append-to-body :close-on-click-modal="false">
      <el-form ref="form" :model="form" :rules="rules" label-width="100px" size="small">
        <el-form-item label="职位名" prop="positionName">
          <el-input v-model="form.positionName" placeholder="请输入职位名" maxlength="100" />
        </el-form-item>
        <el-form-item label="上级职位" prop="parentId">
          <el-select v-model="form.parentId" placeholder="无上级职位" clearable filterable style="width: 100%">
            <el-option label="无上级职位" :value="0" />
            <el-option
              v-for="item in parentOptions"
              :key="item.positionId"
              :label="item.positionName"
              :value="item.positionId"
              :disabled="form.positionId && item.positionId === form.positionId"
            />
          </el-select>
        </el-form-item>
        <el-form-item label="所属公司" prop="companyId">
          <el-select v-model="form.companyId" placeholder="请选择所属公司（可选）" clearable style="width: 100%">
            <el-option
              v-for="item in companyOptions"
              :key="item.id"
              :label="item.compName"
              :value="item.id"
            />
          </el-select>
        </el-form-item>
        <el-form-item label="所属部门" prop="deptId">
          <el-select
            v-model="form.deptId"
            filterable
            clearable
            placeholder="请选择所属部门（可选）"
            style="width: 100%"
          >
            <el-option
              v-for="item in deptOptions"
              :key="item.id"
              :label="item.companyName ? item.deptName + '（' + item.companyName + '）' : item.deptName"
              :value="item.id"
            />
          </el-select>
        </el-form-item>
        <el-form-item label="是否为虚拟" prop="isVirtual">
          <el-radio-group v-model="form.isVirtual">
            <el-radio label="0">否</el-radio>
            <el-radio label="1">是</el-radio>
          </el-radio-group>
        </el-form-item>
        <el-form-item label="显示顺序" prop="orderNum">
          <el-input-number v-model="form.orderNum" :min="0" :max="9999" controls-position="right" />
        </el-form-item>
        <el-form-item label="状态" prop="status">
          <el-radio-group v-model="form.status">
            <el-radio label="0">正常</el-radio>
            <el-radio label="1">停用</el-radio>
          </el-radio-group>
        </el-form-item>
        <el-form-item label="备注" prop="remark">
          <el-input v-model="form.remark" type="textarea" :rows="2" placeholder="请输入备注" maxlength="500" />
        </el-form-item>
      </el-form>
      <div slot="footer" class="dialog-footer">
        <el-button size="small" @click="cancel">取 消</el-button>
        <el-button type="primary" size="small" @click="submitForm">确 定</el-button>
      </div>
    </el-dialog>

    <!-- 配置人员弹窗：人员列表分配（源系统员工列表） -->
    <employee-assign-dialog
      :visible.sync="employeeDialogVisible"
      :position-id="currentPositionId"
      :position-name="currentPositionName"
      @confirm="getList"
    />
  </div>
</template>

<script>
import { listPosition, getPosition, addPosition, updatePosition, delPosition, optionPositionSelect } from '@/api/system/position'
import { listOrgCompanyOptions, listOrgDepartment } from '@/api/flowable/org'
import EmployeeAssignDialog from './EmployeeAssignDialog.vue'

export default {
  name: 'SystemPosition',
  components: { EmployeeAssignDialog },
  data() {
    return {
      loading: true,
      ids: [],
      multiple: true,
      single: true,
      showSearch: true,
      total: 0,
      positionList: [],
      title: '',
      open: false,
      queryParams: {
        pageNum: 1,
        pageSize: 10,
        positionName: null,
        parentName: null,
        deptName: null,
        companyName: null,
        employeeNames: null,
        isVirtual: null
      },
      form: {},
      rules: {
        positionName: [{ required: true, message: '请输入职位名', trigger: 'blur' }],
        isVirtual: [{ required: true, message: '请选择是否为虚拟', trigger: 'change' }]
      },
      deptOptions: [],
      companyOptions: [],
      parentOptions: [],
      employeeDialogVisible: false,
      currentPositionName: '',
      currentPositionId: null
    }
  },
  created() {
    this.getList()
    this.loadOrgTree()
    this.loadParentOptions()
  },
  methods: {
    getList() {
      this.loading = true
      listPosition(this.queryParams).then(response => {
        this.positionList = response.rows || []
        this.total = response.total || 0
        this.loading = false
      }).catch(() => {
        this.loading = false
      })
    },
    loadOrgTree() {
      listOrgCompanyOptions().then(response => {
        this.companyOptions = (response && response.data) || []
      }).catch(() => {
        this.companyOptions = []
      })
      listOrgDepartment({ pageSize: 1000 }).then(response => {
        this.deptOptions = (response && response.data) || []
      }).catch(() => {
        this.deptOptions = []
      })
    },
    loadParentOptions() {
      optionPositionSelect().then(response => {
        this.parentOptions = (response && response.data) || []
      }).catch(() => {
        this.parentOptions = []
      })
    },
    cancel() {
      this.open = false
      this.reset()
    },
    reset() {
      this.form = {
        positionId: null,
        positionName: null,
        parentId: 0,
        deptId: null,
        companyId: null,
        isVirtual: '0',
        orderNum: 0,
        status: '0',
        remark: null
      }
      this.resetForm('form')
    },
    handleQuery() {
      this.queryParams.pageNum = 1
      this.getList()
    },
    resetQuery() {
      this.resetForm('queryForm')
      this.handleQuery()
    },
    handleSelectionChange(selection) {
      this.ids = selection.map(item => item.positionId)
      this.single = selection.length !== 1
      this.multiple = !selection.length
    },
    handleAdd() {
      this.reset()
      this.loadParentOptions()
      this.open = true
      this.title = '添加职位'
    },
    handleUpdate(row) {
      this.reset()
      const positionId = row.positionId || this.ids[0]
      getPosition(positionId).then(response => {
        this.form = Object.assign({}, this.form, response.data || {})
        this.form.parentId = this.form.parentId == null ? 0 : this.form.parentId
        this.form.isVirtual = this.form.isVirtual || '0'
        this.form.status = this.form.status || '0'
        this.open = true
        this.title = '修改职位'
      })
      this.loadParentOptions()
    },
    submitForm() {
      this.$refs['form'].validate(valid => {
        if (!valid) {
          return
        }
        const data = Object.assign({}, this.form)
        if (data.parentId === '') {
          data.parentId = 0
        }
        if (data.positionId != null) {
          updatePosition(data).then(() => {
            this.$modal.msgSuccess('修改成功')
            this.open = false
            this.getList()
            this.loadParentOptions()
          })
        } else {
          addPosition(data).then(() => {
            this.$modal.msgSuccess('新增成功')
            this.open = false
            this.getList()
            this.loadParentOptions()
          })
        }
      })
    },
    handleDelete(row) {
      const positionIds = row.positionId ? [row.positionId] : this.ids
      this.$modal.confirm('是否确认删除所选职位？删除后将同时清除该职位的人员配置，并将其下级职位的上级置空。').then(() => {
        return delPosition(positionIds.join(','))
      }).then(() => {
        this.getList()
        this.loadParentOptions()
        this.$modal.msgSuccess('删除成功')
      }).catch(() => {})
    },
    /** 打开「配置员工」人员列表分配弹窗 */
    handleConfigUsers(row) {
      this.currentPositionId = row.positionId
      this.currentPositionName = row.positionName || ''
      this.employeeDialogVisible = true
    }
  }
}
</script>

<style scoped>
.text-danger {
  color: #f56c6c;
}
</style>
