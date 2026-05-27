CREATE DATABASE IF NOT EXISTS community_health DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
USE community_health;

CREATE TABLE IF NOT EXISTS sys_users (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    created_at DATETIME NOT NULL,
    updated_at DATETIME NOT NULL,
    username VARCHAR(50) NOT NULL UNIQUE,
    password VARCHAR(120) NOT NULL,
    role VARCHAR(50) NOT NULL,
    enabled BIT NOT NULL
);

CREATE TABLE IF NOT EXISTS resident_profiles (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    created_at DATETIME NOT NULL,
    updated_at DATETIME NOT NULL,
    archive_no VARCHAR(64) NOT NULL UNIQUE,
    name VARCHAR(50) NOT NULL,
    gender VARCHAR(10),
    birth_date DATE,
    id_card VARCHAR(30) UNIQUE,
    phone VARCHAR(30),
    address VARCHAR(255),
    occupation VARCHAR(50),
    archive_date DATE,
    archive_org VARCHAR(100)
);

CREATE TABLE IF NOT EXISTS medical_histories (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    created_at DATETIME NOT NULL,
    updated_at DATETIME NOT NULL,
    resident_id BIGINT NOT NULL,
    disease_name VARCHAR(80),
    diagnosed_date DATE,
    treatment_status VARCHAR(255),
    family_disease VARCHAR(120),
    family_relation VARCHAR(120),
    allergen VARCHAR(120),
    allergic_reaction VARCHAR(255),
    smoking_habit VARCHAR(120),
    drinking_habit VARCHAR(120),
    diet_habit VARCHAR(255),
    exercise_habit VARCHAR(255),
    source_type VARCHAR(30)
);

CREATE TABLE IF NOT EXISTS medical_history_diseases (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    created_at DATETIME NOT NULL,
    updated_at DATETIME NOT NULL,
    medical_history_id BIGINT NOT NULL,
    disease_name VARCHAR(80) NOT NULL,
    treatment_status VARCHAR(255),
    checked_at DATE
);

CREATE TABLE IF NOT EXISTS medical_history_genetic_records (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    created_at DATETIME NOT NULL,
    updated_at DATETIME NOT NULL,
    medical_history_id BIGINT NOT NULL,
    disease_name VARCHAR(80) NOT NULL,
    relation_to_resident VARCHAR(80) NOT NULL
);

CREATE TABLE IF NOT EXISTS medical_history_allergy_records (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    created_at DATETIME NOT NULL,
    updated_at DATETIME NOT NULL,
    medical_history_id BIGINT NOT NULL,
    allergen VARCHAR(120) NOT NULL,
    allergic_reaction VARCHAR(255)
);

CREATE TABLE IF NOT EXISTS health_measurements (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    created_at DATETIME NOT NULL,
    updated_at DATETIME NOT NULL,
    resident_id BIGINT NOT NULL,
    measured_at DATETIME NOT NULL,
    location VARCHAR(120),
    height_cm DECIMAL(6,2),
    weight_kg DECIMAL(6,2),
    systolic_bp INT,
    diastolic_bp INT,
    blood_sugar DECIMAL(6,2),
    blood_lipid DECIMAL(6,2),
    heart_rate INT,
    source_type VARCHAR(30),
    alert_flag BIT NOT NULL
);

CREATE TABLE IF NOT EXISTS visit_records (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    created_at DATETIME NOT NULL,
    updated_at DATETIME NOT NULL,
    resident_id BIGINT NOT NULL,
    visit_time DATETIME NOT NULL,
    organization VARCHAR(120),
    diagnosis VARCHAR(255),
    prescription TEXT,
    exam_report TEXT
);

CREATE TABLE IF NOT EXISTS medication_records (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    created_at DATETIME NOT NULL,
    updated_at DATETIME NOT NULL,
    resident_id BIGINT NOT NULL,
    drug_name VARCHAR(120) NOT NULL,
    start_date DATE,
    end_date DATE,
    dosage VARCHAR(120),
    usage_method VARCHAR(120),
    reason VARCHAR(255)
);

CREATE TABLE IF NOT EXISTS vaccination_records (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    created_at DATETIME NOT NULL,
    updated_at DATETIME NOT NULL,
    resident_id BIGINT NOT NULL,
    vaccine_name VARCHAR(120) NOT NULL,
    vaccinated_at DATE,
    institution VARCHAR(120),
    batch_no VARCHAR(80)
);

CREATE TABLE IF NOT EXISTS follow_up_plans (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    created_at DATETIME NOT NULL,
    updated_at DATETIME NOT NULL,
    resident_id BIGINT NOT NULL,
    disease_type VARCHAR(120) NOT NULL,
    period_days INT NOT NULL,
    next_follow_up_date DATE,
    content VARCHAR(255),
    active BIT NOT NULL
);

CREATE TABLE IF NOT EXISTS follow_up_records (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    created_at DATETIME NOT NULL,
    updated_at DATETIME NOT NULL,
    plan_id BIGINT NOT NULL,
    resident_id BIGINT NOT NULL,
    follow_up_time DATETIME NOT NULL,
    doctor_name VARCHAR(50),
    symptoms VARCHAR(255),
    physical_signs VARCHAR(255),
    guidance VARCHAR(255),
    medication_adjustment VARCHAR(255),
    next_reminder_date DATE
);

CREATE TABLE IF NOT EXISTS alert_records (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    created_at DATETIME NOT NULL,
    updated_at DATETIME NOT NULL,
    resident_id BIGINT NOT NULL,
    alert_type VARCHAR(80) NOT NULL,
    level VARCHAR(30) NOT NULL,
    message VARCHAR(255) NOT NULL,
    status VARCHAR(30) NOT NULL,
    related_type VARCHAR(80),
    related_id BIGINT,
    notified_resident BIT NOT NULL,
    notified_doctor BIT NOT NULL
);

CREATE TABLE IF NOT EXISTS operation_logs (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    created_at DATETIME NOT NULL,
    updated_at DATETIME NOT NULL,
    username VARCHAR(50),
    module_name VARCHAR(80),
    action_name VARCHAR(80),
    http_method VARCHAR(20),
    request_path VARCHAR(255),
    ip_address VARCHAR(80)
);

CREATE TABLE IF NOT EXISTS health_assessments (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    created_at DATETIME NOT NULL,
    updated_at DATETIME NOT NULL,
    resident_id BIGINT NOT NULL,
    doctor_id BIGINT NOT NULL,
    assessment_date DATETIME NOT NULL,
    health_score INT,
    health_level VARCHAR(20),
    disease_type VARCHAR(80),
    evaluation VARCHAR(1000),
    guidance VARCHAR(1000),
    doctor_name VARCHAR(50)
);

CREATE TABLE IF NOT EXISTS intervention_records (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    created_at DATETIME NOT NULL,
    updated_at DATETIME NOT NULL,
    resident_id BIGINT,
    doctor_id BIGINT,
    doctor_name VARCHAR(50),
    intervention_type VARCHAR(80) NOT NULL,
    target_metric VARCHAR(80) NOT NULL,
    before_value DECIMAL(10,2),
    after_value DECIMAL(10,2),
    intervention_date DATETIME NOT NULL,
    notes VARCHAR(1000),
    effect_level VARCHAR(30),
    auto_evaluation VARCHAR(500)
);

CREATE TABLE IF NOT EXISTS backup_records (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    created_at DATETIME NOT NULL,
    updated_at DATETIME NOT NULL,
    file_name VARCHAR(100) NOT NULL,
    file_path VARCHAR(255),
    file_size BIGINT NOT NULL,
    status VARCHAR(20),
    operator VARCHAR(50),
    remark VARCHAR(255)
);

ALTER TABLE medical_histories ADD INDEX idx_medical_resident (resident_id);
ALTER TABLE medical_histories ADD UNIQUE INDEX uk_medical_resident (resident_id);
ALTER TABLE medical_history_diseases ADD INDEX idx_history_disease_history (medical_history_id);
ALTER TABLE medical_history_genetic_records ADD INDEX idx_history_genetic_history (medical_history_id);
ALTER TABLE medical_history_allergy_records ADD INDEX idx_history_allergy_history (medical_history_id);
ALTER TABLE health_measurements ADD INDEX idx_measure_resident (resident_id);
ALTER TABLE visit_records ADD INDEX idx_visit_resident (resident_id);
ALTER TABLE medication_records ADD INDEX idx_medication_resident (resident_id);
ALTER TABLE vaccination_records ADD INDEX idx_vaccine_resident (resident_id);
ALTER TABLE follow_up_plans ADD INDEX idx_plan_resident (resident_id);
ALTER TABLE follow_up_records ADD INDEX idx_record_resident (resident_id);
ALTER TABLE alert_records ADD INDEX idx_alert_resident (resident_id);
ALTER TABLE health_assessments ADD INDEX idx_assessment_resident (resident_id);
ALTER TABLE intervention_records ADD INDEX idx_intervention_resident (resident_id);
ALTER TABLE backup_records ADD INDEX idx_backup_created (created_at);

-- ============================================
-- 测试案例数据
-- 包含2个居民（张三和李四）的完整测试数据
-- ============================================

-- 1. 居民档案
INSERT INTO resident_profiles (id, created_at, updated_at, archive_no, name, gender, birth_date, id_card, phone, address, occupation, archive_date, archive_org) VALUES
(1, NOW(), NOW(), 'RC202501001', '张三', '男', '1960-05-15', '11010119600515001X', '13800138001', '幸福社区1栋2单元301室', '退休教师', '2025-01-10', '幸福社区卫生服务中心'),
(2, NOW(), NOW(), 'RC202501002', '李四', '女', '1967-08-22', '11010119670822002X', '13900139002', '幸福社区2栋3单元502室', '会计', '2025-01-12', '幸福社区卫生服务中心')
ON DUPLICATE KEY UPDATE updated_at = NOW();

-- 2. 医疗史（主记录）
INSERT INTO medical_histories (id, created_at, updated_at, resident_id, disease_name, diagnosed_date, treatment_status, family_disease, family_relation, allergen, allergic_reaction, smoking_habit, drinking_habit, diet_habit, exercise_habit, source_type) VALUES
(1, NOW(), NOW(), 1, '高血压', '2020-05-15', '控制中', '高血压', '父亲', '青霉素', '皮疹', '偶尔', '偶尔', '低盐低脂', '每周3次', '社区建档'),
(2, NOW(), NOW(), 2, '2型糖尿病', '2021-03-10', '控制中', '糖尿病', '母亲', '无', '无', '偶尔', '偶尔', '低糖低脂', '每周2次', '社区建档')
ON DUPLICATE KEY UPDATE updated_at = NOW();

-- 3. 医疗史 - 疾病史（子记录）
INSERT INTO medical_history_diseases (id, created_at, updated_at, medical_history_id, disease_name, treatment_status, checked_at) VALUES
(1, NOW(), NOW(), 1, '高血脂', '控制中', '2022-06-20'),
(2, NOW(), NOW(), 1, '冠心病', '稳定', '2023-09-15'),
(3, NOW(), NOW(), 2, '脂肪肝', '轻度', '2022-11-10')
ON DUPLICATE KEY UPDATE updated_at = NOW();

-- 4. 医疗史 - 遗传史（子记录）
INSERT INTO medical_history_genetic_records (id, created_at, updated_at, medical_history_id, disease_name, relation_to_resident) VALUES
(1, NOW(), NOW(), 1, '高血压', '父亲'),
(2, NOW(), NOW(), 2, '糖尿病', '母亲')
ON DUPLICATE KEY UPDATE updated_at = NOW();

-- 5. 医疗史 - 过敏史（子记录）
INSERT INTO medical_history_allergy_records (id, created_at, updated_at, medical_history_id, allergen, allergic_reaction) VALUES
(1, NOW(), NOW(), 1, '青霉素', '皮疹、瘙痒'),
(2, NOW(), NOW(), 2, '无', '无')
ON DUPLICATE KEY UPDATE updated_at = NOW();

-- 6. 健康测量数据（时间序列）
INSERT INTO health_measurements (id, created_at, updated_at, resident_id, measured_at, location, height_cm, weight_kg, systolic_bp, diastolic_bp, blood_sugar, blood_lipid, heart_rate, source_type, alert_flag) VALUES
(1, NOW(), NOW(), 1, '2025-03-20 08:30:00', '幸福社区卫生服务中心', 170.00, 75.00, 145, 92, 5.6, 5.8, 72, '社区测量', 1),
(2, NOW(), NOW(), 1, '2025-03-15 09:00:00', '幸福社区卫生服务中心', 170.00, 75.50, 138, 88, 5.4, 5.6, 70, '社区测量', 0),
(3, NOW(), NOW(), 1, '2025-03-10 08:45:00', '幸福社区卫生服务中心', 170.00, 76.00, 152, 95, 5.8, 6.0, 75, '社区测量', 1),
(4, NOW(), NOW(), 1, '2025-03-05 08:30:00', '幸福社区卫生服务中心', 170.00, 75.00, 140, 88, 5.5, 5.7, 71, '社区测量', 0),
(5, NOW(), NOW(), 2, '2025-03-20 09:00:00', '幸福社区卫生服务中心', 160.00, 65.00, 120, 80, 8.5, 4.5, 68, '社区测量', 1),
(6, NOW(), NOW(), 2, '2025-03-15 09:15:00', '幸福社区卫生服务中心', 160.00, 65.50, 118, 78, 7.8, 4.3, 66, '社区测量', 0),
(7, NOW(), NOW(), 2, '2025-03-10 09:00:00', '幸福社区卫生服务中心', 160.00, 65.00, 9.2, 4.6, 70, 45, 67, '社区测量', 1),
(8, NOW(), NOW(), 2, '2025-03-05 09:00:00', '幸福社区卫生服务中心', 160.00, 65.00, 6.5, 4.2, 65, 42, 69, '社区测量', 0)
ON DUPLICATE KEY UPDATE updated_at = NOW();

-- 7. 就诊记录
INSERT INTO visit_records (id, created_at, updated_at, resident_id, visit_time, organization, diagnosis, prescription, exam_report) VALUES
(1, NOW(), NOW(), 1, '2025-03-18 14:00:00', '幸福社区卫生服务中心', '高血压', '氨氯地平片 5mg 每日1次', '血压145/92mmHg，心率72次/分'),
(2, NOW(), NOW(), 1, '2025-03-10 10:00:00', '幸福社区卫生服务中心', '高血压', '氨氯地平片 5mg 每日1次', '血压152/95mmHg，心率75次/分'),
(3, NOW(), NOW(), 1, '2025-02-20 09:00:00', '幸福社区卫生服务中心', '高血压', '氨氯地平片 5mg 每日1次', '血压138/88mmHg，心率70次/分'),
(4, NOW(), NOW(), 1, '2025-03-15 15:00:00', '市中心医院', '高血压合并高血脂', '阿托伐他汀钙片 20mg 每晚1次', '血脂检查：总胆固醇6.5mmol/L，低密度脂蛋白4.2mmol/L'),
(5, NOW(), NOW(), 2, '2025-03-18 14:30:00', '幸福社区卫生服务中心', '2型糖尿病', '二甲双胍片 0.5g 每日3次', '空腹血糖8.5mmol/L，餐后2小时血糖11.2mmol/L'),
(6, NOW(), NOW(), 2, '2025-03-10 10:30:00', '幸福社区卫生服务中心', '2型糖尿病', '二甲双胍片 0.5g 每日3次', '空腹血糖7.8mmol/L，餐后2小时血糖10.5mmol/L'),
(7, NOW(), NOW(), 2, '2025-02-25 09:00:00', '幸福社区卫生服务中心', '2型糖尿病', '二甲双胍片 0.5g 每日3次', '空腹血糖6.5mmol/L，餐后2小时血糖9.0mmol/L'),
(8, NOW(), NOW(), 2, '2025-03-12 16:00:00', '市中心医院', '2型糖尿病', '瑞舒伐他汀钙片 10mg 每晚1次', '血脂检查：甘油三酯2.8mmol/L，低密度脂蛋白3.8mmol/L')
ON DUPLICATE KEY UPDATE updated_at = NOW();

-- 8. 用药记录
INSERT INTO medication_records (id, created_at, updated_at, resident_id, drug_name, start_date, end_date, dosage, usage_method, reason) VALUES
(1, NOW(), NOW(), 1, '氨氯地平片', '2020-05-15', '2025-03-20', '5mg', '每日1次', '高血压治疗'),
(2, NOW(), NOW(), 1, '阿托伐他汀钙片', '2025-03-15', '2025-03-20', '20mg', '每晚1次', '高血脂治疗'),
(3, NOW(), NOW(), 2, '二甲双胍片', '2021-03-10', '2025-03-20', '0.5g', '每日3次', '2型糖尿病治疗'),
(4, NOW(), NOW(), 2, '瑞舒伐他汀钙片', '2025-03-12', '2025-03-20', '10mg', '每晚1次', '高血脂治疗')
ON DUPLICATE KEY UPDATE updated_at = NOW();

-- 9. 疫苗接种记录
INSERT INTO vaccination_records (id, created_at, updated_at, resident_id, vaccine_name, vaccinated_at, institution, batch_no) VALUES
(1, NOW(), NOW(), 1, '流感疫苗', '2025-01-15', '幸福社区卫生服务中心', 'FLU202501001'),
(2, NOW(), NOW(), 2, '乙肝疫苗', '2018-06-20', '市中心医院', 'HBV201806001')
ON DUPLICATE KEY UPDATE updated_at = NOW();

-- 10. 随访计划
INSERT INTO follow_up_plans (id, created_at, updated_at, resident_id, disease_type, period_days, next_follow_up_date, content, active) VALUES
(1, NOW(), NOW(), 1, '高血压', 30, '2025-04-20', '血压监测、生活方式指导、用药调整', 1),
(2, NOW(), NOW(), 2, '2型糖尿病', 30, '2025-04-20', '血糖监测、饮食指导、运动建议', 1)
ON DUPLICATE KEY UPDATE updated_at = NOW();

-- 11. 随访记录
INSERT INTO follow_up_records (id, created_at, updated_at, plan_id, resident_id, follow_up_time, doctor_name, symptoms, physical_signs, guidance, medication_adjustment, next_reminder_date) VALUES
(1, NOW(), NOW(), 1, 1, '2025-03-20 09:00:00', '王医生', '无明显不适', '血压145/92mmHg，心率72次/分', '继续当前治疗方案，注意低盐饮食', '暂不调整', '2025-04-20'),
(2, NOW(), NOW(), 1, 1, '2025-03-10 09:30:00', '王医生', '头晕、头痛', '血压152/95mmHg，心率75次/分', '增加休息时间，监测血压变化', '氨氯地平片 5mg 每日1次', '2025-03-20'),
(3, NOW(), NOW(), 1, 1, '2025-02-20 10:00:00', '王医生', '无明显不适', '血压138/88mmHg，心率70次/分', '保持良好生活习惯', '暂不调整', '2025-03-10'),
(4, NOW(), NOW(), 2, 2, '2025-03-20 09:30:00', '李医生', '口干、多饮', '空腹血糖8.5mmol/L，餐后2小时血糖11.2mmol/L', '控制碳水化合物摄入，增加运动', '二甲双胍片 0.5g 每日3次', '2025-04-20'),
(5, NOW(), NOW(), 2, 2, '2025-03-10 10:00:00', '李医生', '无明显不适', '空腹血糖7.8mmol/L，餐后2小时血糖10.5mmol/L', '继续当前治疗方案，注意饮食控制', '暂不调整', '2025-03-20')
ON DUPLICATE KEY UPDATE updated_at = NOW();

-- 12. 警报记录
INSERT INTO alert_records (id, created_at, updated_at, resident_id, alert_type, level, message, status, related_type, related_id, notified_resident, notified_doctor) VALUES
(1, NOW(), NOW(), 1, '血压过高', '高', '张三血压145/92mmHg，超出正常范围', '未处理', 'health_measurements', 1, 1, 1),
(2, NOW(), NOW(), 2, '血糖过高', '中', '李四空腹血糖8.5mmol/L，超出正常范围', '未处理', 'health_measurements', 5, 1, 1)
ON DUPLICATE KEY UPDATE updated_at = NOW();

-- 13. 健康评估
INSERT INTO health_assessments (id, created_at, updated_at, resident_id, doctor_id, assessment_date, health_score, health_level, disease_type, evaluation, guidance, doctor_name) VALUES
(1, NOW(), NOW(), 1, 2, '2025-03-20 10:00:00', 65, 'II级', '高血压', '患者65岁，有高血压病史5年，目前血压控制尚可，但仍有波动。建议加强血压监测，注意低盐低脂饮食，保持规律运动。', '继续氨氯地平治疗，建议增加运动量，每周至少150分钟中等强度运动。', '王医生'),
(2, NOW(), NOW(), 1, 2, '2025-03-10 10:30:00', 60, 'II级', '高血压', '患者血压波动较大，最高达152/95mmHg。建议调整生活方式，减少钠盐摄入，控制体重。', '增加运动频率，控制体重在理想范围内，定期复查血脂。', '王医生'),
(3, NOW(), NOW(), 2, 2, '2025-03-20 11:00:00', 55, 'II级', '2型糖尿病', '患者58岁，有糖尿病病史4年，目前血糖控制不稳定，空腹血糖偏高。建议加强血糖监测，严格控制饮食。', '继续二甲双胍治疗，严格控制碳水化合物摄入，增加蔬菜和优质蛋白比例。', '李医生')
ON DUPLICATE KEY UPDATE updated_at = NOW();

-- 14. 干预记录
INSERT INTO intervention_records (id, created_at, updated_at, resident_id, doctor_id, doctor_name, intervention_type, target_metric, before_value, after_value, intervention_date, notes, effect_level, auto_evaluation) VALUES
(1, NOW(), NOW(), 1, 2, '王医生', '生活方式干预', '血压', 152, 145, '2025-03-10 10:30:00', '建议增加运动量，控制体重，减少钠盐摄入', '有效', '血压下降7mmHg，效果良好'),
(2, NOW(), NOW(), 2, 2, '李医生', '饮食干预', '血糖', 9.2, 8.5, '2025-03-20 11:00:00', '建议控制碳水化合物摄入，增加膳食纤维', '有效', '空腹血糖下降0.7mmol/L，效果良好'),
(3, NOW(), NOW(), 2, 2, '李医生', '运动干预', '血糖', 7.8, 8.5, '2025-03-10 10:00:00', '建议增加有氧运动，每周至少150分钟', '无效', '血糖略有上升，需加强运动频率')
ON DUPLICATE KEY UPDATE updated_at = NOW();

-- ============================================
-- 新增居民案例数据
-- 张三 (R20260325001) 和 李四 (R20260325002)
-- ============================================

-- 1. 居民档案
INSERT INTO resident_profiles (id, created_at, updated_at, archive_no, name, gender, birth_date, id_card, phone, address, occupation, archive_date, archive_org) VALUES
(3, NOW(), NOW(), 'R20260325001', '张三', '男', '1988-05-12', '11010119880512001X', '13800138003', '幸福社区1栋2单元301室', '软件工程师', '2026-03-25', '幸福社区卫生服务中心')
ON DUPLICATE KEY UPDATE updated_at = NOW();

INSERT INTO resident_profiles (id, created_at, updated_at, archive_no, name, gender, birth_date, id_card, phone, address, occupation, archive_date, archive_org) VALUES
(4, NOW(), NOW(), 'R20260325002', '李四', '女', '1992-11-03', '11010119921103002X', '13900139003', '幸福社区2栋3单元502室', '护士', '2026-03-25', '幸福社区卫生服务中心')
ON DUPLICATE KEY UPDATE updated_at = NOW();

-- 2. 医疗史（主记录）
INSERT INTO medical_histories (id, created_at, updated_at, resident_id, disease_name, diagnosed_date, treatment_status, family_disease, family_relation, allergen, allergic_reaction, smoking_habit, drinking_habit, diet_habit, exercise_habit, source_type) VALUES
(3, NOW(), NOW(), 3, '慢性胃炎', '2015-08-20', '缓解期', '胃炎', '父亲', '青霉素', '皮疹、瘙痒', '偶尔', '偶尔', '清淡饮食', '每周3次', '社区建档'),
(4, NOW(), NOW(), 4, '过敏性鼻炎', '2018-03-15', '缓解期', '无', '无', '花粉', '打喷嚏、流鼻涕', '不吸烟', '不饮酒', '低敏饮食', '每周2次', '社区建档')
ON DUPLICATE KEY UPDATE updated_at = NOW();

-- 3. 医疗史 - 疾病史（子记录）
INSERT INTO medical_history_diseases (id, created_at, updated_at, medical_history_id, disease_name, treatment_status, checked_at) VALUES
(4, NOW(), NOW(), 3, '胃溃疡', '缓解期', '2019-05-10'),
(5, NOW(), NOW(), 3, '脂肪肝', '轻度', '2022-08-15'),
(6, NOW(), NOW(), 4, '过敏性哮喘', '缓解期', '2020-06-20')
ON DUPLICATE KEY UPDATE updated_at = NOW();

-- 4. 医疗史 - 遗传史（子记录）
INSERT INTO medical_history_genetic_records (id, created_at, updated_at, medical_history_id, disease_name, relation_to_resident) VALUES
(3, NOW(), NOW(), 3, '胃炎', '父亲'),
(4, NOW(), NOW(), 4, '无', '无')
ON DUPLICATE KEY UPDATE updated_at = NOW();

-- 5. 医疗史 - 过敏史（子记录）
INSERT INTO medical_history_allergy_records (id, created_at, updated_at, medical_history_id, allergen, allergic_reaction) VALUES
(3, NOW(), NOW(), 3, '青霉素', '皮疹、瘙痒'),
(4, NOW(), NOW(), 4, '花粉', '打喷嚏、流鼻涕、眼痒')
ON DUPLICATE KEY UPDATE updated_at = NOW();

-- 6. 健康测量数据（时间序列）
INSERT INTO health_measurements (id, created_at, updated_at, resident_id, measured_at, location, height_cm, weight_kg, systolic_bp, diastolic_bp, blood_sugar, blood_lipid, heart_rate, source_type, alert_flag) VALUES
(9, NOW(), NOW(), 3, '2026-03-20 08:30:00', '幸福社区卫生服务中心', 175.00, 70.00, 125, 80, 5.2, 4.8, 70, '社区测量', 0),
(10, NOW(), NOW(), 3, '2026-03-15 09:00:00', '幸福社区卫生服务中心', 175.00, 70.50, 122, 78, 5.0, 4.7, 68, '社区测量', 0),
(11, NOW(), NOW(), 3, '2026-03-10 08:45:00', '幸福社区卫生服务中心', 175.00, 71.00, 128, 82, 5.4, 4.9, 72, '社区测量', 0),
(12, NOW(), NOW(), 3, '2026-03-05 08:30:00', '幸福社区卫生服务中心', 175.00, 70.00, 120, 78, 5.1, 4.8, 69, '社区测量', 0),
(13, NOW(), NOW(), 4, '2026-03-20 09:00:00', '幸福社区卫生服务中心', 162.00, 55.00, 110, 70, 4.8, 4.2, 65, '社区测量', 0),
(14, NOW(), NOW(), 4, '2026-03-15 09:15:00', '幸福社区卫生服务中心', 162.00, 55.50, 108, 68, 4.5, 4.0, 64, '社区测量', 0),
(15, NOW(), NOW(), 4, '2026-03-10 09:00:00', '幸福社区卫生服务中心', 162.00, 55.00, 112, 72, 4.9, 4.3, 66, '社区测量', 0),
(16, NOW(), NOW(), 4, '2026-03-05 09:00:00', '幸福社区卫生服务中心', 162.00, 55.00, 105, 68, 4.6, 4.1, 63, '社区测量', 0)
ON DUPLICATE KEY UPDATE updated_at = NOW();

-- 7. 就诊记录
INSERT INTO visit_records (id, created_at, updated_at, resident_id, visit_time, organization, diagnosis, prescription, exam_report) VALUES
(9, NOW(), NOW(), 3, '2026-03-18 14:00:00', '幸福社区卫生服务中心', '慢性胃炎', '奥美拉唑肠溶胶囊 20mg 每日1次，餐前30分钟服用', '胃镜检查：慢性胃炎，胃黏膜轻度充血'),
(10, NOW(), NOW(), 3, '2026-03-10 10:00:00', '幸福社区卫生服务中心', '慢性胃炎', '奥美拉唑肠溶胶囊 20mg 每日1次，餐前30分钟服用', '胃镜检查：慢性胃炎，胃黏膜轻度充血'),
(11, NOW(), NOW(), 3, '2025-02-20 09:00:00', '幸福社区卫生服务中心', '慢性胃炎', '奥美拉唑肠溶胶囊 20mg 每日1次，餐前30分钟服用', '胃镜检查：慢性胃炎，胃黏膜轻度充血'),
(12, NOW(), NOW(), 4, '2026-03-18 14:30:00', '幸福社区卫生服务中心', '过敏性鼻炎', '氯雷他定片 10mg 每日1次，睡前服用', '鼻内镜检查：鼻黏膜充血，下鼻甲肥大'),
(13, NOW(), NOW(), 4, '2026-03-10 10:30:00', '幸福社区卫生服务中心', '过敏性鼻炎', '氯雷他定片 10mg 每日1次，睡前服用', '鼻内镜检查：鼻黏膜充血，下鼻甲肥大'),
(14, NOW(), NOW(), 4, '2025-02-25 09:00:00', '幸福社区卫生服务中心', '过敏性鼻炎', '氯雷他定片 10mg 每日1次，睡前服用', '鼻内镜检查：鼻黏膜充血，下鼻甲肥大'),
(15, NOW(), NOW(), 4, '2026-03-12 16:00:00', '市中心医院', '过敏性哮喘', '布地奈德吸入气雾剂 200μg 每日2次，早晚各一次', '肺功能检查：轻度阻塞性通气功能障碍，支气管舒张试验阳性')
ON DUPLICATE KEY UPDATE updated_at = NOW();

-- 8. 用药记录
INSERT INTO medication_records (id, created_at, updated_at, resident_id, drug_name, start_date, end_date, dosage, usage_method, reason) VALUES
(5, NOW(), NOW(), 3, '奥美拉唑肠溶胶囊', '2015-08-20', '2026-03-20', '20mg', '每日1次，餐前30分钟服用', '慢性胃炎治疗'),
(6, NOW(), NOW(), 3, '铝碳酸镁片', '2022-08-15', '2026-03-20', '1g', '每日3次，餐后1小时及睡前服用', '胃黏膜保护'),
(7, NOW(), NOW(), 4, '氯雷他定片', '2018-03-15', '2026-03-20', '10mg', '每日1次，睡前服用', '过敏性鼻炎治疗'),
(8, NOW(), NOW(), 4, '布地奈德吸入气雾剂', '2020-06-20', '2026-03-20', '200μg', '每日2次，早晚各一次，吸入后漱口', '过敏性哮喘治疗')
ON DUPLICATE KEY UPDATE updated_at = NOW();

-- 9. 疫苗接种记录
INSERT INTO vaccination_records (id, created_at, updated_at, resident_id, vaccine_name, vaccinated_at, institution, batch_no) VALUES
(3, NOW(), NOW(), 3, '乙肝疫苗', '2010-06-15', '市中心医院', 'HBV201006001'),
(4, NOW(), NOW(), 4, '流感疫苗', '2025-01-15', '幸福社区卫生服务中心', 'FLU202501002')
ON DUPLICATE KEY UPDATE updated_at = NOW();

-- 10. 随访计划
INSERT INTO follow_up_plans (id, created_at, updated_at, resident_id, disease_type, period_days, next_follow_up_date, content, active) VALUES
(3, NOW(), NOW(), 3, '慢性胃炎', 30, '2026-04-20', '症状监测、饮食指导、用药调整', 1),
(4, NOW(), NOW(), 4, '过敏性鼻炎', 30, '2026-04-20', '症状监测、环境控制、用药指导', 1)
ON DUPLICATE KEY UPDATE updated_at = NOW();

-- 11. 随访记录
INSERT INTO follow_up_records (id, created_at, updated_at, plan_id, resident_id, follow_up_time, doctor_name, symptoms, physical_signs, guidance, medication_adjustment, next_reminder_date) VALUES
(5, NOW(), NOW(), 3, 3, '2026-03-20 09:00:00', '王医生', '无明显不适', '血压125/80mmHg，心率70次/分，腹部无压痛', '继续当前治疗方案，注意饮食规律，避免辛辣刺激性食物', '暂不调整', '2026-04-20'),
(6, NOW(), NOW(), 3, 3, '2026-03-10 09:30:00', '王医生', '胃部轻微不适', '血压122/78mmHg，心率68次/分，腹部轻度压痛', '保持规律饮食，避免过饱，少食多餐', '奥美拉唑肠溶胶囊 20mg 每日1次，餐前30分钟服用', '2026-03-20'),
(7, NOW(), NOW(), 3, 3, '2026-02-20 10:00:00', '王医生', '无明显不适', '血压128/82mmHg，心率72次/分，腹部无压痛', '保持良好生活习惯，定期复查', '暂不调整', '2026-03-10'),
(8, NOW(), NOW(), 4, 4, '2026-03-20 09:30:00', '李医生', '无明显不适', '血压110/70mmHg，心率65次/分，鼻黏膜轻度充血', '继续当前治疗方案，注意避免过敏原，保持室内空气流通', '暂不调整', '2026-04-20'),
(9, NOW(), NOW(), 4, 4, '2026-03-10 10:00:00', '李医生', '打喷嚏、流鼻涕', '血压108/68mmHg，心率64次/分，鼻黏膜充血明显', '减少外出，佩戴口罩，保持室内清洁', '氯雷他定片 10mg 每日1次，睡前服用', '2026-03-20')
ON DUPLICATE KEY UPDATE updated_at = NOW();

-- 12. 警报记录
INSERT INTO alert_records (id, created_at, updated_at, resident_id, alert_type, level, message, status, related_type, related_id, notified_resident, notified_doctor) VALUES
(3, NOW(), NOW(), 3, '血压偏高', '低', '张三血压125/80mmHg，略高于正常范围', '未处理', 'health_measurements', 9, 1, 1),
(4, NOW(), NOW(), 4, '血压偏低', '低', '李四血压110/70mmHg，略低于正常范围', '未处理', 'health_measurements', 13, 1, 1)
ON DUPLICATE KEY UPDATE updated_at = NOW();

-- 13. 健康评估
INSERT INTO health_assessments (id, created_at, updated_at, resident_id, doctor_id, assessment_date, health_score, health_level, disease_type, evaluation, guidance, doctor_name) VALUES
(4, NOW(), NOW(), 3, 2, '2026-03-20 10:00:00', 85, 'I级', '慢性胃炎', '患者35岁，有慢性胃炎病史10年，目前症状轻微，血压正常。建议保持规律饮食，避免刺激性食物，定期复查。', '继续奥美拉唑治疗，注意饮食规律，少食多餐，避免过饱。保持良好生活习惯，减少压力。', '王医生'),
(5, NOW(), NOW(), 4, 2, '2026-03-20 11:00:00', 90, 'I级', '过敏性鼻炎', '患者33岁，有过敏性鼻炎病史8年，目前症状轻微，血压正常。建议避免过敏原，保持室内清洁。', '继续氯雷他定治疗，注意避免花粉、尘螨等过敏原，保持室内空气流通，定期清洗床上用品。', '李医生')
ON DUPLICATE KEY UPDATE updated_at = NOW();

-- 14. 干预记录
INSERT INTO intervention_records (id, created_at, updated_at, resident_id, doctor_id, doctor_name, intervention_type, target_metric, before_value, after_value, intervention_date, notes, effect_level, auto_evaluation) VALUES
(4, NOW(), NOW(), 3, 2, '王医生', '饮食干预', '胃部症状', '胃部轻微不适', '无明显不适', '2026-03-10 09:30:00', '建议保持规律饮食，少食多餐，避免辛辣刺激性食物', '有效', '症状明显改善'),
(5, NOW(), NOW(), 4, 2, '李医生', '环境干预', '鼻炎症状', '打喷嚏、流鼻涕', '无明显不适', '2026-03-10 10:00:00', '建议减少外出，佩戴口罩，保持室内清洁，避免接触过敏原', '有效', '症状明显改善')
ON DUPLICATE KEY UPDATE updated_at = NOW();
