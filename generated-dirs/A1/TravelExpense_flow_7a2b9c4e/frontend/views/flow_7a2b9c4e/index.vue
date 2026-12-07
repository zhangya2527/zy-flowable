<template>
  <div class="flow-page">
    <div class="flow-page__head">流程：TravelExpense_flow_7a2b9c4e</div>
    <!-- 在此按流程顺序引入各节点页面：./nodes/ 下的 index.vue -->
  </div>
</template>

<script>
export default {
  name: 'Flow7a2b9c4ePage',
  props: { config: { type: Object, default: () => ({}) } }
}
</script>

<style scoped>
.flow-page { padding: 16px; background: #fff; }
.flow-page__head { font-size: 16px; font-weight: 500; margin-bottom: 16px; }
</style>
