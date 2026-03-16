<template>
  <div class="login-wrap">
    <div class="login-card">
      <h2>用户注册</h2>
      <p class="sub">创建一个新账号</p>
      <el-form :model="form" :rules="rules" ref="formRef" @submit.prevent>
        <el-form-item label="角色" prop="role">
          <el-select v-model="form.role" placeholder="请选择角色">
            <el-option label="社区居民" value="RESIDENT" />
            <el-option label="社区医生" value="DOCTOR" />
            <el-option label="系统管理员" value="ADMIN" />
            <el-option label="公共卫生管理者" value="PUBLIC_HEALTH_MANAGER" />
          </el-select>
        </el-form-item>
        <el-form-item :label="form.role === 'RESIDENT' ? '身份证号' : '用户名'" prop="username">
          <el-input v-model="form.username" :placeholder="form.role === 'RESIDENT' ? '请输入18位身份证号' : '请输入用户名'" />
        </el-form-item>
        <el-form-item label="姓名" prop="fullName">
          <el-input v-model="form.fullName" placeholder="请输入真实姓名" />
        </el-form-item>
        <el-form-item label="密码" prop="password">
          <el-input v-model="form.password" type="password" show-password placeholder="请输入密码" />
        </el-form-item>
        <el-form-item label="确认密码" prop="confirmPassword">
          <el-input v-model="form.confirmPassword" type="password" show-password placeholder="请再次输入密码" />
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
  fullName: "",
  password: "",
  confirmPassword: ""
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

const validateUsername = (rule, value, callback) => {
  if (!value) {
    callback(new Error(form.role === 'RESIDENT' ? '请输入身份证号' : '请输入用户名'));
  } else if (form.role === 'RESIDENT') {
    // 简单的身份证正则校验 (18位，末尾可能是 X/x)
    const idCardReg = /^[1-9]\d{5}(18|19|20)\d{2}((0[1-9])|(1[0-2]))(([0-2][1-9])|10|20|30|31)\d{3}[0-9Xx]$/;
    if (!idCardReg.test(value)) {
      callback(new Error('请输入有效的18位身份证号'));
    } else {
      callback();
    }
  } else {
    callback();
  }
};

const rules = {
  role: [{ required: true, message: '请选择角色', trigger: 'change' }],
  username: [{ required: true, validator: validateUsername, trigger: 'blur' }],
  fullName: [{ required: true, message: '请输入真实姓名', trigger: 'blur' }],
  password: [{ required: true, message: '请输入密码', trigger: 'blur' }],
  confirmPassword: [{ validator: validatePass2, trigger: 'blur' }]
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
</style>
