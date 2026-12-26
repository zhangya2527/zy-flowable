<template>
  <div class="app-container">
    <el-form :model="queryParams" ref="queryForm" size="small" :inline="true" v-show="showSearch" label-width="80px">
      <el-form-item label="公司名称" prop="compName">
        <el-input v-model="queryParams.compName" placeholder="请输入公司名称 / 公司代码 / 地区" clearable
                  style="width: 240px" @keyup.enter.native="handleQuery" />
      </el-form-item>
      <el-form-item label="状态" prop="status">
        <el-select v-model="queryParams.status" placeholder="全部状态" clearable style="width: 120px">
          <el-option label="启用" value="启用" />
          <el-option label="禁用" value="禁用" />
        </el-select>
      </el-form-item>
      <el-form-item>
        <el-button type="primary" icon="el-icon-search" size="mini" @click="handleQuery">搜索</el-button>
        <el-button icon="el-icon-refresh" size="mini" @click="resetQuery">重置</el-button>
      </el-form-item>
    </el-form>

    <el-row :gutter="10" class="mb8">
      <el-col :span="1.5">
        <el-button type="primary" plain icon="el-icon-plus" size="mini" @click="handleAdd()"
                   v-hasPermi="['org:company:add']">新增公司</el-button>
      </el-col>
      <el-col :span="1.5">
        <el-button type="info" plain icon="el-icon-sort" size="mini" @click="toggleExpandAll">展开 / 折叠</el-button>
      </el-col>
      <right-toolbar :showSearch.sync="showSearch" @queryTable="getList"></right-toolbar>
    </el-row>

    <el-table v-loading="loading" :data="companyList" row-key="id" border
              :default-expand-all="isExpandAll" :tree-props="{ children: 'children', hasChildren: 'hasChildren' }">
      <el-table-column prop="compName" label="公司名称" min-width="280" fixed />
      <el-table-column prop="compCode" label="公司代码" width="100" align="center" />
      <el-table-column prop="companyTypeName" label="隶属行业" width="120" align="center" />
      <el-table-column prop="grade" label="公司等级" width="90" align="center" />
      <el-table-column prop="areaName" label="地区名" width="90" align="center" />
      <el-table-column prop="parentName" label="上级公司" min-width="220" show-overflow-tooltip />
      <el-table-column prop="status" label="状态" width="90" align="center">
        <template slot-scope="scope">
          <el-tag :type="scope.row.status === '启用' ? 'success' : 'info'" size="mini">{{ scope.row.status }}</el-tag>
        </template>
      </el-table-column>
      <el-table-column label="操作" width="220" align="center" fixed="right" class-name="small-padding fixed-width">
        <template slot-scope="scope">
          <el-button size="mini" type="text" icon="el-icon-plus" @click="handleAdd(scope.row)"
                     v-hasPermi="['org:company:add']">新增下级</el-button>
          <el-button size="mini" type="text" icon="el-icon-edit" @click="handleUpdate(scope.row)"
                     v-hasPermi="['org:company:edit']">修改</el-button>
          <el-button size="mini" type="text" icon="el-icon-delete" @click="handleDelete(scope.row)"
                     v-hasPermi="['org:company:remove']">删除</el-button>
        </template>
      </el-table-column>
    </el-table>

    <pagination v-show="false" :total="0" :page.sync="queryParams.pageNum" :limit.sync="queryParams.pageSize" />

    <!-- 公司新增/修改弹窗 -->
    <el-dialog :title="title" :visible.sync="open" width="620px" append-to-body>
      <el-form ref="form" :model="form" :rules="rules" label-width="100px">
        <el-form-item label="公司名称" prop="compName">
          <el-input v-model="form.compName" placeholder="请输入公司名称" />
        </el-form-item>
        <el-form-item label="上级公司" prop="parentId">
          <el-select v-model="form.parentId" placeholder="请选择上级公司（不选为顶级）" clearable filterable style="width:100%">
            <el-option v-for="item in parentOptions" :key="item.id" :label="item.compName" :value="item.id" />
          </el-select>
        </el-form-item>
        <el-row>
          <el-col :span="12">
            <el-form-item label="公司代码" prop="compCode">
              <el-input v-model="form.compCode" placeholder="请输入公司代码" />
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="隶属行业" prop="companyTypeName">
              <el-input v-model="form.companyTypeName" placeholder="如：地产、商业、学校" />
            </el-form-item>
          </el-col>
        </el-row>
        <el-row>
          <el-col :span="12">
            <el-form-item label="地区名" prop="areaName">
              <el-input v-model="form.areaName" placeholder="如：深圳、重庆、天津" />
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="状态" prop="status">
              <el-radio-group v-model="form.status">
                <el-radio label="启用">启用</el-radio>
                <el-radio label="禁用">禁用</el-radio>
              </el-radio-group>
            </el-form-item>
          </el-col>
        </el-row>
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
import { listOrgCompany, listOrgCompanyOptions, getOrgCompany, addOrgCompany, updateOrgCompany, delOrgCompany } from '@/api/flowable/org'

export default {
  name: 'OrgCompany',
  data() {
    return {
      loading: true,
      showSearch: true,
      isExpandAll: true,
      companyList: [],
      parentOptions: [],
      title: '',
      open: false,
      queryParams: {
        compName: undefined,
        status: undefined,
        pageNum: 1,
        pageSize: 20
      },
      form: {},
      rules: {
        compName: [{ required: true, message: '公司名称不能为空', trigger: 'blur' }]
      }
    }
  },
  created() {
    this.getList()
    this.loadOptions()
  },
  methods: {
    getList() {
      this.loading = true
      listOrgCompany(this.queryParams).then(res => {
        this.companyList = res.data || []
        this.loading = false
      }).catch(() => { this.loading = false })
    },
    loadOptions() {
      listOrgCompanyOptions().then(res => {
        this.parentOptions = res.data || []
      })
    },
    toggleExpandAll() {
      this.isExpandAll = !this.isExpandAll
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
        compName: undefined,
        parentId: 0,
        compCode: undefined,
        companyTypeName: undefined,
        areaName: undefined,
        status: '启用',
        remark: undefined
      }
      this.resetForm('form')
    },
    handleAdd(row) {
      this.reset()
      this.form.parentId = row ? row.id : 0
      this.title = row ? '新增「' + row.compName + '」的下级公司' : '新增公司'
      this.open = true
    },
    handleUpdate(row) {
      this.reset()
      getOrgCompany(row.id).then(res => {
        this.form = res.data || {}
        if (this.form.parentId == null) this.form.parentId = 0
        this.title = '修改公司'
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
        const request = this.form.id ? updateOrgCompany(this.form) : addOrgCompany(this.form)
        request.then(() => {
          this.$modal.msgSuccess(this.form.id ? '修改成功' : '新增成功')
          this.open = false
          this.getList()
          this.loadOptions()
        })
      })
    },
    handleDelete(row) {
      this.$modal.confirm('确认删除公司「' + row.compName + '」吗？存在下级公司或部门时将不允许删除。').then(() => {
        return delOrgCompany(row.id)
      }).then(() => {
        this.$modal.msgSuccess('删除成功')
        this.getList()
        this.loadOptions()
      }).catch(() => {})
    }
  }
}
</script>
