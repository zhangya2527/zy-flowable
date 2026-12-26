<template>
  <div class="app-container apply-container">
    <!-- 状态概览 -->
    <el-row :gutter="12" class="stat-row">
      <el-col :span="8">
        <div class="stat-card" :class="{ active: queryParams.status === 'all' }" @click="handleStatusChange('all')">
          <div class="stat-icon"><i class="el-icon-document-copy"></i></div>
          <div class="stat-body">
            <div class="stat-value">{{ summary.total }}</div>
            <div class="stat-label">累计申请</div>
          </div>
        </div>
      </el-col>
      <el-col :span="8">
        <div class="stat-card" :class="{ active: queryParams.status === 'running' }" @click="handleStatusChange('running')">
          <div class="stat-icon running"><i class="el-icon-loading"></i></div>
          <div class="stat-body">
            <div class="stat-value">{{ summary.running }}</div>
            <div class="stat-label">进行中</div>
          </div>
        </div>
      </el-col>
      <el-col :span="8">
        <div class="stat-card" :class="{ active: queryParams.status === 'completed' }" @click="handleStatusChange('completed')">
          <div class="stat-icon completed"><i class="el-icon-circle-check"></i></div>
          <div class="stat-body">
            <div class="stat-value">{{ summary.completed }}</div>
            <div class="stat-label">已完成</div>
          </div>
        </div>
      </el-col>
    </el-row>

    <!-- 搜索条件 -->
    <el-form :model="queryParams" ref="queryForm" :inline="true" v-show="showSearch" label-width="68px">
      <el-form-item label="流程名称" prop="name">
        <el-input
          v-model="queryParams.name"
          placeholder="请输入流程名称"
          clearable
          size="small"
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
        <el-button type="primary" plain icon="el-icon-plus" size="mini" @click="handleCreate">发起新申请</el-button>
      </el-col>
      <el-col :span="1.5">
        <el-button plain icon="el-icon-refresh" size="mini" @click="refreshAll">刷新</el-button>
      </el-col>
      <right-toolbar :showSearch.sync="showSearch" @queryTable="refreshAll"></right-toolbar>
    </el-row>

    <el-table v-loading="loading" :data="applyList" border>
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
      <el-table-column label="发起身份" align="left" prop="startIdentity" min-width="220" :show-overflow-tooltip="true">
        <template slot-scope="scope">
          <span v-if="scope.row.startIdentity">{{ scope.row.startIdentity }}</span>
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
      <el-table-column label="操作" width="160" fixed="right" align="center" class-name="small-padding fixed-width">
        <template slot-scope="scope">
          <el-button size="mini" type="text" icon="el-icon-view" @click="handleDetail(scope.row)">查看进度</el-button>
          <el-button
            v-if="scope.row.activeTask"
            size="mini"
            type="text"
            icon="el-icon-circle-close"
            @click="handleStop(scope.row)"
          >撤销申请</el-button>
        </template>
      </el-table-column>
      <template slot="empty">
        <div class="empty-tip">
          <i class="el-icon-folder-opened"></i>
          <p class="empty-title">{{ emptyTitle }}</p>
          <p class="empty-sub">发起申请后，可在这里查看审批进度与当前办理人</p>
          <el-button type="primary" size="mini" icon="el-icon-plus" @click="handleCreate">去发起申请</el-button>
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
import { myProcessList, stopProcess } from "@/api/flowable/process";
import FlowSubjectLink from "../components/FlowSubjectLink";

export default {
  name: "MyApply",
  components: { FlowSubjectLink },
  data() {
    return {
      // 遮罩层
      loading: true,
      // 显示搜索条件
      showSearch: true,
      // 总条数
      total: 0,
      // 我的申请列表
      applyList: [],
      // 状态统计
      summary: {
        total: 0,
        running: 0,
        completed: 0
      },
      // 查询参数：status 为分类（all/running/completed）
      queryParams: {
        pageNum: 1,
        pageSize: 10,
        name: null,
        status: "all"
      }
    };
  },
  computed: {
    emptyTitle() {
      if (this.queryParams.status === "running") {
        return "暂无进行中的申请";
      }
      if (this.queryParams.status === "completed") {
        return "暂无已完成的申请";
      }
      return "暂无申请记录";
    }
  },
  created() {
    this.refreshAll();
  },
  methods: {
    /** 刷新列表与统计 */
    refreshAll() {
      this.getList();
      this.loadSummary();
    },
    /** 查询我的申请列表 */
    getList() {
      this.loading = true;
      const params = {
        pageNum: this.queryParams.pageNum,
        pageSize: this.queryParams.pageSize,
        name: this.queryParams.name,
        status: this.queryParams.status
      };
      myProcessList(params)
        .then(response => {
          const data = response.data || {};
          this.applyList = data.records || [];
          this.total = data.total || 0;
        })
        .finally(() => {
          this.loading = false;
        });
    },
    /** 加载三个状态的数量，用于顶部概览 */
    loadSummary() {
      const base = { name: this.queryParams.name };
      Promise.all([
        myProcessList(Object.assign({ pageNum: 1, pageSize: 1, status: "all" }, base)),
        myProcessList(Object.assign({ pageNum: 1, pageSize: 1, status: "running" }, base)),
        myProcessList(Object.assign({ pageNum: 1, pageSize: 1, status: "completed" }, base))
      ])
        .then(([allRes, runningRes, completedRes]) => {
          this.summary = {
            total: (allRes.data && allRes.data.total) || 0,
            running: (runningRes.data && runningRes.data.total) || 0,
            completed: (completedRes.data && completedRes.data.total) || 0
          };
        })
        .catch(() => {});
    },
    /** 点击概览卡片切换分类 */
    handleStatusChange(status) {
      if (this.queryParams.status === status) {
        return;
      }
      this.queryParams.status = status;
      this.queryParams.pageNum = 1;
      this.getList();
    },
    /** 搜索按钮操作 */
    handleQuery() {
      this.queryParams.pageNum = 1;
      this.refreshAll();
    },
    /** 重置按钮操作 */
    resetQuery() {
      this.resetForm("queryForm");
      this.queryParams.status = "all";
      this.queryParams.pageNum = 1;
      this.refreshAll();
    },
    /** 发起新申请：跳到已发任务页面发起流程 */
    handleCreate() {
      this.$router.push({ path: "/task/process" });
    },
    /** 查看申请进度 */
    handleDetail(row) {
      this.$router.push({
        path: "/flowable/task/myProcess/detail/index",
        query: {
          procInsId: row.procInsId,
          deployId: row.deployId,
          taskId: row.taskId
        }
      });
    },
    /** 撤销申请 */
    handleStop(row) {
      this.$confirm('是否确认撤销申请编号为"' + row.procInsId + '"的流程?', "警告", {
        confirmButtonText: "确定",
        cancelButtonText: "取消",
        type: "warning"
      })
        .then(() => {
          return stopProcess({ instanceId: row.procInsId });
        })
        .then(res => {
          this.$modal.msgSuccess(res.msg || "撤销成功");
          this.refreshAll();
        })
        .catch(() => {});
    }
  }
};
</script>

<style scoped>
.apply-container .stat-row {
  margin-bottom: 8px;
}
.apply-container .stat-card {
  display: flex;
  align-items: center;
  padding: 14px 18px;
  margin-bottom: 12px;
  background: #fff;
  border: 1px solid #ebeef5;
  border-radius: 6px;
  cursor: pointer;
  transition: all 0.2s;
}
.apply-container .stat-card:hover {
  border-color: #b3d8ff;
  box-shadow: 0 2px 8px rgba(64, 158, 255, 0.12);
}
.apply-container .stat-card.active {
  border-color: #409eff;
  box-shadow: 0 0 0 1px #409eff inset;
}
.apply-container .stat-icon {
  width: 42px;
  height: 42px;
  line-height: 42px;
  margin-right: 14px;
  font-size: 20px;
  text-align: center;
  color: #409eff;
  background: #ecf5ff;
  border-radius: 50%;
}
.apply-container .stat-icon.running {
  color: #e6a23c;
  background: #fdf6ec;
}
.apply-container .stat-icon.completed {
  color: #67c23a;
  background: #f0f9eb;
}
.apply-container .stat-value {
  font-size: 22px;
  font-weight: 600;
  line-height: 1.2;
  color: #303133;
}
.apply-container .stat-label {
  font-size: 12px;
  color: #909399;
}
.apply-container .text-muted {
  color: #909399;
}
.apply-container .empty-tip {
  padding: 36px 0;
  color: #909399;
  text-align: center;
}
.apply-container .empty-tip i {
  font-size: 42px;
  color: #c0c4cc;
}
.apply-container .empty-title {
  margin: 12px 0 4px;
  font-size: 14px;
  color: #606266;
}
.apply-container .empty-sub {
  margin: 0 0 12px;
  font-size: 12px;
  color: #a8abb2;
}
</style>
