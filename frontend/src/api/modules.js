import http from "./http";

export const authApi = {
  login: (payload) => http.post("/auth/login", payload),
  register: (payload) => http.post("/auth/register", payload),
  me: () => http.get("/auth/me")
};

export const statsApi = {
  overview: () => http.get("/stats/overview"),
  gender: () => http.get("/stats/gender-distribution"),
  disease: () => http.get("/stats/disease-distribution")
};

export const residentApi = {
  list: () => http.get("/residents"),
  me: () => http.get("/residents/me"),
  create: (payload) => http.post("/residents", payload),
  update: (id, payload) => http.put(`/residents/${id}`, payload),
  remove: (id) => http.delete(`/residents/${id}`)
};

export const measurementApi = {
  list: (residentId) => http.get("/measurements", { params: { residentId } }),
  create: (payload) => http.post("/measurements", payload),
  trend: (residentId) => http.get(`/measurements/trend/${residentId}`)
};

export const followUpApi = {
  plans: (residentId) => http.get("/followups/plans", { params: { residentId } }),
  createPlan: (payload) => http.post("/followups/plans", payload),
  records: (params) => http.get("/followups/records", { params }),
  createRecord: (payload) => http.post("/followups/records", payload)
};

export const alertApi = {
  list: (params) => http.get("/alerts", { params }),
  updateStatus: (id, status) => http.put(`/alerts/${id}/status`, null, { params: { status } })
};

export const medicalHistoryApi = {
  list: (residentId) => http.get("/medical-histories", { params: { residentId } }),
  create: (payload) => http.post("/medical-histories", payload),
  update: (id, payload) => http.put(`/medical-histories/${id}`, payload),
  remove: (id) => http.delete(`/medical-histories/${id}`)
};

export const visitRecordApi = {
  list: (residentId) => http.get("/visits", { params: { residentId } }),
  create: (payload) => http.post("/visits", payload),
  update: (id, payload) => http.put(`/visits/${id}`, payload),
  remove: (id) => http.delete(`/visits/${id}`)
};

export const medicationRecordApi = {
  list: (residentId) => http.get("/medications", { params: { residentId } }),
  create: (payload) => http.post("/medications", payload),
  update: (id, payload) => http.put(`/medications/${id}`, payload),
  remove: (id) => http.delete(`/medications/${id}`)
};

export const vaccinationRecordApi = {
  list: (residentId) => http.get("/vaccinations", { params: { residentId } }),
  create: (payload) => http.post("/vaccinations", payload),
  update: (id, payload) => http.put(`/vaccinations/${id}`, payload),
  remove: (id) => http.delete(`/vaccinations/${id}`)
};

export const userApi = {
  list: (params) => http.get("/users", { params }),
  updateRole: (id, role) => http.put(`/users/${id}/role`, null, { params: { role } }),
  updateStatus: (id, enabled) => http.put(`/users/${id}/status`, null, { params: { enabled } }),
  resetPassword: (id, password) => http.put(`/users/${id}/password`, password)
};

export const systemApi = {
  logs: () => http.get("/system/logs"),
  backupGuide: () => http.get("/system/backup-guide"),
  backup: () => http.post("/system/backup"),
  restore: () => http.post("/system/restore")
};
