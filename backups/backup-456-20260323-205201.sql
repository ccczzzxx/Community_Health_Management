--
-- 数据库备份
-- 数据库: community_health
-- 备份时间: 2026-03-23 20:52:01
--
SET FOREIGN_KEY_CHECKS=0;
SET UNIQUE_CHECKS=0;
SET NAMES utf8mb4;
SET CHARACTER SET utf8mb4;

-- ----------------------------
-- 表结构: alert_records
-- ----------------------------
DROP TABLE IF EXISTS `alert_records`;
CREATE TABLE `alert_records` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `alert_type` varchar(80) NOT NULL,
  `level` varchar(30) NOT NULL,
  `message` varchar(255) NOT NULL,
  `notified_doctor` bit(1) NOT NULL,
  `notified_resident` bit(1) NOT NULL,
  `related_id` bigint DEFAULT NULL,
  `related_type` varchar(80) DEFAULT NULL,
  `resident_id` bigint NOT NULL,
  `status` varchar(30) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `FKnn0ftbh89njk7tnvrl3o0174o` (`resident_id`),
  CONSTRAINT `FKnn0ftbh89njk7tnvrl3o0174o` FOREIGN KEY (`resident_id`) REFERENCES `resident_profiles` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=16 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;



-- ----------------------------
-- 表结构: backup_records
-- ----------------------------
DROP TABLE IF EXISTS `backup_records`;
CREATE TABLE `backup_records` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `file_name` varchar(100) NOT NULL,
  `file_path` varchar(255) DEFAULT NULL,
  `file_size` bigint NOT NULL,
  `operator` varchar(50) DEFAULT NULL,
  `remark` varchar(255) DEFAULT NULL,
  `status` varchar(20) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=27 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

INSERT INTO `backup_records` (`id`, `created_at`, `updated_at`, `file_name`, `file_path`, `file_size`, `operator`, `remark`, `status`) VALUES 
(24, '2026-03-23T19:54:46.617602', '2026-03-23T19:54:46.715181', 'backup-java-20260323-195446.sql', '.\\backups\\backup-java-20260323-195446.sql', 17478, 'system', '', 'SUCCESS');


-- ----------------------------
-- 表结构: follow_up_plans
-- ----------------------------
DROP TABLE IF EXISTS `follow_up_plans`;
CREATE TABLE `follow_up_plans` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `active` bit(1) NOT NULL,
  `content` varchar(255) DEFAULT NULL,
  `disease_type` varchar(120) NOT NULL,
  `next_follow_up_date` date DEFAULT NULL,
  `period_days` int NOT NULL,
  `resident_id` bigint NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;



-- ----------------------------
-- 表结构: follow_up_records
-- ----------------------------
DROP TABLE IF EXISTS `follow_up_records`;
CREATE TABLE `follow_up_records` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `doctor_name` varchar(50) DEFAULT NULL,
  `follow_up_time` datetime(6) NOT NULL,
  `guidance` varchar(255) DEFAULT NULL,
  `medication_adjustment` varchar(255) DEFAULT NULL,
  `next_reminder_date` date DEFAULT NULL,
  `physical_signs` varchar(255) DEFAULT NULL,
  `plan_id` bigint NOT NULL,
  `resident_id` bigint NOT NULL,
  `symptoms` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;



-- ----------------------------
-- 表结构: health_assessments
-- ----------------------------
DROP TABLE IF EXISTS `health_assessments`;
CREATE TABLE `health_assessments` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `assessment_date` datetime(6) NOT NULL,
  `doctor_id` bigint NOT NULL,
  `doctor_name` varchar(50) DEFAULT NULL,
  `evaluation` varchar(1000) DEFAULT NULL,
  `guidance` varchar(1000) DEFAULT NULL,
  `health_level` varchar(20) DEFAULT NULL,
  `health_score` int DEFAULT NULL,
  `resident_id` bigint NOT NULL,
  `disease_type` varchar(80) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;



-- ----------------------------
-- 表结构: health_knowledge
-- ----------------------------
DROP TABLE IF EXISTS `health_knowledge`;
CREATE TABLE `health_knowledge` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `category` varchar(50) NOT NULL,
  `content` text,
  `tags` varchar(255) DEFAULT NULL,
  `title` varchar(120) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=66 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

INSERT INTO `health_knowledge` (`id`, `created_at`, `updated_at`, `category`, `content`, `tags`, `title`) VALUES 
(61, '2026-03-23T19:47:51.865791', '2026-03-23T19:47:51.865791', '慢性病', '高血压患者应坚持监测血压、按时服药，减少高盐饮食，每周至少进行中等强度运动150分钟。出现头晕、胸闷等不适需及时就医。', '高血压,慢病管理,血压监测', '高血压日常管理要点'),
(62, '2026-03-23T19:47:51.896585', '2026-03-23T19:47:51.896585', '慢性病', '糖尿病患者建议定时定量进餐，减少精制糖和高升糖指数食物，增加蔬菜和优质蛋白摄入，配合规律运动和血糖监测。', '糖尿病,血糖,饮食', '糖尿病饮食与血糖控制'),
(63, '2026-03-23T19:47:51.899138', '2026-03-23T19:47:51.899138', '日常护理', '老年居民需注意防跌倒、规律作息、充足饮水，定期监测血压和血糖。家属可协助建立就医与用药提醒。', '老年护理,日常管理', '老年人日常护理建议'),
(64, '2026-03-23T19:47:51.901156', '2026-03-23T19:47:51.901156', '饮食健康', '高血压人群宜低盐低脂，糖尿病人群注意碳水总量控制。建议多选全谷物、豆类、深色蔬菜，减少油炸和含糖饮料。', '饮食,低盐,低糖', '常见慢病人群饮食清单'),
(65, '2026-03-23T19:47:51.904271', '2026-03-23T19:47:51.904271', '运动建议', '建议每周进行3-5次有氧运动（快走、骑行等），每次30分钟以上；并结合2次力量训练，循序渐进，注意心率变化。', '运动,有氧,慢病康复', '社区居民每周运动建议');


-- ----------------------------
-- 表结构: health_measurements
-- ----------------------------
DROP TABLE IF EXISTS `health_measurements`;
CREATE TABLE `health_measurements` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `alert_flag` bit(1) NOT NULL,
  `blood_lipid` decimal(6,2) DEFAULT NULL,
  `blood_sugar` decimal(6,2) DEFAULT NULL,
  `diastolic_bp` int DEFAULT NULL,
  `heart_rate` int DEFAULT NULL,
  `height_cm` decimal(6,2) DEFAULT NULL,
  `location` varchar(120) DEFAULT NULL,
  `measured_at` datetime(6) NOT NULL,
  `resident_id` bigint NOT NULL,
  `source_type` varchar(30) DEFAULT NULL,
  `systolic_bp` int DEFAULT NULL,
  `weight_kg` decimal(6,2) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=26 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;



-- ----------------------------
-- 表结构: intervention_records
-- ----------------------------
DROP TABLE IF EXISTS `intervention_records`;
CREATE TABLE `intervention_records` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `after_value` decimal(10,2) DEFAULT NULL,
  `auto_evaluation` varchar(500) DEFAULT NULL,
  `before_value` decimal(10,2) DEFAULT NULL,
  `doctor_id` bigint DEFAULT NULL,
  `doctor_name` varchar(50) DEFAULT NULL,
  `effect_level` varchar(30) DEFAULT NULL,
  `intervention_date` datetime(6) NOT NULL,
  `intervention_type` varchar(80) NOT NULL,
  `notes` varchar(1000) DEFAULT NULL,
  `resident_id` bigint DEFAULT NULL,
  `target_metric` varchar(80) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;



-- ----------------------------
-- 表结构: login_records
-- ----------------------------
DROP TABLE IF EXISTS `login_records`;
CREATE TABLE `login_records` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `ip_address` varchar(80) DEFAULT NULL,
  `login_role` varchar(50) NOT NULL,
  `user_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  KEY `FK6qkl98cevelfy8de7api25oqs` (`user_id`),
  CONSTRAINT `FK6qkl98cevelfy8de7api25oqs` FOREIGN KEY (`user_id`) REFERENCES `sys_users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=114 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

INSERT INTO `login_records` (`id`, `created_at`, `updated_at`, `ip_address`, `login_role`, `user_id`) VALUES 
(105, '2026-03-23T19:34:16.467073', '2026-03-23T19:34:16.467073', '127.0.0.1', 'ADMIN', 59),
(106, '2026-03-23T20:00:49.055067', '2026-03-23T20:00:49.055067', '127.0.0.1', 'RESIDENT', 60),
(107, '2026-03-23T20:01:00.600229', '2026-03-23T20:01:00.601231', '127.0.0.1', 'RESIDENT', 60),
(108, '2026-03-23T20:01:59.804146', '2026-03-23T20:01:59.804146', '127.0.0.1', 'RESIDENT', 60),
(109, '2026-03-23T20:02:08.379945', '2026-03-23T20:02:08.379945', '127.0.0.1', 'RESIDENT', 60),
(110, '2026-03-23T20:02:36.491137', '2026-03-23T20:02:36.491137', '127.0.0.1', 'RESIDENT', 60),
(111, '2026-03-23T20:02:57.095675', '2026-03-23T20:02:57.095675', '127.0.0.1', 'RESIDENT', 60),
(112, '2026-03-23T20:03:15.057233', '2026-03-23T20:03:15.057233', '127.0.0.1', 'ADMIN', 59),
(113, '2026-03-23T20:05:00.325966', '2026-03-23T20:05:00.325966', '127.0.0.1', 'ADMIN', 59);


-- ----------------------------
-- 表结构: medical_histories
-- ----------------------------
DROP TABLE IF EXISTS `medical_histories`;
CREATE TABLE `medical_histories` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `allergen` varchar(120) DEFAULT NULL,
  `allergic_reaction` varchar(255) DEFAULT NULL,
  `diagnosed_date` date DEFAULT NULL,
  `diet_habit` varchar(255) DEFAULT NULL,
  `disease_name` varchar(80) DEFAULT NULL,
  `drinking_habit` varchar(120) DEFAULT NULL,
  `exercise_habit` varchar(255) DEFAULT NULL,
  `family_disease` varchar(120) DEFAULT NULL,
  `family_relation` varchar(120) DEFAULT NULL,
  `resident_id` bigint NOT NULL,
  `smoking_habit` varchar(120) DEFAULT NULL,
  `treatment_status` varchar(255) DEFAULT NULL,
  `source_type` varchar(30) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

INSERT INTO `medical_histories` (`id`, `created_at`, `updated_at`, `allergen`, `allergic_reaction`, `diagnosed_date`, `diet_habit`, `disease_name`, `drinking_habit`, `exercise_habit`, `family_disease`, `family_relation`, `resident_id`, `smoking_habit`, `treatment_status`, `source_type`) VALUES 
(5, '2026-03-23T20:02:30.863495', '2026-03-23T20:02:30.863495', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 13, NULL, NULL, 'SYSTEM_AUTO');


-- ----------------------------
-- 表结构: medical_history_allergy_records
-- ----------------------------
DROP TABLE IF EXISTS `medical_history_allergy_records`;
CREATE TABLE `medical_history_allergy_records` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `allergen` varchar(120) NOT NULL,
  `allergic_reaction` varchar(255) DEFAULT NULL,
  `medical_history_id` bigint NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;



-- ----------------------------
-- 表结构: medical_history_diseases
-- ----------------------------
DROP TABLE IF EXISTS `medical_history_diseases`;
CREATE TABLE `medical_history_diseases` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `checked_at` date DEFAULT NULL,
  `disease_name` varchar(80) NOT NULL,
  `medical_history_id` bigint NOT NULL,
  `treatment_status` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;



-- ----------------------------
-- 表结构: medical_history_genetic_records
-- ----------------------------
DROP TABLE IF EXISTS `medical_history_genetic_records`;
CREATE TABLE `medical_history_genetic_records` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `disease_name` varchar(80) NOT NULL,
  `medical_history_id` bigint NOT NULL,
  `relation_to_resident` varchar(80) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;



-- ----------------------------
-- 表结构: medication_records
-- ----------------------------
DROP TABLE IF EXISTS `medication_records`;
CREATE TABLE `medication_records` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `dosage` varchar(120) DEFAULT NULL,
  `drug_name` varchar(120) NOT NULL,
  `end_date` date DEFAULT NULL,
  `reason` varchar(255) DEFAULT NULL,
  `resident_id` bigint NOT NULL,
  `start_date` date DEFAULT NULL,
  `usage_method` varchar(120) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;



-- ----------------------------
-- 表结构: operation_logs
-- ----------------------------
DROP TABLE IF EXISTS `operation_logs`;
CREATE TABLE `operation_logs` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `action_name` varchar(80) DEFAULT NULL,
  `http_method` varchar(20) DEFAULT NULL,
  `ip_address` varchar(80) DEFAULT NULL,
  `module_name` varchar(80) DEFAULT NULL,
  `request_path` varchar(255) DEFAULT NULL,
  `username` varchar(50) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=130 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

INSERT INTO `operation_logs` (`id`, `created_at`, `updated_at`, `action_name`, `http_method`, `ip_address`, `module_name`, `request_path`, `username`) VALUES 
(121, '2026-03-23T19:24:52.102125', '2026-03-23T19:24:52.102125', '数据库恢复', 'POST', '127.0.0.1', '系统维护', '/api/system/backups/18/restore', '456'),
(122, '2026-03-23T19:34:22.820529', '2026-03-23T19:34:22.820529', '数据备份', 'POST', '127.0.0.1', '系统维护', '/api/system/backups', '456'),
(123, '2026-03-23T19:39:26.028674', '2026-03-23T19:39:26.028674', '数据备份', 'POST', '127.0.0.1', '系统维护', '/api/system/backups', '456'),
(124, '2026-03-23T19:49:24.389639', '2026-03-23T19:49:24.389639', '数据库恢复', 'POST', '127.0.0.1', '系统维护', '/api/system/backups/21/restore', '456'),
(125, '2026-03-23T19:49:47.485051', '2026-03-23T19:49:47.485051', '数据库恢复', 'POST', '127.0.0.1', '系统维护', '/api/system/backups/22/restore', '456'),
(126, '2026-03-23T19:53:32.754325', '2026-03-23T19:53:32.754325', '数据库恢复', 'POST', '127.0.0.1', '系统维护', '/api/system/backups/23/restore', '456'),
(127, '2026-03-23T19:54:46.724275', '2026-03-23T19:54:46.724275', '数据备份', 'POST', '127.0.0.1', '系统维护', '/api/system/backups', '456'),
(128, '2026-03-23T20:02:30.876122', '2026-03-23T20:02:30.876122', '自助创建', 'POST', '127.0.0.1', '居民档案', '/api/residents/me', '234'),
(129, '2026-03-23T20:47:43.906689', '2026-03-23T20:47:43.906689', '删除备份', 'DELETE', '127.0.0.1', '系统维护', '/api/system/backups/delete', '456');


-- ----------------------------
-- 表结构: resident_profiles
-- ----------------------------
DROP TABLE IF EXISTS `resident_profiles`;
CREATE TABLE `resident_profiles` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `address` varchar(255) DEFAULT NULL,
  `archive_date` date DEFAULT NULL,
  `archive_no` varchar(64) NOT NULL,
  `archive_org` varchar(100) DEFAULT NULL,
  `birth_date` date DEFAULT NULL,
  `gender` varchar(10) DEFAULT NULL,
  `id_card` varchar(30) DEFAULT NULL,
  `name` varchar(50) NOT NULL,
  `occupation` varchar(50) DEFAULT NULL,
  `phone` varchar(30) DEFAULT NULL,
  `user_id` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UK3vooohnldt4hkfupiecmwsw44` (`archive_no`),
  UNIQUE KEY `UKioqrqt6u6srs2tvv42mut9ch3` (`id_card`),
  UNIQUE KEY `UKo36skudwe3uu9lgqjsy2dppwh` (`user_id`),
  CONSTRAINT `FK6muas4ws3qaebks6h9w178yh4` FOREIGN KEY (`user_id`) REFERENCES `sys_users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=14 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

INSERT INTO `resident_profiles` (`id`, `created_at`, `updated_at`, `address`, `archive_date`, `archive_no`, `archive_org`, `birth_date`, `gender`, `id_card`, `name`, `occupation`, `phone`, `user_id`) VALUES 
(13, '2026-03-23T20:02:30.850108', '2026-03-23T20:02:30.850108', '1', '2026-03-23', 'CH-20260323-7226', '阳光社区卫生服务站', '2026-03-23', '男', NULL, '1', '', '', 60);


-- ----------------------------
-- 表结构: sys_users
-- ----------------------------
DROP TABLE IF EXISTS `sys_users`;
CREATE TABLE `sys_users` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `enabled` bit(1) NOT NULL,
  `full_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `password` varchar(120) NOT NULL,
  `role` enum('ADMIN','DOCTOR','PUBLIC_HEALTH_MANAGER','RESIDENT') NOT NULL,
  `username` varchar(50) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UKlgllb14jd9kcm09b9enkkbh0q` (`username`)
) ENGINE=InnoDB AUTO_INCREMENT=61 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

INSERT INTO `sys_users` (`id`, `created_at`, `updated_at`, `enabled`, `full_name`, `password`, `role`, `username`) VALUES 
(56, '2026-03-23T19:32:59.240342', '2026-03-23T19:32:59.240342', 1, NULL, '$2a$10$QTYdUrrORev8RtHtdSOTMeE94qec8yFK72MgJiNmLR5L8SFRlEsMa', 'ADMIN', 'admin'),
(57, '2026-03-23T19:32:59.368928', '2026-03-23T19:32:59.368928', 1, NULL, '$2a$10$IWg6O4UrAwgY5A72pFXlxOHoRM4Hs/sGKU.WfxeCyuarxdwxp7PJW', 'DOCTOR', 'doctor'),
(58, '2026-03-23T19:32:59.454346', '2026-03-23T19:32:59.454346', 1, NULL, '$2a$10$wI1.8Vg0LXIu6xvepxuur.kxzLNmiyNhW/3w7BrOxOY83tysb0Weu', 'RESIDENT', 'resident'),
(59, '2026-03-23T19:34:04.701597', '2026-03-23T19:34:04.701597', 1, NULL, '$2a$10$5YeeCohvYttlBATr7kvnU.1JytOJLdCfLItuGPGpbA8MzvEKASYEq', 'ADMIN', '456'),
(60, '2026-03-23T20:00:43.941609', '2026-03-23T20:00:43.941609', 1, NULL, '$2a$10$rtez5O5zs9NQ9P57rFZpROkmwDtJfheKh2t.Y5PcKQlD5KqQd4WOy', 'RESIDENT', '234');


-- ----------------------------
-- 表结构: vaccination_records
-- ----------------------------
DROP TABLE IF EXISTS `vaccination_records`;
CREATE TABLE `vaccination_records` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `batch_no` varchar(80) DEFAULT NULL,
  `institution` varchar(120) DEFAULT NULL,
  `resident_id` bigint NOT NULL,
  `vaccinated_at` date DEFAULT NULL,
  `vaccine_name` varchar(120) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;



-- ----------------------------
-- 表结构: visit_records
-- ----------------------------
DROP TABLE IF EXISTS `visit_records`;
CREATE TABLE `visit_records` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `diagnosis` varchar(255) DEFAULT NULL,
  `exam_report` text,
  `organization` varchar(120) DEFAULT NULL,
  `prescription` text,
  `resident_id` bigint NOT NULL,
  `visit_time` datetime(6) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;



SET FOREIGN_KEY_CHECKS=1;
SET UNIQUE_CHECKS=1;
