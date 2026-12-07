<template>
  <div class="flow-file-list">
    <div class="ffl__head">
      <span class="ffl__title">{{ title }}</span>
      <span v-if="fileList.length" class="ffl__count">共 {{ fileList.length }} 个</span>
    </div>

    <div v-if="!fileList.length" class="ffl__empty">
      <i class="el-icon-folder-opened"></i>
      {{ emptyText }}
    </div>

    <div v-else class="ffl__items">
      <div v-for="(file, index) in fileList" :key="file.url + '_' + index" class="ffl__item">
        <i class="el-icon-document ffl__icon"></i>
        <div class="ffl__info">
          <a
            class="ffl__name"
            :href="file.url"
            target="_blank"
            rel="noopener noreferrer"
            :title="file.name"
          >{{ file.name }}</a>
          <span v-if="file.meta" class="ffl__meta">{{ file.meta }}</span>
        </div>
        <a class="ffl__action" :href="file.url" :download="file.name">下载</a>
      </div>
    </div>
  </div>
</template>

<script>
/**
 * 流程文件统一展示组件
 *
 * 四个任务入口打开的同一个预览页共用本组件，保证文件区字段与行为一致。
 * 数据来源：流程变量 + 表单 JSON 中的上传组件字段，不新增后端接口、不改变文件访问权限。
 * 入参：
 * - variables 流程变量对象
 * - formJson   表单 JSON（用于识别上传字段及其中文标签）
 * - title / emptyText 文案
 */
const UPLOAD_TYPES = ['upload', 'file', 'picture', 'image']

function isUploadWidget (widget) {
  if (!widget || typeof widget !== 'object') {
    return false
  }
  const type = String(widget.type || '').toLowerCase()
  if (UPLOAD_TYPES.some(item => type.indexOf(item) >= 0)) {
    return true
  }
  const options = widget.options || {}
  return options.dataType === 'file' || options.dataType === 'image'
}

function collectUploadFields (widgets, result) {
  if (!Array.isArray(widgets)) {
    return result
  }
  widgets.forEach(widget => {
    if (!widget || typeof widget !== 'object') {
      return
    }
    if (isUploadWidget(widget)) {
      const key = widget.key || widget.model || widget.id
      if (key) {
        result.push({ key: key, label: widget.label || '' })
      }
    }
    if (Array.isArray(widget.widgetList)) {
      collectUploadFields(widget.widgetList, result)
    }
    if (Array.isArray(widget.columns)) {
      widget.columns.forEach(column => {
        if (column && Array.isArray(column.widgetList)) {
          collectUploadFields(column.widgetList, result)
        }
      })
    }
  })
  return result
}

function fileNameFromUrl (url) {
  if (!url || typeof url !== 'string') {
    return ''
  }
  const clean = url.split(/[?#]/)[0]
  const name = clean.substring(clean.lastIndexOf('/') + 1)
  try {
    return decodeURIComponent(name) || '附件'
  } catch (e) {
    return name || '附件'
  }
}

function looksLikeFileUrl (url) {
  if (!url || typeof url !== 'string') {
    return false
  }
  return /\.(pdf|docx?|xlsx?|pptx?|txt|csv|zip|rar|7z|png|jpe?g|gif|bmp|webp)(\?|$)/i.test(url) ||
    url.indexOf('/profile/') >= 0
}

function buildFileItem (value, label) {
  if (!value) {
    return null
  }
  if (typeof value === 'string') {
    const url = value.trim()
    if (!url) {
      return null
    }
    return { name: label || fileNameFromUrl(url), url: url, meta: '' }
  }
  if (Array.isArray(value)) {
    return null
  }
  const url = value.url || value.path || value.fileUrl ||
    (value.response && (value.response.url || value.response.fileUrl)) || ''
  if (!url) {
    return null
  }
  const name = value.name || value.fileName || label || fileNameFromUrl(url)
  const meta = value.uploadTime || value.createTime || value.time || ''
  return { name: name, url: url, meta: meta ? String(meta) : '' }
}

function normalizeValue (value, label) {
  let source = value
  if (typeof source === 'string') {
    try {
      const parsed = JSON.parse(source)
      if (parsed && typeof parsed === 'object') {
        source = parsed
      }
    } catch (e) {
      // 普通字符串按单个文件地址处理
    }
  }
  if (Array.isArray(source)) {
    return source.map(item => buildFileItem(item, label)).filter(Boolean)
  }
  return [buildFileItem(source, label)].filter(Boolean)
}

export default {
  name: 'FlowFileList',
  props: {
    variables: {
      type: Object,
      default: () => ({})
    },
    formJson: {
      type: Object,
      default: () => null
    },
    title: {
      type: String,
      default: '相关文件'
    },
    emptyText: {
      type: String,
      default: '暂无相关文件'
    }
  },
  computed: {
    fileList () {
      const variables = this.variables || {}
      const fields = collectUploadFields((this.formJson && this.formJson.widgetList) || [], [])
      const result = []
      const seen = new Set()

      const append = items => {
        items.forEach(item => {
          if (!item || seen.has(item.url)) {
            return
          }
          seen.add(item.url)
          result.push(item)
        })
      }

      fields.forEach(field => {
        if (Object.prototype.hasOwnProperty.call(variables, field.key)) {
          append(normalizeValue(variables[field.key], field.label))
        }
      })

      // 兜底：表单 JSON 未识别到上传字段时，扫描变量中像文件地址的字符串/数组/对象
      if (!fields.length) {
        Object.keys(variables).forEach(key => {
          const value = variables[key]
          if (!value) {
            return
          }
          if (typeof value === 'string') {
            if (looksLikeFileUrl(value)) {
              append(normalizeValue(value, key))
            }
            return
          }
          if (typeof value !== 'object') {
            return
          }
          append(normalizeValue(value, key).filter(item => looksLikeFileUrl(item.url)))
        })
      }

      return result
    }
  }
}
</script>

<style lang="scss" scoped>
/* 设计令牌：主色 #1677FF · 分割线 #F0F0F0 · 卡片圆角 8 · 正文 14 / 辅助 12 */
.flow-file-list {
  margin: 16px 0 24px;
  padding: 16px 24px;
  border: 1px solid #f0f0f0;
  border-radius: 8px;
  background: #ffffff;
}

.ffl__head {
  display: flex;
  align-items: center;
  justify-content: space-between;
  margin-bottom: 12px;
}

.ffl__title {
  position: relative;
  padding-left: 11px;
  font-size: 14px;
  font-weight: 500;
  line-height: 22px;
  color: rgba(0, 0, 0, 0.88);

  &::before {
    content: '';
    position: absolute;
    left: 0;
    top: 4px;
    width: 3px;
    height: 14px;
    border-radius: 2px;
    background: #1677ff;
  }
}

.ffl__count {
  font-size: 12px;
  color: rgba(0, 0, 0, 0.45);
}

.ffl__empty {
  padding: 24px 0;
  text-align: center;
  font-size: 12px;
  color: rgba(0, 0, 0, 0.45);
  border: 1px dashed #d9d9d9;
  border-radius: 4px;
  background: #fafafa;

  i {
    margin-right: 6px;
  }
}

.ffl__items {
  border-top: 1px solid #f0f0f0;
}

.ffl__item {
  display: flex;
  align-items: center;
  min-height: 48px;
  padding: 8px 0;
  border-bottom: 1px solid #f0f0f0;

  &:last-child {
    border-bottom: none;
  }
}

.ffl__icon {
  margin-right: 12px;
  font-size: 18px;
  color: #1677ff;
}

.ffl__info {
  flex: 1;
  min-width: 0;
}

.ffl__name {
  display: block;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
  font-size: 14px;
  color: #1677ff;

  &:hover {
    color: #4096ff;
  }
}

.ffl__meta {
  margin-top: 2px;
  font-size: 12px;
  color: rgba(0, 0, 0, 0.45);
}

.ffl__action {
  margin-left: 16px;
  flex: none;
  font-size: 12px;
  color: #1677ff;

  &:hover {
    color: #4096ff;
  }
}
</style>
