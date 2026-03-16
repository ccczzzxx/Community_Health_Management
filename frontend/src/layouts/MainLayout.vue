<template>
  <el-container style="min-height: 100vh">
    <el-header class="header">
      <div class="header-left">
        <img :src="logoImg" alt="Logo" class="logo-img" />
        <div class="system-title">社区健康档案管理系统</div>
      </div>
      <div>
        <span style="margin-right: 16px">{{ auth.username }} ({{ auth.role }})</span>
        <base-button type="danger" size="small" @click="onLogout">退出</base-button>
      </div>
    </el-header>
    <el-container>
      <el-aside width="220px" style="background:rgb(135, 168, 158); color: #fff">
        <el-menu
          :default-active="$route.path"
          background-color="rgb(135, 168, 158)"
          text-color="#000000"
          active-text-color="#000000"
          router
          style="border-right: none;font-weight: 700;font-size: 11px;"
        >
          <!-- 公共菜单 -->
          <el-menu-item v-if="auth.role !== 'RESIDENT'" index="/dashboard">数据看板</el-menu-item>

          <!-- 居民菜单 -->
          <template v-if="auth.role === 'RESIDENT'">
            <el-menu-item index="/my-profile">个人健康档案</el-menu-item>
            <el-menu-item index="/alerts">健康提醒</el-menu-item>
            <el-menu-item index="/health-knowledge">健康知识</el-menu-item>
          </template>

          <!-- 社区医生菜单 -->
          <template v-if="auth.role === 'DOCTOR'">
            <el-menu-item index="/residents">居民档案管理</el-menu-item>
            <el-menu-item index="/followups">随访管理</el-menu-item>
            <el-menu-item index="/measurements">健康检测</el-menu-item>
            <el-menu-item index="/assessments">健康评估</el-menu-item>
            <el-menu-item index="/guidance">健康指导</el-menu-item>
            <el-menu-item index="/alerts">预警中心</el-menu-item>
          </template>

          <!-- 系统管理员菜单 -->
          <template v-if="auth.role === 'ADMIN'">
            <el-menu-item index="/users">用户管理</el-menu-item>
            <el-menu-item index="/system">系统维护</el-menu-item>
          </template>

          <!-- 公共卫生管理者菜单 -->
          <template v-if="auth.role === 'PUBLIC_HEALTH_MANAGER'">
            <el-menu-item index="/disease-analysis">疾病分析</el-menu-item>
            <el-menu-item index="/intervention-assessment">健康干预评估</el-menu-item>
          </template>
        </el-menu>
      </el-aside>
      <el-main style="background: rgb(255,250,235); color: #333">
        <router-view v-slot="{ Component }">
          <component :is="Component" :key="$route.fullPath" />
        </router-view>
      </el-main>
    </el-container>
  </el-container>
</template>

<script setup>
import { useRouter } from "vue-router";
import { useAuthStore } from "../store/auth";
import logoImg from "../assets/社区健康档案管理系统logo设计.png";

const router = useRouter();
const auth = useAuthStore();

const onLogout = () => {
  auth.logout();
  router.push("/login");
};
</script>

<style scoped>
.header {
  background: rgb(70,123,116);
  color: #fff;
  border-bottom: 1px solid rgba(255, 255, 255, 0.12);
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 0 20px;
}

.header-left {
  display: flex;
  align-items: center;
  height: 100%;
}

.logo-img {
  height: 48px;
  width: auto;
  margin-right: 20px;
  object-fit: contain;
}

.system-title {
  font-size: 16px;
}
</style>
