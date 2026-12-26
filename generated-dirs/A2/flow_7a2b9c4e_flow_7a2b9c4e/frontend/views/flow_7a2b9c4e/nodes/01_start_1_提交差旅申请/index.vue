<template>
  <div class="node-page">
    <div class="node-page__head">提交差旅申请</div>
    <!-- 在此引入 ./params/ 下的参数模块组件 -->
  </div>
</template>

<script>
export default {
  name: 'Start1Page',
  props: { config: { type: Object, default: () => ({}) } }
}
</script>

<style scoped>
.node-page { padding: 16px; }
.node-page__head { font-size: 14px; font-weight: 500; margin-bottom: 12px; }
</style>
