<template>
  <div class="param-module">
    <el-form-item label="start_1">
      <el-input v-model="value" />
    </el-form-item>
  </div>
</template>

<script>
export default {
  name: 'Start1Module',
  props: { value: { type: [String, Number], default: '' } }
}
</script>

<style scoped>
.param-module { padding: 4px 0; }
</style>
