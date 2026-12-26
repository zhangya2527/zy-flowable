<template>
  <el-dialog
    :title="dialogTitle"
    :visible.sync="dialogVisible"
    width="960px"
    append-to-body
    :close-on-click-modal="false"
    @open="handleOpen"
  >
    <!-- 查询条件：与源系统「配置员工」保持一致 -->
    <el-form :model="queryParams" size="small" :inline="true" label-width="70px" class="employee-query-form">
      <el-form-item label="登录账号">
        <el-input v-model="queryParams.userName" placeholder="请输入登录账号" clearable style="width: 140px" @keyup.enter.native="handleQuery" />
      </el-form-item>
      <el-form-item label="中文名称">
        <el-input v-model="queryParams.nickName" placeholder="请输入中文名称" clearable style="width: 140px" @keyup.enter.native="handleQuery" />
      </el-form-item>
      <el-form-item label="英文名称">
        <el-input v-model="queryParams.enName" placeholder="请输入英文名称" clearable style="width: 130px" @keyup.enter.native="handleQuery" />
      </el-form-item>
      <el-form-item label="员工工号">
        <el-input v-model="queryParams.empNo" placeholder="请输入员工工号" clearable style="width: 140px" @keyup.enter.native="handleQuery" />
      </el-form-item>
      <el-form-item label="状态">
        <el-select v-model="queryParams.assignStatus" placeholder="全部" clearable style="width: 100px">
          <el-option label="已分配" value="Y" />
          <el-option label="未分配" value="N" />
        </el-select>
      </el-form-item>
      <el-form-item>
        <el-button type="primary" icon="el-icon-search" size="mini" @click="handleQuery">查询</el-button>
        <el-button icon="el-icon-refresh" size="mini" @click="resetQuery">重置</el-button>
      </el-form-item>
    </el-form>

    <el-alert
      :title="'已分配 ' + selectedIds.length + ' 人，点击右侧按钮可分配或取消分配，确定后保存'"
      type="info"
      :closable="false"
      show-icon
      class="employee-tip"
    />

    <el-table
      v-loading="loading"
      :data="employeeList"
      border
      size="small"
      max-height="420"
      row-key="userId"
    >
      <el-table-column label="登录账号" prop="userName" min-width="120" show-overflow-tooltip />
      <el-table-column label="中文名称" prop="nickName" min-width="130" show-overflow-tooltip />
      <el-table-column label="英文名称" prop="enName" min-width="120" show-overflow-tooltip>
        <template slot-scope="scope">{{ scope.row.enName || '-' }}</template>
      </el-table-column>
      <el-table-column label="员工工号" prop="empNo" min-width="120" show-overflow-tooltip />
      <el-table-column label="状态" width="100" align="center">
        <template slot-scope="scope">
          <el-tag size="mini" :type="isSelected(scope.row.userId) ? 'success' : 'info'" effect="plain">
            {{ isSelected(scope.row.userId) ? '已分配' : '未分配' }}
          </el-tag>
        </template>
      </el-table-column>
      <el-table-column label="操作" width="130" align="center" class-name="small-padding fixed-width">
        <template slot-scope="scope">
          <el-button
            v-if="!isSelected(scope.row.userId)"
            type="text"
            size="mini"
            icon="el-icon-circle-plus-outline"
            class="text-success"
            @click="handleToggle(scope.row)"
          >分配</el-button>
          <el-button
            v-else
            type="text"
            size="mini"
            icon="el-icon-remove-outline"
            class="text-danger"
            @click="handleToggle(scope.row)"
          >取消分配</el-button>
        </template>
      </el-table-column>
    </el-table>

    <div class="employee-pagination">
      <el-pagination
        background
        :current-page="queryParams.pageNum"
        :page-size="queryParams.pageSize"
        :page-sizes="[12, 30, 50]"
        :total="total"
        layout="total, sizes, prev, pager, next, jumper"
        @size-change="handleSizeChange"
        @current-change="handleCurrentChange"
      />
    </div>

    <div slot="footer" class="dialog-footer">
      <el-button size="small" @click="cancel">取 消</el-button>
      <el-button type="primary" size="small" :loading="saving" @click="submitForm">确 定</el-button>
    </div>
  </el-dialog>
</template>

<script>
import { listPositionEmployees, getPositionUsers, savePositionUsers } from '@/api/system/position'

export default {
  name: 'EmployeeAssignDialog',
  props: {
    visible: {
      type: Boolean,
      default: false
    },
    positionId: {
      type: [Number, String],
      default: null
    },
    positionName: {
      type: String,
      default: ''
    }
  },
  data() {
    return {
      loading: false,
      saving: false,
      total: 0,
      employeeList: [],
      selectedIds: [],
      queryParams: {
        positionId: null,
        pageNum: 1,
        pageSize: 12,
        userName: null,
        nickName: null,
        enName: null,
        empNo: null,
        assignStatus: null
      }
    }
  },
  computed: {
    dialogVisible: {
      get() {
        return this.visible
      },
      set(val) {
        this.$emit('update:visible', val)
      }
    },
    dialogTitle() {
      return this.positionName ? '配置员工 - ' + this.positionName : '配置员工'
    }
  },
  methods: {
    handleOpen() {
      this.queryParams = {
        positionId: this.positionId,
        pageNum: 1,
        pageSize: 12,
        userName: null,
        nickName: null,
        enName: null,
        empNo: null,
        assignStatus: null
      }
      this.selectedIds = []
      this.loadSelectedUsers()
    },
    loadSelectedUsers() {
      if (!this.positionId) {
        this.loadList()
        return
      }
      getPositionUsers(this.positionId).then(response => {
        this.selectedIds = (response && response.data) ? response.data.map(Number) : []
        this.loadList()
      }).catch(() => {
        this.selectedIds = []
        this.loadList()
      })
    },
    loadList() {
      if (!this.positionId) {
        return
      }
      this.loading = true
      this.queryParams.positionId = this.positionId
      listPositionEmployees(this.queryParams).then(response => {
        this.employeeList = response.rows || []
        this.total = response.total || 0
        this.loading = false
      }).catch(() => {
        this.loading = false
      })
    },
    isSelected(userId) {
      return this.selectedIds.indexOf(Number(userId)) >= 0
    },
    handleToggle(row) {
      const uid = Number(row.userId)
      const idx = this.selectedIds.indexOf(uid)
      if (idx >= 0) {
        this.selectedIds.splice(idx, 1)
      } else {
        this.selectedIds.push(uid)
      }
    },
    handleQuery() {
      this.queryParams.pageNum = 1
      this.loadList()
    },
    resetQuery() {
      this.queryParams = {
        positionId: this.positionId,
        pageNum: 1,
        pageSize: 12,
        userName: null,
        nickName: null,
        enName: null,
        empNo: null,
        assignStatus: null
      }
      this.loadList()
    },
    handleSizeChange(val) {
      this.queryParams.pageSize = val
      this.queryParams.pageNum = 1
      this.loadList()
    },
    handleCurrentChange(val) {
      this.queryParams.pageNum = val
      this.loadList()
    },
    cancel() {
      this.dialogVisible = false
    },
    submitForm() {
      if (!this.positionId) {
        this.$modal.msgError('请先选择职位')
        return
      }
      this.saving = true
      savePositionUsers({
        positionId: this.positionId,
        userIds: this.selectedIds
      }).then(() => {
        this.saving = false
        this.$modal.msgSuccess('人员配置已保存')
        this.dialogVisible = false
        this.$emit('confirm')
      }).catch(() => {
        this.saving = false
      })
    }
  }
}
</script>

<style scoped>
.employee-query-form {
  padding: 4px 0 10px;
}
.employee-tip {
  margin-bottom: 10px;
}
.employee-pagination {
  padding-top: 12px;
  text-align: right;
}
.text-success {
  color: #67c23a;
}
.text-danger {
  color: #f56c6c;
}
</style>
