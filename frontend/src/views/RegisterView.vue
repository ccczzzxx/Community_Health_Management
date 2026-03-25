<template>
  <div class="login-wrap">
    <!-- 静态几何背景层 -->
    <div class="bg-grid"></div>
    <div class="bg-static-shapes">
      <div class="shape circle-1"></div>
      <div class="shape circle-2"></div>
      <div class="shape lines-1"></div>
      <!-- 新增亮色亮元素 -->
      <div class="shape bright-rect-1"></div>
      <div class="shape bright-rect-2"></div>
      <div class="shape bright-triangle"></div>
    </div>
    
    <div class="login-card">
      <h2>用户注册</h2>
      <el-form :model="form" :rules="rules" ref="formRef" @submit.prevent>
        <!-- 隐藏的输入框用于干扰浏览器的自动填充 -->
        <div style="position: absolute; top: -9999px; left: -9999px;">
          <input type="text" name="fake_username" tabindex="-1">
          <input type="password" name="fake_password" tabindex="-1">
        </div>
        <el-form-item label="角色" prop="role">
          <el-select v-model="form.role" placeholder="请选择角色">
            <el-option label="社区居民" value="RESIDENT" />
            <el-option label="社区医生" value="DOCTOR" />
            <el-option label="系统管理员" value="ADMIN" />
            <el-option label="公共卫生管理者" value="PUBLIC_HEALTH_MANAGER" />
          </el-select>
        </el-form-item>
        <el-form-item label="用户名" prop="username">
          <el-input v-model="form.username" placeholder="请输入用户名（网名/系统账号）" autocomplete="new-password" />
        </el-form-item>
        <el-form-item label="密码" prop="password">
          <el-input v-model="form.password" type="password" show-password placeholder="请输入密码" autocomplete="new-password" />
        </el-form-item>
        <el-form-item label="确认密码" prop="confirmPassword">
          <el-input v-model="form.confirmPassword" type="password" show-password placeholder="请再次输入密码" autocomplete="new-password" />
        </el-form-item>
        <el-form-item v-if="form.role !== 'RESIDENT'" label="邀请码" prop="invitationCode">
          <el-input v-model="form.invitationCode" placeholder="请输入系统邀请码" />
        </el-form-item>
        <el-form-item>
          <div class="button-group">
          <base-button type="primary" :disabled="loading" @click="onRegister">
            {{ loading ? '注册中...' : '注册' }}
          </base-button>
          <base-button @click="onBack">返回登录</base-button>
        </div>
        </el-form-item>
      </el-form>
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
const formRef = ref(null);

const form = reactive({
  role: "RESIDENT",
  username: "",
  password: "",
  confirmPassword: "",
  invitationCode: ""
});

const validatePass2 = (rule, value, callback) => {
  if (value === '') {
    callback(new Error('请再次输入密码'));
  } else if (value !== form.password) {
    callback(new Error('两次输入密码不一致!'));
  } else {
    callback();
  }
};

const validateInvitation = (rule, value, callback) => {
  if (form.role !== 'RESIDENT' && !value) {
    callback(new Error('该角色注册需要邀请码'));
  } else {
    callback();
  }
};

const rules = {
  role: [{ required: true, message: '请选择角色', trigger: 'change' }],
  username: [{ required: true, message: '请输入用户名', trigger: 'blur' }],
  password: [{ required: true, message: '请输入密码', trigger: 'blur' }],
  confirmPassword: [{ validator: validatePass2, trigger: 'blur' }],
  invitationCode: [{ validator: validateInvitation, trigger: 'blur' }]
};

const onRegister = async () => {
  if (!formRef.value) return;
  
  await formRef.value.validate(async (valid) => {
    if (valid) {
      loading.value = true;
      try {
        const { confirmPassword, ...registerData } = form;
        await auth.register(registerData);
        ElMessage.success("注册成功，请登录");
        router.push("/login");
      } catch (error) {
        ElMessage.error(error.message);
      } finally {
        loading.value = false;
      }
    }
  });
};

const onBack = () => {
  router.push("/login");
};
</script>

<style scoped>
.login-wrap {
  min-height: 100vh;
  display: grid;
  place-items: center;
  position: relative;
  overflow: hidden;
  background-color: #022c22; /* 调浅一点点的深森林绿 */
}

/* 静态网格背景 */
.bg-grid {
  position: absolute;
  inset: 0;
  background-image: 
    linear-gradient(rgba(255, 255, 255, 0.04) 1px, transparent 1px),
    linear-gradient(90deg, rgba(255, 255, 255, 0.04) 1px, transparent 1px);
  background-size: 50px 50px;
  z-index: 0;
}

/* 静态几何形状 */
.bg-static-shapes {
  position: absolute;
  inset: 0;
  overflow: hidden;
  z-index: 0;
  pointer-events: none;
}

.shape {
  position: absolute;
  opacity: 0.15;
}

.circle-1 {
  width: 400px;
  height: 400px;
  border: 1px solid rgba(255, 255, 255, 0.2);
  border-radius: 50%;
  top: -100px;
  right: 10%;
}

.circle-2 {
  width: 250px;
  height: 250px;
  border: 1px solid rgba(255, 255, 255, 0.1);
  border-radius: 50%;
  bottom: 15%;
  left: 5%;
}

.lines-1 {
  width: 200px;
  height: 200px;
  background: repeating-linear-gradient(
    45deg,
    rgba(255, 255, 255, 0.1),
    rgba(255, 255, 255, 0.1) 1px,
    transparent 1px,
    transparent 10px
  );
  bottom: 10%;
  right: 15%;
}

/* 亮色元素 - 约 30% 视觉占比 */
.bright-rect-1 {
  width: 120px;
  height: 120px;
  background: linear-gradient(45deg, rgba(45, 212, 191, 0.4), rgba(45, 212, 191, 0.1));
  top: 15%;
  left: 12%;
  transform: rotate(15deg);
  border-radius: 20px;
  box-shadow: 0 0 30px rgba(45, 212, 191, 0.2);
}

.bright-rect-2 {
  width: 80px;
  height: 80px;
  background: linear-gradient(225deg, rgba(251, 191, 36, 0.3), rgba(251, 191, 36, 0.05));
  bottom: 25%;
  right: 8%;
  transform: rotate(-10deg);
  border-radius: 15px;
  box-shadow: 0 0 25px rgba(251, 191, 36, 0.15);
}

.bright-triangle {
  width: 150px;
  height: 150px;
  background: rgba(255, 255, 255, 0.08);
  clip-path: polygon(50% 0%, 0% 100%, 100% 100%);
  top: 45%;
  right: 20%;
  transform: rotate(160deg);
  filter: blur(1px);
}

/* 装饰性几何元素 - 更加灵动 */
.login-card::before {
  content: "";
  position: absolute;
  top: -100px;
  right: -80px;
  width: 200px;
  height: 200px;
  background: linear-gradient(135deg, rgba(45, 212, 191, 0.2), transparent);
  clip-path: polygon(30% 0%, 70% 0%, 100% 30%, 100% 70%, 70% 100%, 30% 100%, 0% 70%, 0% 30%); /* 不规则八边形 */
  z-index: -1;
  animation: rotate-slow 15s infinite linear;
}

@keyframes rotate-slow {
  from { transform: rotate(0deg); }
  to { transform: rotate(360deg); }
}

.login-card {
  width: min(440px, 92vw);
  background: rgba(255, 255, 255, 0.035);
  border: 1px solid rgba(255, 255, 255, 0.15);
  backdrop-filter: blur(80px) saturate(180%);
  border-radius: 40px;
  padding: 60px;
  box-shadow: 
    0 40px 120px -30px rgba(0, 0, 0, 0.6),
    inset 0 1px 0 rgba(255, 255, 255, 0.08);
  position: relative;
  z-index: 2;
  transition: all 0.6s cubic-bezier(0.16, 1, 0.3, 1);
}

.login-card:hover {
  background: rgba(255, 255, 255, 0.1);
  border-color: rgba(255, 255, 255, 0.25);
}

.button-group {
  display: flex;
  gap: 16px;
  width: 100%;
  margin-top: 24px;
}
.button-group .base-button {
  flex: 1;
}

h2 {
  margin: 0 0 40px;
  text-align: center;
  color: #ffffff;
  font-size: 28px;
  font-weight: 800;
  letter-spacing: -0.5px;
  text-shadow: 0 2px 10px rgba(0, 0, 0, 0.2);
}

/* 优化表单文字颜色 */
:deep(.el-form-item__label) {
  color: rgba(255, 255, 255, 0.85) !important;
  font-weight: 500;
  font-size: 15px;
  margin-bottom: 8px !important;
}

:deep(.el-input__wrapper) {
  background-color: rgba(0, 0, 0, 0.2) !important;
  box-shadow: none !important;
  border: 1px solid rgba(255, 255, 255, 0.1) !important;
  border-radius: 12px !important;
  padding: 8px 16px !important;
  transition: all 0.3s;
}

:deep(.el-input__wrapper.is-focus) {
  border-color: #2dd4bf !important;
  background-color: rgba(0, 0, 0, 0.3) !important;
}

:deep(.el-input__inner) {
  color: #ffffff !important;
  height: 40px;
}

:deep(.el-select) {
  width: 100%;
}

:deep(.el-select .el-input__wrapper) {
  background-color: rgba(0, 0, 0, 0.2) !important;
}
</style>
