<template>
  <el-dialog
    :visible.sync="visible"
    :title="dialogTitle"
    width="80%"
    top="5vh"
    append-to-body
    custom-class="flow-diagram-dialog"
    @opened="handleOpened"
    @closed="handleClosed"
  >
    <div class="fdd">
      <!-- 基本信息 -->
      <div class="fdd__meta">
        <span class="fdd__name">{{ info.definitionName || row.name || '流程图' }}</span>
        <el-tag v-if="info.version" size="mini" type="info">v{{ info.version }}</el-tag>
        <el-tag v-if="info.suspended" size="mini" type="warning">已挂起</el-tag>
        <span class="fdd__item">流程标识：{{ info.definitionKey || row.flowKey || '—' }}</span>
        <span class="fdd__item">部署ID：{{ info.deploymentId || row.deploymentId || '—' }}</span>
        <span class="fdd__item">部署时间：{{ info.deploymentTime || row.deploymentTime || '—' }}</span>
      </div>

      <!-- 画布 -->
      <div v-loading="status === 'loading'" class="fdd__body" element-loading-text="正在加载流程图">
        <div ref="canvas" class="fdd__canvas"></div>
        <div v-if="status === 'error'" class="fdd__error">
          <i class="el-icon-warning-outline"></i>
          <p class="fdd__error-text">{{ errorMsg }}</p>
          <el-button size="small" type="primary" plain icon="el-icon-refresh" @click="load">重新加载</el-button>
        </div>
        <div v-if="status === 'empty'" class="fdd__error">
          <i class="el-icon-document"></i>
          <p class="fdd__error-text">该流程图缺少图形信息（BPMNDiagram），无法预览</p>
        </div>
      </div>
    </div>

    <div slot="footer" class="fdd__footer">
      <el-button-group>
        <el-button size="small" icon="el-icon-rank" :disabled="status !== 'success'" @click="fitViewport">适应屏幕</el-button>
        <el-button size="small" icon="el-icon-zoom-in" :disabled="status !== 'success'" @click="zoom(true)">放大</el-button>
        <el-button size="small" icon="el-icon-zoom-out" :disabled="status !== 'success'" @click="zoom(false)">缩小</el-button>
      </el-button-group>
      <span class="fdd__zoom">{{ zoomText }}</span>
      <span class="fdd__tips">支持滚轮缩放、拖拽平移</span>
      <span class="fdd__spacer"></span>
      <el-button size="small" icon="el-icon-document-copy" :disabled="!xml" @click="copyXml">复制 XML</el-button>
      <el-button size="small" icon="el-icon-download" :disabled="!xml" @click="downloadXml">下载 XML</el-button>
      <el-button size="small" @click="visible = false">关 闭</el-button>
    </div>
  </el-dialog>
</template>

<script>
import { CustomViewer } from '@/components/Process/common';
import { getDiagram } from '@/api/flowable/definition';

const MIN_ZOOM = 0.2;
const MAX_ZOOM = 4;

export default {
  name: 'FlowDiagramDialog',
  data() {
    return {
      visible: false,
      // idle / loading / success / empty / error
      status: 'idle',
      errorMsg: '',
      row: {},
      info: {},
      xml: '',
      viewer: null,
      zoomLevel: 1
    };
  },
  computed: {
    dialogTitle() {
      const name = this.info.definitionName || this.row.name;
      return name ? `流程图 - ${name}` : '流程图';
    },
    zoomText() {
      return this.status === 'success' ? Math.round(this.zoomLevel * 100) + '%' : '—';
    }
  },
  beforeDestroy() {
    this.destroyViewer();
  },
  methods: {
    /** 由父组件调用：打开并加载指定流程定义 */
    open(row) {
      this.row = row || {};
      this.info = {};
      this.xml = '';
      this.errorMsg = '';
      this.status = 'loading';
      this.visible = true;
      this.$nextTick(() => this.load());
    },
    /** 查询流程图并渲染 */
    async load() {
      const definitionKey = this.row && (this.row.id || this.row.flowKey);
      if (!definitionKey) {
        this.status = 'error';
        this.errorMsg = '缺少流程定义标识，无法查询流程图';
        return;
      }
      this.status = 'loading';
      this.errorMsg = '';
      try {
        const res = await getDiagram(definitionKey);
        const data = (res && res.data) || {};
        this.info = data;
        this.xml = data.diagramXml || '';
        if (!this.xml) {
          throw new Error('接口未返回流程图内容');
        }
        const rendered = await this.render();
        if (!rendered) {
          // 缺少图形信息，状态已置为 empty
          return;
        }
        this.status = 'success';
      } catch (e) {
        this.destroyViewer();
        this.status = 'error';
        this.errorMsg = (e && e.message) || '流程图加载失败';
      }
    },
    /** 渲染 XML 到画布；缺少图形信息时返回 false */
    async render() {
      this.destroyViewer();
      this.viewer = new CustomViewer({
        container: this.$refs.canvas
      });
      await this.viewer.importXML(this.xml);
      const definitions = this.viewer.getDefinitions();
      if (!definitions || !definitions.diagrams || definitions.diagrams.length === 0) {
        this.status = 'empty';
        return false;
      }
      this.viewer.on('canvas.viewbox.changed', this.syncZoom);
      this.$nextTick(() => this.fitViewport());
      return true;
    },
    /** 适应画布 */
    fitViewport() {
      const canvas = this.getCanvas();
      if (!canvas) return;
      canvas.zoom('fit-viewport', 'auto');
      this.syncZoom();
    },
    /** 缩放 */
    zoom(zoomIn) {
      const canvas = this.getCanvas();
      if (!canvas) return;
      const next = canvas.zoom() + (zoomIn ? 0.1 : -0.1);
      if (next < MIN_ZOOM || next > MAX_ZOOM) return;
      canvas.zoom(next);
      this.syncZoom();
    },
    getCanvas() {
      return this.viewer ? this.viewer.get('canvas') : null;
    },
    syncZoom() {
      const canvas = this.getCanvas();
      if (canvas) this.zoomLevel = canvas.zoom();
    },
    /** 复制 XML 到剪贴板 */
    async copyXml() {
      if (!this.xml) return;
      try {
        if (navigator.clipboard && window.isSecureContext) {
          await navigator.clipboard.writeText(this.xml);
        } else {
          const textarea = document.createElement('textarea');
          textarea.value = this.xml;
          textarea.style.position = 'fixed';
          textarea.style.opacity = '0';
          document.body.appendChild(textarea);
          textarea.select();
          document.execCommand('copy');
          document.body.removeChild(textarea);
        }
        this.$modal.msgSuccess('流程图 XML 已复制');
      } catch (e) {
        this.$modal.msgError('复制失败，请使用「下载 XML」');
      }
    },
    /** 下载 XML */
    downloadXml() {
      if (!this.xml) return;
      const key = this.info.definitionKey || this.row.flowKey || 'flow';
      const version = this.info.version || this.row.version || '';
      const fileName = `${key}${version ? '-v' + version : ''}.bpmn20.xml`;
      const blob = new Blob([this.xml], { type: 'application/xml;charset=utf-8' });
      const url = window.URL.createObjectURL(blob);
      const link = document.createElement('a');
      link.href = url;
      link.download = fileName;
      document.body.appendChild(link);
      link.click();
      document.body.removeChild(link);
      window.URL.revokeObjectURL(url);
    },
    destroyViewer() {
      if (this.viewer) {
        try {
          this.viewer.off('canvas.viewbox.changed', this.syncZoom);
          this.viewer.destroy();
        } catch (e) {
          // 忽略销毁异常
        }
        this.viewer = null;
      }
    },
    handleClosed() {
      this.destroyViewer();
      this.status = 'idle';
      this.xml = '';
      this.info = {};
      this.errorMsg = '';
      this.zoomLevel = 1;
    },
    /** 弹窗打开动画结束后重新适配，避免容器初始尺寸为 0 导致图形过小 */
    handleOpened() {
      if (this.status === 'success') {
        this.$nextTick(() => this.fitViewport());
      }
    }
  }
};
</script>

<style lang="scss">
/* bpmn-js 基础样式需全局引入，scoped 会给动态生成的画布节点加不上作用域而失效 */
@import '~bpmn-js/dist/assets/diagram-js.css';
@import '~bpmn-js/dist/assets/bpmn-font/css/bpmn.css';
@import '~bpmn-js/dist/assets/bpmn-font/css/bpmn-embedded.css';
</style>

<style lang="scss" scoped>
.fdd__meta {
  display: flex;
  align-items: center;
  flex-wrap: wrap;
  gap: 12px;
  padding: 0 0 12px;
  font-size: 13px;
  color: #606266;

  .fdd__name {
    font-size: 15px;
    font-weight: 600;
    color: #303133;
  }

  .fdd__item {
    color: #909399;
  }
}

.fdd__body {
  position: relative;
  height: 60vh;
  min-height: 320px;
  border: 1px solid #ebeef5;
  border-radius: 4px;
  background-color: #fafafa;
  overflow: hidden;
}

.fdd__canvas {
  width: 100%;
  height: 100%;

  /* diagram-js 默认给 svg 加了 min-height:650px，弹窗内需按容器高度自适应 */
  ::v-deep .djs-container {
    width: 100% !important;
    height: 100% !important;
    overflow: hidden;
  }

  ::v-deep .djs-container > svg {
    min-height: 0 !important;
    height: 100% !important;
  }
}

.fdd__error {
  position: absolute;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  background-color: #fafafa;
  color: #909399;

  i {
    font-size: 40px;
    margin-bottom: 12px;
    color: #e6a23c;
  }

  .fdd__error-text {
    margin: 0 0 16px;
    font-size: 14px;
    max-width: 80%;
    text-align: center;
    line-height: 22px;
  }
}

.fdd__footer {
  display: flex;
  align-items: center;

  .fdd__zoom {
    margin-left: 12px;
    min-width: 46px;
    font-size: 13px;
    color: #606266;
  }

  .fdd__tips {
    margin-left: 8px;
    font-size: 12px;
    color: #c0c4cc;
  }

  .fdd__spacer {
    flex: 1;
  }
}
</style>
