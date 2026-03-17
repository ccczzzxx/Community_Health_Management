<template>
  <div class="alerts-view">
    <el-alert
      title="预警中心说明"
      type="warning"
      description="系统会自动根据居民的健康检测数据和随访计划生成预警信息。请及时处理高风险预警。"
      show-icon
      class="mb-20"
    />
    <div class="page-card">
    <div class="toolbar">
      <el-select v-model="status" placeholder="状态筛选" clearable style="width: 180px" @change="load">
        <el-option label="NEW" value="NEW" />
        <el-option label="PROCESSING" value="PROCESSING" />
        <el-option label="DONE" value="DONE" />
      </el-select>
      <base-button @click="load">刷新</base-button>
    </div>

    <el-table :data="list" border>
      <el-table-column prop="id" label="ID" width="70" />
      <el-table-column prop="residentId" label="居民ID" width="90" />
      <el-table-column prop="alertType" label="预警类型" width="140" />
      <el-table-column prop="level" label="级别" width="90" />
      <el-table-column prop="message" label="内容" />
      <el-table-column prop="status" label="状态" width="110" />
      <el-table-column label="创建时间" width="180" align="center">
        <template #default="{ row }">
          {{ formatDateTime(row.createdAt) }}
        </template>
      </el-table-column>
      <el-table-column label="操作" width="180">
        <template #default="{ row }">
          <base-button size="small" type="warning" @click="setStatus(row, 'PROCESSING')">处理中</base-button>
          <base-button size="small" type="success" @click="setStatus(row, 'DONE')">已处理</base-button>
        </template>
      </el-table-column>
    </el-table>
  </div>
</div>
</template>

<script setup>
import { computed, ref } from "vue";
import { ElMessage } from "element-plus";
import { alertApi } from "../api/modules";
import { useAuthStore } from "../store/auth";

const auth = useAuthStore();
const canEdit = computed(() => auth.role === "ADMIN" || auth.role === "DOCTOR");

const list = ref([]);
const status = ref("");

const formatDateTime = (dateStr) => {
  if (!dateStr) return "";
  const date = new Date(dateStr);
  const y = date.getFullYear();
  const m = String(date.getMonth() + 1).padStart(2, "0");
  const d = String(date.getDate()).padStart(2, "0");
  const h = String(date.getHours()).padStart(2, "0");
  const min = String(date.getMinutes()).padStart(2, "0");
  const s = String(date.getSeconds()).padStart(2, "0");
  return `${y}-${m}-${d} ${h}:${min}:${s}`;
};

const load = async () => {
  try {
    const params = {};
    if (status.value) params.status = status.value;
    const res = await alertApi.list(params);
    list.value = res.data || [];
  } catch (error) {
    console.error("加载预警列表失败:", error);
    ElMessage.error(error.message || "获取预警列表失败");
  }
};

const setStatus = async (row, targetStatus) => {
  try {
    await alertApi.updateStatus(row.id, targetStatus);
    ElMessage.success("状态已更新");
    load();
  } catch (error) {
    ElMessage.error(error.message);
  }
};

load();
</script>

<style scoped>
.alerts-view {
  max-width: 1200px;
  margin: 0 auto;
}
.mb-20 {
  margin-bottom: 20px;
}
</style>
