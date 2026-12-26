<template>
  <div class="app-container auth-page">
    <!-- 查询区：常用筛选一行，按钮右对齐 -->
    <el-form :model="queryParams" ref="queryForm" :inline="true" size="small" label-width="84px" class="auth-query">
      <el-form-item label="授权人" prop="authorizerName">
        <el-input
          v-model="queryParams.authorizerName"
          placeholder="授权人名称"
          clearable
          size="small"
          style="width: 160px"
          @keyup.enter.native="handleQuery"
        />
      </el-form-item>
      <el-form-item label="代理人" prop="proxyName">
        <el-input
          v-model="queryParams.proxyName"
          placeholder="代理人名称"
          clearable
          size="small"
          style="width: 160px"
          @keyup.enter.native="handleQuery"
        />
      </el-form-item>
      <el-form-item label="流程" prop="procDefKeys">
        <el-select
          v-model="queryParams.procDefKeys"
          placeholder="全部流程"
          clearable
          filterable
          size="small"
          style="width: 180px"
        >
          <el-option
            v-for="item in procOptions"
            :key="item.procDefKey"
            :label="item.procDefName"
            :value="item.procDefKey"
          />
        </el-select>
      </el-form-item>
      <el-form-item label="状态" prop="enabled">
        <el-select v-model="queryParams.enabled" placeholder="全部状态" clearable size="small" style="width: 120px">
          <el-option label="已启用" value="1" />
          <el-option label="已停用" value="0" />
        </el-select>
      </el-form-item>
      <el-form-item class="auth-query-actions">
        <el-button type="primary" icon="el-icon-search" size="small" @click="handleQuery">搜索</el-button>
        <el-button icon="el-icon-refresh" size="small" @click="resetQuery">重置</el-button>
      </el-form-item>
    </el-form>

    <!-- 工具栏：主按钮 ≤1 -->
    <el-row :gutter="8" class="auth-toolbar">
      <el-col :span="24">
        <el-button type="primary" icon="el-icon-plus" size="small" @click="handleAdd">新增授权</el-button>
        <el-button
          icon="el-icon-delete"
          size="small"
          :disabled="ids.length === 0"
          @click="handleDelete()"
        >删除</el-button>
        <el-button icon="el-icon-refresh" size="small" @click="getList">刷新</el-button>
      </el-col>
    </el-row>

    <!-- 列表 -->
    <el-table
      v-loading="loading"
      :data="list"
      border
      size="small"
      class="auth-table"
      @selection-change="handleSelectionChange"
    >
      <el-table-column type="selection" width="46" align="center" />
      <el-table-column label="创建人" align="left" prop="createBy" width="100">
        <template slot-scope="scope">
          <span>{{ scope.row.createBy || '—' }}</span>
        </template>
      </el-table-column>
      <el-table-column label="授权人" align="left" prop="authorizerName" width="120" :show-overflow-tooltip="true">
        <template slot-scope="scope">
          <span class="auth-user">{{ scope.row.authorizerName || '—' }}</span>
        </template>
      </el-table-column>
      <el-table-column label="代理人" align="left" prop="proxyName" width="120" :show-overflow-tooltip="true">
        <template slot-scope="scope">
          <span class="auth-user">{{ scope.row.proxyName || '—' }}</span>
        </template>
      </el-table-column>
      <el-table-column label="授权流程" align="left" prop="procDefNames" min-width="180" :show-overflow-tooltip="true">
        <template slot-scope="scope">
          <span>{{ scope.row.procDefNames || scope.row.procDefKeys || '—' }}</span>
        </template>
      </el-table-column>
      <el-table-column label="开始时间" align="center" prop="startTime" width="160" class-name="auth-num-cell">
        <template slot-scope="scope">
          <span>{{ scope.row.startTime || '—' }}</span>
        </template>
      </el-table-column>
      <el-table-column label="结束时间" align="center" prop="endTime" width="160" class-name="auth-num-cell">
        <template slot-scope="scope">
          <span>{{ scope.row.endTime || '—' }}</span>
        </template>
      </el-table-column>
      <el-table-column label="状态" align="center" width="90">
        <template slot-scope="scope">
          <span class="auth-status" :class="statusClass(scope.row)">{{ scope.row.statusText || '—' }}</span>
        </template>
      </el-table-column>
      <el-table-column label="操作" align="center" width="210" fixed="right" class-name="small-padding fixed-width">
        <template slot-scope="scope">
          <div class="auth-row-actions">
            <el-button size="mini" type="text" icon="el-icon-edit" @click="handleUpdate(scope.row)">编辑</el-button>
            <el-button size="mini" type="text" icon="el-icon-turn-off" @click="toggleEnabled(scope.row)">
              {{ scope.row.enabled === '1' ? '停用' : '启用' }}
            </el-button>
            <el-button size="mini" type="text" icon="el-icon-delete" class="auth-danger-text" @click="handleDelete(scope.row)">删除</el-button>
          </div>
        </template>
      </el-table-column>
      <template slot="empty">
        <div class="auth-empty">
          <i class="el-icon-document"></i>
          <p class="auth-empty-title">暂无代办授权</p>
          <p class="auth-empty-sub">点击「新增授权」配置授权人与代理人</p>
        </div>
      </template>
    </el-table>

    <pagination
      v-show="total > 0"
      :total="total"
      :page.sync="queryParams.pageNum"
      :limit.sync="queryParams.pageSize"
      @pagination="getList"
    />

    <!-- 新增/编辑弹窗 -->
    <el-dialog
      :title="dialogTitle"
      :visible.sync="dialogVisible"
      width="640px"
      append-to-body
      custom-class="auth-dialog"
      :close-on-click-modal="false"
      @closed="resetForm"
    >
      <el-form :model="form" :rules="rules" ref="authForm" size="small" label-width="96px">
        <el-form-item label="授权人" prop="authorizerId">
          <el-select
            v-model="form.authorizerId"
            class="auth-full"
            filterable
            remote
            clearable
            :remote-method="remoteAuthorizers"
            :loading="userLoading"
            placeholder="输入姓名或账号搜索授权人"
            @change="onAuthorizerChange"
          >
            <el-option
              v-for="user in authorizerOptions"
              :key="user.userId"
              :label="userLabel(user)"
              :value="user.userId"
            />
          </el-select>
        </el-form-item>
        <el-form-item label="代理人" prop="proxyId">
          <el-select
            v-model="form.proxyId"
            class="auth-full"
            filterable
            remote
            clearable
            :remote-method="remoteProxies"
            :loading="userLoading"
            placeholder="输入姓名或账号搜索代理人"
            @change="onProxyChange"
          >
            <el-option
              v-for="user in proxyOptions"
              :key="user.userId"
              :label="userLabel(user)"
              :value="user.userId"
            />
          </el-select>
        </el-form-item>
        <el-form-item label="授权流程" prop="procDefKeys" class="auth-proc-form-item">
          <div class="auth-proc-tree-box" v-loading="procTreeLoading">
            <div class="auth-proc-tree-toolbar">
              <span class="auth-proc-tree-hint">按分类勾选流程，可多选</span>
              <el-input
                v-model="procFilterText"
                size="mini"
                clearable
                prefix-icon="el-icon-search"
                placeholder="筛选流程名称"
                class="auth-proc-tree-filter"
              />
            </div>
            <el-tree
              ref="procTree"
              :data="procTree"
              :props="procTreeProps"
              node-key="id"
              show-checkbox
              :default-expanded-keys="procExpandedKeys"
              :filter-node-method="filterProcNode"
              @check-change="onProcCheckChange"
              empty-text="暂无可授权流程"
              class="auth-proc-tree"
            >
              <span slot-scope="{ node, data }" class="auth-proc-node">
                <span :class="data.isProc ? 'auth-proc-leaf' : 'auth-proc-cat'">{{ node.label }}</span>
                <span v-if="data.isProc" class="auth-proc-key">{{ data.procDefKey }}</span>
                <span v-if="!data.isProc && scopeStats(data).total > 0" class="auth-proc-stat">
                  流程 {{ scopeStats(data).total }} · 已授权 {{ scopeStats(data).authorized }} · 未授权 {{ scopeStats(data).unauthorized }}
                </span>
              </span>
            </el-tree>
            <div class="auth-proc-selected">
              <span class="auth-proc-selected-label">已选 {{ form.procDefKeys.length }} 个流程：</span>
              <span v-if="form.procDefKeys.length === 0" class="auth-proc-selected-empty">未选择</span>
              <el-tag
                v-for="k in form.procDefKeys"
                :key="k"
                size="mini"
                closable
                type="info"
                @close="removeProcKey(k)"
              >{{ procNameByKey(k) }}</el-tag>
            </div>
          </div>
        </el-form-item>
        <el-form-item label="生效时间" prop="timeRange">
          <el-date-picker
            v-model="form.timeRange"
            class="auth-full"
            type="datetimerange"
            range-separator="至"
            start-placeholder="开始时间"
            end-placeholder="结束时间"
            value-format="yyyy-MM-dd HH:mm:ss"
            :default-time="['00:00:00', '23:59:59']"
          />
        </el-form-item>
        <el-form-item label="备注" prop="remark">
          <el-input
            v-model="form.remark"
            type="textarea"
            :rows="3"
            maxlength="500"
            show-word-limit
            placeholder="填写授权原因或备注（选填）"
          />
        </el-form-item>
      </el-form>
      <div slot="footer" class="auth-dialog-footer">
        <el-button size="small" @click="dialogVisible = false">取 消</el-button>
        <el-button type="primary" size="small" :loading="submitting" :disabled="submitting" @click="submitForm">确 定</el-button>
      </div>
    </el-dialog>
  </div>
</template>

<script>
import {
  listTodoAuth, getTodoAuth, addTodoAuth, updateTodoAuth, delTodoAuth, changeTodoAuthEnabled,
  listDefinitionOptions, listUserOptions, listCategory, listCategoryProcDefs
} from '@/api/flowable/todoAuth'

export default {
  name: 'FlowTodoAuth',
  data() {
    return {
      loading: true,
      total: 0,
      list: [],
      ids: [],
      procOptions: [],
      // 树形流程选择
      procTree: [],
      procTreeLoading: false,
      procExpandedKeys: [],
      procFilterText: '',
      procTreeProps: { children: 'children', label: 'label', disabled: 'disabled' },
      queryParams: {
        pageNum: 1,
        pageSize: 10,
        authorizerName: undefined,
        proxyName: undefined,
        procDefKeys: undefined,
        enabled: undefined
      },
      // 弹窗
      dialogVisible: false,
      dialogTitle: '',
      submitting: false,
      userLoading: false,
      authorizerOptions: [],
      proxyOptions: [],
      form: this.emptyForm(),
      rules: {
        authorizerId: [{ required: true, message: '请选择授权人', trigger: 'change' }],
        proxyId: [{ required: true, message: '请选择代理人', trigger: 'change' }],
        procDefKeys: [{ type: 'array', required: true, message: '请至少选择一个流程', trigger: 'change' }],
        timeRange: [{ type: 'array', required: true, message: '请选择生效时间范围', trigger: 'change' }]
      }
    }
  },
  created() {
    this.getList()
    this.loadProcOptions()
    this.remoteAuthorizers('')
    this.remoteProxies('')
  },
  watch: {
    procFilterText(val) {
      if (this.$refs.procTree) {
        this.$refs.procTree.filter(val)
      }
    }
  },
  methods: {
    emptyForm() {
      return {
        authId: undefined,
        authorizerId: undefined,
        authorizerName: undefined,
        proxyId: undefined,
        proxyName: undefined,
        procDefKeys: [],
        procDefNames: undefined,
        timeRange: [],
        remark: undefined,
        enabled: '1'
      }
    },
    getList() {
      this.loading = true
      listTodoAuth(this.queryParams).then(res => {
        // 后端 getDataTable 返回 TableDataInfo，顶层为 rows/total（非 data.records）
        const data = res || {}
        this.list = data.rows || data.records || []
        this.total = data.total || 0
      }).catch(() => {
        this.list = []
        this.total = 0
      }).finally(() => {
        this.loading = false
      })
    },
    handleQuery() {
      this.queryParams.pageNum = 1
      this.getList()
    },
    resetQuery() {
      this.resetForm('queryForm')
      this.queryParams = {
        pageNum: 1,
        pageSize: 10,
        authorizerName: undefined,
        proxyName: undefined,
        procDefKeys: undefined,
        enabled: undefined
      }
      this.handleQuery()
    },
    handleSelectionChange(selection) {
      this.ids = selection.map(item => item.authId)
    },
    // 组装树形流程选择：一级分类 → 二级分类 → 流程叶子，未归类流程归入「未分类流程」
    loadProcOptions() {
      this.procTreeLoading = true
      Promise.all([
        listDefinitionOptions(),
        listCategory({})
      ]).then(([defRes, catRes]) => {
        const defs = (defRes && defRes.data) || []
        const catTree = (catRes && catRes.data) || []
        this.procOptions = defs
        // 收集所有分类ID（含各级），供批量查询分类下流程
        const allIds = []
        const collect = nodes => {
          (nodes || []).forEach(n => {
            if (n.categoryId != null) allIds.push(n.categoryId)
            if (n.children && n.children.length) collect(n.children)
          })
        }
        collect(catTree)
        if (allIds.length === 0) {
          this.buildProcTree(catTree, defs, [])
          return
        }
        return Promise.all(allIds.map(id =>
          listCategoryProcDefs(id).then(r => ({ id: id, procs: (r && r.data) || [] })).catch(() => ({ id: id, procs: [] }))
        )).then(results => {
          this.buildProcTree(catTree, defs, results)
        })
      }).catch(() => {
        this.procOptions = []
        this.procTree = []
      }).finally(() => {
        this.procTreeLoading = false
      })
    },
    // 由分类树 + 分类流程映射 + 全部流程，构建 el-tree 数据
    buildProcTree(catTree, defs, catProcResults) {
      const defMap = {}
      defs.forEach(d => { defMap[d.procDefKey] = d })
      // 分类ID -> 该分类已绑定流程KEY[]
      const keysByCat = {}
      catProcResults.forEach(r => {
        keysByCat[r.id] = (r.procs || []).map(p => p.procDefKey).filter(Boolean)
      })
      const groupedKeys = new Set()
      const makeProcNode = key => {
        const d = defMap[key] || {}
        return {
          id: 'proc_' + key,
          procDefKey: key,
          label: d.procDefName || key,
          isProc: true,
          disabled: false,
          children: []
        }
      }
      const buildCat = node => {
        const catNode = {
          id: 'cat_' + node.categoryId,
          label: node.categoryName,
          isProc: false,
          disabled: false,
          scopeKeys: [], // 该分类（含子分类）范围内的流程KEY，用于统计
          children: []
        }
        // 该分类直接绑定的流程（去重：一个流程只归属第一个命中的分类）
        ;(keysByCat[node.categoryId] || []).forEach(key => {
          if (defMap[key] && !groupedKeys.has(key)) {
            groupedKeys.add(key)
            catNode.children.push(makeProcNode(key))
            catNode.scopeKeys.push(key)
          }
        })
        // 子分类并入本级统计范围
        ;(node.children || []).forEach(c => {
          const childNode = buildCat(c)
          catNode.children.push(childNode)
          ;(childNode.scopeKeys || []).forEach(k => {
            if (catNode.scopeKeys.indexOf(k) === -1) catNode.scopeKeys.push(k)
          })
        })
        return catNode
      }
      const roots = (catTree || []).map(buildCat)
      // 未归类流程（没有命中任何分类绑定）单独成组，避免原已选流程丢失
      const unassigned = defs.filter(d => !groupedKeys.has(d.procDefKey))
      if (unassigned.length) {
        const unassignedKeys = unassigned.map(d => d.procDefKey)
        roots.push({
          id: 'cat_unassigned',
          label: '未分类流程',
          isProc: false,
          disabled: false,
          scopeKeys: unassignedKeys,
          children: unassignedKeys.map(k => makeProcNode(k))
        })
      }
      this.procTree = roots
      // 默认展开一级分类
      this.procExpandedKeys = roots.map(r => r.id)
      // 若弹窗已打开且有已选流程，树异步加载完成后补回填
      if (this.dialogVisible && this.form.procDefKeys && this.form.procDefKeys.length) {
        this.$nextTick(() => {
          if (this.$refs.procTree) {
            this.$refs.procTree.setCheckedKeys(this.form.procDefKeys.map(k => 'proc_' + k))
          }
        })
      }
    },
    onProcCheckChange() {
      if (!this.$refs.procTree) return
      const keys = this.$refs.procTree.getCheckedKeys().filter(k => typeof k === 'string' && k.indexOf('proc_') === 0)
      this.form.procDefKeys = keys.map(k => k.substring(5))
      if (this.$refs.authForm) this.$refs.authForm.validateField('procDefKeys')
    },
    removeProcKey(key) {
      this.form.procDefKeys = this.form.procDefKeys.filter(k => k !== key)
      if (this.$refs.procTree) this.$refs.procTree.setChecked('proc_' + key, false)
      if (this.$refs.authForm) this.$refs.authForm.validateField('procDefKeys')
    },
    procNameByKey(key) {
      const opt = this.procOptions.find(o => o.procDefKey === key)
      return opt ? opt.procDefName : key
    },
    // 分类节点范围内的流程统计：总数 / 已授权(当前已勾选) / 未授权
    scopeStats(data) {
      const keys = data.scopeKeys || []
      const total = keys.length
      const selected = this.form.procDefKeys || []
      let authorized = 0
      keys.forEach(k => { if (selected.indexOf(k) !== -1) authorized++ })
      return { total: total, authorized: authorized, unauthorized: total - authorized }
    },
    filterProcNode(value, data) {
      if (!value) return true
      const kw = String(value).toLowerCase()
      return String(data.label || '').toLowerCase().indexOf(kw) !== -1 ||
        String(data.procDefKey || '').toLowerCase().indexOf(kw) !== -1
    },
    remoteAuthorizers(keyword) {
      this.userLoading = true
      listUserOptions(keyword || '').then(res => {
        this.authorizerOptions = (res && res.data) || []
      }).catch(() => {
        this.authorizerOptions = []
      }).finally(() => {
        this.userLoading = false
      })
    },
    remoteProxies(keyword) {
      this.userLoading = true
      listUserOptions(keyword || '').then(res => {
        this.proxyOptions = (res && res.data) || []
      }).catch(() => {
        this.proxyOptions = []
      }).finally(() => {
        this.userLoading = false
      })
    },
    userLabel(user) {
      const nick = user.nickName || user.userName || ''
      return user.userName && user.userName !== nick ? nick + '（' + user.userName + '）' : nick
    },
    onAuthorizerChange(val) {
      const u = this.authorizerOptions.find(item => String(item.userId) === String(val))
      if (u) this.form.authorizerName = u.nickName || u.userName
    },
    onProxyChange(val) {
      const u = this.proxyOptions.find(item => String(item.userId) === String(val))
      if (u) this.form.proxyName = u.nickName || u.userName
    },
    procNamesByKeys(keys) {
      if (!Array.isArray(keys)) return ''
      return keys.map(k => {
        const opt = this.procOptions.find(o => o.procDefKey === k)
        return opt ? opt.procDefName : k
      }).filter(Boolean).join(',')
    },
    handleAdd() {
      this.form = this.emptyForm()
      this.procFilterText = ''
      this.dialogTitle = '新增代办授权'
      this.dialogVisible = true
      this.$nextTick(() => {
        if (this.$refs.authForm) this.$refs.authForm.clearValidate()
        if (this.$refs.procTree) this.$refs.procTree.setCheckedKeys([])
      })
    },
    handleUpdate(row) {
      getTodoAuth(row.authId).then(res => {
        const d = (res && res.data) || {}
        this.form = {
          authId: d.authId,
          authorizerId: d.authorizerId,
          authorizerName: d.authorizerName,
          proxyId: d.proxyId,
          proxyName: d.proxyName,
          procDefKeys: d.procDefKeys ? d.procDefKeys.split(',').map(s => s.trim()).filter(Boolean) : [],
          procDefNames: d.procDefNames,
          timeRange: (d.startTime && d.endTime) ? [d.startTime, d.endTime] : [],
          remark: d.remark,
          enabled: d.enabled
        }
        // 保证当前选中的用户出现在下拉选项中
        if (d.authorizerId && !this.authorizerOptions.some(u => String(u.userId) === String(d.authorizerId))) {
          this.authorizerOptions.push({ userId: d.authorizerId, userName: d.authorizerName, nickName: d.authorizerName })
        }
        if (d.proxyId && !this.proxyOptions.some(u => String(u.userId) === String(d.proxyId))) {
          this.proxyOptions.push({ userId: d.proxyId, userName: d.proxyName, nickName: d.proxyName })
        }
        this.dialogTitle = '编辑代办授权'
        this.procFilterText = ''
        this.dialogVisible = true
        this.$nextTick(() => {
          if (this.$refs.authForm) this.$refs.authForm.clearValidate()
          // 回填树勾选：form.procDefKeys 是原始KEY，树节点 id 为 proc_<KEY>
          if (this.$refs.procTree) {
            this.$refs.procTree.setCheckedKeys(this.form.procDefKeys.map(k => 'proc_' + k))
          }
        })
      })
    },
    submitForm() {
      if (this.submitting) return
      this.$refs.authForm.validate(valid => {
        if (!valid) return
        if (String(this.form.authorizerId) === String(this.form.proxyId)) {
          this.$modal.msgError('授权人与代理人不能是同一人')
          return
        }
        this.submitting = true
        const payload = {
          authId: this.form.authId,
          authorizerId: this.form.authorizerId,
          authorizerName: this.form.authorizerName,
          proxyId: this.form.proxyId,
          proxyName: this.form.proxyName,
          procDefKeys: Array.isArray(this.form.procDefKeys) ? this.form.procDefKeys.join(',') : '',
          procDefNames: this.procNamesByKeys(this.form.procDefKeys),
          startTime: this.form.timeRange[0],
          endTime: this.form.timeRange[1],
          remark: this.form.remark,
          enabled: this.form.authId ? this.form.enabled : '1'
        }
        const req = this.form.authId ? updateTodoAuth(payload) : addTodoAuth(payload)
        req.then(() => {
          this.$modal.msgSuccess(this.form.authId ? '修改成功' : '新增成功')
          this.dialogVisible = false
          this.getList()
        }).catch(() => {}).finally(() => {
          this.submitting = false
        })
      })
    },
    toggleEnabled(row) {
      const next = row.enabled === '1' ? '0' : '1'
      const tip = next === '0' ? '停用后该授权将立即失效，确认停用？' : '确认启用该授权？'
      this.$confirm(tip, '提示', { type: 'warning' }).then(() => {
        changeTodoAuthEnabled({ authId: row.authId, enabled: next }).then(() => {
          this.$modal.msgSuccess(next === '0' ? '已停用' : '已启用')
          this.getList()
        }).catch(() => {})
      }).catch(() => {})
    },
    handleDelete(row) {
      const authIds = row && row.authId ? row.authId : this.ids
      if (!authIds || (Array.isArray(authIds) && authIds.length === 0)) {
        this.$modal.msgWarning('请选择要删除的授权')
        return
      }
      this.$confirm('确认删除选中的代办授权？删除后不可恢复。', '提示', { type: 'warning' }).then(() => {
        delTodoAuth(authIds).then(() => {
          this.$modal.msgSuccess('删除成功')
          this.getList()
        }).catch(() => {})
      }).catch(() => {})
    },
    resetForm() {
      this.form = this.emptyForm()
      if (this.$refs.authForm) this.$refs.authForm.clearValidate()
    },
    statusClass(row) {
      const map = {
        VALID: 'auth-status-valid',
        PENDING: 'auth-status-pending',
        EXPIRED: 'auth-status-expired',
        DISABLED: 'auth-status-disabled'
      }
      return map[row.status] || 'auth-status-disabled'
    }
  }
}
</script>

<style lang="scss" scoped>
.auth-page {
  background: #fff;
  border-radius: 8px;
  padding: 24px;

  .auth-query {
    margin-bottom: 16px;
    .auth-query-actions {
      float: right;
    }
  }

  .auth-toolbar {
    margin-bottom: 12px;
  }

  .auth-num-cell {
    font-variant-numeric: tabular-nums;
  }

  .auth-user {
    color: rgba(0, 0, 0, 0.88);
  }

  .auth-danger-text {
    color: #ff4d4f;
  }

  // 操作列三个按钮强制同一行，避免 fixed 列因按钮换行被撑高导致与行数据错位
  .auth-row-actions {
    white-space: nowrap;
    .el-button + .el-button {
      margin-left: 4px;
    }
    .el-button {
      padding: 0;
    }
  }

  .auth-status {
    display: inline-block;
    padding: 2px 8px;
    border-radius: 2px;
    font-size: 12px;
    line-height: 18px;
    white-space: nowrap;
  }
  .auth-status-valid {
    background: #f6ffed;
    color: #389e0d;
  }
  .auth-status-pending {
    background: #e6f4ff;
    color: #0958d9;
  }
  .auth-status-expired {
    background: #fffbe6;
    color: #d48806;
  }
  .auth-status-disabled {
    background: #f5f5f5;
    color: rgba(0, 0, 0, 0.45);
  }

  .auth-empty {
    padding: 36px 0;
    text-align: center;
    color: rgba(0, 0, 0, 0.45);
    i {
      font-size: 42px;
      color: rgba(0, 0, 0, 0.25);
    }
    .auth-empty-title {
      margin: 12px 0 4px;
      font-size: 14px;
      color: rgba(0, 0, 0, 0.65);
    }
    .auth-empty-sub {
      margin: 0;
      font-size: 12px;
    }
  }
}

.auth-dialog {
  border-radius: 8px;
  .el-dialog__header {
    padding: 20px 24px 0;
    border-bottom: 1px solid #f0f0f0;
  }
  .el-dialog__title {
    font-size: 16px;
    font-weight: 500;
    color: rgba(0, 0, 0, 0.88);
  }
  .el-dialog__body {
    padding: 20px 24px;
  }
  .el-dialog__footer {
    padding: 12px 24px 20px;
    border-top: 1px solid #f0f0f0;
  }
  .auth-full {
    width: 100%;
  }
  .auth-dialog-footer {
    display: block;
    text-align: right;
  }
  .auth-proc-form-item {
    .el-form-item__content {
      line-height: 1.5;
    }
  }
  .auth-proc-tree-box {
    width: 100%;
    border: 1px solid #d9d9d9;
    border-radius: 4px;
    overflow: hidden;
  }
  .auth-proc-tree-toolbar {
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: 8px;
    padding: 8px 12px;
    border-bottom: 1px solid #f0f0f0;
    background: #fafafa;
  }
  .auth-proc-tree-hint {
    font-size: 12px;
    color: rgba(0, 0, 0, 0.45);
    white-space: nowrap;
  }
  .auth-proc-tree-filter {
    width: 180px;
  }
  .auth-proc-tree {
    max-height: 230px;
    overflow-y: auto;
    padding: 8px 12px;
  }
  .auth-proc-node {
    display: inline-flex;
    align-items: center;
    gap: 8px;
    font-size: 14px;
    line-height: 28px;
  }
  .auth-proc-cat {
    color: rgba(0, 0, 0, 0.88);
    font-weight: 500;
  }
  .auth-proc-leaf {
    color: rgba(0, 0, 0, 0.65);
  }
  .auth-proc-key {
    font-size: 12px;
    color: rgba(0, 0, 0, 0.45);
    font-variant-numeric: tabular-nums;
  }
  .auth-proc-stat {
    font-size: 12px;
    line-height: 20px;
    color: #1677ff;
    margin-left: 12px;
    font-variant-numeric: tabular-nums;
    white-space: nowrap;
  }
  .auth-proc-selected {
    min-height: 36px;
    padding: 8px 12px;
    border-top: 1px solid #f0f0f0;
    background: #fafafa;
    line-height: 20px;
  }
  .auth-proc-selected-label {
    font-size: 12px;
    color: rgba(0, 0, 0, 0.65);
    margin-right: 4px;
  }
  .auth-proc-selected-empty {
    font-size: 12px;
    color: rgba(0, 0, 0, 0.45);
  }
  .auth-proc-selected .el-tag {
    margin: 2px 6px 2px 0;
  }
}
</style>
