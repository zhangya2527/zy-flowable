<template>
  <div class="app-container trace-container">
    <!-- 搜索条件 -->
    <el-form :model="queryParams" ref="queryForm" :inline="true" v-show="showSearch" label-width="68px">
      <el-form-item label="流程名称" prop="name">
        <el-input
          v-model="queryParams.name"
          placeholder="流程名称 / 申请主题"
          clearable
          size="small"
          @keyup.enter.native="handleQuery"
        />
      </el-form-item>
      <el-form-item label="关联类型" prop="relation">
        <el-select v-model="queryParams.relation" placeholder="全部" clearable size="small" style="width: 130px">
          <el-option label="全部" value="all" />
          <el-option label="我发起的" value="started" />
          <el-option label="我审批的" value="approved" />
        </el-select>
      </el-form-item>
      <el-form-item label="流程状态" prop="status">
        <el-select v-model="queryParams.status" placeholder="全部状态" clearable size="small" style="width: 130px">
          <el-option label="进行中" value="running" />
          <el-option label="已完成" value="completed" />
        </el-select>
      </el-form-item>
      <el-form-item>
        <el-button type="primary" icon="el-icon-search" size="mini" @click="handleQuery">搜索</el-button>
        <el-button icon="el-icon-refresh" size="mini" @click="resetQuery">重置</el-button>
      </el-form-item>
    </el-form>

    <el-row :gutter="10" class="mb8">
      <el-col :span="1.5">
        <el-button type="primary" plain icon="el-icon-refresh" size="mini" @click="getList">刷新</el-button>
      </el-col>
      <right-toolbar :showSearch.sync="showSearch" @queryTable="getList"></right-toolbar>
    </el-row>

    <!-- 合并列表：我发起的 + 我审批的（含转办、加签） -->
    <el-table v-loading="loading" :data="traceData" border class="trace-table">
      <el-table-column label="申请单号" align="center" prop="procInsId" width="120" :show-overflow-tooltip="true" />
      <el-table-column label="流程主题" align="left" prop="procInstName" min-width="200" :show-overflow-tooltip="true">
        <template slot-scope="scope">
          <flow-subject-link :row="scope.row" />
        </template>
      </el-table-column>
      <el-table-column label="流程名" align="left" prop="procDefName" min-width="140" :show-overflow-tooltip="true" />
      <el-table-column label="申请者" align="center" prop="startUserName" width="110">
        <template slot-scope="scope">
          <span v-if="scope.row.startUserName">{{ scope.row.startUserName }}</span>
          <span v-else style="color:#c0c4cc;">—</span>
        </template>
      </el-table-column>
      <el-table-column label="申请日期" align="center" prop="applyTime" width="160">
        <template slot-scope="scope">
          <span v-if="scope.row.applyTime">{{ scope.row.applyTime }}</span>
          <span v-else style="color:#c0c4cc;">—</span>
        </template>
      </el-table-column>
      <el-table-column label="申请者公司" align="center" prop="startCompanyName" width="130">
        <template slot-scope="scope">
          <span v-if="scope.row.startCompanyName">{{ scope.row.startCompanyName }}</span>
          <span v-else style="color:#c0c4cc;">—</span>
        </template>
      </el-table-column>
      <el-table-column label="当前参与者" align="center" prop="assigneeName" width="130">
        <template slot-scope="scope">
          <span v-if="scope.row.assigneeName">{{ scope.row.assigneeName }}</span>
          <span v-else style="color:#c0c4cc;">—</span>
        </template>
      </el-table-column>
      <el-table-column label="接收日期" align="center" prop="taskCreateTime" width="160">
        <template slot-scope="scope">
          <span v-if="scope.row.taskCreateTime">{{ scope.row.taskCreateTime }}</span>
          <span v-else style="color:#c0c4cc;">—</span>
        </template>
      </el-table-column>
      <el-table-column label="当前节点" align="center" prop="taskName" min-width="130">
        <template slot-scope="scope">
          <span v-if="scope.row.taskName">{{ scope.row.taskName }}</span>
          <span v-else style="color:#c0c4cc;">—</span>
        </template>
      </el-table-column>
      <el-table-column label="滞留" align="center" prop="stayText" width="130">
        <template slot-scope="scope">
          <span v-if="scope.row.stayText">{{ scope.row.stayText }}</span>
          <span v-else style="color:#c0c4cc;">—</span>
        </template>
      </el-table-column>
      <el-table-column label="操作" width="150" fixed="right" align="center" class-name="small-padding fixed-width">
        <template slot-scope="scope">
          <el-button size="mini" type="text" icon="el-icon-tickets" @click="handleDetail(scope.row)">详情</el-button>
          <el-button
            v-if="scope.row.startedByMe && scope.row.activeTask"
            size="mini"
            type="text"
            icon="el-icon-circle-close"
            @click="handleStop(scope.row)"
          >取消申请</el-button>
        </template>
      </el-table-column>
      <template slot="empty">
        <div class="empty-tip">
          <i class="el-icon-document"></i>
          <p class="empty-title">暂无相关流程</p>
          <p class="empty-sub">你发起的流程和处理过的审批会统一显示在这里</p>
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
  </div>
</template>

<script>
import { traceList, stopProcess } from "@/api/flowable/process";
import FlowSubjectLink from "../components/FlowSubjectLink";

export default {
  name: "FlowTrace",
  components: { FlowSubjectLink },
  data() {
    return {
      // 遮罩层
      loading: true,
      // 显示搜索条件
      showSearch: true,
      // 总条数
      total: 0,
      // 合并后的流程列表
      traceData: [],
      // 查询参数
      queryParams: {
        pageNum: 1,
        pageSize: 10,
        name: null,
        relation: "all",
        status: null
      }
    };
  },
  created() {
    this.getList();
  },
  methods: {
    /** 查询合并列表：我发起的 + 我审批的（含转办、加签） */
    getList() {
      this.loading = true;
      traceList(this.queryParams)
        .then(response => {
          const data = response.data || {};
          this.traceData = data.records || [];
          this.total = data.total || 0;
        })
        .finally(() => {
          this.loading = false;
        });
    },
    /** 我审批标签的悬浮提示：我最后一次处理的节点与时间 */
    approvedTip(row) {
      const node = row.myTaskName || "审批节点";
      const time = row.myFinishTime || "尚未办结";
      return "我处理：" + node + "（" + time + "）";
    },
    /** 搜索按钮操作 */
    handleQuery() {
      this.queryParams.pageNum = 1;
      this.getList();
    },
    /** 重置按钮操作 */
    resetQuery() {
      this.resetForm("queryForm");
      this.queryParams.relation = "all";
      this.queryParams.status = null;
      this.handleQuery();
    },
    /** 查看详情：统一使用流程详情页，并带上返回路径 */
    handleDetail(row) {
      this.$router.push({
        path: "/flowable/task/myProcess/detail/index",
        query: {
          procInsId: row.procInsId,
          deployId: row.deployId,
          taskId: row.taskId,
          from: "/task/flowTrace"
        }
      });
    },
    /** 取消申请 */
    handleStop(row) {
      this.$confirm('是否确认取消流程编号为"' + row.procInsId + '"的申请?', "警告", {
        confirmButtonText: "确定",
        cancelButtonText: "取消",
        type: "warning"
      })
        .then(() => {
          return stopProcess({ instanceId: row.procInsId });
        })
        .then(res => {
          this.$modal.msgSuccess(res.msg || "取消成功");
          this.getList();
        })
        .catch(() => {});
    }
  }
};
</script>

<style scoped>
.trace-container .trace-table {
  margin-top: 4px;
}
.trace-container .relation-tag {
  margin-left: 4px;
}
.trace-container .text-muted {
  color: #909399;
}
.trace-container .empty-tip {
  padding: 36px 0;
  color: #909399;
  text-align: center;
}
.trace-container .empty-tip i {
  font-size: 42px;
  color: #c0c4cc;
}
.trace-container .empty-title {
  margin: 12px 0 4px;
  font-size: 14px;
  color: #606266;
}
.trace-container .empty-sub {
  margin: 0;
  font-size: 12px;
  color: #a8abb2;
}
</style>
