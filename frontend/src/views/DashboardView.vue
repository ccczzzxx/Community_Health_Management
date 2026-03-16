<template>
  <div>
    <div class="cards">
      <div class="stat-card">
        <div class="label">居民档案总数</div>
        <div class="value">{{ overview.residentCount }}</div>
      </div>
      <div class="stat-card">
        <div class="label">健康信息记录数</div>
        <div class="value">{{ overview.medicalHistoryCount }}</div>
      </div>
      <div class="stat-card">
        <div class="label">待处理预警数</div>
        <div class="value">{{ overview.newAlertCount }}</div>
      </div>
    </div>

    <div class="page-card">
      <h3>居民性别分布</h3>
      <div ref="genderChartRef" class="chart"></div>
    </div>

    <div class="page-card">
      <h3>社区疾病谱统计</h3>
      <div ref="diseaseChartRef" class="chart"></div>
    </div>
  </div>
</template>

<script setup>
import * as echarts from "echarts";
import { nextTick, onBeforeUnmount, onMounted, ref } from "vue";
import { ElMessage } from "element-plus";
import { statsApi } from "../api/modules";

const overview = ref({
  residentCount: 0,
  medicalHistoryCount: 0,
  newAlertCount: 0
});
const genderData = ref([]);
const diseaseData = ref([]);

const genderChartRef = ref();
const diseaseChartRef = ref();
let genderChart;
let diseaseChart;

const renderCharts = () => {
  if (genderChartRef.value) {
    genderChart = echarts.init(genderChartRef.value);
    genderChart.setOption({
      tooltip: { trigger: "item" },
      series: [{ type: "pie", radius: ["35%", "65%"], data: genderData.value }]
    });
  }
  if (diseaseChartRef.value) {
    diseaseChart = echarts.init(diseaseChartRef.value);
    diseaseChart.setOption({
      tooltip: { trigger: "axis" },
      xAxis: { type: "category", data: diseaseData.value.map((i) => i.name) },
      yAxis: { type: "value" },
      series: [{ type: "bar", data: diseaseData.value.map((i) => i.value), itemStyle: { color: "#1f7a8c" } }]
    });
  }
};

const load = async () => {
  try {
    const [overviewRes, genderRes, diseaseRes] = await Promise.all([
      statsApi.overview(),
      statsApi.gender(),
      statsApi.disease()
    ]);
    overview.value = overviewRes.data;
    genderData.value = genderRes.data;
    diseaseData.value = diseaseRes.data;
    await nextTick();
    renderCharts();
  } catch (error) {
    ElMessage.error(error.message);
  }
};

onMounted(load);

onBeforeUnmount(() => {
  genderChart?.dispose();
  diseaseChart?.dispose();
});
</script>

<style scoped>
.cards {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(180px, 1fr));
  gap: 12px;
  margin-bottom: 16px;
}

.stat-card {
  background: rgb(255,250,235);
  border: 1px solid #e6e8ef;
  border-radius: 12px;
  padding: 18px;
}

.label {
  color: #667b88;
  margin-bottom: 8px;
}

.value {
  font-size: 32px;
  font-weight: bold;
  color: #0f5867;
}
</style>
