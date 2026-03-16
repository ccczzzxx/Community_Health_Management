<template>
  <div class="page-card">
    <div class="toolbar">
      <el-select v-model="selectedResidentId" placeholder="选择居民" clearable style="width: 220px" @change="onResidentChange">
        <el-option v-for="item in residents" :key="item.id" :label="`${item.name} (${item.archiveNo})`" :value="item.id" />
      </el-select>
      <base-button v-if="canEdit" type="primary" @click="showDialog = true">新增检测记录</base-button>
      <base-button @click="load">刷新</base-button>
    </div>

    <el-table :data="list" border>
      <el-table-column prop="measuredAt" label="测量时间" width="170" />
      <el-table-column prop="location" label="地点" width="120" />
      <el-table-column prop="systolicBp" label="收缩压" width="95" />
      <el-table-column prop="diastolicBp" label="舒张压" width="95" />
      <el-table-column prop="bloodSugar" label="血糖" width="95" />
      <el-table-column prop="bloodLipid" label="血脂" width="95" />
      <el-table-column prop="heartRate" label="心率" width="90" />
      <el-table-column prop="sourceType" label="来源" width="90" />
      <el-table-column label="预警" width="90">
        <template #default="{ row }">
          <el-tag :type="row.alertFlag ? 'danger' : 'success'">{{ row.alertFlag ? "异常" : "正常" }}</el-tag>
        </template>
      </el-table-column>
    </el-table>
  </div>

  <div class="page-card" v-if="selectedResidentId">
    <h3>最近20次血压与血糖趋势</h3>
    <div ref="chartRef" class="chart"></div>
  </div>

  <el-dialog v-model="showDialog" title="新增健康检测记录" width="620px">
    <el-form :model="form" label-width="110px">
      <el-form-item label="居民">
        <el-select v-model="form.residentId" style="width: 100%">
          <el-option v-for="item in residents" :key="item.id" :label="`${item.name} (${item.archiveNo})`" :value="item.id" />
        </el-select>
      </el-form-item>
      <el-row :gutter="12">
        <el-col :span="12">
          <el-form-item label="测量时间">
            <el-date-picker v-model="form.measuredAt" type="datetime" value-format="YYYY-MM-DDTHH:mm:ss" style="width: 100%" />
          </el-form-item>
        </el-col>
        <el-col :span="12">
          <el-form-item label="测量地点">
            <el-input v-model="form.location" />
          </el-form-item>
        </el-col>
      </el-row>
      <el-row :gutter="12">
        <el-col :span="12">
          <el-form-item label="收缩压">
            <el-input-number v-model="form.systolicBp" :min="40" :max="250" style="width: 100%" />
          </el-form-item>
        </el-col>
        <el-col :span="12">
          <el-form-item label="舒张压">
            <el-input-number v-model="form.diastolicBp" :min="30" :max="180" style="width: 100%" />
          </el-form-item>
        </el-col>
      </el-row>
      <el-row :gutter="12">
        <el-col :span="12">
          <el-form-item label="血糖">
            <el-input-number v-model="form.bloodSugar" :step="0.1" :precision="1" :min="1" :max="40" style="width: 100%" />
          </el-form-item>
        </el-col>
        <el-col :span="12">
          <el-form-item label="血脂">
            <el-input-number v-model="form.bloodLipid" :step="0.1" :precision="1" :min="1" :max="20" style="width: 100%" />
          </el-form-item>
        </el-col>
      </el-row>
      <el-form-item label="心率">
        <el-input-number v-model="form.heartRate" :min="30" :max="220" style="width: 100%" />
      </el-form-item>
    </el-form>
    <template #footer>
        <el-button @click="showDialog = false">取消</el-button>
        <el-button type="primary" @click="onSubmit">保存</el-button>
      </template>
  </el-dialog>
</template>

<script setup>
import * as echarts from "echarts";
import { computed, nextTick, onBeforeUnmount, ref } from "vue";
import { ElMessage } from "element-plus";
import { measurementApi, residentApi } from "../api/modules";
import { useAuthStore } from "../store/auth";

const auth = useAuthStore();
const canEdit = computed(() => auth.role === "ADMIN" || auth.role === "DOCTOR");

const residents = ref([]);
const selectedResidentId = ref();
const list = ref([]);
const showDialog = ref(false);
const form = ref({
  residentId: null,
  measuredAt: "",
  location: "",
  systolicBp: null,
  diastolicBp: null,
  bloodSugar: null,
  bloodLipid: null,
  heartRate: null,
  sourceType: "MANUAL"
});

const chartRef = ref();
let chart;

const loadResidents = async () => {
  const res = await residentApi.list();
  residents.value = res.data;
};

const load = async () => {
  const res = await measurementApi.list(selectedResidentId.value);
  list.value = res.data;
};

const renderTrend = async () => {
  if (!selectedResidentId.value) return;
  const res = await measurementApi.trend(selectedResidentId.value);
  const data = res.data;
  await nextTick();
  if (!chartRef.value) return;
  chart?.dispose();
  chart = echarts.init(chartRef.value);
  chart.setOption({
    tooltip: { trigger: "axis" },
    legend: { data: ["收缩压", "舒张压", "血糖"] },
    xAxis: { type: "category", data: data.map((i) => i.measuredAt?.slice(5, 16)) },
    yAxis: { type: "value" },
    series: [
      { name: "收缩压", type: "line", smooth: true, data: data.map((i) => i.systolicBp) },
      { name: "舒张压", type: "line", smooth: true, data: data.map((i) => i.diastolicBp) },
      { name: "血糖", type: "line", smooth: true, data: data.map((i) => i.bloodSugar) }
    ]
  });
};

const onResidentChange = async () => {
  await load();
  await renderTrend();
};

const onSubmit = async () => {
  try {
    await measurementApi.create(form.value);
    ElMessage.success("保存成功");
    showDialog.value = false;
    form.value = {
      residentId: null,
      measuredAt: "",
      location: "",
      systolicBp: null,
      diastolicBp: null,
      bloodSugar: null,
      bloodLipid: null,
      heartRate: null,
      sourceType: "MANUAL"
    };
    await load();
    await renderTrend();
  } catch (error) {
    ElMessage.error(error.message);
  }
};

loadResidents();
load();

onBeforeUnmount(() => {
  chart?.dispose();
});
</script>
