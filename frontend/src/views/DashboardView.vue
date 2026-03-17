<template>
  <div class="dashboard-view animate-fade-in" v-loading="loading">
    <el-alert
      title="系统维护看板"
      type="warning"
      description="管理员模式：监控系统运行状态、资源负载及数据库备份情况，确保系统稳定运行。"
      show-icon
      class="mb-20"
    />

    <!-- 系统状态统计 -->
    <el-row :gutter="20" class="mb-20">
      <el-col :span="6">
        <div class="stat-card sys-card">
          <div class="label">系统用户总数</div>
          <div class="value">{{ systemStats.totalUsers }}</div>
        </div>
      </el-col>
      <el-col :span="6">
        <div class="stat-card sys-card">
          <div class="label">数据库大小 / 备份数</div>
          <div class="value">{{ systemStats.dbSize }} / {{ systemStats.totalBackups }}</div>
        </div>
      </el-col>
      <el-col :span="6">
        <div class="stat-card sys-card">
          <div class="label">系统运行时长</div>
          <div class="value">{{ systemStats.uptime }}</div>
        </div>
      </el-col>
      <el-col :span="6">
        <div class="stat-card sys-card">
          <div class="label">CPU / 内存负载</div>
          <div class="value">{{ systemStats.cpuUsage }} / {{ systemStats.memoryUsage.split(' / ')[0] }}</div>
        </div>
      </el-col>
    </el-row>

    <el-row :gutter="20">
      <el-col :span="12">
        <el-card class="page-card mb-20">
          <template #header>
            <div class="card-header"><span class="title">全区居民性别分布</span></div>
          </template>
          <div ref="genderChartRef" class="chart"></div>
        </el-card>
      </el-col>
      <el-col :span="12">
        <el-card class="page-card mb-20">
          <template #header>
            <div class="card-header"><span class="title">全区疾病谱统计</span></div>
          </template>
          <div ref="diseaseChartRef" class="chart"></div>
        </el-card>
      </el-col>
    </el-row>
  </div>
</template>

<script setup>
import * as echarts from "echarts";
import { nextTick, onBeforeUnmount, onMounted, ref, reactive } from "vue";
import { ElMessage } from "element-plus";
import { statsApi, systemApi } from "../api/modules";

const loading = ref(false);
const systemStats = reactive({
  totalUsers: 0,
  totalLogs: 0,
  totalBackups: 0,
  dbSize: "0 MB",
  uptime: "0",
  cpuUsage: "0%",
  memoryUsage: "0 / 0"
});

const genderChartRef = ref();
const diseaseChartRef = ref();
let genderChart;
let diseaseChart;

const load = async () => {
  loading.value = true;
  try {
    const [sysRes, genRes, disRes] = await Promise.all([
      systemApi.stats(),
      statsApi.gender(),
      statsApi.disease()
    ]);
    
    Object.assign(systemStats, sysRes.data);
    
    await nextTick();
    renderCharts(genRes.data, disRes.data);
  } catch (error) {
    console.error("加载管理员看板失败", error);
    ElMessage.error("获取统计数据失败");
  } finally {
    loading.value = false;
  }
};

const renderCharts = (genderData, diseaseData) => {
  if (genderChartRef.value) {
    genderChart = echarts.init(genderChartRef.value);
    genderChart.setOption({
      tooltip: { trigger: "item" },
      series: [{ type: "pie", radius: ["35%", "65%"], data: genderData }]
    });
  }
  if (diseaseChartRef.value) {
    diseaseChart = echarts.init(diseaseChartRef.value);
    diseaseChart.setOption({
      tooltip: { trigger: "axis" },
      xAxis: { type: "category", data: diseaseData.map((i) => i.name) },
      yAxis: { type: "value" },
      series: [{ type: "bar", data: diseaseData.map((i) => i.value), itemStyle: { color: "#1f7a8c" } }]
    });
  }
};

onMounted(load);
onBeforeUnmount(() => {
  genderChart?.dispose();
  diseaseChart?.dispose();
});
</script>

<style scoped>
.dashboard-view {
  max-width: 1200px;
  margin: 0 auto;
}

.mb-20 {
  margin-bottom: 20px;
}

.cards {
  display: grid;
  grid-template-columns: repeat(3, 1fr);
  gap: 20px;
}

.stat-card {
  background: #fff;
  padding: 24px;
  border-radius: 12px;
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.05);
  text-align: center;
  transition: transform 0.3s;
}

.stat-card:hover {
  transform: translateY(-5px);
}

.sys-card {
  border-top: 4px solid #f59e0b;
}

.phm-card {
  border-top: 4px solid #1aa094;
}

.stat-card .label {
  color: #64748b;
  font-size: 14px;
  margin-bottom: 8px;
}

.stat-card .value {
  font-size: 24px;
  font-weight: 700;
  color: #1e293b;
}

.page-card {
  background: #fff;
  padding: 24px;
  border-radius: 12px;
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.05);
}

.chart-title {
  font-size: 16px;
  font-weight: 600;
  color: #2f4056;
  margin-bottom: 20px;
  text-align: center;
}

.chart {
  height: 350px;
}

.animate-fade-in { animation: fadeIn 0.4s ease-out; }
@keyframes fadeIn { from { opacity: 0; transform: translateY(10px); } to { opacity: 1; transform: translateY(0); } }
</style>
