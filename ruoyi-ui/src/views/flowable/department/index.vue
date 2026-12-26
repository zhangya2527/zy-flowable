<template>
  <div class="app-container">
    <el-form :model="queryParams" ref="queryForm" size="small" :inline="true" v-show="showSearch" label-width="80px">
      <el-form-item label="部门名称" prop="deptName">
        <el-input v-model="queryParams.deptName" placeholder="请输入部门名称" clearable
                  style="width: 200px" @keyup.enter.native="handleQuery" />
      </el-form-item>
      <el-form-item label="所属公司" prop="companyId">
        <el-select v-model="queryParams.companyId" placeholder="全部公司" clearable filterable style="width: 260px">
          <el-option v-for="item in companyOptions" :key="item.id" :label="item.compName" :value="item.id" />
        </el-select>
      </el-form-item>
      <el-form-item label="上级部门" prop="pdeptName">
        <el-input v-model="queryParams.pdeptName" placeholder="请输入上级部门路径" clearable
                  style="width: 200px" @keyup.enter.native="handleQuery" />
      </el-form-item>
      <el-form-item>
        <el-button type="primary" icon="el-icon-search" size="mini" @click="handleQuery">搜索</el-button>
        <el-button icon="el-icon-refresh" size="mini" @click="resetQuery">重置</el-button>
      </el-form-item>
    </el-form>

    <el-row :gutter="10" class="mb8">
      <el-col :span="1.5">
        <el-button type="primary" plain icon="el-icon-plus" size="mini" @click="handleAdd"
                   v-hasPermi="['org:department:edit']">新增部门</el-button>
      </el-col>
      <right-toolbar :showSearch.sync="showSearch" @queryTable="getList"></right-toolbar>
    </el-row>

    <el-table v-loading="loading" :data="departmentList" border>
      <el-table-column prop="id" label="部门ID" width="90" align="center" />
      <el-table-column prop="deptName" label="部门名称" min-width="160" fixed />
      <el-table-column prop="deptNameEn" label="部门英文名称" min-width="140" show-overflow-tooltip />
      <el-table-column prop="pdeptName" label="上级部门" min-width="240" show-overflow-tooltip />
      <el-table-column prop="companyName" label="公司名称" min-width="240" show-overflow-tooltip />
      <el-table-column prop="grade" label="部门等级" width="90" align="center" />
      <el-table-column label="操作" width="150" align="center" fixed="right" class-name="small-padding fixed-width">
        <template slot-scope="scope">
          <el-button size="mini" type="text" icon="el-icon-edit" @click="handleUpdate(scope.row)"
                     v-hasPermi="['org:department:edit']">修改</el-button>
          <el-button size="mini" type="text" icon="el-icon-delete" @click="handleDelete(scope.row)"
                     v-hasPermi="['org:department:edit']">删除</el-button>
        </template>
      </el-table-column>
    </el-table>

    <pagination v-show="false" :total="0" :page.sync="queryParams.pageNum" :limit.sync="queryParams.pageSize" />

    <!-- 部门新增/修改弹窗 -->
    <el-dialog :title="title" :visible.sync="open" width="620px" append-to-body>
      <el-form ref="form" :model="form" :rules="rules" label-width="110px">
        <el-form-item label="部门名称" prop="deptName">
          <el-input v-model="form.deptName" placeholder="请输入部门名称" />
        </el-form-item>
        <el-form-item label="部门英文名称" prop="deptNameEn">
          <el-input v-model="form.deptNameEn" placeholder="请输入部门英文名称" />
        </el-form-item>
        <el-form-item label="所属公司" prop="companyId">
          <el-select v-model="form.companyId" placeholder="请选择所属公司" clearable filterable style="width:100%">
            <el-option v-for="item in companyOptions" :key="item.id" :label="item.compName" :value="item.id" />
          </el-select>
        </el-form-item>
        <el-form-item label="上级部门" prop="pdeptName">
          <el-input v-model="form.pdeptName" placeholder="留空则按「公司名_部门名」自动生成" />
        </el-form-item>
        <el-row>
          <el-col :span="12">
            <el-form-item label="部门等级" prop="grade">
              <el-input-number v-model="form.grade" :min="1" :max="9" controls-position="right" style="width:100%" />
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="部门代码" prop="deptCode">
              <el-input v-model="form.deptCode" placeholder="请输入部门代码" />
            </el-form-item>
          </el-col>
        </el-row>
        <el-form-item label="负责人" prop="leader">
          <el-input v-model="form.leader" placeholder="请输入负责人工号或姓名" />
        </el-form-item>
        <el-form-item label="备注" prop="remark">
          <el-input v-model="form.remark" type="textarea" :rows="2" placeholder="请输入备注" />
        </el-form-item>
      </el-form>
      <div slot="footer" class="dialog-footer">
        <el-button type="primary" @click="submitForm">确 定</el-button>
        <el-button @click="cancel">取 消</el-button>
      </div>
    </el-dialog>
  </div>
</template>

<script>
import {
  listOrgDepartment, listOrgCompanyOptions, getOrgDepartment,
  addOrgDepartment, updateOrgDepartment, delOrgDepartment
} from '@/api/flowable/org'

export default {
  name: 'OrgDepartment',
  data() {
    return {
      loading: true,
      showSearch: true,
      departmentList: [],
      companyOptions: [],
      title: '',
      open: false,
      queryParams: {
        deptName: undefined,
        companyId: undefined,
        pdeptName: undefined,
        pageNum: 1,
        pageSize: 20
      },
      form: {},
      rules: {
        deptName: [{ required: true, message: '部门名称不能为空', trigger: 'blur' }],
        companyId: [{ required: true, message: '请选择所属公司', trigger: 'change' }]
      }
    }
  },
  created() {
    this.loadCompanyOptions()
    this.getList()
  },
  methods: {
    getList() {
      this.loading = true
      listOrgDepartment(this.queryParams).then(res => {
        this.departmentList = res.data || []
        this.loading = false
      }).catch(() => { this.loading = false })
    },
    loadCompanyOptions() {
      listOrgCompanyOptions().then(res => {
        this.companyOptions = res.data || []
      })
    },
    handleQuery() {
      this.getList()
    },
    resetQuery() {
      this.resetForm('queryForm')
      this.handleQuery()
    },
    reset() {
      this.form = {
        id: undefined,
        deptName: undefined,
        deptNameEn: undefined,
        companyId: undefined,
        pdeptName: undefined,
        grade: 1,
        deptCode: undefined,
        leader: undefined,
        remark: undefined
      }
      this.resetForm('form')
    },
    handleAdd() {
      this.reset()
      this.title = '新增部门'
      this.open = true
    },
    handleUpdate(row) {
      this.reset()
      getOrgDepartment(row.id).then(res => {
        this.form = res.data || {}
        this.title = '修改部门'
        this.open = true
      })
    },
    cancel() {
      this.open = false
      this.reset()
    },
    submitForm() {
      this.$refs['form'].validate(valid => {
        if (!valid) return
        const request = this.form.id ? updateOrgDepartment(this.form) : addOrgDepartment(this.form)
        request.then(() => {
          this.$modal.msgSuccess(this.form.id ? '修改成功' : '新增成功')
          this.open = false
          this.getList()
        })
      })
    },
    handleDelete(row) {
      this.$modal.confirm('确认删除部门「' + row.deptName + '」吗？').then(() => {
        return delOrgDepartment(row.id)
      }).then(() => {
        this.$modal.msgSuccess('删除成功')
        this.getList()
      }).catch(() => {})
    }
  }
}
</script>
