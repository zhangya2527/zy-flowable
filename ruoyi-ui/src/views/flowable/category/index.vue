<template>
  <div class="app-container category-page">
    <div class="cat-layout">
      <!-- 左：分类树 -->
      <aside class="cat-aside">
        <div class="cat-aside-head">
          <span class="cat-aside-title">流程分类</span>
          <span class="cat-aside-count">{{ flatList.length }} 项</span>
          <el-button
            v-hasPermi="['flowable:category:add']"
            type="text"
            icon="el-icon-plus"
            class="cat-aside-add"
            @click="handleAddRoot"
          >新增</el-button>
        </div>

        <div class="cat-aside-search">
          <el-input
            v-model="keyword"
            size="small"
            clearable
            placeholder="搜索分类名称"
            prefix-icon="el-icon-search"
          />
        </div>

        <div v-loading="loading" class="cat-tree">
          <div
            v-for="row in rows"
            :key="row.node.id"
            class="cat-row"
            :class="{ 'is-active': row.node.id === activeId && mode === 'edit', 'is-hidden': !row.node.visible }"
            :style="{ paddingLeft: 8 + row.depth * 16 + 'px' }"
            @click="handleSelect(row.node)"
          >
            <span class="cat-caret" @click.stop="toggleExpand(row.node, row.hasChildren)">
              <i v-if="row.hasChildren" :class="row.expanded ? 'el-icon-caret-bottom' : 'el-icon-caret-right'" />
            </span>
            <i
              class="cat-icon"
              :class="row.hasChildren ? (row.expanded ? 'el-icon-folder-opened' : 'el-icon-folder') : 'el-icon-document'"
            />
            <span class="cat-name" :title="row.node.name">{{ row.node.name }}</span>
            <span v-if="!row.node.visible" class="cat-hidden-tag">隐藏</span>
            <i
              v-hasPermi="['flowable:category:edit']"
              class="cat-eye"
              :class="row.node.visible ? 'el-icon-view' : 'el-icon-turn-off'"
              :title="row.node.visible ? '点击设为不展示' : '点击设为展示'"
              @click.stop="toggleVisible(row.node)"
            />
          </div>

          <div v-if="loadError" class="cat-empty">
            <i class="el-icon-warning-outline" />
            <p>分类加载失败，请稍后重试</p>
            <el-button type="text" @click="loadTree()">重新加载</el-button>
          </div>

          <div v-else-if="!rows.length" class="cat-empty">
            <template v-if="keyword">
              <i class="el-icon-search" />
              <p>未找到「{{ keyword }}」相关分类</p>
              <el-button type="text" @click="keyword = ''">清空搜索</el-button>
            </template>
            <template v-else>
              <i class="el-icon-folder-opened" />
              <p>还没有流程分类</p>
              <el-button v-hasPermi="['flowable:category:add']" type="text" @click="handleAddRoot">新增一级分类</el-button>
            </template>
          </div>
        </div>

        <div class="cat-aside-foot">
          <i class="el-icon-sort" />
          同级按排序号升序排列
        </div>
      </aside>

      <!-- 右：分类表单 -->
      <section class="cat-main">
        <div class="cat-main-head">
          <span class="cat-main-title">{{ formTitle }}</span>
          <el-tag v-if="form && form.id" size="mini" effect="plain" class="cat-main-tag">编号 {{ form.id }}</el-tag>
          <span v-if="form" class="cat-main-sub">上级：{{ parentName }}</span>
          <span v-if="isDirty" class="cat-main-dirty">
            <i class="el-icon-edit-outline" />未提交
          </span>
        </div>

        <div v-if="form" v-loading="loading" class="cat-main-body">
          <div class="cat-main-cols">
            <div class="cat-card cat-form-col">
              <div class="cat-card-head">
                <span class="cat-card-title">基础信息</span>
                <span class="cat-card-desc">带 <em>*</em> 为必填项</span>
              </div>

              <div class="cat-form-wrap">
                <el-form
                  ref="form"
                  :model="form"
                  :rules="rules"
                  :disabled="!canEdit || submitting"
                  label-width="88px"
                  size="small"
                  class="cat-form"
                >
                  <el-form-item label="名称" prop="name">
                    <el-input v-model="form.name" maxlength="30" placeholder="请输入分类名称" class="cat-field" />
                  </el-form-item>

                  <el-form-item label="排序" prop="sort">
                    <el-input-number v-model="form.sort" :min="1" :max="999" controls-position="right" class="cat-number" />
                    <span class="cat-tip">数字越小越靠前</span>
                  </el-form-item>

                  <el-form-item label="类型" prop="classType">
                    <el-select v-model="form.classType" placeholder="请选择" class="cat-field">
                      <el-option v-for="item in classTypeOptions" :key="item.value" :label="item.label" :value="item.value" />
                    </el-select>
                  </el-form-item>

                  <el-form-item label="上级" prop="parentId">
                    <el-select v-model="form.parentId" placeholder="请选择上级分类" class="cat-field">
                      <el-option label="顶级" :value="0" />
                      <el-option v-for="item in parentOptions" :key="item.value" :label="item.label" :value="item.value" />
                    </el-select>
                  </el-form-item>

                  <el-form-item label="是否展示" prop="visible">
                    <el-select v-model="form.visible" class="cat-field">
                      <el-option label="是" :value="1" />
                      <el-option label="否" :value="0" />
                    </el-select>
                  </el-form-item>
                </el-form>
              </div>

              <div class="cat-hint">
                <div class="cat-hint-title"><i class="el-icon-info" />使用说明</div>
                <ul>
                  <li>删除分类会同时删除其所有下级分类，操作不可恢复。</li>
                  <li>「是否展示」控制该分类在流程发起页是否可见，也可点击左侧列表右侧的眼睛图标快速切换。</li>
                  <li>同级分类按「排序」升序展示，数字越小越靠前；同名分类在同一上级下不允许重复。</li>
                  <li>只有末级分类可绑定流程，一个分类可同时关联多个已部署流程。</li>
                </ul>
              </div>
            </div>

            <div class="cat-card cat-procdef-col">
              <div class="cat-card-head">
                <span class="cat-card-title">
                  <i class="el-icon-connection" />已关联流程
                  <em class="cat-procdef-count">{{ procDefs.length }}</em>
                </span>
                <el-button
                  v-hasPermi="['flowable:category:edit']"
                  type="primary"
                  plain
                  size="mini"
                  icon="el-icon-plus"
                  :disabled="!isLeaf || procLoading"
                  @click="openBindDialog"
                >绑定流程</el-button>
              </div>

              <div v-if="form.id && !isLeaf" class="cat-procdef-tip">
                <i class="el-icon-warning-outline" />「{{ form.name }}」下还有子分类，只有末级分类可以绑定流程
              </div>

              <div v-loading="procLoading" class="cat-procdef-body">
                <el-table v-if="procDefs.length" :data="procDefs" size="mini" class="cat-procdef-table">
                  <el-table-column label="流程" min-width="150">
                    <template slot-scope="scope">
                      <div class="cat-procdef-name" :title="scope.row.procDefName">{{ scope.row.procDefName || scope.row.procDefKey }}</div>
                      <div class="cat-procdef-key">
                        {{ scope.row.procDefKey }}
                        <em v-if="scope.row.version">v{{ scope.row.version }}</em>
                      </div>
                    </template>
                  </el-table-column>
                  <el-table-column label="状态" width="72" align="center">
                    <template slot-scope="scope">
                      <span class="cat-state" :class="stateClass(scope.row.suspensionState)">
                        {{ stateText(scope.row.suspensionState) }}
                      </span>
                    </template>
                  </el-table-column>
                  <el-table-column label="操作" width="60" align="center">
                    <template slot-scope="scope">
                      <el-button
                        v-hasPermi="['flowable:category:edit']"
                        type="text"
                        size="mini"
                        class="cat-procdef-unbind"
                        @click="handleUnbind(scope.row)"
                      >解绑</el-button>
                    </template>
                  </el-table-column>
                </el-table>

                <div v-else-if="!procLoading && !form.id" class="cat-procdef-empty">
                  <i class="el-icon-connection" />
                  <p>保存分类后可绑定流程</p>
                </div>

                <div v-else-if="!procLoading" class="cat-procdef-empty">
                  <i class="el-icon-connection" />
                  <p>该分类暂未关联流程</p>
                  <el-button
                    v-hasPermi="['flowable:category:edit']"
                    type="text"
                    size="mini"
                    :disabled="!isLeaf"
                    @click="openBindDialog"
                  >立即绑定</el-button>
                </div>
              </div>
            </div>
          </div>
        </div>

        <div v-else class="cat-placeholder">
          <i class="el-icon-folder-opened" />
          <p>请在左侧选择一个分类，或新增一级分类</p>
        </div>

        <el-dialog
          title="绑定流程"
          :visible.sync="bindDialog"
          width="480px"
          append-to-body
          custom-class="cat-bind-dialog"
        >
          <div class="cat-bind-tip">选择要关联到「{{ form ? form.name : '' }}」的已部署流程</div>
          <el-select
            v-model="bindKey"
            filterable
            clearable
            placeholder="请选择流程"
            style="width: 100%"
            :loading="optionLoading"
          >
            <el-option
              v-for="item in bindableOptions"
              :key="item.procDefKey"
              :label="item.procDefName + '（' + item.procDefKey + (item.version ? ' · v' + item.version : '') + '）'"
              :value="item.procDefKey"
            />
          </el-select>
          <div v-if="!optionLoading && !bindableOptions.length" class="cat-bind-empty">
            没有可绑定的流程：可能已全部绑定，或尚无已部署的流程定义
          </div>
          <span slot="footer">
            <el-button size="small" @click="bindDialog = false">取消</el-button>
            <el-button type="primary" size="small" :loading="binding" :disabled="!bindKey" @click="confirmBind">确定绑定</el-button>
          </span>
        </el-dialog>

        <div v-if="form" class="cat-actions">
          <el-button
            v-hasPermi="['flowable:category:add', 'flowable:category:edit']"
            type="primary"
            size="small"
            :loading="submitting"
            @click="handleSubmit"
          >提交</el-button>
          <el-button
            v-hasPermi="['flowable:category:add']"
            size="small"
            :disabled="!form.id || submitting"
            @click="handleAddChild"
          >添加子数据</el-button>
          <el-button v-hasPermi="['flowable:category:add']" size="small" :disabled="submitting" @click="handleAddRoot">添加一级模型</el-button>
          <el-button
            v-hasPermi="['flowable:category:remove']"
            type="danger"
            plain
            size="small"
            class="cat-actions-danger"
            :disabled="!form.id || submitting"
            @click="handleDelete"
          >删除该模型</el-button>
        </div>
      </section>
    </div>
  </div>
</template>

<script>
import {
  listCategory,
  addCategory,
  updateCategory,
  delCategory,
  changeCategoryVisible,
  listDefinitionOptions,
  listCategoryProcDefs,
  bindCategoryProcDef,
  unbindCategoryProcDef
} from '@/api/flowable/category'
import { classTypeOptions } from './constants'

export default {
  name: 'FlowCategoryConfig',
  data() {
    const validateName = (rule, value, callback) => {
      const name = (value || '').trim()
      if (!name) {
        callback(new Error('请输入分类名称'))
        return
      }
      const siblings = this.flatList.filter(
        item => item.parentId === this.form.parentId && item.id !== this.form.id
      )
      if (siblings.some(item => item.name === name)) {
        callback(new Error('同级下已存在同名分类'))
        return
      }
      callback()
    }

    return {
      keyword: '',
      flatList: [],
      activeId: null,
      collapsed: {},
      mode: 'edit',
      form: null,
      original: null,
      loading: false,
      loadError: false,
      submitting: false,
      // 已关联流程
      procDefs: [],
      procLoading: false,
      procOptions: [],
      optionLoading: false,
      bindDialog: false,
      bindKey: '',
      binding: false,
      classTypeOptions: classTypeOptions,
      rules: {
        name: [
          { required: true, validator: validateName, trigger: 'blur' }
        ],
        sort: [
          { required: true, message: '请输入排序号', trigger: 'change' }
        ],
        classType: [
          { required: true, message: '请选择分类类型', trigger: 'change' }
        ]
      }
    }
  },
  computed: {
    tree() {
      return this.buildTree(this.flatList)
    },
    rows() {
      const kw = this.keyword.trim()
      const result = []
      const walk = (nodes, depth) => {
        nodes.forEach(node => {
          const children = node.children || []
          if (kw && node.name.indexOf(kw) === -1 && !this.hasMatchChild(node, kw)) {
            return
          }
          const expanded = kw ? true : !this.collapsed[node.id]
          result.push({ node: node, depth: depth, hasChildren: children.length > 0, expanded: expanded })
          if (children.length && expanded) {
            walk(children, depth + 1)
          }
        })
      }
      walk(this.tree, 0)
      return result
    },
    parentOptions() {
      const exclude = {}
      if (this.form && this.form.id) {
        exclude[this.form.id] = true
        this.collectDescendants(this.form.id).forEach(id => {
          exclude[id] = true
        })
      }
      const options = []
      const walk = (nodes, depth) => {
        nodes.forEach(node => {
          if (exclude[node.id]) {
            return
          }
          options.push({ value: node.id, label: '　'.repeat(depth) + node.name })
          walk(node.children || [], depth + 1)
        })
      }
      walk(this.tree, 0)
      return options
    },
    parentName() {
      if (!this.form) {
        return ''
      }
      if (!this.form.parentId) {
        return '顶级'
      }
      const parent = this.flatList.find(item => item.id === this.form.parentId)
      return parent ? parent.name : '顶级'
    },
    formTitle() {
      if (!this.form) {
        return '分类配置'
      }
      if (this.mode === 'create') {
        return this.form.parentId ? '添加子分类' : '新增一级分类'
      }
      return '修改' + (this.original ? this.original.name : this.form.name)
    },
    isDirty() {
      if (!this.form || !this.original) {
        return false
      }
      return this.pick(this.form) !== this.pick(this.original)
    },
    // 新增态按「新增」权限放开，编辑态按「修改」权限控制表单可编辑性
    canEdit() {
      if (!this.$auth) {
        return true
      }
      return this.mode === 'create'
        ? this.$auth.hasPermi('flowable:category:add')
        : this.$auth.hasPermi('flowable:category:edit')
    },
    // 是否末级分类：只有末级分类允许绑定流程
    isLeaf() {
      if (!this.form || !this.form.id) {
        return false
      }
      return !this.flatList.some(item => item.parentId === this.form.id)
    },
    // 绑定弹窗中过滤掉已关联的流程
    bindableOptions() {
      const bound = {}
      this.procDefs.forEach(item => {
        bound[item.procDefKey] = true
      })
      return this.procOptions.filter(item => !bound[item.procDefKey])
    }
  },
  created() {
    this.loadTree()
  },
  methods: {
    /**
     * 加载分类树并保持选中项
     * @param {Number} preferId 优先选中的分类ID（新增后自动选中新分类、删除后选中父级）
     */
    loadTree(preferId) {
      this.loading = true
      this.loadError = false
      return listCategory({})
        .then(res => {
          this.flatList = this.flatten(res.data || [])
          const next =
            this.flatList.find(item => item.id === preferId) ||
            this.flatList.find(item => item.id === this.activeId) ||
            this.flatList.filter(item => item.parentId === 0).sort(this.compare)[0]
          if (next) {
            this.loadNode(next)
          } else {
            this.form = null
            this.original = null
            this.activeId = null
            this.procDefs = []
          }
        })
        .catch(() => {
          this.loadError = true
        })
        .finally(() => {
          this.loading = false
        })
    },
    // 接口树结构转为平铺结构，页面内统一按 parentId 组装
    flatten(nodes, out) {
      const result = out || []
      nodes.forEach(node => {
        result.push({
          id: node.categoryId,
          name: node.categoryName,
          sort: node.sortNum,
          classType: node.classType,
          parentId: node.parentId || 0,
          visible: node.visible
        })
        if (node.children && node.children.length) {
          this.flatten(node.children, result)
        }
      })
      return result
    },
    compare(a, b) {
      if (a.sort !== b.sort) {
        return a.sort - b.sort
      }
      return a.id - b.id
    },
    buildTree(list) {
      const map = {}
      list.forEach(item => {
        map[item.id] = Object.assign({}, item, { children: [] })
      })
      const roots = []
      list.forEach(item => {
        const node = map[item.id]
        if (item.parentId && map[item.parentId]) {
          map[item.parentId].children.push(node)
        } else {
          roots.push(node)
        }
      })
      const sortTree = nodes => {
        nodes.sort(this.compare)
        nodes.forEach(node => sortTree(node.children))
      }
      sortTree(roots)
      return roots
    },
    hasMatchChild(node, kw) {
      return (node.children || []).some(child => child.name.indexOf(kw) > -1 || this.hasMatchChild(child, kw))
    },
    collectDescendants(id) {
      const result = []
      const queue = [id]
      while (queue.length) {
        const current = queue.shift()
        this.flatList
          .filter(item => item.parentId === current)
          .forEach(item => {
            result.push(item.id)
            queue.push(item.id)
          })
      }
      return result
    },
    pick(form) {
      return JSON.stringify({
        name: form.name,
        sort: form.sort,
        classType: form.classType,
        parentId: form.parentId,
        visible: form.visible
      })
    },
    confirmLeave() {
      if (!this.form || !this.isDirty) {
        return Promise.resolve(true)
      }
      return this.$confirm('当前修改尚未提交，切换后将丢失，是否继续？', '提示', {
        type: 'warning',
        confirmButtonText: '放弃修改',
        cancelButtonText: '继续编辑'
      })
        .then(() => true)
        .catch(() => false)
    },
    handleSelect(node) {
      if (this.mode === 'edit' && node.id === this.activeId) {
        return
      }
      this.confirmLeave().then(ok => {
        if (ok) {
          this.loadNode(node)
        }
      })
    },
    loadNode(node) {
      this.mode = 'edit'
      this.activeId = node.id
      this.form = {
        id: node.id,
        name: node.name,
        sort: node.sort,
        classType: node.classType,
        parentId: node.parentId,
        visible: node.visible
      }
      this.original = JSON.parse(JSON.stringify(this.form))
      this.clearValidate()
      this.loadProcDefs(node.id)
    },
    /**
     * 加载分类下已关联的流程
     * @param {Number} categoryId 分类ID
     */
    loadProcDefs(categoryId) {
      this.procDefs = []
      if (!categoryId) {
        return Promise.resolve()
      }
      this.procLoading = true
      return listCategoryProcDefs(categoryId)
        .then(res => {
          // 切换分类后忽略迟到的旧请求结果
          if (this.form && this.form.id === categoryId) {
            this.procDefs = res.data || []
          }
        })
        .catch(() => {})
        .finally(() => {
          this.procLoading = false
        })
    },
    /**
     * 加载可选流程定义（懒加载，只取一次）
     */
    loadProcOptions() {
      if (this.procOptions.length || this.optionLoading) {
        return Promise.resolve()
      }
      this.optionLoading = true
      return listDefinitionOptions()
        .then(res => {
          this.procOptions = res.data || []
        })
        .catch(() => {})
        .finally(() => {
          this.optionLoading = false
        })
    },
    openBindDialog() {
      if (!this.form || !this.form.id || !this.isLeaf) {
        return
      }
      this.bindKey = ''
      this.bindDialog = true
      this.loadProcOptions()
    },
    confirmBind() {
      if (!this.bindKey) {
        return
      }
      const categoryId = this.form.id
      this.binding = true
      bindCategoryProcDef(categoryId, this.bindKey)
        .then(() => {
          this.$modal.msgSuccess('绑定成功')
          this.bindDialog = false
          this.bindKey = ''
          this.loadProcDefs(categoryId)
        })
        .catch(() => {})
        .finally(() => {
          this.binding = false
        })
    },
    handleUnbind(row) {
      const name = row.procDefName || row.procDefKey
      this.$confirm('确定解除「' + name + '」与当前分类的关联吗？', '解绑确认', {
        type: 'warning',
        confirmButtonText: '解绑',
        cancelButtonText: '取消'
      })
        .then(() => {
          return unbindCategoryProcDef(this.form.id, row.procDefKey).then(() => {
            this.$modal.msgSuccess('已解除「' + name + '」的绑定')
            this.loadProcDefs(this.form.id)
          })
        })
        .catch(() => {})
    },
    stateText(state) {
      if (state === 1) {
        return '已激活'
      }
      if (state === 2) {
        return '已挂起'
      }
      return '已下线'
    },
    stateClass(state) {
      if (state === 1) {
        return 'is-active'
      }
      if (state === 2) {
        return 'is-suspended'
      }
      return 'is-offline'
    },
    clearValidate() {
      this.$nextTick(() => {
        if (this.$refs.form) {
          this.$refs.form.clearValidate()
        }
      })
    },
    toggleExpand(node, hasChildren) {
      if (!hasChildren) {
        return
      }
      this.$set(this.collapsed, node.id, !this.collapsed[node.id])
    },
    nextSort(parentId) {
      const siblings = this.flatList.filter(item => item.parentId === parentId)
      if (!siblings.length) {
        return 1
      }
      return Math.max.apply(null, siblings.map(item => item.sort)) + 1
    },
    startCreate(parentId) {
      this.mode = 'create'
      this.activeId = null
      this.procDefs = []
      const parent = this.flatList.find(item => item.id === parentId)
      this.form = {
        id: null,
        name: '',
        sort: this.nextSort(parentId),
        classType: parent ? parent.classType : 'A1',
        parentId: parentId,
        visible: 1
      }
      this.original = JSON.parse(JSON.stringify(this.form))
      this.clearValidate()
    },
    handleAddRoot() {
      this.confirmLeave().then(ok => {
        if (ok) {
          this.startCreate(0)
        }
      })
    },
    handleAddChild() {
      if (!this.form || !this.form.id) {
        return
      }
      const parentId = this.form.id
      this.confirmLeave().then(ok => {
        if (ok) {
          this.$set(this.collapsed, parentId, false)
          this.startCreate(parentId)
        }
      })
    },
    handleSubmit() {
      this.$refs.form.validate(valid => {
        if (!valid) {
          return
        }
        const isCreate = this.mode === 'create'
        const currentId = this.form.id
        const payload = {
          parentId: this.form.parentId || 0,
          categoryName: this.form.name.trim(),
          sortNum: Number(this.form.sort),
          classType: this.form.classType,
          visible: Number(this.form.visible)
        }
        const action = isCreate
          ? addCategory(payload)
          : updateCategory(Object.assign({ categoryId: currentId }, payload))
        this.submitting = true
        action
          .then(res => {
            this.$modal.msgSuccess(isCreate ? '新增成功' : '修改成功')
            if (payload.parentId) {
              this.$set(this.collapsed, payload.parentId, false)
            }
            return this.loadTree(isCreate ? Number(res.data) : currentId)
          })
          .catch(() => {})
          .finally(() => {
            this.submitting = false
          })
      })
    },
    handleDelete() {
      if (!this.form || !this.form.id) {
        return
      }
      const node = this.flatList.find(item => item.id === this.form.id)
      if (!node) {
        return
      }
      const children = this.collectDescendants(node.id)
      const tip = children.length
        ? '分类「' + node.name + '」下还有 ' + children.length + ' 个子分类，删除后一并移除，且不可恢复。是否继续？'
        : '删除分类「' + node.name + '」后不可恢复，是否继续？'
      this.$confirm(tip, '删除确认', {
        type: 'warning',
        confirmButtonText: '删除',
        cancelButtonText: '取消'
      })
        .then(() => {
          delCategory(node.id)
            .then(() => {
              this.$modal.msgSuccess('删除成功')
              this.loadTree(node.parentId)
            })
            .catch(() => {})
        })
        .catch(() => {})
    },
    toggleVisible(node) {
      const visible = node.visible ? 0 : 1
      changeCategoryVisible({ categoryId: node.id, visible: visible })
        .then(() => {
          // 树节点是 flatList 的副本，状态调整需要回写源数据，否则切换分类后会被重置
          const source = this.flatList.find(item => item.id === node.id)
          if (source) {
            source.visible = visible
          }
          if (this.form && this.form.id === node.id) {
            this.form.visible = visible
            this.original.visible = visible
          }
          this.$modal.msgSuccess('「' + node.name + '」已设为' + (visible ? '展示' : '不展示'))
        })
        .catch(() => {})
    }
  }
}
</script>

<style scoped>
.category-page {
  height: calc(100vh - 84px);
  padding: 16px 20px;
  overflow: hidden;
  background: #f5f7fa;
}
.cat-layout {
  display: flex;
  height: 100%;
  min-height: 0;
}

/* 左侧分类树 */
.cat-aside {
  display: flex;
  flex: 0 0 296px;
  flex-direction: column;
  width: 296px;
  height: 100%;
  margin-right: 16px;
  overflow: hidden;
  background: #fff;
  border: 1px solid #ebeef5;
  border-radius: 4px;
}
.cat-aside-head {
  display: flex;
  align-items: center;
  padding: 12px 16px 8px;
}
.cat-aside-title {
  font-size: 14px;
  font-weight: 600;
  color: #303133;
}
.cat-aside-count {
  flex: 1;
  margin-left: 8px;
  font-size: 12px;
  color: #909399;
}
.cat-aside-add {
  padding: 0;
  font-size: 12px;
}
.cat-aside-search {
  padding: 0 16px 12px;
}
.cat-tree {
  flex: 1;
  min-height: 0;
  padding: 0 8px 8px;
  overflow-y: auto;
}
.cat-row {
  display: flex;
  align-items: center;
  height: 30px;
  padding-right: 8px;
  cursor: pointer;
  border-radius: 4px;
  transition: background-color 0.2s;
}
.cat-row:hover {
  background: #f5f7fa;
}
.cat-row.is-active {
  background: #ecf5ff;
}
.cat-caret {
  flex: 0 0 14px;
  width: 14px;
  font-size: 12px;
  color: #909399;
  text-align: center;
}
.cat-icon {
  flex: 0 0 auto;
  margin: 0 6px 0 2px;
  font-size: 14px;
  color: #409eff;
}
.cat-row.is-hidden .cat-icon {
  color: #c0c4cc;
}
.cat-name {
  flex: 1;
  min-width: 0;
  overflow: hidden;
  font-size: 13px;
  color: #303133;
  text-overflow: ellipsis;
  white-space: nowrap;
}
.cat-row.is-active .cat-name {
  font-weight: 600;
  color: #409eff;
}
.cat-row.is-hidden .cat-name {
  color: #a8abb2;
}
.cat-hidden-tag {
  flex: 0 0 auto;
  padding: 0 4px;
  margin-right: 4px;
  font-size: 11px;
  line-height: 16px;
  color: #909399;
  background: #f4f4f5;
  border-radius: 2px;
}
.cat-eye {
  flex: 0 0 auto;
  padding: 2px;
  font-size: 13px;
  color: #909399;
  visibility: hidden;
}
.cat-row:hover .cat-eye,
.cat-row.is-active .cat-eye {
  visibility: visible;
}
.cat-eye:hover {
  color: #409eff;
}
.cat-empty {
  padding: 32px 8px;
  font-size: 12px;
  color: #909399;
  text-align: center;
}
.cat-empty i {
  font-size: 22px;
  color: #c0c4cc;
}
.cat-empty p {
  margin: 8px 0 0;
}
.cat-aside-foot {
  flex: 0 0 auto;
  padding: 8px 16px;
  font-size: 11px;
  line-height: 16px;
  color: #909399;
  background: #fafafa;
  border-top: 1px solid #ebeef5;
}
.cat-aside-foot i {
  margin-right: 4px;
}

/* 右侧表单 */
.cat-main {
  display: flex;
  flex: 1;
  flex-direction: column;
  min-width: 0;
  height: 100%;
  overflow: hidden;
  background: #fff;
  border: 1px solid #ebeef5;
  border-radius: 4px;
}
.cat-main-head {
  display: flex;
  flex: 0 0 auto;
  align-items: center;
  padding: 12px 20px;
  border-bottom: 1px solid #ebeef5;
}
.cat-main-title {
  font-size: 14px;
  font-weight: 600;
  color: #303133;
}
.cat-main-tag {
  margin-left: 8px;
}
.cat-main-sub {
  margin-left: 12px;
  font-size: 12px;
  color: #909399;
}
.cat-main-dirty {
  margin-left: auto;
  font-size: 12px;
  color: #e6a23c;
}
.cat-main-dirty i {
  margin-right: 3px;
}
.cat-main-body {
  display: flex;
  flex: 1;
  flex-direction: column;
  min-height: 0;
  padding: 16px 20px 20px;
  overflow-y: auto;
  background: #fafafa;
}
/* 左表单 + 右流程关联：两栏等高卡片撑满内容区，窄屏纵向堆叠 */
.cat-main-cols {
  display: flex;
  flex: 1 1 auto;
  align-items: stretch;
  gap: 16px;
  min-height: 480px;
}
.cat-card {
  display: flex;
  flex-direction: column;
  min-width: 0;
  overflow: hidden;
  background: #fff;
  border: 1px solid #ebeef5;
  border-radius: 4px;
}
.cat-card-head {
  display: flex;
  flex: 0 0 auto;
  align-items: center;
  justify-content: space-between;
  height: 44px;
  padding: 0 16px;
  border-bottom: 1px solid #ebeef5;
}
.cat-card-title {
  display: flex;
  align-items: center;
  font-size: 13px;
  font-weight: 600;
  color: #303133;
}
.cat-card-title i {
  margin-right: 5px;
  color: #409eff;
}
.cat-card-desc {
  font-size: 12px;
  font-weight: 400;
  color: #909399;
}
.cat-card-desc em {
  font-style: normal;
  color: #f56c6c;
}
.cat-form-col {
  flex: 0 0 440px;
}
.cat-form-wrap {
  flex: 1;
  min-height: 0;
  padding: 20px 16px 4px;
}
.cat-procdef-col {
  flex: 1 1 auto;
}
.cat-procdef-count {
  padding: 0 6px;
  margin-left: 6px;
  font-size: 11px;
  font-style: normal;
  font-weight: 400;
  line-height: 16px;
  color: #909399;
  background: #f4f4f5;
  border-radius: 8px;
}
.cat-procdef-tip {
  flex: 0 0 auto;
  padding: 8px 16px;
  font-size: 12px;
  line-height: 18px;
  color: #d48806;
  background: #fffbe6;
  border-bottom: 1px solid #f0f0f0;
}
.cat-procdef-tip i {
  margin-right: 4px;
}
.cat-procdef-body {
  display: flex;
  flex: 1;
  flex-direction: column;
  min-height: 120px;
  padding: 12px 16px 16px;
}
.cat-procdef-table {
  width: 100%;
}
.cat-procdef-table /deep/ th {
  padding: 6px 0;
  font-size: 12px;
  font-weight: 600;
  color: #606266;
  background: #fafafa;
}
.cat-procdef-table /deep/ td {
  padding: 6px 0;
  font-size: 12px;
}
.cat-procdef-name {
  overflow: hidden;
  font-size: 12px;
  line-height: 18px;
  color: #303133;
  text-overflow: ellipsis;
  white-space: nowrap;
}
.cat-procdef-key {
  overflow: hidden;
  font-size: 11px;
  line-height: 16px;
  color: #909399;
  text-overflow: ellipsis;
  white-space: nowrap;
}
.cat-procdef-key em {
  margin-left: 4px;
  font-style: normal;
  color: #b1b3b8;
}
.cat-procdef-muted {
  color: #c0c4cc;
}
.cat-procdef-unbind {
  color: #f56c6c;
}
.cat-procdef-empty {
  margin: auto 0;
  padding: 24px 8px;
  font-size: 12px;
  color: #909399;
  text-align: center;
}
.cat-procdef-empty i {
  font-size: 28px;
  color: #dcdfe6;
}
.cat-procdef-empty p {
  margin: 10px 0 2px;
}
.cat-state {
  display: inline-block;
  padding: 0 6px;
  font-size: 11px;
  line-height: 18px;
  border-radius: 2px;
}
.cat-state.is-active {
  color: #389e0d;
  background: #f6ffed;
}
.cat-state.is-suspended {
  color: #d48806;
  background: #fffbe6;
}
.cat-state.is-offline {
  color: #909399;
  background: #f4f4f5;
}
.cat-bind-tip {
  margin-bottom: 8px;
  font-size: 12px;
  color: #909399;
}
.cat-bind-empty {
  margin-top: 8px;
  font-size: 12px;
  color: #e6a23c;
}
.cat-form {
  width: 100%;
}
.cat-form .el-form-item {
  margin-bottom: 18px;
}
.cat-form .el-form-item:last-child {
  margin-bottom: 0;
}
.cat-form /deep/ .el-form-item__label {
  padding-right: 8px;
  font-size: 13px;
  white-space: nowrap;
}
.cat-field {
  width: 280px;
}
.cat-number {
  width: 150px;
}
.cat-tip {
  margin-left: 8px;
  font-size: 12px;
  color: #909399;
}
.cat-hint {
  flex: 0 0 auto;
  padding: 12px 16px 14px;
  margin-top: auto;
  font-size: 12px;
  line-height: 20px;
  color: #909399;
  border-top: 1px solid #f0f0f0;
}
.cat-hint-title {
  margin-bottom: 4px;
  font-weight: 600;
  color: #606266;
}
.cat-hint-title i {
  margin-right: 4px;
  color: #909399;
}
.cat-hint ul {
  padding-left: 18px;
  margin: 0;
}
.cat-hint li {
  list-style: disc;
}
@media (max-width: 1280px) {
  .cat-main-cols {
    flex-direction: column;
    min-height: 0;
  }
  .cat-form-col {
    flex: 0 0 auto;
  }
  .cat-procdef-col {
    min-height: 280px;
  }
}
.cat-placeholder {
  flex: 1;
  padding-top: 140px;
  color: #909399;
  text-align: center;
}
.cat-placeholder i {
  font-size: 32px;
  color: #c0c4cc;
}
.cat-placeholder p {
  margin: 12px 0 0;
  font-size: 13px;
}
.cat-actions {
  display: flex;
  flex: 0 0 auto;
  align-items: center;
  padding: 12px 20px;
  border-top: 1px solid #ebeef5;
}
.cat-actions .el-button + .el-button {
  margin-left: 8px;
}
.cat-actions .cat-actions-danger {
  margin-left: auto;
}
</style>
