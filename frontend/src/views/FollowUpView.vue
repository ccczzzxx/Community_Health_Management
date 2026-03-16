<template>
  <div class="page-card">
    <div class="toolbar">
      <el-select v-model="selectedResidentId" placeholder="选择居民" clearable style="width: 240px" @change="loadAll">
        <el-option v-for="item in residents" :key="item.id" :label="`${item.name} (${item.archiveNo})`" :value="item.id" />
      </el-select>
      <base-button v-if="canEdit" type="primary" @click="planDialog = true">新增随访计划</base-button>
      <base-button v-if="canEdit" type="success" @click="recordDialog = true">新增随访记录</base-button>
      <base-button @click="loadAll">刷新</base-button>
    </div>

    <h3>随访计划</h3>
    <el-table :data="plans" border>
      <el-table-column prop="residentId" label="居民ID" width="90" />
      <el-table-column prop="diseaseType" label="慢病类型" width="180" />
      <el-table-column prop="periodDays" label="周期(天)" width="100" />
      <el-table-column prop="nextFollowUpDate" label="下次随访日期" width="140" />
      <el-table-column prop="content" label="内容" />
      <el-table-column label="状态" width="100">
        <template #default="{ row }">
          <el-tag :type="row.active ? 'success' : 'info'">{{ row.active ? "启用" : "停用" }}</el-tag>
        </template>
      </el-table-column>
    </el-table>
  </div>

  <div class="page-card">
    <h3>随访记录</h3>
    <el-table :data="records" border>
      <el-table-column prop="residentId" label="居民ID" width="90" />
      <el-table-column prop="followUpTime" label="随访时间" width="170" />
      <el-table-column prop="doctorName" label="医生" width="120" />
      <el-table-column prop="symptoms" label="症状" />
      <el-table-column prop="guidance" label="健康指导" />
      <el-table-column prop="nextReminderDate" label="下次提醒" width="130" />
    </el-table>
  </div>

  <el-dialog v-model="planDialog" title="新增随访计划" width="620px">
    <el-form :model="planForm" label-width="100px">
      <el-form-item label="居民">
        <el-select v-model="planForm.residentId" style="width: 100%">
          <el-option v-for="item in residents" :key="item.id" :label="`${item.name} (${item.archiveNo})`" :value="item.id" />
        </el-select>
      </el-form-item>
      <el-form-item label="慢病类型">
        <el-input v-model="planForm.diseaseType" placeholder="如：高血压/糖尿病" />
      </el-form-item>
      <el-form-item label="周期天数">
        <el-input-number v-model="planForm.periodDays" :min="1" :max="365" style="width: 100%" />
      </el-form-item>
      <el-form-item label="下次日期">
        <el-date-picker v-model="planForm.nextFollowUpDate" type="date" value-format="YYYY-MM-DD" style="width: 100%" />
      </el-form-item>
      <el-form-item label="计划内容">
        <el-input v-model="planForm.content" type="textarea" />
      </el-form-item>
    </el-form>
    <template #footer>
        <el-button @click="planDialog = false">取消</el-button>
        <el-button type="primary" @click="savePlan">保存</el-button>
      </template>
  </el-dialog>

  <el-dialog v-model="recordDialog" title="新增随访记录" width="620px">
    <el-form :model="recordForm" label-width="100px">
      <el-form-item label="随访计划">
        <el-select v-model="recordForm.planId" style="width: 100%">
          <el-option v-for="item in plans" :key="item.id" :label="`计划#${item.id} ${item.diseaseType}`" :value="item.id" />
        </el-select>
      </el-form-item>
      <el-form-item label="居民ID">
        <el-input-number v-model="recordForm.residentId" :min="1" style="width: 100%" />
      </el-form-item>
      <el-form-item label="随访时间">
        <el-date-picker v-model="recordForm.followUpTime" type="datetime" value-format="YYYY-MM-DDTHH:mm:ss" style="width: 100%" />
      </el-form-item>
      <el-form-item label="医生">
        <el-input v-model="recordForm.doctorName" />
      </el-form-item>
      <el-form-item label="症状">
        <el-input v-model="recordForm.symptoms" />
      </el-form-item>
      <el-form-item label="健康指导">
        <el-input v-model="recordForm.guidance" />
      </el-form-item>
      <el-form-item label="用药调整">
        <el-input v-model="recordForm.medicationAdjustment" />
      </el-form-item>
      <el-form-item label="下次提醒">
        <el-date-picker v-model="recordForm.nextReminderDate" type="date" value-format="YYYY-MM-DD" style="width: 100%" />
      </el-form-item>
    </el-form>
    <template #footer>
        <el-button @click="recordDialog = false">取消</el-button>
        <el-button type="primary" @click="saveRecord">保存</el-button>
      </template>
  </el-dialog>
</template>

<script setup>
import { computed, ref } from "vue";
import { ElMessage } from "element-plus";
import { followUpApi, residentApi } from "../api/modules";
import { useAuthStore } from "../store/auth";

const auth = useAuthStore();
const canEdit = computed(() => auth.role === "ADMIN" || auth.role === "DOCTOR");

const residents = ref([]);
const selectedResidentId = ref();
const plans = ref([]);
const records = ref([]);
const planDialog = ref(false);
const recordDialog = ref(false);

const planForm = ref({
  residentId: null,
  diseaseType: "",
  periodDays: 30,
  nextFollowUpDate: "",
  content: "",
  active: true
});

const recordForm = ref({
  planId: null,
  residentId: null,
  followUpTime: "",
  doctorName: "",
  symptoms: "",
  physicalSigns: "",
  guidance: "",
  medicationAdjustment: "",
  nextReminderDate: ""
});

const loadResidents = async () => {
  const res = await residentApi.list();
  residents.value = res.data;
};

const loadAll = async () => {
  const [plansRes, recordsRes] = await Promise.all([
    followUpApi.plans(selectedResidentId.value),
    followUpApi.records({ residentId: selectedResidentId.value })
  ]);
  plans.value = plansRes.data;
  records.value = recordsRes.data;
};

const savePlan = async () => {
  try {
    await followUpApi.createPlan(planForm.value);
    ElMessage.success("计划已保存");
    planDialog.value = false;
    planForm.value = {
      residentId: null,
      diseaseType: "",
      periodDays: 30,
      nextFollowUpDate: "",
      content: "",
      active: true
    };
    loadAll();
  } catch (error) {
    ElMessage.error(error.message);
  }
};

const saveRecord = async () => {
  try {
    await followUpApi.createRecord(recordForm.value);
    ElMessage.success("记录已保存");
    recordDialog.value = false;
    recordForm.value = {
      planId: null,
      residentId: null,
      followUpTime: "",
      doctorName: "",
      symptoms: "",
      physicalSigns: "",
      guidance: "",
      medicationAdjustment: "",
      nextReminderDate: ""
    };
    loadAll();
  } catch (error) {
    ElMessage.error(error.message);
  }
};

loadResidents();
loadAll();
</script>
