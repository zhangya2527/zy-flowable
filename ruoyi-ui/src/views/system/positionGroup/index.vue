<template>
  <div class="app-container">
    <el-form :model="queryParams" ref="queryForm" size="small" :inline="true" v-show="showSearch" label-width="80px">
      <el-form-item label="岗位组名称" prop="groupName">
        <el-input
          v-model="queryParams.groupName"
          placeholder="请输入岗位组名称"
          clearable
          style="width: 180px"
          @keyup.enter.native="handleQuery"
        />
      </el-form-item>
      <el-form-item label="等级" prop="level">
        <el-input
          v-model="queryParams.level"
          placeholder="请输入等级"
          clearable
          style="width: 100px"
          @keyup.enter.native="handleQuery"
        />
      </el-form-item>
      <el-form-item>
        <el-button type="primary" icon="el-icon-search" size="mini" @click="handleQuery">搜索</el-button>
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
          v-hasPermi="['system:positionGroup:add']"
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
          v-hasPermi="['system:positionGroup:remove']"
        >批量删除</el-button>
      </el-col>
      <right-toolbar :showSearch.sync="showSearch" @queryTable="getList" />
    </el-row>

    <el-table
      v-loading="loading"
      :data="groupList"
      border
      @selection-change="handleSelectionChange"
    >
      <el-table-column type="selection" width="46" align="center" />
      <el-table-column label="岗位组名称" prop="groupName" min-width="180" />
      <el-table-column label="排序" prop="orderNum" width="90" align="center" />
      <el-table-column label="等级" prop="level" width="90" align="center" />
      <el-table-column label="备注" prop="remark" min-width="240" show-overflow-tooltip>
        <template slot-scope="scope">
          <span>{{ scope.row.remark || '-' }}</span>
        </template>
      </el-table-column>
      <el-table-column label="已配职位" prop="positionNames" min-width="200" show-overflow-tooltip>
        <template slot-scope="scope">
          <span :class="{ 'text-muted': !scope.row.positionNames }">{{ scope.row.positionNames || '-' }}</span>
        </template>
      </el-table-column>
      <el-table-column label="操作" width="260" align="center" class-name="small-padding fixed-width">
        <template slot-scope="scope">
          <el-button
            size="mini"
            type="text"
            icon="el-icon-setting"
            @click="handleConfig(scope.row)"
            v-hasPermi="['system:positionGroup:config']"
          >配置岗位组</el-button>
          <el-button
            size="mini"
            type="text"
            icon="el-icon-edit"
            @click="handleUpdate(scope.row)"
            v-hasPermi="['system:positionGroup:edit']"
          >修改</el-button>
          <el-button
            size="mini"
            type="text"
            icon="el-icon-delete"
            class="text-danger"
            @click="handleDelete(scope.row)"
            v-hasPermi="['system:positionGroup:remove']"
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

    <!-- 新增 / 修改岗位组 -->
    <el-dialog :title="title" :visible.sync="open" width="520px" append-to-body>
      <el-form ref="form" :model="form" :rules="rules" label-width="90px">
        <el-form-item label="岗位组名称" prop="groupName">
          <el-input v-model="form.groupName" placeholder="请输入岗位组名称" maxlength="100" />
        </el-form-item>
        <el-form-item label="排序" prop="orderNum">
          <el-input-number v-model="form.orderNum" :min="0" :max="9999" controls-position="right" style="width: 140px" />
        </el-form-item>
        <el-form-item label="等级" prop="level">
          <el-input-number v-model="form.level" :min="1" :max="99" controls-position="right" style="width: 140px" />
        </el-form-item>
        <el-form-item label="备注" prop="remark">
          <el-input v-model="form.remark" type="textarea" :rows="3" maxlength="500" placeholder="请输入备注" />
        </el-form-item>
      </el-form>
      <div slot="footer" class="dialog-footer">
        <el-button size="small" @click="cancel">取 消</el-button>
        <el-button type="primary" size="small" @click="submitForm">确 定</el-button>
      </div>
    </el-dialog>

    <!-- 配置岗位组：公司(C) -> 部门(D) -> 职位(P) -> 已绑定人员(U) -->
    <el-dialog
      :title="configTitle"
      :visible.sync="configOpen"
      width="860px"
      append-to-body
      :close-on-click-modal="false"
    >
      <div class="pg-tip">
        Tip: 层级为「公司(C) → 部门(D) → 职位(P) → 已绑定人员(U)」。勾选左侧「职位(P)」后点击
        <strong>&gt;&gt;&gt;</strong> 加入岗位组；在右侧选中后点击 <strong>&lt;&lt;&lt;</strong> 移出。
        公司/部门/人员节点仅用于层级展示，不可勾选。
      </div>
      <div class="pg-config-body" v-loading="configLoading">
        <div class="pg-panel pg-left">
          <div class="pg-panel-title">组织架构（职位选择）</div>
          <div class="pg-tree-search">
            <el-input
              v-model="treeFilter"
              size="mini"
              clearable
              placeholder="搜索公司 / 部门 / 职位 / 人员"
              prefix-icon="el-icon-search"
              @input="handleTreeFilter"
            />
          </div>
          <el-tree
            ref="orgTree"
            :data="orgTree"
            node-key="id"
            show-checkbox
            :check-strictly="true"
            :props="treeProps"
            :default-expanded-keys="expandedKeys"
            :expand-on-click-node="false"
            :filter-node-method="filterOrgNode"
            highlight-current
            class="pg-tree"
            empty-text="暂无组织、职位与人员数据，请先在「公司管理」「部门管理」「职位管理」中维护"
          >
            <span class="custom-tree-node" slot-scope="{ node, data }" :title="nodeTooltip(data)">
              <span
                class="pg-node-label"
                :class="{
                  'pg-node-company': data.type === 'company',
                  'pg-node-dept': data.type === 'dept',
                  'pg-node-position': data.type === 'position',
                  'pg-node-user': data.type === 'user',
                  'pg-node-selected': data.type === 'position' && selectedIdSet.has(data.positionId)
                }"
              >{{ node.label }}</span>
              <span v-if="nodeHint(data)" class="pg-node-hint">{{ nodeHint(data) }}</span>
            </span>
          </el-tree>
        </div>

        <div class="pg-actions">
          <el-button size="mini" :disabled="configLoading" @click="moveRight" title="将左侧勾选的职位加入岗位组">&gt;&gt;&gt;</el-button>
          <el-button size="mini" :disabled="configLoading || rightSelected.length === 0" @click="moveLeft" title="将右侧选中的职位移出岗位组">&lt;&lt;&lt;</el-button>
        </div>

        <div class="pg-panel pg-right">
          <div class="pg-panel-title">
            <span>已选职位（{{ selectedPositions.length }}）</span>
            <el-button
              v-if="selectedPositions.length > 0"
              type="text"
              size="mini"
              class="text-danger"
              @click="clearSelected"
            >清空</el-button>
          </div>
          <el-table
            :data="selectedPositions"
            height="390"
            size="mini"
            border
            @selection-change="val => rightSelected = val"
            empty-text="请从左侧选择职位"
          >
            <el-table-column type="selection" width="40" align="center" />
            <el-table-column label="职位名" prop="positionName" min-width="120" show-overflow-tooltip />
            <el-table-column label="部门" prop="deptName" min-width="100" show-overflow-tooltip>
              <template slot-scope="scope">{{ scope.row.deptName || '-' }}</template>
            </el-table-column>
            <el-table-column label="公司" prop="companyName" min-width="150" show-overflow-tooltip>
              <template slot-scope="scope">{{ scope.row.companyName || '-' }}</template>
            </el-table-column>
          </el-table>
        </div>
      </div>
      <div slot="footer" class="dialog-footer">
        <el-button size="small" @click="cancelConfig">取 消</el-button>
        <el-button type="primary" size="small" :loading="configSaving" @click="submitConfig">保 存 配 置</el-button>
      </div>
    </el-dialog>
  </div>
</template>

<script>
import {
  listPositionGroup,
  getPositionGroup,
  addPositionGroup,
  updatePositionGroup,
  delPositionGroup,
  getPositionOrgTree,
  getPositionGroupConfig,
  savePositionGroupConfig
} from '@/api/system/positionGroup'

export default {
  name: 'PositionGroup',
  data() {
    return {
      loading: true,
      ids: [],
      single: true,
      multiple: true,
      showSearch: true,
      total: 0,
      groupList: [],
      title: '',
      open: false,
      queryParams: {
        pageNum: 1,
        pageSize: 10,
        groupName: null,
        level: null
      },
      form: {},
      rules: {
        groupName: [{ required: true, message: '岗位组名称不能为空', trigger: 'blur' }]
      },
      // 配置弹窗
      configOpen: false,
      configTitle: '',
      configLoading: false,
      configSaving: false,
      currentGroupId: null,
      orgTree: [],
      expandedKeys: [],
      treeFilter: '',
      selectedPositions: [],
      rightSelected: [],
      positionMeta: {},
      treeProps: {
        label: 'label',
        children: 'children',
        disabled: 'disabled'
      }
    }
  },
  computed: {
    selectedIdSet() {
      return new Set(this.selectedPositions.map(item => item.positionId))
    }
  },
  created() {
    this.getList()
  },
  methods: {
    getList() {
      this.loading = true
      listPositionGroup(this.queryParams).then(response => {
        this.groupList = response.rows || []
        this.total = response.total || 0
        this.loading = false
      }).catch(() => {
        this.loading = false
      })
    },
    cancel() {
      this.open = false
      this.reset()
    },
    reset() {
      this.form = {
        groupId: null,
        groupName: null,
        orderNum: 0,
        level: 1,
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
      this.ids = selection.map(item => item.groupId)
      this.single = selection.length !== 1
      this.multiple = !selection.length
    },
    handleAdd() {
      this.reset()
      this.open = true
      this.title = '添加岗位组'
    },
    handleUpdate(row) {
      this.reset()
      const groupId = row.groupId || this.ids[0]
      getPositionGroup(groupId).then(response => {
        const data = response.data || {}
        this.form = {
          groupId: data.groupId,
          groupName: data.groupName,
          orderNum: data.orderNum == null ? 0 : Number(data.orderNum),
          level: data.level == null ? 1 : Number(data.level),
          remark: data.remark
        }
        this.open = true
        this.title = '修改岗位组'
      })
    },
    submitForm() {
      this.$refs['form'].validate(valid => {
        if (!valid) return
        if (this.form.groupId != null) {
          updatePositionGroup(this.form).then(() => {
            this.$modal.msgSuccess('修改成功')
            this.open = false
            this.getList()
          })
        } else {
          addPositionGroup(this.form).then(() => {
            this.$modal.msgSuccess('新增成功')
            this.open = false
            this.getList()
          })
        }
      })
    },
    handleDelete(row) {
      const groupIds = row.groupId ? [row.groupId] : this.ids
      this.$modal.confirm('是否确认删除所选岗位组？组内已配置的职位关联将一并清除。').then(() => {
        return delPositionGroup(groupIds.join(','))
      }).then(() => {
        this.getList()
        this.$modal.msgSuccess('删除成功')
      }).catch(() => {})
    },
    // ===== 配置岗位组 =====
    handleConfig(row) {
      this.currentGroupId = row.groupId
      this.configTitle = '配置 岗位组：' + row.groupName
      this.configOpen = true
      this.configLoading = true
      this.selectedPositions = []
      this.rightSelected = []
      this.positionMeta = {}
      this.orgTree = []
      this.treeFilter = ''
      Promise.all([getPositionOrgTree(), getPositionGroupConfig(row.groupId)])
        .then(([treeRes, cfgRes]) => {
          const tree = treeRes.data || []
          this.decorateTree(tree, '', '')
          this.orgTree = tree
          // 默认只展开一级公司，避免 170+ 部门与 1700+ 职位一次性展开造成卡顿
          this.expandedKeys = tree.filter(n => n.type === 'company' && n.level === 1).map(n => n.id)
          const checkedIds = (cfgRes.data && cfgRes.data.positionIds) || []
          this.selectedPositions = checkedIds
            .map(id => this.positionMeta[id])
            .filter(Boolean)
          this.$nextTick(() => {
            if (this.$refs.orgTree) {
              this.$refs.orgTree.setCheckedKeys(checkedIds.map(id => 'p_' + id))
            }
          })
        })
        .catch(() => {
          this.$modal.msgError('加载组织树或岗位组配置失败')
        })
        .finally(() => {
          this.configLoading = false
        })
    },
    // 收集职位元数据供右侧已选表格展示；disabled/selectable 由后端节点字段控制
    decorateTree(nodes, deptName, companyName) {
      for (const node of nodes) {
        if (node.type === 'company') {
          companyName = this.stripSuffix(node.label)
          deptName = ''
        } else if (node.type === 'dept') {
          deptName = this.stripSuffix(node.label)
        } else if (node.type === 'position') {
          if (node.positionId != null) {
            this.positionMeta[node.positionId] = {
              positionId: node.positionId,
              positionName: this.stripSuffix(node.label),
              deptName: deptName,
              companyName: companyName
            }
          }
        }
        if (node.children && node.children.length) {
          this.decorateTree(node.children, deptName, companyName)
        }
      }
    },
    stripSuffix(label) {
      if (!label) return ''
      return label.replace(/\((C|D|P|U)\)$/, '')
    },
    handleTreeFilter(value) {
      if (this.$refs.orgTree) {
        this.$refs.orgTree.filter(value)
      }
    },
    filterOrgNode(value, data) {
      if (!value) return true
      const kw = String(value).trim().toLowerCase()
      if (!kw) return true
      return (data.label || '').toLowerCase().includes(kw)
        || (data.userName || '').toLowerCase().includes(kw)
        || (data.employeeNames || '').toLowerCase().includes(kw)
    },
    // 空状态提示：无部门/无职位/职位未绑定人员
    nodeHint(data) {
      if (!data || !data.type) return ''
      const empty = !data.children || data.children.length === 0
      if (!empty) return ''
      if (data.type === 'company') return '（暂无部门/职位）'
      if (data.type === 'dept') return '（暂无职位）'
      if (data.type === 'position') return '（未绑定人员）'
      return ''
    },
    nodeTooltip(data) {
      if (!data || !data.type) return ''
      const parts = []
      if (data.type === 'position') {
        parts.push('职位：' + this.stripSuffix(data.label))
        const boundCount = (data.children || []).filter(c => c.type === 'user').length
        parts.push('已绑定人员：' + boundCount + ' 人')
        if (data.employeeNames) {
          parts.push('源系统对应员工（快照）：' + data.employeeNames)
        }
      } else if (data.type === 'user') {
        parts.push('人员：' + this.stripSuffix(data.label))
        parts.push('账号：' + (data.userName || '-'))
      } else if (data.type === 'company') {
        parts.push('公司：' + this.stripSuffix(data.label))
      } else if (data.type === 'dept') {
        parts.push('部门：' + this.stripSuffix(data.label))
      }
      return parts.join(' ｜ ')
    },
    getCheckedPositionNodes() {
      const tree = this.$refs.orgTree
      if (!tree) return []
      return tree.getCheckedNodes().filter(n => n.type === 'position' && n.positionId != null)
    },
    moveRight() {
      const nodes = this.getCheckedPositionNodes()
      const exists = new Set(this.selectedPositions.map(item => item.positionId))
      let added = 0
      for (const node of nodes) {
        const meta = this.positionMeta[node.positionId]
        if (meta && !exists.has(node.positionId)) {
          this.selectedPositions.push({ ...meta })
          exists.add(node.positionId)
          added++
        }
      }
      if (this.$refs.orgTree) {
        this.$refs.orgTree.setCheckedKeys([])
      }
      if (added === 0) {
        this.$modal.msgInfo('勾选的职位已在岗位组中')
      }
    },
    moveLeft() {
      if (!this.rightSelected.length) return
      const removed = new Set(this.rightSelected.map(item => item.positionId))
      this.selectedPositions = this.selectedPositions.filter(item => !removed.has(item.positionId))
      if (this.$refs.orgTree) {
        const remainKeys = this.getCheckedPositionNodes()
          .filter(n => !removed.has(n.positionId))
          .map(n => n.id)
        this.$refs.orgTree.setCheckedKeys(remainKeys)
      }
      this.rightSelected = []
    },
    clearSelected() {
      this.selectedPositions = []
      this.rightSelected = []
      if (this.$refs.orgTree) {
        this.$refs.orgTree.setCheckedKeys([])
      }
    },
    cancelConfig() {
      this.configOpen = false
      this.orgTree = []
      this.treeFilter = ''
      this.selectedPositions = []
      this.rightSelected = []
    },
    submitConfig() {
      // 合并已选列表与左侧当前勾选（避免用户勾选后忘记点 >>>）
      const ids = new Set(this.selectedPositions.map(item => item.positionId))
      for (const node of this.getCheckedPositionNodes()) {
        ids.add(node.positionId)
      }
      this.configSaving = true
      savePositionGroupConfig(this.currentGroupId, Array.from(ids))
        .then(() => {
          this.$modal.msgSuccess('岗位组配置已保存')
          this.configOpen = false
          this.getList()
        })
        .catch(() => {
          this.$modal.msgError('保存岗位组配置失败')
        })
        .finally(() => {
          this.configSaving = false
        })
    }
  }
}
</script>

<style scoped>
.text-muted {
  color: #c0c4cc;
}
.text-danger {
  color: #f56c6c;
}
.pg-tip {
  margin-bottom: 12px;
  padding: 8px 12px;
  font-size: 12px;
  line-height: 20px;
  color: #909399;
  background: #f5f7fa;
  border-radius: 4px;
}
.pg-tip strong {
  color: #409eff;
}
.pg-config-body {
  display: flex;
  align-items: stretch;
  min-height: 420px;
}
.pg-panel {
  flex: 1;
  min-width: 0;
  border: 1px solid #e4e7ed;
  border-radius: 4px;
  overflow: hidden;
}
.pg-panel-title {
  display: flex;
  align-items: center;
  justify-content: space-between;
  height: 36px;
  padding: 0 12px;
  font-size: 13px;
  font-weight: 500;
  color: #303133;
  background: #f5f7fa;
  border-bottom: 1px solid #e4e7ed;
}
.pg-tree-search {
  padding: 8px 10px 4px;
  border-bottom: 1px solid #f0f0f0;
}
.pg-tree {
  height: 350px;
  overflow: auto;
  padding: 8px;
}
.custom-tree-node {
  display: inline-flex;
  align-items: center;
  font-size: 13px;
}
.pg-node-label {
  line-height: 22px;
}
.pg-node-company {
  font-weight: 600;
  color: #303133;
}
.pg-node-dept {
  color: #606266;
}
.pg-node-position {
  color: #409eff;
}
.pg-node-user {
  color: #909399;
}
.pg-node-selected {
  font-weight: 600;
}
.pg-node-hint {
  margin-left: 6px;
  font-size: 12px;
  color: #c0c4cc;
}
.pg-actions {
  display: flex;
  flex-direction: column;
  justify-content: center;
  gap: 12px;
  padding: 0 12px;
}
</style>
