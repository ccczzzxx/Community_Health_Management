<template>
  <el-container style="min-height: 100vh">
    <el-header class="header">
      <div class="header-left">
        <img :src="logoImg" alt="Logo" class="logo-img" />
        <div class="system-title">社区健康档案管理系统</div>
      </div>
      <div class="user-info">
        <span class="user-name">{{ auth.username }}</span>
        <el-tag size="small" effect="plain" type="info">{{ auth.role }}</el-tag>
        <el-divider direction="vertical" />
        <el-button type="danger" link @click="onLogout">
          <el-icon><SwitchButton /></el-icon> 退出
        </el-button>
      </div>
    </el-header>
    <el-container>
      <el-aside width="240px" class="aside">
        <el-menu
          :default-active="$route.fullPath"
          class="sidebar-menu"
          router
        >
          <!-- 数据看板：仅限 管理员 (依据接口文档 VII) -->
          <el-menu-item v-if="auth.role === 'ADMIN'" index="/dashboard">
            <el-icon><DataBoard /></el-icon>
            <span>运行看板</span>
          </el-menu-item>

          <!-- 居民菜单 (依据接口文档 III, IV, V, VIII) -->
          <template v-if="auth.role === 'RESIDENT'">
            <el-menu-item index="/health-overview">
              <el-icon><DataBoard /></el-icon>
              <span>健康概览</span>
            </el-menu-item>
            <el-menu-item index="/health-reminders">
              <el-icon><Bell /></el-icon>
              <span>健康提醒</span>
            </el-menu-item>
            <el-sub-menu index="profile-group">
              <template #title>
                <el-icon><User /></el-icon>
                <span>健康档案</span>
              </template>
              <el-menu-item index="/my-profile" class="sub-menu-item">
                <el-icon class="sub-icon"><InfoFilled /></el-icon>
                <span>基本信息</span>
              </el-menu-item>
              <el-menu-item index="/my-profile?tab=measurements" class="sub-menu-item">
                <el-icon class="sub-icon"><Monitor /></el-icon>
                <span>测量记录</span>
              </el-menu-item>
              <el-menu-item index="/my-profile?tab=history" class="sub-menu-item">
                <el-icon class="sub-icon"><FirstAidKit /></el-icon>
                <span>我的健康史</span>
              </el-menu-item>
              <el-menu-item index="/my-profile?tab=visits" class="sub-menu-item">
                <el-icon class="sub-icon"><List /></el-icon>
                <span>就诊记录</span>
              </el-menu-item>
              <el-menu-item index="/my-profile?tab=medications" class="sub-menu-item">
                <el-icon class="sub-icon"><Management /></el-icon>
                <span>用药记录</span>
              </el-menu-item>
              <el-menu-item index="/my-profile?tab=vaccinations" class="sub-menu-item">
                <el-icon class="sub-icon"><Check /></el-icon>
                <span>疫苗接种</span>
              </el-menu-item>
            </el-sub-menu>
            <el-menu-item index="/knowledge">
              <el-icon><Reading /></el-icon>
              <span>健康知识</span>
            </el-menu-item>
          </template>

          <!-- 社区医生菜单 (依据接口文档 III, IV, V, VI) -->
          <template v-if="auth.role === 'DOCTOR'">
            <el-menu-item index="/doctor-dashboard">
              <el-icon><DataBoard /></el-icon>
              <span>工作台</span>
            </el-menu-item>
            <el-sub-menu index="doctor-group">
              <template #title>
                <el-icon><UserFilled /></el-icon>
                <span>居民档案管理</span>
              </template>
              <el-menu-item index="/residents" class="sub-menu-item">
                <el-icon class="sub-icon"><UserFilled /></el-icon>
                <span>档案列表</span>
              </el-menu-item>
              <el-menu-item index="/measurements" class="sub-menu-item">
                <el-icon class="sub-icon"><Monitor /></el-icon>
                <span>测量录入</span>
              </el-menu-item>
              <el-menu-item index="/health-assessments" class="sub-menu-item">
                <el-icon class="sub-icon"><Guide /></el-icon>
                <span>健康评估</span>
              </el-menu-item>
            </el-sub-menu>
            <el-sub-menu index="follow-up-group">
              <template #title>
                <el-icon><Calendar /></el-icon>
                <span>随访管理</span>
              </template>
              <el-menu-item index="/follow-up-plans" class="sub-menu-item">
                <el-icon class="sub-icon"><Calendar /></el-icon>
                <span>随访计划</span>
              </el-menu-item>
              <el-menu-item index="/follow-up-records" class="sub-menu-item">
                <el-icon class="sub-icon"><Document /></el-icon>
                <span>随访记录</span>
              </el-menu-item>
            </el-sub-menu>
            <el-menu-item index="/alerts">
              <el-icon><Warning /></el-icon>
              <span>预警中心</span>
            </el-menu-item>
          </template>

          <!-- 系统管理员菜单 (依据接口文档 VIII) -->
          <template v-if="auth.role === 'ADMIN'">
            <el-sub-menu index="admin-group">
              <template #title>
                <el-icon><Setting /></el-icon>
                <span>系统管理</span>
              </template>
              <el-menu-item index="/users" class="sub-menu-item">
                <el-icon class="sub-icon"><UserFilled /></el-icon>
                <span>账号管理</span>
              </el-menu-item>
              <el-menu-item index="/permissions" class="sub-menu-item">
                <el-icon class="sub-icon"><Lock /></el-icon>
                <span>权限管理</span>
              </el-menu-item>
              <el-menu-item index="/backups" class="sub-menu-item">
                <el-icon class="sub-icon"><Management /></el-icon>
                <span>数据备份</span>
              </el-menu-item>
              <el-menu-item index="/system-logs" class="sub-menu-item">
                <el-icon class="sub-icon"><Operation /></el-icon>
                <span>操作日志</span>
              </el-menu-item>
            </el-sub-menu>
          </template>

          <!-- 公共卫生管理者菜单 (依据接口文档 VII) -->
          <template v-if="auth.role === 'PUBLIC_HEALTH_MANAGER'">
            <el-menu-item index="/phm-dashboard">
              <el-icon><DataBoard /></el-icon>
              <span>全区概览</span>
            </el-menu-item>
            <el-sub-menu index="phm-group">
              <template #title>
                <el-icon><TrendCharts /></el-icon>
                <span>统计分析</span>
              </template>
              <el-menu-item index="/disease-analysis" class="sub-menu-item">
                <el-icon class="sub-icon"><TrendCharts /></el-icon>
                <span>疾病分析</span>
              </el-menu-item>
              <el-menu-item index="/intervention-effect" class="sub-menu-item">
                <el-icon class="sub-icon"><PieChart /></el-icon>
                <span>效果评估</span>
              </el-menu-item>
            </el-sub-menu>
          </template>
        </el-menu>
      </el-aside>
      <el-main class="main-content">
        <router-view v-slot="{ Component }">
          <transition name="fade-slide" mode="out-in">
            <component :is="Component" :key="$route.fullPath" />
          </transition>
        </router-view>
      </el-main>
    </el-container>
  </el-container>
</template>

<script setup>
import { useRouter } from "vue-router";
import { useAuthStore } from "../store/auth";
import logoImg from "../assets/社区健康档案管理系统logo设计.png";
import { 
  DataBoard, User, Bell, Reading, UserFilled, 
  Calendar, Monitor, Document, Guide, Warning, 
  Setting, Operation, TrendCharts, PieChart,
  SwitchButton, InfoFilled, FirstAidKit, List,
  Management, Check, Lock
} from "@element-plus/icons-vue";

const router = useRouter();
const auth = useAuthStore();

const onLogout = () => {
  auth.logout();
  router.push("/login");
};
</script>

<style scoped>
.header {
  background: #ffffff;
  color: #2f4056; /* 深蓝灰色 (47, 64, 86) */
  border-bottom: 1px solid #edf2f7;
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 0 24px;
  height: 64px !important;
  box-shadow: 0 2px 4px rgba(0, 0, 0, 0.02);
  z-index: 10;
}

.header-left {
  display: flex;
  align-items: center;
  gap: 12px;
}

.logo-img {
  height: 36px;
  width: auto;
  object-fit: contain;
}

.system-title {
  font-size: 18px;
  font-weight: 700;
  color: #1aa094; /* 翡翠绿 (26, 160, 148) */
  letter-spacing: -0.2px;
}

.user-info {
  display: flex;
  align-items: center;
  gap: 16px;
  font-size: 14px;
}

.user-name {
  font-weight: 600;
  color: #2f4056;
}

.aside {
  background: #2f4056; /* 深蓝灰色主题背景 */
  border-right: none;
  transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
  box-shadow: 4px 0 10px rgba(0, 0, 0, 0.05);
}

.sidebar-menu {
  border-right: none;
  padding: 16px 12px;
  background: transparent;
}

:deep(.el-menu) {
  background-color: transparent;
}

:deep(.el-menu-item) {
  height: 48px;
  line-height: 48px;
  margin-bottom: 4px; /* 同步间距 */
  border-radius: 8px;
  color: rgba(255, 255, 255, 0.7);
  font-size: 14px;
  transition: all 0.3s;
}

:deep(.el-sub-menu__title) {
  height: 48px;
  line-height: 48px;
  margin-bottom: 4px; /* 同步间距 */
  border-radius: 8px;
  color: rgba(255, 255, 255, 0.7) !important;
  font-size: 14px;
  transition: all 0.3s;
}

:deep(.el-sub-menu.is-active .el-sub-menu__title) {
  color: #ffffff !important;
}

:deep(.el-sub-menu.is-active .el-sub-menu__title span) {
  font-weight: 600;
}

:deep(.el-sub-menu.is-active .el-sub-menu__title .el-icon) {
  color: #1aa094;
}

:deep(.el-sub-menu__title span) {
  font-weight: 500; /* 与一级菜单保持一致 */
}

/* 子菜单项样式 */
:deep(.sub-menu-item) {
  height: 40px !important; /* 子菜单项高度稍低 */
  line-height: 40px !important;
  margin-left: 12px; /* 缩进 */
  margin-bottom: 4px;
  font-size: 13px; /* 子菜单字体稍微小一点，增加层次感 */
  opacity: 0.85;
}

:deep(.sub-icon) {
  font-size: 16px !important; /* 子菜单图标更小 */
  margin-right: 8px !important;
}

:deep(.el-menu-item .el-icon), :deep(.el-sub-menu__title .el-icon) {
  margin-right: 12px;
  font-size: 18px;
  color: rgba(255, 255, 255, 0.5);
  transition: all 0.3s;
}

:deep(.el-menu-item:hover), :deep(.sub-menu-item:hover) {
  background-color: rgba(255, 255, 255, 0.1) !important;
  color: #ffffff !important;
  opacity: 1;
}

:deep(.el-menu-item:hover .el-icon), :deep(.el-sub-menu__title:hover .el-icon), :deep(.sub-menu-item:hover .sub-icon) {
  color: #1aa094;
  transform: scale(1.1);
}

:deep(.el-menu-item.is-active) {
  background-color: #1aa094 !important; /* 翡翠绿激活色 */
  color: #ffffff !important;
  box-shadow: 0 4px 12px rgba(26, 160, 148, 0.3);
  font-weight: 600;
  opacity: 1;
}

:deep(.sub-menu-item.is-active) {
  margin-left: 12px;
  background-color: rgba(26, 160, 148, 0.15) !important; /* 子菜单激活时使用浅色背景 */
  color: #1aa094 !important;
  box-shadow: none; /* 去掉子菜单激活时的阴影，显得更轻盈 */
  border-left: 3px solid #1aa094;
  border-radius: 0 8px 8px 0;
}

:deep(.el-menu-item.is-active .el-icon), :deep(.sub-menu-item.is-active .sub-icon) {
  color: #ffffff;
}

:deep(.sub-menu-item.is-active .sub-icon) {
  color: #1aa094;
}

.main-content {
  background: #f0f2f5; /* 稍微深一点点的灰色背景，增加层次感 */
  padding: 24px;
  overflow-x: hidden;
}

/* 页面切换动画 - 更加丝滑 */
.fade-slide-enter-active,
.fade-slide-leave-active {
  transition: all 0.4s cubic-bezier(0.34, 1.56, 0.64, 1);
}

.fade-slide-enter-from {
  opacity: 0;
  transform: translateY(15px);
}

.fade-slide-leave-to {
  opacity: 0;
  transform: translateY(-15px);
}
</style>
