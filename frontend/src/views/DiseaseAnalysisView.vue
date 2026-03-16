<template>
  <div class="analysis-view">
    <h2>疾病分析与统计</h2>
    
    <div class="charts-grid">
      <el-card class="chart-card">
        <template #header>
          <div class="card-header">
            <span>社区疾病谱分布</span>
          </div>
        </template>
        <div ref="diseaseChartRef" class="chart-container"></div>
      </el-card>

      <el-card class="chart-card">
        <template #header>
          <div class="card-header">
            <span>居民性别分布</span>
          </div>
        </template>
        <div ref="genderChartRef" class="chart-container"></div>
      </el-card>
    </div>

    <el-card class="data-card" style="margin-top: 20px">
      <template #header>
        <div class="card-header">
          <span>常见病与多发病统计</span>
        </div>
      </template>
      <el-table :data="diseaseData" style="width: 100%">
        <el-table-column prop="name" label="疾病名称" />
        <el-table-column prop="value" label="患病人数" sortable />
        <el-table-column label="占比">
          <template #default="{ row }">
            <el-progress :percentage="calculatePercentage(row.value)" />
          </template>
        </el-table-column>
      </el-table>
    </el-card>
  </div>
</template>

<script setup>
import { ref, onMounted } from "vue";
import * as echarts from "echarts";
import { statsApi } from "../api/modules";

const diseaseChartRef = ref(null);
const genderChartRef = ref(null);
const diseaseData = ref([]);
const totalCases = ref(0);

const calculatePercentage = (val) => {
  if (totalCases.value === 0) return 0;
  return Number(((val / totalCases.value) * 100).toFixed(1));
};

const initCharts = async () => {
  // 疾病分布图
  const diseaseRes = await statsApi.disease();
  const diseaseList = diseaseRes.data;
  diseaseData.value = diseaseList;
  totalCases.value = diseaseList.reduce((acc, cur) => acc + cur.value, 0);

  const diseaseChart = echarts.init(diseaseChartRef.value);
  diseaseChart.setOption({
    tooltip: { trigger: 'item' },
    legend: { top: '5%', left: 'center' },
    series: [
      {
        name: '疾病分布',
        type: 'pie',
        radius: ['40%', '70%'],
        avoidLabelOverlap: false,
        itemStyle: {
          borderRadius: 10,
          borderColor: '#fff',
          borderWidth: 2
        },
        label: { show: false, position: 'center' },
        emphasis: {
          label: { show: true, fontSize: 20, fontWeight: 'bold' }
        },
        labelLine: { show: false },
        data: diseaseList
      }
    ]
  });

  // 性别分布图
  const genderRes = await statsApi.gender();
  const genderList = genderRes.data.map(item => ({
    ...item,
    name: item.name === 'M' ? '男' : (item.name === 'F' ? '女' : '未知')
  }));
  
  const genderChart = echarts.init(genderChartRef.value);
  genderChart.setOption({
    tooltip: { trigger: 'item' },
    legend: { top: '5%', left: 'center' },
    series: [
      {
        name: '性别分布',
        type: 'pie',
        radius: '50%',
        data: genderList,
        emphasis: {
          itemStyle: {
            shadowBlur: 10,
            shadowOffsetX: 0,
            shadowColor: 'rgba(0, 0, 0, 0.5)'
          }
        }
      }
    ]
  });
};

onMounted(() => {
  initCharts();
});
</script>

<style scoped>
.analysis-view {
  padding: 20px;
}
.charts-grid {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 20px;
}
.chart-container {
  height: 300px;
}
</style>
