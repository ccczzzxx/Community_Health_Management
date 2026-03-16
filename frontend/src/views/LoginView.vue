<template>
  <div class="login-wrap">
    <div class="login-card">
      <h2>社区健康档案管理系统</h2>
      <p class="sub">Spring Boot + Vue3 + MySQL</p>
      <el-form :model="form" @submit.prevent>
        <el-form-item label="角色">
          <el-select v-model="form.role" placeholder="请选择角色">
            <el-option label="社区居民" value="RESIDENT" />
            <el-option label="社区医生" value="DOCTOR" />
            <el-option label="系统管理员" value="ADMIN" />
            <el-option label="公共卫生管理者" value="PUBLIC_HEALTH_MANAGER" />
          </el-select>
        </el-form-item>
        <el-form-item :label="form.role === 'RESIDENT' ? '身份证号' : '用户名'">
          <el-input v-model="form.username" :placeholder="form.role === 'RESIDENT' ? '请输入18位身份证号' : '请输入用户名'" />
        </el-form-item>
        <el-form-item label="密码">
          <el-input v-model="form.password" type="password" show-password placeholder="请输入密码" />
        </el-form-item>
        <el-form-item>
          <div class="button-group">
          <base-button type="primary" :disabled="loading" @click="onLogin">
            {{ loading ? '登录中...' : '登录' }}
          </base-button>
          <base-button @click="onRegister">注册</base-button>
        </div>
        </el-form-item>
      </el-form>
      <div class="hint">默认账号：admin/admin123，doctor/doctor123，resident/resident123</div>
    </div>
  </div>
</template>

<script setup>
import { reactive, ref } from "vue";
import { useRouter } from "vue-router";
import { ElMessage } from "element-plus";
import { useAuthStore } from "../store/auth";

const router = useRouter();
const auth = useAuthStore();
const loading = ref(false);
const form = reactive({
  role: "RESIDENT",
  username: "admin",
  password: "admin123"
});

const onLogin = async () => {
  loading.value = true;
  try {
    await auth.login(form);
    ElMessage.success("登录成功");
    router.push("/dashboard");
  } catch (error) {
    ElMessage.error(error.message);
  } finally {
    loading.value = false;
  }
};

const onRegister = () => {
  router.push("/register");
};
</script>

<style scoped>
.login-wrap {
  min-height: 100vh;
  display: grid;
  place-items: center;
  background: linear-gradient(135deg, #c8e6f4, #e8f4f6, #eef5fa);
}

.login-card {
  width: min(420px, 92vw);
  background: rgb(255,250,235);
  border: 1px solid #d9e4ea;
  border-radius: 14px;
  padding: 24px;
  box-shadow: 0 14px 30px rgba(18, 54, 72, 0.12);
}

.button-group {
  display: flex;
  gap: 12px;
  width: 100%;
}
.button-group .base-button {
  flex: 1;
}

h2 {
  margin: 0 0 8px;
}

.sub {
  margin: 0 0 20px;
  color: #5d7380;
}

.hint {
  font-size: 12px;
  color: #8ca0ab;
  margin-top: 8px;
}
</style>
