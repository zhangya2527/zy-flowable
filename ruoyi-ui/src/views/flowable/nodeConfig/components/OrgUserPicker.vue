<template>
  <el-dialog
    :title="pickerTitle"
    :visible.sync="dialogVisible"
    width="680px"
    append-to-body
    :close-on-click-modal="false"
    class="org-user-picker"
    @closed="handleClosed"
  >
    <div class="oup-toolbar">
      <el-input
        v-model="keyword"
        size="small"
        clearable
        :placeholder="searchPlaceholder"
        prefix-icon="el-icon-search"
        class="oup-search"
        @input="handleFilter"
      />
      <span class="oup-tip">{{ pickerTip }}</span>
    </div>

    <div v-loading="loading" class="oup-tree-wrap">
      <el-tree
        v-if="treeData.length"
        ref="orgTree"
        :data="treeData"
        :props="treeProps"
        :filter-node-method="filterNode"
        :expand-on-click-node="false"
        :check-strictly="true"
        show-checkbox
        node-key="id"
        default-expand-all
        highlight-current
        class="oup-tree"
        @check-change="handleCheck"
      >
        <span slot-scope="{ node, data }" class="oup-node">
          <i
            class="oup-node-icon"
            :class="nodeIcon(data)"
          />
          <span class="oup-node-label">{{ node.label }}</span>
          <span v-if="data.nodeType === 'user'" class="oup-node-dept">{{ data.deptName }}</span>
          <span v-else-if="mode === 'company' && !data.selectable" class="oup-node-dept">下属部门</span>
        </span>
      </el-tree>
      <div v-else-if="!loading" class="oup-empty">暂无组织架构数据</div>
    </div>

    <div class="oup-selected">
      <span class="oup-selected-label">{{ selectedLabel }}</span>
      <div class="oup-selected-body">
        <el-tag
          v-for="item in selectedItems"
          :key="tagKeyOf(item)"
          size="mini"
          closable
          class="oup-tag"
          @close="removeItem(item)"
        >{{ tagLabelOf(item) }}</el-tag>
        <span v-if="!selectedItems.length" class="oup-selected-empty">{{ emptyLabel }}</span>

      </div>
    </div>

    <span slot="footer" class="dialog-footer">
      <el-button size="small" @click="dialogVisible = false">取 消</el-button>
      <el-button size="small" @click="handleClear">清 空</el-button>
      <el-button type="primary" size="small" @click="handleConfirm">确 定</el-button>
    </span>
  </el-dialog>
</template>

<script>
import { deptTreeSelect, listUser } from '@/api/system/user'

export default {
  name: 'OrgUserPicker',
  props: {
    visible: {
      type: Boolean,
      default: false
    },
    // user=选择人员，dept=选择部门，company=选择公司（集团/子公司）
    mode: {
      type: String,
      default: 'user',
      validator: val => ['user', 'dept', 'company'].indexOf(val) > -1
    },
    // 已选 ID 数组（支持数字或字符串）
    selectedIds: {
      type: Array,
      default: () => []
    },
    // 已选名称（兼容历史配置只有名称没有 ID 的情况）
    selectedNames: {
      type: String,
      default: ''
    }
  },
  data() {
    return {
      dialogVisible: false,
      loading: false,
      keyword: '',
      userList: [],
      deptOptions: [],
      treeData: [],
      selectedItems: [],
      treeProps: {
        children: 'children',
        label: 'label',
        disabled: 'disabled'
      }
    }
  },
  computed: {
    pickerTitle() {
      const map = { user: '选择审批人', dept: '选择发起部门', company: '选择发起公司' }
      return map[this.mode] || '选择审批人'
    },
    pickerTip() {
      const map = {
        user: '按部门层级展开，勾选具体人员',
        dept: '按部门层级展开，勾选发起部门',
        company: '仅可选择集团或子公司'
      }
      return map[this.mode] || ''
    },
    searchPlaceholder() {
      return this.mode === 'user' ? '输入部门 / 姓名 / 账号搜索' : '输入组织名称搜索'
    },
    selectedLabel() {
      const map = { user: '已选人员', dept: '已选部门', company: '已选公司' }
      return map[this.mode] || '已选人员'
    },
    emptyLabel() {
      const map = { user: '请勾选人员', dept: '请勾选部门', company: '请勾选公司' }
      return map[this.mode] || '请勾选'
    },
    confirmWarning() {
      const map = { user: '请至少勾选一名人员', dept: '请至少勾选一个部门', company: '请至少勾选一家公司' }
      return map[this.mode] || '请至少勾选一项'
    }
  },
  watch: {
    visible(val) {
      this.dialogVisible = val
      if (val) {
        this.loadData()
      }
    },
    dialogVisible(val) {
      this.$emit('update:visible', val)
    }
  },
  methods: {
    /** 按模式加载组织架构：人员模式拉部门树+用户，部门/公司模式只需部门树 */
    loadData() {
      this.loading = true
      this.keyword = ''
      this.selectedItems = []
      const requests = this.mode === 'user'
        ? [deptTreeSelect(), listUser({ pageNum: 1, pageSize: 1000, status: '0' })]
        : [deptTreeSelect()]
      Promise.all(requests).then(results => {
        this.deptOptions = (results[0] && results[0].data) || []
        this.userList = this.mode === 'user' ? ((results[1] && results[1].rows) || []) : []
        if (this.mode === 'user') {
          this.treeData = this.buildUserTree(this.deptOptions, this.userList)
        } else if (this.mode === 'company') {
          this.treeData = this.buildCompanyTree(this.deptOptions)
        } else {
          this.treeData = this.buildDeptTree(this.deptOptions)
        }
        this.restoreSelection()
      }).catch(() => {
        this.treeData = []
        this.$modal.msgError('组织架构加载失败，请稍后重试')
      }).finally(() => {
        this.loading = false
      })
    },
    /** 部门节点仅作分组不可勾选，人员节点挂载到所属部门下 */
    buildUserTree(depts, users) {
      const usersByDept = {}
      users.forEach(user => {
        const deptId = user.dept && user.dept.deptId != null ? user.dept.deptId : 0
        const deptName = (user.dept && user.dept.deptName) || '未分配部门'
        if (!usersByDept[deptId]) {
          usersByDept[deptId] = []
        }
        usersByDept[deptId].push({
          id: 'user-' + user.userId,
          userId: user.userId,
          nodeType: 'user',
          selectable: true,
          label: user.nickName + '（' + user.userName + '）',
          nickName: user.nickName,
          userName: user.userName,
          deptId: deptId,
          deptName: deptName,
          disabled: false
        })
      })
      const walk = list => (list || []).map(dept => {
        const children = walk(dept.children).concat(usersByDept[dept.id] || [])
        return {
          id: 'dept-' + dept.id,
          deptId: dept.id,
          nodeType: 'dept',
          selectable: false,
          label: dept.label,
          disabled: true,
          children: children
        }
      })
      const tree = walk(depts)
      // 未归属任何有效部门的用户统一放到根下，避免遗漏
      if (usersByDept[0] && usersByDept[0].length) {
        tree.push.apply(tree, usersByDept[0])
      }
      return tree
    },
    /** 部门模式：展示完整部门层级，所有部门可勾选 */
    buildDeptTree(depts) {
      const walk = (list, level) => (list || []).map(dept => ({
        id: 'dept-' + dept.id,
        deptId: dept.id,
        nodeType: 'dept',
        selectable: true,
        label: dept.label,
        level: level,
        disabled: false,
        children: walk(dept.children, level + 1)
      }))
      return walk(depts, 0)
    },
    /** 公司模式：展示完整层级便于定位，仅公司级节点（集团/子公司）可勾选 */
    isCompanyNode(dept, level) {
      const name = String(dept.label || '')
      return /公司|集团|总公司|分公司/.test(name) || level === 0
    },
    buildCompanyTree(depts) {
      const walk = (list, level) => (list || []).map(dept => {
        const selectable = this.isCompanyNode(dept, level)
        return {
          id: 'dept-' + dept.id,
          deptId: dept.id,
          nodeType: 'dept',
          selectable: selectable,
          label: dept.label,
          level: level,
          disabled: !selectable,
          children: walk(dept.children, level + 1)
        }
      })
      return walk(depts, 0)
    },
    nodeIcon(data) {
      if (data.nodeType === 'user') {
        return 'el-icon-user'
      }
      return this.mode === 'company' && data.selectable ? 'el-icon-office-building' : 'el-icon-menu'
    },
    /** 回填已选：优先按 ID，其次按名称兼容历史数据 */
    restoreSelection() {
      this.$nextTick(() => {
        const tree = this.$refs.orgTree
        if (!tree) {
          return
        }
        const idSet = (this.selectedIds || []).map(id => String(id))
        const names = (this.selectedNames || '').split(/[,，、]/).map(name => name.trim()).filter(Boolean)
        const keys = []
        const matched = []
        const collect = nodes => {
          (nodes || []).forEach(node => {
            if (node.selectable) {
              const rawId = node.nodeType === 'user' ? node.userId : node.deptId
              const rawName = node.nodeType === 'user' ? node.nickName : node.label
              if (idSet.indexOf(String(rawId)) > -1 || names.indexOf(rawName) > -1) {
                keys.push(node.id)
                matched.push(this.toItem(node))
              }
            }
            collect(node.children)
          })
        }
        collect(this.treeData)
        tree.setCheckedKeys(keys)
        this.selectedItems = matched
      })
    },
    toItem(node) {
      if (node.nodeType === 'user') {
        return {
          userId: node.userId,
          nickName: node.nickName,
          userName: node.userName,
          deptName: node.deptName
        }
      }
      return {
        deptId: node.deptId,
        label: node.label
      }
    },
    tagKeyOf(item) {
      return item.userId != null ? 'user-' + item.userId : 'dept-' + item.deptId
    },
    tagLabelOf(item) {
      return item.nickName || item.label || ''
    },
    handleFilter(value) {
      if (this.$refs.orgTree) {
        this.$refs.orgTree.filter(value)
      }
    },
    filterNode(value, data) {
      if (!value) {
        return true
      }
      const kw = String(value).trim().toLowerCase()
      if ((data.label || '').toLowerCase().indexOf(kw) > -1) {
        return true
      }
      // 人员节点按所属部门名也能搜到
      if (data.nodeType === 'user' && (data.deptName || '').toLowerCase().indexOf(kw) > -1) {
        return true
      }
      return false
    },
    /** 勾选状态变化时同步右侧已选标签 */
    handleCheck() {
      this.syncChecked()
    },
    syncChecked() {
      const tree = this.$refs.orgTree
      if (!tree) {
        return
      }
      this.selectedItems = tree.getCheckedNodes().filter(node => node.selectable).map(this.toItem)
    },
    removeItem(item) {
      const tree = this.$refs.orgTree
      if (tree) {
        tree.setChecked(this.tagKeyOf(item), false)
      }
      const key = this.tagKeyOf(item)
      this.selectedItems = this.selectedItems.filter(entry => this.tagKeyOf(entry) !== key)
    },
    handleClear() {
      if (this.$refs.orgTree) {
        this.$refs.orgTree.setCheckedKeys([])
      }
      this.selectedItems = []
    },
    handleConfirm() {
      this.syncChecked()
      if (!this.selectedItems.length) {
        this.$modal.msgWarning(this.confirmWarning)
        return
      }
      const items = this.selectedItems
      const targetIds = items.map(item => (item.userId != null ? item.userId : item.deptId))
      const targetName = items.map(this.tagLabelOf).join(',')
      this.$emit('confirm', {
        mode: this.mode,
        users: this.mode === 'user' ? items : [],
        items: items,
        targetIds: targetIds,
        targetName: targetName,
        targetType: this.mode
      })
      this.dialogVisible = false
    },
    handleClosed() {
      this.keyword = ''
    }
  }
}
</script>

<style scoped>
.org-user-picker /deep/ .el-dialog__body {
  padding: 16px 20px;
}
.oup-toolbar {
  display: flex;
  align-items: center;
  justify-content: space-between;
  margin-bottom: 12px;
}
.oup-search {
  width: 260px;
}
.oup-tip {
  font-size: 12px;
  color: #909399;
}
.oup-tree-wrap {
  min-height: 240px;
  max-height: 340px;
  overflow-y: auto;
  border: 1px solid #ebeef5;
  border-radius: 4px;
}
.oup-tree {
  padding: 8px;
}
.oup-node {
  display: flex;
  align-items: center;
  font-size: 13px;
}
.oup-node-icon {
  margin-right: 6px;
  font-size: 13px;
  color: #909399;
}
.oup-node-label {
  color: #303133;
}
.oup-node-dept {
  margin-left: 8px;
  font-size: 12px;
  color: #909399;
}
.oup-empty {
  padding: 60px 0;
  font-size: 13px;
  color: #909399;
  text-align: center;
}
.oup-selected {
  display: flex;
  align-items: flex-start;
  margin-top: 12px;
}
.oup-selected-label {
  flex: 0 0 auto;
  width: 64px;
  font-size: 13px;
  line-height: 24px;
  color: #606266;
}
.oup-selected-body {
  display: flex;
  flex: 1;
  flex-wrap: wrap;
  gap: 8px;
  min-height: 24px;
}
.oup-tag {
  border-radius: 2px;
}
.oup-selected-empty {
  font-size: 12px;
  line-height: 24px;
  color: #c0c4cc;
}
</style>
