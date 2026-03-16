<template>
  <div class="my-profile">
    <el-card class="profile-card" v-loading="loading">
      <template #header>
        <div class="card-header">
          <span>个人健康档案 (编号: {{ profile.archiveNo || '未建档' }})</span>
        </div>
      </template>

      <el-tabs v-model="activeTab" v-if="profile.id">
        <!-- 基本信息 -->
        <el-tab-pane label="基本信息" name="basic">
          <el-descriptions :column="2" border>
            <el-descriptions-item label="姓名">{{ profile.name }}</el-descriptions-item>
            <el-descriptions-item label="性别">{{ profile.gender === 'M' ? '男' : (profile.gender === 'F' ? '女' : '未知') }}</el-descriptions-item>
            <el-descriptions-item label="身份证号">{{ profile.idCard }}</el-descriptions-item>
            <el-descriptions-item label="出生日期">{{ profile.birthDate }}</el-descriptions-item>
            <el-descriptions-item label="联系方式">{{ profile.phone }}</el-descriptions-item>
            <el-descriptions-item label="职业">{{ profile.occupation }}</el-descriptions-item>
            <el-descriptions-item label="家庭住址" :span="2">{{ profile.address }}</el-descriptions-item>
            <el-descriptions-item label="建档机构">{{ profile.archiveOrg }}</el-descriptions-item>
            <el-descriptions-item label="建档日期">{{ profile.archiveDate }}</el-descriptions-item>
          </el-descriptions>
        </el-tab-pane>

        <!-- 健康信息 (既往史等) -->
        <el-tab-pane label="健康信息" name="history">
          <el-table :data="medicalHistories" style="width: 100%">
            <el-table-column prop="diseaseName" label="疾病名称" width="150" />
            <el-table-column prop="diagnosedDate" label="确诊时间" width="120" />
            <el-table-column prop="treatmentStatus" label="治疗情况" />
            <el-table-column prop="familyDisease" label="家族史" />
            <el-table-column prop="allergen" label="过敏史" />
            <el-table-column label="生活习惯" width="200">
              <template #default="{ row }">
                吸烟: {{ row.smokingHabit || '无' }}<br>
                饮酒: {{ row.drinkingHabit || '无' }}
              </template>
            </el-table-column>
          </el-table>
        </el-tab-pane>

        <!-- 健康测量记录 -->
        <el-tab-pane label="测量记录" name="measurements">
          <el-table :data="measurements" style="width: 100%">
            <el-table-column prop="measuredAt" label="测量时间" width="180" />
            <el-table-column prop="location" label="测量地点" />
            <el-table-column label="血压 (mmHg)">
              <template #default="{ row }">{{ row.systolicBp }} / {{ row.diastolicBp }}</template>
            </el-table-column>
            <el-table-column prop="bloodSugar" label="血糖 (mmol/L)" />
            <el-table-column prop="heartRate" label="心率 (次/分)" />
            <el-table-column label="体格">
              <template #default="{ row }">{{ row.heightCm }}cm, {{ row.weightKg }}kg</template>
            </el-table-column>
          </el-table>
        </el-tab-pane>

        <!-- 就诊记录 -->
        <el-tab-pane label="就诊记录" name="visits">
          <el-table :data="visits" style="width: 100%">
            <el-table-column prop="visitTime" label="就诊时间" width="180" />
            <el-table-column prop="organization" label="就诊机构" />
            <el-table-column prop="diagnosis" label="诊断结果" />
            <el-table-column prop="prescription" label="处方" />
            <el-table-column prop="examReport" label="检查报告" />
          </el-table>
        </el-tab-pane>

        <!-- 用药记录 -->
        <el-tab-pane label="用药记录" name="medications">
          <el-table :data="medications" style="width: 100%">
            <el-table-column prop="drugName" label="药品名称" width="150" />
            <el-table-column label="用药时间" width="200">
              <template #default="{ row }">{{ row.startDate }} ~ {{ row.endDate }}</template>
            </el-table-column>
            <el-table-column prop="dosage" label="剂量" />
            <el-table-column prop="usageMethod" label="用法" />
            <el-table-column prop="reason" label="用药原因" />
          </el-table>
        </el-tab-pane>

        <!-- 疫苗接种 -->
        <el-tab-pane label="疫苗接种" name="vaccinations">
          <el-table :data="vaccinations" style="width: 100%">
            <el-table-column prop="vaccineName" label="疫苗名称" />
            <el-table-column prop="vaccinatedAt" label="接种时间" />
            <el-table-column prop="institution" label="接种机构" />
            <el-table-column prop="batchNo" label="批号" />
          </el-table>
        </el-tab-pane>

      </el-tabs>
      
      <el-empty v-else description="暂无档案信息，请联系社区医生建立健康档案。" />
    </el-card>
  </div>
</template>

<script setup>
import { ref, onMounted, watch } from "vue";
import { ElMessage } from "element-plus";
import { residentApi, medicalHistoryApi, measurementApi, visitRecordApi, medicationRecordApi, vaccinationRecordApi } from "../api/modules";

const loading = ref(false);
const activeTab = ref("basic");
const profile = ref({});

// 子模块数据
const medicalHistories = ref([]);
const measurements = ref([]);
const visits = ref([]);
const medications = ref([]);
const vaccinations = ref([]);

const fetchProfile = async () => {
  loading.value = true;
  try {
    const res = await residentApi.me();
    profile.value = res.data;
    if (profile.value.id) {
      fetchSubData(activeTab.value);
    }
  } catch (error) {
    if (error.response?.status !== 404) {
      ElMessage.error("获取档案失败");
    }
  } finally {
    loading.value = false;
  }
};

const fetchSubData = async (tabName) => {
  const residentId = profile.value.id;
  if (!residentId) return;

  try {
    if (tabName === 'history' && medicalHistories.value.length === 0) {
      const res = await medicalHistoryApi.list(residentId);
      medicalHistories.value = res.data;
    } else if (tabName === 'measurements' && measurements.value.length === 0) {
      const res = await measurementApi.list(residentId);
      measurements.value = res.data;
    } else if (tabName === 'visits' && visits.value.length === 0) {
      const res = await visitRecordApi.list(residentId);
      visits.value = res.data;
    } else if (tabName === 'medications' && medications.value.length === 0) {
      const res = await medicationRecordApi.list(residentId);
      medications.value = res.data;
    } else if (tabName === 'vaccinations' && vaccinations.value.length === 0) {
      const res = await vaccinationRecordApi.list(residentId);
      vaccinations.value = res.data;
    }
  } catch (e) {
    console.error("获取记录失败", e);
  }
};

watch(activeTab, (newVal) => {
  fetchSubData(newVal);
});

onMounted(() => {
  fetchProfile();
});
</script>

<style scoped>
.my-profile {
  padding: 20px;
}
.profile-card {
  min-height: 500px;
}
</style>
