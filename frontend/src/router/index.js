import { createRouter, createWebHistory } from "vue-router";
import { useAuthStore } from "../store/auth";

const LoginView = () => import("../views/LoginView.vue");
const RegisterView = () => import("../views/RegisterView.vue");
const MainLayout = () => import("../layouts/MainLayout.vue");
const DashboardView = () => import("../views/DashboardView.vue");
const ResidentsView = () => import("../views/ResidentsView.vue");
const MeasurementsView = () => import("../views/MeasurementsView.vue");
const FollowUpView = () => import("../views/FollowUpView.vue");
const AlertsView = () => import("../views/AlertsView.vue");

const MyProfileView = () => import("../views/MyProfileView.vue");
const HealthKnowledgeView = () => import("../views/HealthKnowledgeView.vue");
const HealthAssessmentView = () => import("../views/HealthAssessmentView.vue");
const HealthGuidanceView = () => import("../views/HealthGuidanceView.vue");
const UserManagementView = () => import("../views/UserManagementView.vue");
const SystemMaintenanceView = () => import("../views/SystemMaintenanceView.vue");
const DiseaseAnalysisView = () => import("../views/DiseaseAnalysisView.vue");
const InterventionAssessmentView = () => import("../views/InterventionAssessmentView.vue");

const router = createRouter({
  history: createWebHistory(),
  routes: [
    {
      path: "/login",
      name: "login",
      component: LoginView
    },
    {
      path: "/register",
      name: "register",
      component: RegisterView
    },
    {
      path: "/",
      component: MainLayout,
      redirect: "/dashboard",
      children: [
        { path: "dashboard", name: "dashboard", component: DashboardView },
        { path: "residents", name: "residents", component: ResidentsView },
        { path: "measurements", name: "measurements", component: MeasurementsView },
        { path: "followups", name: "followups", component: FollowUpView },
        { path: "alerts", name: "alerts", component: AlertsView },
        
        // Resident routes
        { path: "my-profile", name: "my-profile", component: MyProfileView },
        { path: "health-knowledge", name: "health-knowledge", component: HealthKnowledgeView },

        // Doctor routes
        { path: "assessments", name: "assessments", component: HealthAssessmentView },
        { path: "guidance", name: "guidance", component: HealthGuidanceView },

        // Admin routes
        { path: "users", name: "users", component: UserManagementView },
        { path: "system", name: "system", component: SystemMaintenanceView },

        // Public Health Manager routes
        { path: "disease-analysis", name: "disease-analysis", component: DiseaseAnalysisView },
        { path: "intervention-assessment", name: "intervention-assessment", component: InterventionAssessmentView }
      ]
    }
  ]
});

router.beforeEach((to, from, next) => {
  const store = useAuthStore();
  if (to.path !== "/login" && to.path !== "/register" && !store.isLogin) {
    next("/login");
    return;
  }
  if ((to.path === "/login" || to.path === "/register") && store.isLogin) {
    next("/dashboard");
    return;
  }
  next();
});

export default router;
