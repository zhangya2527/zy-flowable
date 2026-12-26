<template>
  <div class="custom-page">
    <div class="custom-page__head">
      <span class="custom-page__title">提交差旅申请</span>
      <span class="custom-page__desc"></span>
    </div>
    <el-form ref="form" :model="form" :rules="rules" label-width="140px" size="small">
      <el-form-item label="申请单号" prop="applyNo">
        <el-input v-model="form.applyNo" />
      </el-form-item>
      <el-form-item label="申请人" prop="applicant">
        <el-input v-model="form.applicant" />
      </el-form-item>
      <el-form-item label="申请部门" prop="deptName">
        <el-input v-model="form.deptName" />
      </el-form-item>
      <el-form-item label="申请日期" prop="applyDate">
        <el-input v-model="form.applyDate" />
      </el-form-item>
      <el-form-item label="金额（元）" prop="amount">
        <el-input v-model="form.amount" />
      </el-form-item>
      <el-form-item label="申请事由" prop="reason">
        <el-input v-model="form.reason" />
      </el-form-item>
      <el-form-item label="附件" prop="attachment">
        <el-input v-model="form.attachment" />
      </el-form-item>
      <el-form-item label="备注" prop="remark">
        <el-input v-model="form.remark" />
      </el-form-item>
      <el-form-item>
        <el-button type="primary" :loading="loading" @click="submitForm">提交</el-button>
      </el-form-item>
    </el-form>
  </div>
</template>

<script>
import { submitStart1 } from '@/api/flowable/generated/flow_7a2b9c4e'

export default {
  name: 'Start1Page',
  props: { config: { type: Object, default: () => ({}) } },
  data() {
    return {
      loading: false,
      form: {
        applyNo: '',
        applicant: '',
        deptName: '',
        applyDate: '',
        amount: '',
        reason: '',
        attachment: '',
        remark: '',
      },
      rules: {
        applyNo: [{ required: true, message: '请输入申请单号', trigger: 'blur' }],
        applicant: [{ required: true, message: '请输入申请人', trigger: 'blur' }],
        deptName: [{ required: true, message: '请输入申请部门', trigger: 'blur' }],
        applyDate: [{ required: true, message: '请输入申请日期', trigger: 'blur' }],
        amount: [{ required: true, message: '请输入金额（元）', trigger: 'blur' }],
      },
      options: {
        applyNoOptions: [],
        applicantOptions: [],
        deptNameOptions: [],
        applyDateOptions: [],
        amountOptions: [],
        reasonOptions: [],
        attachmentOptions: [],
        remarkOptions: [],
      }
    }
  },
  methods: {
    submitForm() {
      this.$refs.form.validate(valid => {
        if (!valid) return
        this.loading = true
        submitStart1(this.form).then(() => {
          this.$modal.msgSuccess('提交成功')
        }).finally(() => { this.loading = false })
      })
    }
  }
}
</script>

<style scoped>
.custom-page { padding: 16px; background: #fff; }
.custom-page__head { display: flex; align-items: baseline; margin-bottom: 16px; }
.custom-page__title { font-size: 16px; font-weight: 500; color: #303133; }
.custom-page__desc { margin-left: 12px; font-size: 12px; color: #909399; }
</style>
