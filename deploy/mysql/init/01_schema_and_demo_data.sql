-- ============================================================================
-- 凌空 · 毽影（LINGKONG LAB）全站数据库表结构与演示数据初始化脚本
-- 兼容：学生端 server-go (GORM) + 教师端 server-java (MyBatis-Plus / XML)
-- 特点：完全幂等（可重复执行），日期基于 CURDATE() 动态生成
-- 默认演示账号：
--   学生端：student01 / 123456（id=1，林逸飞，学号 20260001，初一(1)班）
--   教师端：teacher01 / 123456（id=2，何小荷，体育学院）
-- ============================================================================

SET NAMES utf8mb4;
SET CHARACTER SET utf8mb4;
CREATE DATABASE IF NOT EXISTS `lingxi_jianqiu` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE `lingxi_jianqiu`;

-- ============================================================================
-- 1. 建表（补充教师端及跨端共享业务表，确保独立部署一键建齐）
-- ============================================================================

CREATE TABLE IF NOT EXISTS `users` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `username` VARCHAR(50) NOT NULL,
  `password_hash` VARCHAR(128) NOT NULL,
  `password_salt` VARCHAR(32) NOT NULL DEFAULT '',
  `role` ENUM('ADMIN','TEACHER','STUDENT') NOT NULL DEFAULT 'STUDENT',
  `active` TINYINT(1) NOT NULL DEFAULT 1,
  `avatar` VARCHAR(255) DEFAULT '',
  `email` VARCHAR(255) DEFAULT '',
  `telephone` VARCHAR(20) DEFAULT '',
  `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
  `updated_at` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted_at` DATETIME NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_users_username` (`username`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `teacher_profile` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `teacher_id` BIGINT NOT NULL,
  `name` VARCHAR(50) NOT NULL DEFAULT '',
  `avatar` VARCHAR(255) DEFAULT '',
  `email` VARCHAR(255) DEFAULT '',
  `phone` VARCHAR(30) DEFAULT '',
  `gender` TINYINT DEFAULT 0,
  `specialty` VARCHAR(100) DEFAULT '',
  `bio` TEXT,
  `active` TINYINT(1) DEFAULT 1,
  `department` VARCHAR(100) DEFAULT '',
  `teaching_years` INT DEFAULT 0,
  `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
  `updated_at` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_teacher_profile_teacher_id` (`teacher_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `class` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `name` VARCHAR(100) NOT NULL,
  `teacher_id` BIGINT NOT NULL,
  `grade` INT DEFAULT 7,
  `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
  `updated_at` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_class_teacher_id` (`teacher_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `student_profile` (
  `id` BIGINT NOT NULL,
  `user_id` BIGINT NULL,
  `student_id` VARCHAR(50) NOT NULL,
  `real_name` VARCHAR(50) NOT NULL,
  `gender` VARCHAR(10) DEFAULT '未知',
  `grade` INT DEFAULT 2026,
  `major` VARCHAR(50) DEFAULT '体育教育',
  `class_id` VARCHAR(20) NOT NULL DEFAULT '1',
  `avatar` VARCHAR(255) DEFAULT '',
  `email` VARCHAR(255) DEFAULT '',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_student_profile_student_id` (`student_id`),
  KEY `idx_student_profile_class_id` (`class_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `student_profiles` (
  `user_id` BIGINT UNSIGNED NOT NULL,
  `student_id` BIGINT UNSIGNED NOT NULL,
  `real_name` VARCHAR(50) NOT NULL,
  `gender` VARCHAR(10) DEFAULT '未知',
  `grade` BIGINT UNSIGNED NOT NULL DEFAULT 2026,
  `major` VARCHAR(50) DEFAULT '体育教育',
  `class_id` VARCHAR(20) DEFAULT '1',
  `avatar` VARCHAR(255) DEFAULT '',
  `email` VARCHAR(255) DEFAULT '',
  PRIMARY KEY (`user_id`),
  UNIQUE KEY `uk_student_profiles_student_id` (`student_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `student` (
  `id` BIGINT NOT NULL,
  `class_id` BIGINT NOT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_student_class_id` (`class_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `course_categories` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `parent_id` BIGINT UNSIGNED NULL,
  `name` VARCHAR(255) NOT NULL,
  `enabled` TINYINT(1) DEFAULT 1,
  `deleted_at` DATETIME NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `course_infos` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `name` VARCHAR(255) NOT NULL,
  `category_id` BIGINT UNSIGNED NULL,
  `content` TEXT,
  `description` TEXT,
  `video_url` VARCHAR(500) DEFAULT '',
  `video_duration` VARCHAR(50) DEFAULT '00:00',
  `teacher_name` VARCHAR(255) DEFAULT '',
  `cover_image_url` VARCHAR(255) DEFAULT '',
  `level_name` VARCHAR(255) DEFAULT '初级',
  `created_by` BIGINT UNSIGNED NULL,
  `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
  `updated_at` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `enabled` TINYINT(1) DEFAULT 1,
  `deleted_at` DATETIME NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `video_progresses` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `user_id` BIGINT UNSIGNED NOT NULL,
  `video_path` VARCHAR(500) NOT NULL,
  `progress` INT DEFAULT 0,
  `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
  `updated_at` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_user_video` (`user_id`, `video_path`(255))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `teacher_class_notifications` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `class_id` BIGINT NOT NULL,
  `teacher_id` BIGINT NOT NULL,
  `title` VARCHAR(200) NOT NULL,
  `content` TEXT NOT NULL,
  `type` VARCHAR(20) NOT NULL DEFAULT 'normal',
  `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
  `updated_at` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_notif_class` (`class_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `teacher_lesson` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `class_id` BIGINT NOT NULL,
  `teacher_id` BIGINT NOT NULL,
  `content` VARCHAR(255) NOT NULL,
  `preview_image` VARCHAR(500) DEFAULT '',
  `video_url` VARCHAR(500) DEFAULT '',
  `video_duration` INT DEFAULT 0,
  `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_lesson_class_teacher` (`class_id`, `teacher_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `teacher_knowledge_points` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `lesson_id` BIGINT NOT NULL,
  `title` VARCHAR(255) NOT NULL,
  `description` TEXT,
  `demo_video_url` VARCHAR(500) DEFAULT '',
  `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_kp_lesson` (`lesson_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `teacher_classroom_notes` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `lesson_id` BIGINT NOT NULL,
  `content` TEXT NOT NULL,
  `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_note_lesson` (`lesson_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `ai_training_plans` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `student_id` BIGINT NOT NULL,
  `class_id` BIGINT NOT NULL,
  `lesson_id` BIGINT NULL,
  `goal` TEXT,
  `tasks` TEXT,
  `progress` INT DEFAULT 0,
  `review_status` VARCHAR(20) NOT NULL DEFAULT '待定',
  `reviewer_id` BIGINT NULL,
  `reviewed_at` DATETIME NULL,
  `review_comment` TEXT NULL,
  `week_start_date` VARCHAR(20) NULL,
  `week_end_date` VARCHAR(20) NULL,
  `week_number` INT DEFAULT 1,
  `total_weeks` INT DEFAULT 1,
  `full_plan_json` LONGTEXT,
  `plan_source` VARCHAR(20) DEFAULT 'ai',
  `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_plan_student_class` (`student_id`, `class_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `teacher_action_videos` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `title` VARCHAR(255) NOT NULL,
  `url` VARCHAR(500) NOT NULL,
  `duration` VARCHAR(20) DEFAULT '00:00',
  `category` VARCHAR(50) NOT NULL,
  `description` TEXT,
  `teacher_id` BIGINT NOT NULL,
  `class_id` BIGINT DEFAULT 1,
  `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
  `updated_at` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `teacher_action_video_recommendations` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `video_id` BIGINT NOT NULL,
  `student_id` BIGINT NOT NULL,
  `teacher_id` BIGINT NOT NULL,
  `comment` TEXT,
  `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_rec_video_student` (`video_id`, `student_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `teacher_homework` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `title` VARCHAR(255) NOT NULL,
  `requirements` TEXT,
  `demo_video_url` VARCHAR(500) DEFAULT '',
  `deadline` DATETIME NOT NULL,
  `class_id` BIGINT NOT NULL,
  `teacher_id` BIGINT NOT NULL,
  `status` TINYINT NOT NULL DEFAULT 1,
  `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
  `updated_at` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_hw_class_teacher` (`class_id`, `teacher_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `teacher_homework_submission` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `homework_id` BIGINT NOT NULL,
  `student_id` BIGINT NOT NULL,
  `video_url` VARCHAR(500) DEFAULT '',
  `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
  `updated_at` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_hw_submission` (`homework_id`, `student_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `teacher_homework_feedback` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `submission_id` BIGINT NOT NULL,
  `homework_id` BIGINT NOT NULL,
  `ai_score` DECIMAL(5,2) NULL,
  `teacher_score` DECIMAL(5,2) NULL,
  `teacher_comment` TEXT,
  `ai_suggestion` TEXT,
  `status` TINYINT NOT NULL DEFAULT 0,
  `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
  `updated_at` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_feedback_submission` (`submission_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `student_checkin` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `student_id` BIGINT NOT NULL,
  `checkin_date` DATE NOT NULL,
  `duration` INT NOT NULL DEFAULT 0,
  `checkin_type` VARCHAR(50) DEFAULT '日常训练',
  `score` DECIMAL(4,1) DEFAULT 85.0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_student_checkin_date` (`student_id`, `checkin_date`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `student_learning` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `student_id` BIGINT NOT NULL,
  `learning_hours` DECIMAL(5,2) NOT NULL DEFAULT 0.00,
  `action_type` VARCHAR(50) DEFAULT '盘踢',
  `score` DECIMAL(5,2) DEFAULT 85.00,
  `checkin_date` DATE NOT NULL,
  `start_learning_time` DATETIME NOT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_student_learning_sid` (`student_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `homework_scores` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `student_id` BIGINT NOT NULL,
  `score` DECIMAL(5,2) NOT NULL,
  `homework_date` DATE NOT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_hw_scores_sid_date` (`student_id`, `homework_date`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `shuttlecock_skills` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `student_id` BIGINT NOT NULL,
  `skill_type` VARCHAR(50) NOT NULL,
  `skill_name` VARCHAR(100) NOT NULL DEFAULT '',
  `level` INT DEFAULT 3,
  `personal_score` DECIMAL(5,2) NOT NULL,
  `class_avg_score` DECIMAL(5,2) NOT NULL,
  `learned_date` DATE NULL,
  `updated_at` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_student_skill_type` (`student_id`, `skill_type`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `action_scores` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `student_id` BIGINT NOT NULL,
  `action_type` VARCHAR(50) NOT NULL,
  `score` DECIMAL(5,2) NOT NULL DEFAULT 80.00,
  `current_score` DECIMAL(5,2) NOT NULL,
  `history_avg_score` DECIMAL(5,2) NOT NULL,
  `recent_scores` VARCHAR(255) DEFAULT '[]',
  `feedback` TEXT,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_student_action_type` (`student_id`, `action_type`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `ai_teaching_advice` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `target_type` VARCHAR(20) NOT NULL,
  `target_id` BIGINT NOT NULL,
  `priority_level` VARCHAR(10) NOT NULL DEFAULT 'medium',
  `title` VARCHAR(255) NOT NULL,
  `description` TEXT NOT NULL,
  `suggestions` TEXT NOT NULL,
  `week_start_date` DATE NOT NULL,
  `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_advice_target` (`target_type`, `target_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `student_physique` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `student_id` INT NOT NULL,
  `weight` DECIMAL(5,2),
  `bmi` DECIMAL(4,1),
  `fat_percentage` DECIMAL(4,1),
  `skeletal_muscle_mass` DECIMAL(5,1),
  `visceral_fat_level` DECIMAL(3,1),
  `limb_skeletal_muscle_index` DECIMAL(4,1),
  `estimated_waist_hip_ratio` DECIMAL(4,2),
  `body_type` VARCHAR(50),
  `body_shape` VARCHAR(50),
  `basal_metabolism_rate` INT,
  `moisture_rate` DECIMAL(4,1),
  `bone_salt_amount` DECIMAL(5,2),
  `protein_percentage` DECIMAL(4,1),
  `lean_body_mass` DECIMAL(5,1),
  `body_age` INT,
  `heart_rate` INT,
  `segment_moisture` DECIMAL(5,2),
  `segment_protein` DECIMAL(5,2),
  `segment_fat_mass` DECIMAL(5,2),
  `segment_bone_salt` DECIMAL(5,2),
  `segment_fat_total` DECIMAL(5,1),
  `segment_fat_right_upper` DECIMAL(4,1),
  `segment_fat_left_upper` DECIMAL(4,1),
  `segment_fat_trunk` DECIMAL(4,1),
  `segment_fat_right_lower` DECIMAL(4,1),
  `segment_fat_left_lower` DECIMAL(4,1),
  `segment_skeletal_muscle_total` DECIMAL(5,1),
  `segment_skeletal_right_upper` DECIMAL(4,1),
  `segment_skeletal_left_upper` DECIMAL(4,1),
  `segment_skeletal_trunk` DECIMAL(4,1),
  `segment_skeletal_right_lower` DECIMAL(4,1),
  `segment_skeletal_left_lower` DECIMAL(4,1),
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP,
  `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_student_physique_sid` (`student_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `student_physiques` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `student_id` BIGINT UNSIGNED NOT NULL,
  `weight` DECIMAL(5,2),
  `bmi` DECIMAL(4,1),
  `fat_percentage` DECIMAL(4,1),
  `skeletal_muscle_mass` DECIMAL(5,1),
  `visceral_fat_level` DECIMAL(3,1),
  `limb_skeletal_muscle_index` DECIMAL(4,1),
  `est_waist_hip_ratio` DECIMAL(4,2),
  `body_type` VARCHAR(50),
  `body_shape` VARCHAR(50),
  `basal_metabolism_rate` BIGINT,
  `moisture_rate` DECIMAL(4,1),
  `bone_salt_amount` DECIMAL(5,2),
  `protein_percentage` DECIMAL(4,1),
  `lean_body_mass` DECIMAL(5,1),
  `body_age` BIGINT,
  `heart_rate` BIGINT,
  `segment_moisture` DECIMAL(5,2),
  `segment_protein` DECIMAL(5,2),
  `segment_fat_mass` DECIMAL(5,2),
  `segment_bone_salt` DECIMAL(5,2),
  `segment_fat_total` DECIMAL(5,1),
  `segment_fat_right_upper` DECIMAL(4,1),
  `segment_fat_left_upper` DECIMAL(4,1),
  `segment_fat_trunk` DECIMAL(4,1),
  `segment_fat_right_lower` DECIMAL(4,1),
  `segment_fat_left_lower` DECIMAL(4,1),
  `segment_skeletal_muscle_total` DECIMAL(5,1),
  `segment_skeletal_right_upper` DECIMAL(4,1),
  `segment_skeletal_left_upper` DECIMAL(4,1),
  `segment_skeletal_trunk` DECIMAL(4,1),
  `segment_skeletal_right_lower` DECIMAL(4,1),
  `segment_skeletal_left_lower` DECIMAL(4,1),
  `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
  `updated_at` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_student_physiques_sid` (`student_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `motion_analysis_data` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `task_id` VARCHAR(64) NULL,
  `student_id` BIGINT UNSIGNED NOT NULL,
  `analysis_data` JSON,
  `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_motion_analysis_task_id` (`task_id`),
  KEY `idx_motion_analysis_sid` (`student_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `practice_records` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `student_id` BIGINT UNSIGNED NOT NULL,
  `action_type` VARCHAR(100) NOT NULL,
  `video_url` VARCHAR(500) NOT NULL DEFAULT '',
  `result_data` TEXT,
  `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_practice_sid` (`student_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `schedules` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `student_id` BIGINT UNSIGNED NOT NULL,
  `schedule_date` DATE NOT NULL,
  `time` VARCHAR(20) NOT NULL,
  `type` VARCHAR(50) DEFAULT 'warning',
  `content` TEXT,
  `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_schedules_sid` (`student_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

ALTER TABLE `schedules` MODIFY COLUMN `time` VARCHAR(20) NOT NULL;

CREATE TABLE IF NOT EXISTS `ai_transcription_tasks` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `task_id` VARCHAR(64) NOT NULL,
  `video_url` VARCHAR(500) DEFAULT '',
  `transcription` TEXT,
  `auto_chapters` TEXT,
  `summarization` TEXT,
  `meeting_assistance` TEXT,
  `personal_note` TEXT,
  `task_status` VARCHAR(50) DEFAULT '进行中',
  `title` VARCHAR(255) DEFAULT '',
  `deleted` INT DEFAULT 0,
  `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_ai_trans_task_id` (`task_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `ai_analysis_results` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `task_id` VARCHAR(64) NOT NULL,
  `student_id` BIGINT UNSIGNED NOT NULL,
  `analysis_data` JSON,
  `stability_score` DOUBLE DEFAULT 0,
  `proficiency_score` DOUBLE DEFAULT 0,
  `fluency_score` DOUBLE DEFAULT 0,
  `overall_score` DOUBLE DEFAULT 0,
  `feedback` TEXT,
  `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_ai_analysis_task_id` (`task_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- 2. 基础用户、教师档案、班级、学生档案
-- ============================================================================

-- 保留已有 student01（id=1）的密码哈希；首次初始化时写入默认 123456 哈希
INSERT IGNORE INTO `users` (`id`, `username`, `password_hash`, `password_salt`, `role`, `active`, `email`, `telephone`) VALUES
(1, 'student01', '$2a$10$9syi/ee452F5sw1gOAv9YOBCyPekQN9MV1Jc1m0aiNcoqThFu.XWS', '1234', 'STUDENT', 1, 'student01@lingkong-lab.edu.cn', '13900139001');

UPDATE `users`
SET `email` = 'student01@lingkong-lab.edu.cn', `telephone` = '13900139001', `active` = 1
WHERE `id` = 1;

-- 教师账号（id=2）：teacher01 / 123456（SHA-256('123456' + '1234')）
INSERT INTO `users` (`id`, `username`, `password_hash`, `password_salt`, `role`, `active`, `email`, `telephone`) VALUES
(2, 'teacher01', '462ddb9fa125fdac01fe132e057295c3b8fd1946f394b12c382ec4ab43b25cf5', '1234', 'TEACHER', 1, 'he.xiaohe@lingkong-lab.edu.cn', '13800138001')
ON DUPLICATE KEY UPDATE
  `password_hash` = VALUES(`password_hash`),
  `password_salt` = VALUES(`password_salt`),
  `role` = 'TEACHER',
  `active` = 1,
  `email` = VALUES(`email`),
  `telephone` = VALUES(`telephone`);

-- 同班学生账号（id=101..111）
INSERT INTO `users` (`id`, `username`, `password_hash`, `password_salt`, `role`, `active`, `email`, `telephone`) VALUES
(101, 'student02', '462ddb9fa125fdac01fe132e057295c3b8fd1946f394b12c382ec4ab43b25cf5', '1234', 'STUDENT', 1, 'chen.siyu@lingkong-lab.edu.cn', '13900139002'),
(102, 'student03', '462ddb9fa125fdac01fe132e057295c3b8fd1946f394b12c382ec4ab43b25cf5', '1234', 'STUDENT', 1, 'wang.haoran@lingkong-lab.edu.cn', '13900139003'),
(103, 'student04', '462ddb9fa125fdac01fe132e057295c3b8fd1946f394b12c382ec4ab43b25cf5', '1234', 'STUDENT', 1, 'zhou.yutong@lingkong-lab.edu.cn', '13900139004'),
(104, 'student05', '462ddb9fa125fdac01fe132e057295c3b8fd1946f394b12c382ec4ab43b25cf5', '1234', 'STUDENT', 1, 'zhao.mingxuan@lingkong-lab.edu.cn', '13900139005'),
(105, 'student06', '462ddb9fa125fdac01fe132e057295c3b8fd1946f394b12c382ec4ab43b25cf5', '1234', 'STUDENT', 1, 'sun.ruoxi@lingkong-lab.edu.cn', '13900139006'),
(106, 'student07', '462ddb9fa125fdac01fe132e057295c3b8fd1946f394b12c382ec4ab43b25cf5', '1234', 'STUDENT', 1, 'wu.junjie@lingkong-lab.edu.cn', '13900139007'),
(107, 'student08', '462ddb9fa125fdac01fe132e057295c3b8fd1946f394b12c382ec4ab43b25cf5', '1234', 'STUDENT', 1, 'zheng.jianing@lingkong-lab.edu.cn', '13900139008'),
(108, 'student09', '462ddb9fa125fdac01fe132e057295c3b8fd1946f394b12c382ec4ab43b25cf5', '1234', 'STUDENT', 1, 'liu.zihao@lingkong-lab.edu.cn', '13900139009'),
(109, 'student10', '462ddb9fa125fdac01fe132e057295c3b8fd1946f394b12c382ec4ab43b25cf5', '1234', 'STUDENT', 1, 'zhang.xinyi@lingkong-lab.edu.cn', '13900139010'),
(110, 'student11', '462ddb9fa125fdac01fe132e057295c3b8fd1946f394b12c382ec4ab43b25cf5', '1234', 'STUDENT', 1, 'xu.zhiyuan@lingkong-lab.edu.cn', '13900139011'),
(111, 'student12', '462ddb9fa125fdac01fe132e057295c3b8fd1946f394b12c382ec4ab43b25cf5', '1234', 'STUDENT', 1, 'huang.shihan@lingkong-lab.edu.cn', '13900139012')
ON DUPLICATE KEY UPDATE `active` = 1;

-- 教师档案
INSERT INTO `teacher_profile`
(`id`, `teacher_id`, `name`, `avatar`, `email`, `phone`, `gender`, `specialty`, `bio`, `active`, `department`, `teaching_years`)
VALUES
(1, 2, '何小荷', '', 'he.xiaohe@lingkong-lab.edu.cn', '13800138001', 2, '民族传统体育 · 毽球专项与运动生物力学',
 '国家一级毽球裁判员，深耕高校与中学毽球专项教学 8 年，专注于计算机视觉动作评分与个性化体能训练融合实践。',
 1, '体育教学部', 8)
ON DUPLICATE KEY UPDATE
  `name` = VALUES(`name`), `email` = VALUES(`email`), `phone` = VALUES(`phone`),
  `specialty` = VALUES(`specialty`), `bio` = VALUES(`bio`), `department` = VALUES(`department`),
  `teaching_years` = VALUES(`teaching_years`), `active` = 1;

-- 班级
INSERT INTO `class` (`id`, `name`, `teacher_id`, `grade`) VALUES
(1, '初一(1)班 · 毽球专项', 2, 7),
(2, '初一(2)班 · 毽球提高', 2, 7)
ON DUPLICATE KEY UPDATE `name` = VALUES(`name`), `teacher_id` = VALUES(`teacher_id`), `grade` = VALUES(`grade`);

-- 学生档案（同步写入 Java `student_profile`、Go `student_profiles` 与 `student`）
INSERT INTO `student_profile` (`id`, `user_id`, `student_id`, `real_name`, `gender`, `grade`, `major`, `class_id`, `avatar`, `email`) VALUES
(1,   1,   '20260001', '林逸飞', '男', 2026, '体育教育', '1', '', 'student01@lingkong-lab.edu.cn'),
(101, 101, '20260002', '陈思雨', '女', 2026, '体育教育', '1', '', 'chen.siyu@lingkong-lab.edu.cn'),
(102, 102, '20260003', '王浩然', '男', 2026, '运动训练', '1', '', 'wang.haoran@lingkong-lab.edu.cn'),
(103, 103, '20260004', '周语桐', '女', 2026, '体育教育', '1', '', 'zhou.yutong@lingkong-lab.edu.cn'),
(104, 104, '20260005', '赵明轩', '男', 2026, '运动训练', '1', '', 'zhao.mingxuan@lingkong-lab.edu.cn'),
(105, 105, '20260006', '孙若溪', '女', 2026, '体育教育', '1', '', 'sun.ruoxi@lingkong-lab.edu.cn'),
(106, 106, '20260007', '吴俊杰', '男', 2026, '运动训练', '1', '', 'wu.junjie@lingkong-lab.edu.cn'),
(107, 107, '20260008', '郑嘉宁', '女', 2026, '体育教育', '1', '', 'zheng.jianing@lingkong-lab.edu.cn'),
(108, 108, '20260009', '刘子豪', '男', 2026, '运动训练', '1', '', 'liu.zihao@lingkong-lab.edu.cn'),
(109, 109, '20260010', '张欣怡', '女', 2026, '体育教育', '2', '', 'zhang.xinyi@lingkong-lab.edu.cn'),
(110, 110, '20260011', '徐致远', '男', 2026, '运动训练', '2', '', 'xu.zhiyuan@lingkong-lab.edu.cn'),
(111, 111, '20260012', '黄诗涵', '女', 2026, '体育教育', '2', '', 'huang.shihan@lingkong-lab.edu.cn')
ON DUPLICATE KEY UPDATE
  `real_name` = VALUES(`real_name`), `gender` = VALUES(`gender`),
  `major` = VALUES(`major`), `class_id` = VALUES(`class_id`), `email` = VALUES(`email`);

INSERT INTO `student_profiles` (`user_id`, `student_id`, `real_name`, `gender`, `grade`, `major`, `class_id`, `avatar`, `email`) VALUES
(1,   20260001, '林逸飞', '男', 2026, '体育教育', '1', '', 'student01@lingkong-lab.edu.cn'),
(101, 20260002, '陈思雨', '女', 2026, '体育教育', '1', '', 'chen.siyu@lingkong-lab.edu.cn'),
(102, 20260003, '王浩然', '男', 2026, '运动训练', '1', '', 'wang.haoran@lingkong-lab.edu.cn'),
(103, 20260004, '周语桐', '女', 2026, '体育教育', '1', '', 'zhou.yutong@lingkong-lab.edu.cn'),
(104, 20260005, '赵明轩', '男', 2026, '运动训练', '1', '', 'zhao.mingxuan@lingkong-lab.edu.cn'),
(105, 20260006, '孙若溪', '女', 2026, '体育教育', '1', '', 'sun.ruoxi@lingkong-lab.edu.cn'),
(106, 20260007, '吴俊杰', '男', 2026, '运动训练', '1', '', 'wu.junjie@lingkong-lab.edu.cn'),
(107, 20260008, '郑嘉宁', '女', 2026, '体育教育', '1', '', 'zheng.jianing@lingkong-lab.edu.cn'),
(108, 20260009, '刘子豪', '男', 2026, '运动训练', '1', '', 'liu.zihao@lingkong-lab.edu.cn'),
(109, 20260010, '张欣怡', '女', 2026, '体育教育', '2', '', 'zhang.xinyi@lingkong-lab.edu.cn'),
(110, 20260011, '徐致远', '男', 2026, '运动训练', '2', '', 'xu.zhiyuan@lingkong-lab.edu.cn'),
(111, 20260012, '黄诗涵', '女', 2026, '体育教育', '2', '', 'huang.shihan@lingkong-lab.edu.cn')
ON DUPLICATE KEY UPDATE
  `real_name` = VALUES(`real_name`), `gender` = VALUES(`gender`),
  `major` = VALUES(`major`), `class_id` = VALUES(`class_id`), `email` = VALUES(`email`);

INSERT INTO `student` (`id`, `class_id`) VALUES
(1,1),(101,1),(102,1),(103,1),(104,1),(105,1),(106,1),(107,1),(108,1),(109,2),(110,2),(111,2)
ON DUPLICATE KEY UPDATE `class_id` = VALUES(`class_id`);

-- ============================================================================
-- 3. 学生端课程中心（course_categories + course_infos + video_progresses）
-- ============================================================================

INSERT INTO `course_categories` (`id`, `parent_id`, `name`, `enabled`) VALUES
(1, NULL, '基本课程', 1),
(2, NULL, '综合课程', 1),
(11, 1, '基本动作', 1),
(12, 1, '基本技术', 1),
(13, 1, '比赛规则', 1),
(14, 1, '战术运用', 1),
(21, 2, '单人专项动作', 1),
(22, 2, '系列课程', 1)
ON DUPLICATE KEY UPDATE `name` = VALUES(`name`), `parent_id` = VALUES(`parent_id`), `enabled` = 1;

INSERT INTO `course_infos`
(`id`, `name`, `category_id`, `content`, `description`, `video_url`, `video_duration`, `teacher_name`, `cover_image_url`, `level_name`, `created_by`, `enabled`)
VALUES
(1,  '准备姿势与敏捷滑步',   11, '站位重心分配、启动步法与横向滑步衔接。', '夯实启动重心与敏捷移位能力，减少救球失衡。', '/videos/基本动作/准备姿势与敏捷滑步.mp4', '08:45', '何小荷', '', '初级', 2, 1),
(2,  '单脚盘踢标准动作精讲', 11, '抬大腿带小腿内摆，内足弓平面平稳击球。', '最核心控球脚法，提升连续传球稳定性。',   '/videos/基本动作/单脚盘踢标准动作精讲.mp4', '12:20', '何小荷', '', '初级', 2, 1),
(3,  '双脚交替盘踢节奏训练', 11, '左右足弓均衡衔接与支撑膝微屈缓冲。',   '建立左右脚均衡球感，目标连续 60 次不落地。', '/videos/基本动作/双脚交替盘踢节奏训练.mp4', '10:15', '何小荷', '', '中级', 2, 1),
(4,  '正脚背发球与落点控制', 12, '绷直脚背瞬间抖腕发力，兼顾平快与精准。', '发球先手压迫技巧与后场深区落点练习。',   '/videos/基本技术/正脚背发球与落点控制.mp4', '11:30', '张志强', '', '中级', 2, 1),
(5,  '大腿磕踢卸力与二传',   12, '大腿前中段水平上提缓冲，把球调至网口。', '防守反击中关键过渡动作，稳定起球高度。',   '/videos/基本技术/大腿磕踢卸力与二传.mp4',   '09:50', '何小荷', '', '初级', 2, 1),
(6,  '脚外侧拐踢大角度变线', 12, '微侧身让出击球空间，小腿由内向外扫踢。', '打破对手预判的侧向变线核心技术。',       '/videos/基本技术/脚外侧拐踢大角度变线.mp4', '13:10', '张志强', '', '中级', 2, 1),
(7,  '现代网毽竞赛规则精解', 13, '发球站位、触球次数、过网击球与违例判定。', '快速掌握正式比赛得分规则与常见犯规点。',   '/videos/比赛规则/现代网毽竞赛规则精解.mp4', '14:00', '何小荷', '', '初级', 2, 1),
(8,  '三人制网毽攻防站位',   14, '一传保护、二传组织与网前主攻协同轮转。', '理解团队分工与补位路线，提升回合得分率。', '/videos/战术运用/三人制网毽攻防站位.mp4',   '15:40', '张志强', '', '高级', 2, 1),
(9,  '盘踢专项强化',         21, '高频连续盘踢与 68° 出球仰角闭环纠偏。', '配合 AI 姿态评分针对性修正踝关节外翻。',   '/videos/单人专项动作/盘踢.mp4',             '09:20', '何小荷', '', '中级', 2, 1),
(10, '绷踢爆发力专项',       21, '髋膝踝鞭打传导链与脚尖充分绷直训练。',   '显著提升网前平抽与进攻球速。',             '/videos/单人专项动作/绷踢.mp4',             '10:05', '何小荷', '', '高级', 2, 1),
(11, '拐踢纠偏与控线专项',   21, '改善髋内旋不足与触球点偏外问题。',       '针对拐踢薄弱项设计的 15 分钟提分模块。',   '/videos/单人专项动作/拐踢.mp4',             '11:15', '何小荷', '', '中级', 2, 1),
(12, '零基础七天毽球入门营', 22, '从控球启蒙到连续 50 踢的阶段化训练课。', '适合新生的系统入门跟练系列。',             '/videos/系列课程/零基础七天入门营.mp4',     '18:30', '何小荷', '', '初级', 2, 1)
ON DUPLICATE KEY UPDATE
  `name` = VALUES(`name`), `category_id` = VALUES(`category_id`), `description` = VALUES(`description`),
  `video_duration` = VALUES(`video_duration`), `teacher_name` = VALUES(`teacher_name`), `enabled` = 1;

INSERT INTO `video_progresses` (`user_id`, `video_path`, `progress`) VALUES
(1, '基本动作/准备姿势与敏捷滑步.mp4', 100),
(1, '基本动作/单脚盘踢标准动作精讲.mp4', 85),
(1, '基本技术/大腿磕踢卸力与二传.mp4', 64),
(1, '单人专项动作/盘踢.mp4', 92),
(1, '单人专项动作/拐踢.mp4', 35)
ON DUPLICATE KEY UPDATE `progress` = VALUES(`progress`);

-- ============================================================================
-- 4. 教师课堂管理 + 学生课堂回放（teacher_lesson / knowledge_points / notes）
-- ============================================================================

INSERT INTO `teacher_lesson`
(`id`, `class_id`, `teacher_id`, `content`, `preview_image`, `video_url`, `video_duration`, `created_at`)
VALUES
(1, 1, 2, '第 4 周 · 盘踢与足弓稳定专项实训课', "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 160 96'><rect width='160' height='96' fill='%2310151d'/><path d='M16 76 Q80 12 144 66' fill='none' stroke='%23ff4d2d' stroke-width='3' stroke-dasharray='5 4'/><circle cx='16' cy='76' r='4' fill='%2300e5a0'/><circle cx='106' cy='46' r='5' fill='%23ff4d2d'/></svg>", '/videos/单人专项动作/盘踢.mp4', 2580, DATE_SUB(NOW(), INTERVAL 1 DAY)),
(2, 1, 2, '第 3 周 · 磕踢二传缓冲与网前衔接课', "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 160 96'><rect width='160' height='96' fill='%2310151d'/><path d='M18 78 Q78 8 140 70' fill='none' stroke='%2300e5a0' stroke-width='3' stroke-dasharray='5 4'/><circle cx='18' cy='78' r='4' fill='%23ff4d2d'/><circle cx='88' cy='40' r='5' fill='%2300e5a0'/></svg>", '/videos/基本技术/大腿磕踢卸力与二传.mp4', 2460, DATE_SUB(NOW(), INTERVAL 5 DAY)),
(3, 1, 2, '第 2 周 · 脚外侧拐踢变线与步法协同课', "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 160 96'><rect width='160' height='96' fill='%2310151d'/><path d='M14 74 Q92 22 146 62' fill='none' stroke='%23ff6b4a' stroke-width='3' stroke-dasharray='5 4'/><circle cx='14' cy='74' r='4' fill='%2300e5a0'/><circle cx='118' cy='48' r='5' fill='%23ff4d2d'/></svg>", '/videos/单人专项动作/拐踢.mp4', 2640, DATE_SUB(NOW(), INTERVAL 10 DAY)),
(4, 1, 2, '第 1 周 · 正脚背绷踢发力链与节奏控制', "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 160 96'><rect width='160' height='96' fill='%2310151d'/><path d='M16 78 Q88 26 146 56' fill='none' stroke='%23ff4d2d' stroke-width='3' stroke-dasharray='5 4'/><circle cx='16' cy='78' r='4' fill='%2300e5a0'/><circle cx='122' cy='48' r='5' fill='%2300e5a0'/></svg>", '/videos/单人专项动作/绷踢.mp4', 2520, DATE_SUB(NOW(), INTERVAL 14 DAY)),
(5, 2, 2, '提高班 · 三人制网毽战术轮转实战课', "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 160 96'><rect width='160' height='96' fill='%2310151d'/><path d='M16 76 Q80 14 144 64' fill='none' stroke='%2300e5a0' stroke-width='3' stroke-dasharray='5 4'/><circle cx='16' cy='76' r='4' fill='%23ff4d2d'/><circle cx='100' cy='44' r='5' fill='%23ff4d2d'/></svg>", '/videos/战术运用/三人制网毽攻防站位.mp4', 2700, DATE_SUB(NOW(), INTERVAL 3 DAY))
ON DUPLICATE KEY UPDATE `content` = VALUES(`content`), `preview_image` = VALUES(`preview_image`), `video_duration` = VALUES(`video_duration`);

INSERT INTO `teacher_knowledge_points` (`id`, `lesson_id`, `title`, `description`, `demo_video_url`) VALUES
(1, 1, '支撑腿微屈缓冲', '支撑膝保持 15°-20° 微屈，落地瞬间吸收冲击并维持躯干中线稳定。', '/videos/基本动作/单脚盘踢标准动作精讲.mp4'),
(2, 1, '内足弓端平锁踝', '触球瞬间踝关节向内锁紧，使足弓与地面近似平行，避免毽球侧旋偏飞。', '/videos/单人专项动作/盘踢.mp4'),
(3, 1, '68° 黄金出球仰角', '击球点位于髋膝之间前上方，出球仰角控制在 65°-72° 最利于连击与传球。', ''),
(4, 2, '大腿前中段水平上提', '磕踢时主动收腹提髋，大腿抬至近水平位置，避免小腿前甩导致球路前冲。', '/videos/基本技术/大腿磕踢卸力与二传.mp4'),
(5, 2, '接球卸力节奏控制', '接触毽球瞬间微降髋部缓冲动能，将高速来球稳定调整至网口二传高度。', ''),
(6, 3, '侧身让位与髋内旋', '提前半步侧身留出外侧挥摆空间，小腿果断由内向外扫击完成变线。', '/videos/单人专项动作/拐踢.mp4'),
(7, 3, '交叉步快速回位', '完成侧向拐踢后立即用交叉步回撤中区，防止对手快打反角。', ''),
(8, 4, '脚背绷直鞭打加速', '大腿带动小腿鞭打，脚尖充分绷直，用正脚背前段击球提升平抽速度。', '/videos/单人专项动作/绷踢.mp4'),
(9, 5, '一传二传三角保护', '主攻手后撤准备扣杀时，另外两名队员形成前后保护站位。', '/videos/战术运用/三人制网毽攻防站位.mp4')
ON DUPLICATE KEY UPDATE `title` = VALUES(`title`), `description` = VALUES(`description`);

INSERT INTO `teacher_classroom_notes` (`id`, `lesson_id`, `content`, `created_at`) VALUES
(1, 1, '本节课全班盘踢连续 20 次达标率提升至 82%，林逸飞、陈思雨节奏最稳；王浩然与刘子豪在左侧支撑时易仰身，下周安排单腿平衡辅助练习。', DATE_SUB(NOW(), INTERVAL 1 DAY)),
(2, 1, 'AI 姿态回放显示多数同学踝关节锁紧度达标，但第 12 踢后抬脚高度下降明显，需强化髋屈肌耐力。', DATE_SUB(NOW(), INTERVAL 1 DAY)),
(3, 2, '磕踢二传配合中，周语桐和孙若溪触球缓冲准确，部分男生习惯用膝盖顶球导致落点偏远，已布置分组对墙缓冲作业。', DATE_SUB(NOW(), INTERVAL 5 DAY)),
(4, 3, '拐踢是当前班级共性薄弱项（均分 71.8），已向 4 名重点学生推送拐踢纠偏示范视频并生成专项训练计划。', DATE_SUB(NOW(), INTERVAL 10 DAY)),
(5, 4, '正脚背绷踢爆发力表现良好，注意提醒学生在发力前做好踝关节动态热身。', DATE_SUB(NOW(), INTERVAL 14 DAY)),
(6, 5, '提高班三人配合默契度进步明显，下一阶段增加发球抢攻演练。', DATE_SUB(NOW(), INTERVAL 3 DAY))
ON DUPLICATE KEY UPDATE `content` = VALUES(`content`);

-- ============================================================================
-- 5. 学生端 AI 学习伴侣笔记（ai_transcription_tasks）
-- ============================================================================

INSERT INTO `ai_transcription_tasks`
(`id`, `task_id`, `video_url`, `transcription`, `auto_chapters`, `summarization`, `meeting_assistance`, `personal_note`, `task_status`, `title`, `deleted`, `created_at`)
VALUES
(1, 'demo_note_panti_001', '/videos/单人专项动作/盘踢.mp4',
 '本节重点讲解盘踢时的支撑腿稳定性、髋关节外展幅度以及内足弓平面锁紧技巧。击球瞬间保持支撑膝微屈，眼睛注视毽托，连续发力节奏控制在每分钟 54 次左右。',
 '[{"Headline":"一、准备站位与重心下沉","Summary":"双脚与肩同宽，支撑膝微屈 15°-20°，上半身保持直立略前倾，确保连续起脚不晃动。"},{"Headline":"二、髋外展与内足弓锁紧","Summary":"由大腿带动小腿内摆，触球瞬间踝关节内翻锁紧，使足弓平面正对毽托中心。"},{"Headline":"三、68° 出球仰角与连击节奏","Summary":"击球高度控制在腰腹下方，发力轻巧有弹性，避免过度后仰造成球路偏斜。"}]',
 '{"MindMapSummary":[{"Title":"盘踢稳定专项课","Topic":[{"Title":"支撑与重心","Topic":[{"Title":"支撑膝微屈缓冲","Topic":[]},{"Title":"躯干中线稳定","Topic":[]}]},{"Title":"击球技术","Topic":[{"Title":"大腿带小腿内摆","Topic":[]},{"Title":"内足弓端平锁踝","Topic":[]}]},{"Title":"常见纠偏","Topic":[{"Title":"球路外偏修正","Topic":[]},{"Title":"发力过猛控速","Topic":[]}]}]}]}',
 '{"Keywords":["盘踢","内足弓","锁踝","髋关节外展","支撑腿稳定","68°仰角","连击节奏","重心控制","缓冲回位"]}',
 '<p><strong>今日复盘：</strong>连续盘踢 200 次中，前 120 次非常稳定，后半段右腿略疲劳导致球路偏左。</p><p><strong>下次目标：</strong>每次训练前增加 3 组髋外展弹力带激活，保持后半程抬脚高度不掉线。</p>',
 '已完成', '盘踢标准动作与连击节奏复盘', 0, DATE_SUB(NOW(), INTERVAL 1 DAY)),

(2, 'demo_note_guaiti_002', '/videos/单人专项动作/拐踢.mp4',
 '脚外侧拐踢用于中远距离变线和救险，核心在于提前微侧身让出挥腿空间，小腿由内向外迅速扫踢，击球后快速还原重心。',
 '[{"Headline":"一、侧身预判与步法让位","Summary":"来球偏体侧时提前半步交叉调整，避免正对来球导致发力受阻。"},{"Headline":"二、小腿外摆扫踢发力","Summary":"膝关节略屈引导小腿由内向外鞭打，脚外侧平贴毽托外缘完成大角度变线。"},{"Headline":"三、回位衔接防守站姿","Summary":"落地后迅速还原至左右开位准备姿势，衔接下一拍保护。"}]',
 '{"MindMapSummary":[{"Title":"拐踢变线纠偏","Topic":[{"Title":"预判步法","Topic":[{"Title":"提前半步侧身","Topic":[]},{"Title":"留出外摆空间","Topic":[]}]},{"Title":"扫踢发力","Topic":[{"Title":"小腿由内向外","Topic":[]},{"Title":"脚外侧控线","Topic":[]}]},{"Title":"薄弱改进","Topic":[{"Title":"增强髋内旋柔韧","Topic":[]},{"Title":"提升弱侧脚准度","Topic":[]}]}]}]}',
 '{"Keywords":["拐踢","脚外侧","大角度变线","侧身让位","髋内旋","小腿扫踢","弱侧脚强化","回位速度"]}',
 '<p>拐踢目前是我 6 项基本功里的短板（74 分），重点要改掉不敢侧身、只靠脚腕撩球的坏习惯。</p>',
 '已完成', '脚外侧拐踢变线动作纠偏笔记', 0, DATE_SUB(NOW(), INTERVAL 4 DAY)),

(3, 'demo_note_bengti_003', '/videos/单人专项动作/绷踢.mp4',
 '正脚背绷踢讲究脚尖充分绷直和膝踝鞭打传导，适合发球先手压迫和网前平抽进攻。',
 '[{"Headline":"一、送髋引腿蓄力","Summary":"上步同时略微送髋拉长股四头肌，为小腿前摆积蓄弹性势能。"},{"Headline":"二、脚尖绷直瞬间击球","Summary":"正脚背前段击打毽托底部偏后位置，球速平快且带下坠感。"}]',
 '{"MindMapSummary":[{"Title":"正脚背绷踢进攻","Topic":[{"Title":"发力链条","Topic":[{"Title":"送髋蓄力","Topic":[]},{"Title":"膝关节鞭打","Topic":[]}]},{"Title":"击球细节","Topic":[{"Title":"脚尖充分绷直","Topic":[]},{"Title":"抖腕控落点","Topic":[]}]}]}]}',
 '{"Keywords":["绷踢","正脚背","鞭打发力","送髋","平抽进攻","爆发力","发球抢攻"]}',
 '<p>绷踢最高单次评分达到 92 分，继续保持正脚背发球落点精准度训练。</p>',
 '已完成', '正脚背绷踢爆发力与发球要点', 0, DATE_SUB(NOW(), INTERVAL 7 DAY)),

(4, 'demo_note_keti_004', '/videos/基本技术/大腿磕踢卸力与二传.mp4',
 '磕踢以大腿前中段触球，重点在于主动收腹提髋与接触瞬间的微卸力缓冲，是网毽一传转二传的桥梁。',
 '[{"Headline":"一、核心收紧提膝","Summary":"保持上身挺拔不后坐，大腿快速抬平迎接来球。"},{"Headline":"二、缓冲调高落点","Summary":"接触毽托时微卸力，将球送到网口上方 2 米最佳起攻区。"}]',
 '{"MindMapSummary":[{"Title":"大腿磕踢二传技术","Topic":[{"Title":"核心控制","Topic":[{"Title":"收腹提髋","Topic":[]},{"Title":"避免后仰","Topic":[]}]},{"Title":"落点调球","Topic":[{"Title":"卸力缓冲","Topic":[]},{"Title":"网口精准喂球","Topic":[]}]}]}]}',
 '{"Keywords":["磕踢","大腿触球","卸力缓冲","二传组织","核心收紧","抬膝高度"]}',
 '<p>配合二传练习时注意控制抬膝高度，不要用膝盖尖硬顶。</p>',
 '已完成', '大腿磕踢缓冲与网前二传课堂总结', 0, DATE_SUB(NOW(), INTERVAL 11 DAY))
ON DUPLICATE KEY UPDATE
  `title` = VALUES(`title`), `auto_chapters` = VALUES(`auto_chapters`),
  `summarization` = VALUES(`summarization`), `meeting_assistance` = VALUES(`meeting_assistance`),
  `personal_note` = VALUES(`personal_note`), `task_status` = '已完成', `deleted` = 0;

-- ============================================================================
-- 6. 动作分析数据 & 练习记录（motion_analysis_data / ai_analysis_results / practice_records）
-- ============================================================================

INSERT INTO `motion_analysis_data` (`id`, `task_id`, `student_id`, `analysis_data`, `created_at`) VALUES
(1, 'motion_s1_panti_01', 1, '{
  "motionName": "盘踢",
  "taskId": "motion_s1_panti_01",
  "result": {"stabilityScore": 92, "proficiencyScore": 90, "fluencyScore": 89, "overallScore": 91},
  "gvhResult": {
    "action_count": 3,
    "threshold": 0.18,
    "actions": [
      {"action_id": 1, "start_frame": 2, "end_frame": 11, "peak_frame": 6, "side": "right"},
      {"action_id": 2, "start_frame": 14, "end_frame": 23, "peak_frame": 18, "side": "left"},
      {"action_id": 3, "start_frame": 26, "end_frame": 35, "peak_frame": 30, "side": "right"}
    ],
    "eval_results": [
      {"status": "completed", "pred_peak_frame": 6, "gt_peak_frame": 6, "action_type": "盘踢", "side": "right",
       "metrics": {"hip_angle_error": 3.4, "knee_angle_error": 2.8, "ankle_angle_error": 2.1, "foot_height_error": 0.03},
       "feedback": {"综合评分": 92, "action_type": "盘踢", "side": "right", "feedback_detail": {"髋关节": {"评分": 91}, "膝关节": {"评分": 93}, "踝关节": {"评分": 95}, "抬脚高度": {"评分": 89}}}},
      {"status": "completed", "pred_peak_frame": 18, "gt_peak_frame": 19, "action_type": "盘踢", "side": "left",
       "metrics": {"hip_angle_error": 5.1, "knee_angle_error": 4.2, "ankle_angle_error": 3.8, "foot_height_error": 0.05},
       "feedback": {"综合评分": 88, "action_type": "盘踢", "side": "left", "feedback_detail": {"髋关节": {"评分": 86}, "膝关节": {"评分": 89}, "踝关节": {"评分": 90}, "抬脚高度": {"评分": 87}}}},
      {"status": "completed", "pred_peak_frame": 30, "gt_peak_frame": 30, "action_type": "盘踢", "side": "right",
       "metrics": {"hip_angle_error": 3.0, "knee_angle_error": 2.6, "ankle_angle_error": 2.4, "foot_height_error": 0.02},
       "feedback": {"综合评分": 93, "action_type": "盘踢", "side": "right", "feedback_detail": {"髋关节": {"评分": 92}, "膝关节": {"评分": 94}, "踝关节": {"评分": 94}, "抬脚高度": {"评分": 92}}}}
    ],
    "elevation_records": [
      {"frame":0,"left":0.02,"right":0.03,"max":0.03,"is_raised":false},
      {"frame":2,"left":0.03,"right":0.14,"max":0.14,"is_raised":false},
      {"frame":4,"left":0.02,"right":0.34,"max":0.34,"is_raised":true},
      {"frame":6,"left":0.02,"right":0.52,"max":0.52,"is_raised":true},
      {"frame":8,"left":0.03,"right":0.38,"max":0.38,"is_raised":true},
      {"frame":10,"left":0.04,"right":0.16,"max":0.16,"is_raised":false},
      {"frame":12,"left":0.06,"right":0.04,"max":0.06,"is_raised":false},
      {"frame":14,"left":0.16,"right":0.03,"max":0.16,"is_raised":false},
      {"frame":16,"left":0.35,"right":0.02,"max":0.35,"is_raised":true},
      {"frame":18,"left":0.49,"right":0.02,"max":0.49,"is_raised":true},
      {"frame":20,"left":0.33,"right":0.03,"max":0.33,"is_raised":true},
      {"frame":22,"left":0.14,"right":0.04,"max":0.14,"is_raised":false},
      {"frame":24,"left":0.04,"right":0.05,"max":0.05,"is_raised":false},
      {"frame":26,"left":0.03,"right":0.18,"max":0.18,"is_raised":true},
      {"frame":28,"left":0.02,"right":0.39,"max":0.39,"is_raised":true},
      {"frame":30,"left":0.02,"right":0.54,"max":0.54,"is_raised":true},
      {"frame":32,"left":0.03,"right":0.36,"max":0.36,"is_raised":true},
      {"frame":34,"left":0.04,"right":0.15,"max":0.15,"is_raised":false},
      {"frame":36,"left":0.03,"right":0.04,"max":0.04,"is_raised":false}
    ]
  }
}', DATE_SUB(NOW(), INTERVAL 1 DAY)),

(2, 'motion_s1_bengti_02', 1, '{
  "motionName": "绷踢",
  "taskId": "motion_s1_bengti_02",
  "result": {"stabilityScore": 87, "proficiencyScore": 89, "fluencyScore": 88, "overallScore": 88},
  "gvhResult": {
    "action_count": 2,
    "threshold": 0.18,
    "actions": [
      {"action_id": 1, "start_frame": 3, "end_frame": 12, "peak_frame": 8, "side": "right"},
      {"action_id": 2, "start_frame": 16, "end_frame": 25, "peak_frame": 21, "side": "right"}
    ],
    "eval_results": [
      {"status": "completed", "pred_peak_frame": 8, "gt_peak_frame": 8, "action_type": "绷踢", "side": "right",
       "metrics": {"hip_angle_error": 4.5, "knee_angle_error": 3.1, "ankle_angle_error": 3.5, "foot_height_error": 0.04},
       "feedback": {"综合评分": 87, "action_type": "绷踢", "side": "right", "feedback_detail": {"髋关节": {"评分": 86}, "膝关节": {"评分": 90}, "踝关节": {"评分": 88}, "抬脚高度": {"评分": 84}}}},
      {"status": "completed", "pred_peak_frame": 21, "gt_peak_frame": 21, "action_type": "绷踢", "side": "right",
       "metrics": {"hip_angle_error": 3.8, "knee_angle_error": 2.9, "ankle_angle_error": 3.0, "foot_height_error": 0.03},
       "feedback": {"综合评分": 90, "action_type": "绷踢", "side": "right", "feedback_detail": {"髋关节": {"评分": 89}, "膝关节": {"评分": 92}, "踝关节": {"评分": 91}, "抬脚高度": {"评分": 88}}}}
    ],
    "elevation_records": [
      {"frame":0,"left":0.02,"right":0.02,"max":0.02,"is_raised":false},
      {"frame":4,"left":0.02,"right":0.22,"max":0.22,"is_raised":true},
      {"frame":8,"left":0.03,"right":0.56,"max":0.56,"is_raised":true},
      {"frame":12,"left":0.03,"right":0.14,"max":0.14,"is_raised":false},
      {"frame":16,"left":0.02,"right":0.20,"max":0.20,"is_raised":true},
      {"frame":21,"left":0.02,"right":0.58,"max":0.58,"is_raised":true},
      {"frame":25,"left":0.03,"right":0.12,"max":0.12,"is_raised":false}
    ]
  }
}', DATE_SUB(NOW(), INTERVAL 3 DAY)),

(3, 'motion_s1_guaiti_03', 1, '{
  "motionName": "拐踢",
  "taskId": "motion_s1_guaiti_03",
  "result": {"stabilityScore": 74, "proficiencyScore": 72, "fluencyScore": 76, "overallScore": 74},
  "gvhResult": {
    "action_count": 2,
    "threshold": 0.18,
    "actions": [
      {"action_id": 1, "start_frame": 2, "end_frame": 11, "peak_frame": 7, "side": "right"},
      {"action_id": 2, "start_frame": 15, "end_frame": 24, "peak_frame": 20, "side": "left"}
    ],
    "eval_results": [
      {"status": "completed", "pred_peak_frame": 7, "gt_peak_frame": 6, "action_type": "拐踢", "side": "right",
       "metrics": {"hip_angle_error": 8.2, "knee_angle_error": 6.8, "ankle_angle_error": 7.5, "foot_height_error": 0.08},
       "feedback": {"综合评分": 76, "action_type": "拐踢", "side": "right", "feedback_detail": {"髋关节": {"评分": 74}, "膝关节": {"评分": 78}, "踝关节": {"评分": 75}, "抬脚高度": {"评分": 77}}}},
      {"status": "completed", "pred_peak_frame": 20, "gt_peak_frame": 19, "action_type": "拐踢", "side": "left",
       "metrics": {"hip_angle_error": 9.4, "knee_angle_error": 7.6, "ankle_angle_error": 8.9, "foot_height_error": 0.09},
       "feedback": {"综合评分": 72, "action_type": "拐踢", "side": "left", "feedback_detail": {"髋关节": {"评分": 70}, "膝关节": {"评分": 74}, "踝关节": {"评分": 71}, "抬脚高度": {"评分": 73}}}}
    ],
    "elevation_records": [
      {"frame":0,"left":0.02,"right":0.03,"max":0.03,"is_raised":false},
      {"frame":4,"left":0.03,"right":0.24,"max":0.24,"is_raised":true},
      {"frame":7,"left":0.02,"right":0.43,"max":0.43,"is_raised":true},
      {"frame":11,"left":0.04,"right":0.12,"max":0.12,"is_raised":false},
      {"frame":16,"left":0.22,"right":0.03,"max":0.22,"is_raised":true},
      {"frame":20,"left":0.40,"right":0.02,"max":0.40,"is_raised":true},
      {"frame":24,"left":0.11,"right":0.03,"max":0.11,"is_raised":false}
    ]
  }
}', DATE_SUB(NOW(), INTERVAL 6 DAY))
ON DUPLICATE KEY UPDATE `analysis_data` = VALUES(`analysis_data`);

INSERT INTO `ai_analysis_results`
(`id`, `task_id`, `student_id`, `analysis_data`, `stability_score`, `proficiency_score`, `fluency_score`, `overall_score`, `feedback`, `created_at`)
VALUES
(1, 'motion_s1_panti_01', 1, '{"action":"盘踢","hip":91,"knee":93,"ankle":95,"height":89}', 92, 90, 89, 91, '右侧盘踢动作稳定标准，左侧支撑期抬脚高度可再提高 3-5cm。', DATE_SUB(NOW(), INTERVAL 1 DAY)),
(2, 'motion_s1_bengti_02', 1, '{"action":"绷踢","hip":88,"knee":91,"ankle":90,"height":86}', 87, 89, 88, 88, '正脚背击球爆发力良好，注意落地缓冲与快速回位。', DATE_SUB(NOW(), INTERVAL 3 DAY)),
(3, 'motion_s1_guaiti_03', 1, '{"action":"拐踢","hip":72,"knee":76,"ankle":73,"height":75}', 74, 72, 76, 74, '侧身让位略慢导致髋内旋受限，建议加强小腿外摆专项训练。', DATE_SUB(NOW(), INTERVAL 6 DAY))
ON DUPLICATE KEY UPDATE `overall_score` = VALUES(`overall_score`), `feedback` = VALUES(`feedback`);

INSERT INTO `practice_records` (`id`, `student_id`, `action_type`, `video_url`, `result_data`, `created_at`) VALUES
(1, 1,   '盘踢', '/videos/单人专项动作/盘踢.mp4', '{"score":91,"hip_score":91,"knee_score":93,"ankle_score":95,"foot_height_score":89}', DATE_SUB(NOW(), INTERVAL 1 DAY)),
(2, 1,   '绷踢', '/videos/单人专项动作/绷踢.mp4', '{"score":88,"hip_score":88,"knee_score":91,"ankle_score":90,"foot_height_score":86}', DATE_SUB(NOW(), INTERVAL 3 DAY)),
(3, 1,   '拐踢', '/videos/单人专项动作/拐踢.mp4', '{"score":74,"hip_score":72,"knee_score":76,"ankle_score":73,"foot_height_score":75}', DATE_SUB(NOW(), INTERVAL 5 DAY)),
(4, 101, '盘踢', '/videos/单人专项动作/盘踢.mp4', '{"score":93}', DATE_SUB(NOW(), INTERVAL 1 DAY)),
(5, 102, '拐踢', '/videos/单人专项动作/拐踢.mp4', '{"score":65}', DATE_SUB(NOW(), INTERVAL 2 DAY)),
(6, 103, '磕踢', '/videos/基本技术/大腿磕踢卸力与二传.mp4', '{"score":86}', DATE_SUB(NOW(), INTERVAL 2 DAY)),
(7, 104, '绷踢', '/videos/单人专项动作/绷踢.mp4', '{"score":62}', DATE_SUB(NOW(), INTERVAL 3 DAY))
ON DUPLICATE KEY UPDATE `result_data` = VALUES(`result_data`);

-- ============================================================================
-- 7. 学生体质体测数据（同时写入 Java `student_physique` 与 Go `student_physiques`）
-- ============================================================================

INSERT INTO `student_physique`
(`student_id`, `weight`, `bmi`, `fat_percentage`, `skeletal_muscle_mass`, `visceral_fat_level`, `limb_skeletal_muscle_index`, `estimated_waist_hip_ratio`,
 `body_type`, `body_shape`, `basal_metabolism_rate`, `moisture_rate`, `bone_salt_amount`, `protein_percentage`, `lean_body_mass`, `body_age`, `heart_rate`,
 `segment_moisture`, `segment_protein`, `segment_fat_mass`, `segment_bone_salt`, `segment_fat_total`,
 `segment_fat_right_upper`, `segment_fat_left_upper`, `segment_fat_trunk`, `segment_fat_right_lower`, `segment_fat_left_lower`,
 `segment_skeletal_muscle_total`, `segment_skeletal_right_upper`, `segment_skeletal_left_upper`, `segment_skeletal_trunk`, `segment_skeletal_right_lower`, `segment_skeletal_left_lower`)
VALUES
(1,   64.80, 21.4, 14.8, 32.6, 5.0, 8.2, 0.81, '标准型',     '运动型', 1685, 61.5, 3.15, 18.6, 55.2, 18, 66, 39.85, 12.05, 9.59, 3.15, 9.6,  0.6, 0.6, 4.9, 1.8, 1.7, 32.6, 3.1, 3.0, 14.5, 6.1, 5.9),
(101, 52.40, 19.8, 19.2, 24.8, 4.0, 6.8, 0.76, '标准型',     '匀称型', 1360, 58.2, 2.55, 17.4, 42.3, 17, 68, 30.50, 9.12,  10.06, 2.55, 10.1, 0.7, 0.7, 4.8, 2.0, 1.9, 24.8, 2.1, 2.0, 11.4, 4.7, 4.6),
(102, 71.20, 23.6, 20.5, 33.1, 7.5, 8.0, 0.86, '偏胖型',     '匀称型', 1710, 56.8, 3.25, 17.1, 56.6, 21, 74, 40.44, 12.18, 14.60, 3.25, 14.6, 0.9, 0.9, 7.8, 2.5, 2.5, 33.1, 3.1, 3.0, 14.8, 6.1, 6.1),
(103, 50.60, 19.2, 18.0, 24.2, 3.5, 6.7, 0.74, '偏瘦肌肉型', '运动型', 1340, 59.4, 2.48, 17.9, 41.5, 17, 65, 30.05, 9.06,  9.11, 2.48, 9.1,  0.6, 0.6, 4.3, 1.8, 1.8, 24.2, 2.1, 2.0, 11.1, 4.5, 4.5),
(104, 59.50, 19.6, 13.4, 29.5, 4.0, 7.6, 0.79, '偏瘦型',     '匀称型', 1580, 62.1, 2.90, 18.2, 51.5, 18, 70, 36.95, 10.83, 7.97, 2.90, 8.0,  0.5, 0.5, 4.0, 1.5, 1.5, 29.5, 2.7, 2.6, 13.3, 5.5, 5.4),
(105, 54.00, 20.4, 20.1, 25.1, 4.5, 6.9, 0.77, '标准型',     '匀称型', 1390, 57.6, 2.60, 17.2, 43.1, 18, 69, 31.10, 9.29,  10.85, 2.60, 10.9, 0.7, 0.7, 5.3, 2.1, 2.1, 25.1, 2.2, 2.1, 11.5, 4.7, 4.6),
(106, 68.50, 22.4, 15.2, 35.2, 5.5, 8.6, 0.82, '强壮型',     '运动型', 1760, 61.0, 3.35, 19.0, 58.1, 18, 63, 41.78, 13.02, 10.41, 3.35, 10.4, 0.6, 0.6, 5.4, 1.9, 1.9, 35.2, 3.4, 3.3, 15.6, 6.5, 6.4),
(107, 53.20, 20.0, 19.5, 24.6, 4.0, 6.8, 0.75, '标准型',     '匀称型', 1375, 58.0, 2.52, 17.5, 42.8, 18, 67, 30.86, 9.31,  10.37, 2.52, 10.4, 0.7, 0.7, 5.0, 2.0, 2.0, 24.6, 2.1, 2.1, 11.3, 4.6, 4.5),
(108, 66.00, 22.0, 17.4, 31.4, 6.0, 7.9, 0.83, '标准型',     '匀称型', 1645, 59.2, 3.08, 17.8, 54.5, 19, 72, 39.07, 11.75, 11.48, 3.08, 11.5, 0.7, 0.7, 6.1, 2.0, 2.0, 31.4, 2.9, 2.9, 14.1, 5.8, 5.7),
(109, 51.80, 19.5, 18.8, 24.5, 3.8, 6.8, 0.75, '标准型',     '运动型', 1355, 58.6, 2.50, 17.6, 42.1, 17, 66, 30.35, 9.12,  9.74, 2.50, 9.7,  0.6, 0.6, 4.7, 1.9, 1.9, 24.5, 2.1, 2.0, 11.3, 4.6, 4.5),
(110, 65.40, 21.7, 15.6, 32.8, 5.0, 8.2, 0.81, '标准型',     '运动型', 1690, 60.8, 3.18, 18.5, 55.2, 18, 65, 39.76, 12.10, 10.20, 3.18, 10.2, 0.6, 0.6, 5.2, 1.9, 1.9, 32.8, 3.1, 3.0, 14.6, 6.1, 6.0),
(111, 52.90, 19.9, 19.0, 24.9, 4.0, 6.9, 0.76, '标准型',     '匀称型', 1370, 58.4, 2.54, 17.5, 42.8, 18, 68, 30.89, 9.26,  10.05, 2.54, 10.1, 0.7, 0.7, 4.8, 2.0, 1.9, 24.9, 2.1, 2.1, 11.4, 4.7, 4.6)
ON DUPLICATE KEY UPDATE
  `weight` = VALUES(`weight`), `bmi` = VALUES(`bmi`), `fat_percentage` = VALUES(`fat_percentage`),
  `skeletal_muscle_mass` = VALUES(`skeletal_muscle_mass`), `body_type` = VALUES(`body_type`), `body_shape` = VALUES(`body_shape`);

INSERT INTO `student_physiques`
(`student_id`, `weight`, `bmi`, `fat_percentage`, `skeletal_muscle_mass`, `visceral_fat_level`, `limb_skeletal_muscle_index`, `est_waist_hip_ratio`,
 `body_type`, `body_shape`, `basal_metabolism_rate`, `moisture_rate`, `bone_salt_amount`, `protein_percentage`, `lean_body_mass`, `body_age`, `heart_rate`,
 `segment_moisture`, `segment_protein`, `segment_fat_mass`, `segment_bone_salt`, `segment_fat_total`,
 `segment_fat_right_upper`, `segment_fat_left_upper`, `segment_fat_trunk`, `segment_fat_right_lower`, `segment_fat_left_lower`,
 `segment_skeletal_muscle_total`, `segment_skeletal_right_upper`, `segment_skeletal_left_upper`, `segment_skeletal_trunk`, `segment_skeletal_right_lower`, `segment_skeletal_left_lower`)
SELECT
  `student_id`, `weight`, `bmi`, `fat_percentage`, `skeletal_muscle_mass`, `visceral_fat_level`, `limb_skeletal_muscle_index`, `estimated_waist_hip_ratio`,
  `body_type`, `body_shape`, `basal_metabolism_rate`, `moisture_rate`, `bone_salt_amount`, `protein_percentage`, `lean_body_mass`, `body_age`, `heart_rate`,
  `segment_moisture`, `segment_protein`, `segment_fat_mass`, `segment_bone_salt`, `segment_fat_total`,
  `segment_fat_right_upper`, `segment_fat_left_upper`, `segment_fat_trunk`, `segment_fat_right_lower`, `segment_fat_left_lower`,
  `segment_skeletal_muscle_total`, `segment_skeletal_right_upper`, `segment_skeletal_left_upper`, `segment_skeletal_trunk`, `segment_skeletal_right_lower`, `segment_skeletal_left_lower`
FROM `student_physique`
ON DUPLICATE KEY UPDATE
  `weight` = VALUES(`weight`), `bmi` = VALUES(`bmi`), `fat_percentage` = VALUES(`fat_percentage`),
  `skeletal_muscle_mass` = VALUES(`skeletal_muscle_mass`), `body_type` = VALUES(`body_type`);

-- ============================================================================
-- 8. 六维技能、动作评分、打卡记录、学习时长、作业成绩（双端共享）
-- ============================================================================

INSERT INTO `shuttlecock_skills` (`student_id`, `skill_type`, `skill_name`, `level`, `personal_score`, `class_avg_score`, `learned_date`) VALUES
-- student01（林逸飞）：盘踢/绷踢强，拐踢偏弱（触发 AI 课堂智能推荐拐踢）
(1, '盘踢', '盘踢', 5, 92.0, 81.5, DATE_SUB(CURDATE(), INTERVAL 1 DAY)),
(1, '跳踢', '跳踢', 4, 83.0, 74.2, DATE_SUB(CURDATE(), INTERVAL 3 DAY)),
(1, '踏踢', '踏踢', 4, 85.0, 76.8, DATE_SUB(CURDATE(), INTERVAL 4 DAY)),
(1, '磕踢', '磕踢', 4, 88.0, 79.4, DATE_SUB(CURDATE(), INTERVAL 2 DAY)),
(1, '拐踢', '拐踢', 3, 74.0, 72.0, DATE_SUB(CURDATE(), INTERVAL 5 DAY)),
(1, '绷踢', '绷踢', 5, 89.0, 78.6, DATE_SUB(CURDATE(), INTERVAL 2 DAY)),
-- 101 陈思雨（全能优等）
(101, '盘踢', '盘踢', 5, 94.0, 81.5, DATE_SUB(CURDATE(), INTERVAL 1 DAY)),
(101, '跳踢', '跳踢', 4, 86.0, 74.2, DATE_SUB(CURDATE(), INTERVAL 2 DAY)),
(101, '踏踢', '踏踢', 5, 88.0, 76.8, DATE_SUB(CURDATE(), INTERVAL 2 DAY)),
(101, '磕踢', '磕踢', 5, 91.0, 79.4, DATE_SUB(CURDATE(), INTERVAL 1 DAY)),
(101, '拐踢', '拐踢', 4, 84.0, 72.0, DATE_SUB(CURDATE(), INTERVAL 3 DAY)),
(101, '绷踢', '绷踢', 4, 87.0, 78.6, DATE_SUB(CURDATE(), INTERVAL 2 DAY)),
-- 102 王浩然（需重点关注：拐踢/跳踢/踏踢 < 70）
(102, '盘踢', '盘踢', 3, 75.0, 81.5, DATE_SUB(CURDATE(), INTERVAL 4 DAY)),
(102, '跳踢', '跳踢', 2, 62.0, 74.2, DATE_SUB(CURDATE(), INTERVAL 6 DAY)),
(102, '踏踢', '踏踢', 2, 66.0, 76.8, DATE_SUB(CURDATE(), INTERVAL 5 DAY)),
(102, '磕踢', '磕踢', 3, 73.0, 79.4, DATE_SUB(CURDATE(), INTERVAL 3 DAY)),
(102, '拐踢', '拐踢', 2, 61.0, 72.0, DATE_SUB(CURDATE(), INTERVAL 7 DAY)),
(102, '绷踢', '绷踢', 3, 72.0, 78.6, DATE_SUB(CURDATE(), INTERVAL 4 DAY)),
-- 103 周语桐
(103, '盘踢', '盘踢', 4, 86.0, 81.5, DATE_SUB(CURDATE(), INTERVAL 1 DAY)),
(103, '跳踢', '跳踢', 4, 79.0, 74.2, DATE_SUB(CURDATE(), INTERVAL 3 DAY)),
(103, '踏踢', '踏踢', 4, 82.0, 76.8, DATE_SUB(CURDATE(), INTERVAL 2 DAY)),
(103, '磕踢', '磕踢', 5, 89.0, 79.4, DATE_SUB(CURDATE(), INTERVAL 1 DAY)),
(103, '拐踢', '拐踢', 3, 76.0, 72.0, DATE_SUB(CURDATE(), INTERVAL 4 DAY)),
(103, '绷踢', '绷踢', 4, 81.0, 78.6, DATE_SUB(CURDATE(), INTERVAL 2 DAY)),
-- 104 赵明轩（需重点关注：3 项 < 70）
(104, '盘踢', '盘踢', 3, 72.0, 81.5, DATE_SUB(CURDATE(), INTERVAL 5 DAY)),
(104, '跳踢', '跳踢', 2, 58.0, 74.2, DATE_SUB(CURDATE(), INTERVAL 8 DAY)),
(104, '踏踢', '踏踢', 2, 64.0, 76.8, DATE_SUB(CURDATE(), INTERVAL 6 DAY)),
(104, '磕踢', '磕踢', 3, 70.0, 79.4, DATE_SUB(CURDATE(), INTERVAL 4 DAY)),
(104, '拐踢', '拐踢', 2, 59.0, 72.0, DATE_SUB(CURDATE(), INTERVAL 9 DAY)),
(104, '绷踢', '绷踢', 3, 68.0, 78.6, DATE_SUB(CURDATE(), INTERVAL 5 DAY)),
-- 105 孙若溪
(105, '盘踢', '盘踢', 4, 84.0, 81.5, DATE_SUB(CURDATE(), INTERVAL 2 DAY)),
(105, '跳踢', '跳踢', 3, 75.0, 74.2, DATE_SUB(CURDATE(), INTERVAL 3 DAY)),
(105, '踏踢', '踏踢', 4, 79.0, 76.8, DATE_SUB(CURDATE(), INTERVAL 3 DAY)),
(105, '磕踢', '磕踢', 4, 83.0, 79.4, DATE_SUB(CURDATE(), INTERVAL 2 DAY)),
(105, '拐踢', '拐踢', 3, 71.0, 72.0, DATE_SUB(CURDATE(), INTERVAL 5 DAY)),
(105, '绷踢', '绷踢', 4, 80.0, 78.6, DATE_SUB(CURDATE(), INTERVAL 2 DAY)),
-- 106 吴俊杰（力量强项）
(106, '盘踢', '盘踢', 4, 85.0, 81.5, DATE_SUB(CURDATE(), INTERVAL 1 DAY)),
(106, '跳踢', '跳踢', 5, 88.0, 74.2, DATE_SUB(CURDATE(), INTERVAL 2 DAY)),
(106, '踏踢', '踏踢', 5, 86.0, 76.8, DATE_SUB(CURDATE(), INTERVAL 2 DAY)),
(106, '磕踢', '磕踢', 4, 80.0, 79.4, DATE_SUB(CURDATE(), INTERVAL 3 DAY)),
(106, '拐踢', '拐踢', 4, 78.0, 72.0, DATE_SUB(CURDATE(), INTERVAL 4 DAY)),
(106, '绷踢', '绷踢', 5, 92.0, 78.6, DATE_SUB(CURDATE(), INTERVAL 1 DAY)),
-- 107 郑嘉宁
(107, '盘踢', '盘踢', 4, 82.0, 81.5, DATE_SUB(CURDATE(), INTERVAL 2 DAY)),
(107, '跳踢', '跳踢', 3, 74.0, 74.2, DATE_SUB(CURDATE(), INTERVAL 4 DAY)),
(107, '踏踢', '踏踢', 3, 76.0, 76.8, DATE_SUB(CURDATE(), INTERVAL 3 DAY)),
(107, '磕踢', '磕踢', 4, 81.0, 79.4, DATE_SUB(CURDATE(), INTERVAL 2 DAY)),
(107, '拐踢', '拐踢', 3, 73.0, 72.0, DATE_SUB(CURDATE(), INTERVAL 5 DAY)),
(107, '绷踢', '绷踢', 4, 78.0, 78.6, DATE_SUB(CURDATE(), INTERVAL 3 DAY)),
-- 108 刘子豪（需重点关注：拐踢/跳踢 < 70）
(108, '盘踢', '盘踢', 3, 74.0, 81.5, DATE_SUB(CURDATE(), INTERVAL 3 DAY)),
(108, '跳踢', '跳踢', 2, 65.0, 74.2, DATE_SUB(CURDATE(), INTERVAL 5 DAY)),
(108, '踏踢', '踏踢', 3, 71.0, 76.8, DATE_SUB(CURDATE(), INTERVAL 4 DAY)),
(108, '磕踢', '磕踢', 3, 73.0, 79.4, DATE_SUB(CURDATE(), INTERVAL 3 DAY)),
(108, '拐踢', '拐踢', 2, 64.0, 72.0, DATE_SUB(CURDATE(), INTERVAL 6 DAY)),
(108, '绷踢', '绷踢', 3, 75.0, 78.6, DATE_SUB(CURDATE(), INTERVAL 3 DAY)),
-- Class 2 学生（109..111）
(109, '盘踢', '盘踢', 5, 89.0, 86.0, DATE_SUB(CURDATE(), INTERVAL 1 DAY)),
(109, '跳踢', '跳踢', 4, 82.0, 80.0, DATE_SUB(CURDATE(), INTERVAL 2 DAY)),
(109, '踏踢', '踏踢', 4, 84.0, 82.0, DATE_SUB(CURDATE(), INTERVAL 2 DAY)),
(109, '磕踢', '磕踢', 4, 86.0, 84.0, DATE_SUB(CURDATE(), INTERVAL 1 DAY)),
(109, '拐踢', '拐踢', 4, 80.0, 78.0, DATE_SUB(CURDATE(), INTERVAL 3 DAY)),
(109, '绷踢', '绷踢', 4, 85.0, 83.0, DATE_SUB(CURDATE(), INTERVAL 2 DAY)),
(110, '盘踢', '盘踢', 4, 85.0, 86.0, DATE_SUB(CURDATE(), INTERVAL 1 DAY)),
(110, '跳踢', '跳踢', 4, 81.0, 80.0, DATE_SUB(CURDATE(), INTERVAL 2 DAY)),
(110, '踏踢', '踏踢', 4, 83.0, 82.0, DATE_SUB(CURDATE(), INTERVAL 2 DAY)),
(110, '磕踢', '磕踢', 4, 84.0, 84.0, DATE_SUB(CURDATE(), INTERVAL 2 DAY)),
(110, '拐踢', '拐踢', 3, 77.0, 78.0, DATE_SUB(CURDATE(), INTERVAL 3 DAY)),
(110, '绷踢', '绷踢', 4, 86.0, 83.0, DATE_SUB(CURDATE(), INTERVAL 1 DAY)),
(111, '盘踢', '盘踢', 4, 84.0, 86.0, DATE_SUB(CURDATE(), INTERVAL 2 DAY)),
(111, '跳踢', '跳踢', 3, 77.0, 80.0, DATE_SUB(CURDATE(), INTERVAL 3 DAY)),
(111, '踏踢', '踏踢', 4, 79.0, 82.0, DATE_SUB(CURDATE(), INTERVAL 3 DAY)),
(111, '磕踢', '磕踢', 4, 82.0, 84.0, DATE_SUB(CURDATE(), INTERVAL 2 DAY)),
(111, '拐踢', '拐踢', 3, 76.0, 78.0, DATE_SUB(CURDATE(), INTERVAL 4 DAY)),
(111, '绷踢', '绷踢', 4, 79.0, 83.0, DATE_SUB(CURDATE(), INTERVAL 2 DAY))
ON DUPLICATE KEY UPDATE
  `personal_score` = VALUES(`personal_score`), `class_avg_score` = VALUES(`class_avg_score`), `level` = VALUES(`level`);

INSERT INTO `action_scores` (`student_id`, `action_type`, `score`, `current_score`, `history_avg_score`, `recent_scores`, `feedback`) VALUES
(1, '盘踢', 92.0, 92.0, 88.5, '[84,87,90,92]', '["足弓平面端平稳定，连续击球轨迹直","支撑腿微屈缓冲自然，建议继续巩固左侧弱势脚"]'),
(1, '绷踢', 89.0, 89.0, 85.2, '[81,84,87,89]', '["脚背绷直发力干脆，球速优势明显","落地瞬间可稍微放低重心加快衔接"]'),
(1, '磕踢', 88.0, 88.0, 84.0, '[80,82,86,88]', '["大腿上提与地面接近水平，二传高度稳定","收腹控制良好，注意减少小腿前摆"]'),
(1, '踏踢', 85.0, 85.0, 81.5, '[78,80,83,85]', '["网前下压时机准确，压迫感强","起跳后落地膝踝注意屈膝卸力"]'),
(1, '跳踢', 83.0, 83.0, 79.0, '[75,78,81,83]', '["滞空击球点高度达标，爆发力持续提升","空中转髋衔接可再紧凑些"]'),
(1, '拐踢', 74.0, 74.0, 71.0, '[68,70,72,74]', '["当前薄弱项：侧身让位略慢导致髋内旋幅度不足","建议每天加练 3 组对墙脚外侧扫踢定线"]'),
(101, '盘踢', 94.0, 94.0, 91.2, '[89,91,92,94]', '["动作标准度全班领先，左右脚均衡"]'),
(101, '磕踢', 91.0, 91.0, 88.0, '[85,87,89,91]', '["二传缓冲极其柔和，落点精准"]'),
(101, '绷踢', 87.0, 87.0, 84.5, '[82,83,86,87]', '["脚背发力节奏流畅，可适度提升爆发力"]'),
(101, '拐踢', 84.0, 84.0, 80.5, '[77,79,82,84]', '["外侧变线角度清晰，步法衔接快"]'),
(102, '盘踢', 75.0, 75.0, 72.0, '[68,70,73,75]', '["基础节拍较稳，后半程体能下降导致变形"]'),
(102, '拐踢', 61.0, 61.0, 60.0, '[58,59,60,61]', '["核心薄弱项：侧向移步偏慢，易用脚尖勾球"]'),
(102, '跳踢', 62.0, 62.0, 61.0, '[59,60,61,62]', '["起跳时机偏早，落地平衡度待加强"]'),
(103, '盘踢', 86.0, 86.0, 83.0, '[80,82,84,86]', '["动作轻盈协调，连踢节奏感好"]'),
(103, '磕踢', 89.0, 89.0, 86.0, '[83,85,87,89]', '["核心控制稳健，适合担任二传手"]'),
(104, '盘踢', 72.0, 72.0, 70.0, '[67,69,71,72]', '["足弓锁紧不够充分，球路偶有外偏"]'),
(104, '拐踢', 59.0, 59.0, 58.0, '[56,57,58,59]', '["需重点辅导：先从原地辅助摆腿练起"]'),
(106, '绷踢', 92.0, 92.0, 89.5, '[87,89,90,92]', '["力量与爆发力出众，网前进攻极具威胁"]'),
(106, '跳踢', 88.0, 88.0, 85.0, '[82,84,86,88]', '["弹跳充分，空中击球动作干脆"]'),
(109, '盘踢', 89.0, 89.0, 86.5, '[84,86,87,89]', '["基础扎实，左右脚衔接自然"]')
ON DUPLICATE KEY UPDATE
  `score` = VALUES(`score`), `current_score` = VALUES(`current_score`),
  `history_avg_score` = VALUES(`history_avg_score`), `recent_scores` = VALUES(`recent_scores`), `feedback` = VALUES(`feedback`);

-- 打卡记录（动态覆盖近 14 天与当月多天，duration 单位：秒）
INSERT INTO `student_checkin` (`student_id`, `checkin_date`, `duration`, `checkin_type`, `score`) VALUES
-- student01 近 14 天高频打卡（含今天）
(1, CURDATE(),                       4200, '专项盘踢', 92.0),
(1, DATE_SUB(CURDATE(), INTERVAL 1 DAY),  3900, '综合跟练', 91.0),
(1, DATE_SUB(CURDATE(), INTERVAL 2 DAY),  3600, '绷踢强化', 89.0),
(1, DATE_SUB(CURDATE(), INTERVAL 3 DAY),  4500, '课堂复盘', 90.0),
(1, DATE_SUB(CURDATE(), INTERVAL 4 DAY),  3000, '拐踢纠偏', 82.0),
(1, DATE_SUB(CURDATE(), INTERVAL 5 DAY),  4800, '对抗训练', 88.5),
(1, DATE_SUB(CURDATE(), INTERVAL 6 DAY),  3300, '磕踢缓冲', 87.0),
(1, DATE_SUB(CURDATE(), INTERVAL 7 DAY),  3600, '基础盘踢', 86.5),
(1, DATE_SUB(CURDATE(), INTERVAL 9 DAY),  4200, '综合体能', 85.0),
(1, DATE_SUB(CURDATE(), INTERVAL 10 DAY), 3600, '专项盘踢', 86.0),
(1, DATE_SUB(CURDATE(), INTERVAL 11 DAY), 3000, '步法训练', 84.5),
(1, DATE_SUB(CURDATE(), INTERVAL 12 DAY), 3900, '课堂复盘', 85.5),
(1, DATE_SUB(CURDATE(), INTERVAL 13 DAY), 3300, '基础盘踢', 84.0),
-- 101 陈思雨（当月全勤标兵）
(101, CURDATE(),                       4500, '专项训练', 94.0),
(101, DATE_SUB(CURDATE(), INTERVAL 1 DAY),  4200, '专项训练', 93.0),
(101, DATE_SUB(CURDATE(), INTERVAL 2 DAY),  3900, '专项训练', 92.5),
(101, DATE_SUB(CURDATE(), INTERVAL 3 DAY),  3600, '专项训练', 91.0),
(101, DATE_SUB(CURDATE(), INTERVAL 4 DAY),  4200, '专项训练', 92.0),
(101, DATE_SUB(CURDATE(), INTERVAL 5 DAY),  3900, '专项训练', 90.5),
(101, DATE_SUB(CURDATE(), INTERVAL 6 DAY),  3600, '专项训练', 91.5),
(101, DATE_SUB(CURDATE(), INTERVAL 7 DAY),  4200, '专项训练', 90.0),
(101, DATE_SUB(CURDATE(), INTERVAL 8 DAY),  3600, '专项训练', 89.5),
(101, DATE_SUB(CURDATE(), INTERVAL 9 DAY),  3900, '专项训练', 90.0),
(101, DATE_SUB(CURDATE(), INTERVAL 10 DAY), 3600, '专项训练', 89.0),
(101, DATE_SUB(CURDATE(), INTERVAL 11 DAY), 4200, '专项训练', 91.0),
(101, DATE_SUB(CURDATE(), INTERVAL 12 DAY), 3600, '专项训练', 88.5),
-- 102..108 Class 1 同学（含今天打卡，确保教师端首页“今日打卡”和学情趋势丰满）
(102, CURDATE(),                       2400, '拐踢补弱', 72.0),
(102, DATE_SUB(CURDATE(), INTERVAL 2 DAY),  2700, '基础练习', 70.0),
(102, DATE_SUB(CURDATE(), INTERVAL 5 DAY),  2400, '基础练习', 69.0),
(102, DATE_SUB(CURDATE(), INTERVAL 8 DAY),  2100, '基础练习', 68.0),
(103, CURDATE(),                       3600, '磕踢二传', 87.5),
(103, DATE_SUB(CURDATE(), INTERVAL 1 DAY),  3300, '盘踢练习', 86.0),
(103, DATE_SUB(CURDATE(), INTERVAL 3 DAY),  3600, '综合练习', 85.0),
(103, DATE_SUB(CURDATE(), INTERVAL 5 DAY),  3000, '盘踢练习', 84.5),
(103, DATE_SUB(CURDATE(), INTERVAL 7 DAY),  3600, '磕踢二传', 85.5),
(103, DATE_SUB(CURDATE(), INTERVAL 9 DAY),  3300, '综合练习', 84.0),
(104, DATE_SUB(CURDATE(), INTERVAL 1 DAY),  2100, '基础练习', 68.0),
(104, DATE_SUB(CURDATE(), INTERVAL 4 DAY),  1800, '基础练习', 66.5),
(104, DATE_SUB(CURDATE(), INTERVAL 8 DAY),  2400, '基础练习', 67.0),
(105, CURDATE(),                       3300, '盘踢练习', 83.0),
(105, DATE_SUB(CURDATE(), INTERVAL 2 DAY),  3000, '磕踢练习', 82.0),
(105, DATE_SUB(CURDATE(), INTERVAL 4 DAY),  3600, '综合练习', 81.5),
(105, DATE_SUB(CURDATE(), INTERVAL 6 DAY),  3000, '盘踢练习', 80.5),
(106, CURDATE(),                       4200, '绷踢爆发', 90.0),
(106, DATE_SUB(CURDATE(), INTERVAL 1 DAY),  3900, '跳踢训练', 88.5),
(106, DATE_SUB(CURDATE(), INTERVAL 3 DAY),  4200, '对抗训练', 89.0),
(106, DATE_SUB(CURDATE(), INTERVAL 5 DAY),  3600, '绷踢爆发', 87.5),
(106, DATE_SUB(CURDATE(), INTERVAL 7 DAY),  3900, '跳踢训练', 86.5),
(107, CURDATE(),                       3000, '综合练习', 81.0),
(107, DATE_SUB(CURDATE(), INTERVAL 2 DAY),  3300, '盘踢练习', 80.0),
(107, DATE_SUB(CURDATE(), INTERVAL 5 DAY),  2700, '磕踢练习', 79.5),
(108, DATE_SUB(CURDATE(), INTERVAL 1 DAY),  2400, '基础练习', 73.0),
(108, DATE_SUB(CURDATE(), INTERVAL 4 DAY),  2700, '步法练习', 71.5),
-- Class 2 同学（109..111）
(109, CURDATE(),                       3900, '战术对抗', 88.0),
(109, DATE_SUB(CURDATE(), INTERVAL 2 DAY),  3600, '盘踢强化', 87.0),
(109, DATE_SUB(CURDATE(), INTERVAL 4 DAY),  3900, '战术对抗', 86.5),
(110, CURDATE(),                       3600, '绷踢专项', 85.0),
(110, DATE_SUB(CURDATE(), INTERVAL 1 DAY),  3300, '综合练习', 84.5),
(111, DATE_SUB(CURDATE(), INTERVAL 1 DAY),  3000, '磕踢二传', 82.0),
(111, DATE_SUB(CURDATE(), INTERVAL 3 DAY),  3300, '盘踢练习', 81.0)
ON DUPLICATE KEY UPDATE `duration` = VALUES(`duration`), `score` = VALUES(`score`);

-- 学生学习记录表（Go `GetLearningStats` 与 Java `student_learning` 共用）
DELETE FROM `student_learning` WHERE `student_id` IN (1,101,102,103,104,105,106,107,108,109,110,111);
INSERT INTO `student_learning` (`student_id`, `learning_hours`, `action_type`, `score`, `checkin_date`, `start_learning_time`)
SELECT `student_id`, ROUND(`duration` / 3600.0, 2), `checkin_type`, `score`, `checkin_date`, CONCAT(`checkin_date`, ' 16:30:00')
FROM `student_checkin`;

-- 作业成绩（覆盖 1 班与 2 班近 14 天，确保分布图与趋势图零空值）
DELETE FROM `homework_scores` WHERE `student_id` IN (1,101,102,103,104,105,106,107,108,109,110,111);
INSERT INTO `homework_scores` (`student_id`, `score`, `homework_date`) VALUES
-- 近 14 天多轮次作业成绩
(1,   86.0, DATE_SUB(CURDATE(), INTERVAL 12 DAY)),
(1,   89.0, DATE_SUB(CURDATE(), INTERVAL 8 DAY)),
(1,   91.5, DATE_SUB(CURDATE(), INTERVAL 4 DAY)),
(1,   93.0, DATE_SUB(CURDATE(), INTERVAL 1 DAY)),
(101, 90.0, DATE_SUB(CURDATE(), INTERVAL 12 DAY)),
(101, 92.5, DATE_SUB(CURDATE(), INTERVAL 8 DAY)),
(101, 94.0, DATE_SUB(CURDATE(), INTERVAL 4 DAY)),
(101, 95.0, DATE_SUB(CURDATE(), INTERVAL 1 DAY)),
(102, 65.0, DATE_SUB(CURDATE(), INTERVAL 12 DAY)),
(102, 68.0, DATE_SUB(CURDATE(), INTERVAL 8 DAY)),
(102, 71.0, DATE_SUB(CURDATE(), INTERVAL 4 DAY)),
(102, 73.5, DATE_SUB(CURDATE(), INTERVAL 1 DAY)),
(103, 82.0, DATE_SUB(CURDATE(), INTERVAL 12 DAY)),
(103, 85.0, DATE_SUB(CURDATE(), INTERVAL 8 DAY)),
(103, 87.5, DATE_SUB(CURDATE(), INTERVAL 4 DAY)),
(103, 89.0, DATE_SUB(CURDATE(), INTERVAL 1 DAY)),
(104, 57.0, DATE_SUB(CURDATE(), INTERVAL 12 DAY)),
(104, 61.0, DATE_SUB(CURDATE(), INTERVAL 8 DAY)),
(104, 64.5, DATE_SUB(CURDATE(), INTERVAL 4 DAY)),
(104, 68.0, DATE_SUB(CURDATE(), INTERVAL 1 DAY)),
(105, 79.0, DATE_SUB(CURDATE(), INTERVAL 12 DAY)),
(105, 81.5, DATE_SUB(CURDATE(), INTERVAL 8 DAY)),
(105, 84.0, DATE_SUB(CURDATE(), INTERVAL 4 DAY)),
(105, 85.5, DATE_SUB(CURDATE(), INTERVAL 1 DAY)),
(106, 88.0, DATE_SUB(CURDATE(), INTERVAL 12 DAY)),
(106, 90.5, DATE_SUB(CURDATE(), INTERVAL 8 DAY)),
(106, 91.0, DATE_SUB(CURDATE(), INTERVAL 4 DAY)),
(106, 92.5, DATE_SUB(CURDATE(), INTERVAL 1 DAY)),
(107, 76.0, DATE_SUB(CURDATE(), INTERVAL 12 DAY)),
(107, 78.5, DATE_SUB(CURDATE(), INTERVAL 8 DAY)),
(107, 81.0, DATE_SUB(CURDATE(), INTERVAL 4 DAY)),
(107, 82.0, DATE_SUB(CURDATE(), INTERVAL 1 DAY)),
(108, 69.0, DATE_SUB(CURDATE(), INTERVAL 12 DAY)),
(108, 72.0, DATE_SUB(CURDATE(), INTERVAL 8 DAY)),
(108, 74.0, DATE_SUB(CURDATE(), INTERVAL 4 DAY)),
(108, 76.5, DATE_SUB(CURDATE(), INTERVAL 1 DAY)),
-- Class 2
(109, 86.0, DATE_SUB(CURDATE(), INTERVAL 10 DAY)),
(109, 89.5, DATE_SUB(CURDATE(), INTERVAL 5 DAY)),
(109, 91.0, DATE_SUB(CURDATE(), INTERVAL 1 DAY)),
(110, 83.0, DATE_SUB(CURDATE(), INTERVAL 10 DAY)),
(110, 85.5, DATE_SUB(CURDATE(), INTERVAL 5 DAY)),
(110, 87.5, DATE_SUB(CURDATE(), INTERVAL 1 DAY)),
(111, 78.0, DATE_SUB(CURDATE(), INTERVAL 10 DAY)),
(111, 80.5, DATE_SUB(CURDATE(), INTERVAL 5 DAY)),
(111, 83.0, DATE_SUB(CURDATE(), INTERVAL 1 DAY));

-- ============================================================================
-- 9. 学生个人运动日程（schedules，对应学生端个人主页日历）
-- ============================================================================

DELETE FROM `schedules` WHERE `student_id` = 1;
INSERT INTO `schedules` (`student_id`, `schedule_date`, `time`, `type`, `content`) VALUES
(1, DATE_SUB(CURDATE(), INTERVAL 2 DAY), '16:30', 'success', '盘踢连续 150 次稳定打卡（已完成）'),
(1, DATE_SUB(CURDATE(), INTERVAL 1 DAY), '17:00', 'success', 'AI 动作评估上传与复盘（91 分）'),
(1, CURDATE(),                           '08:00', 'success', '晨间动态拉伸与髋关节激活 15 分钟'),
(1, CURDATE(),                           '16:30', 'warning', '脚外侧拐踢专项纠偏 3 组 × 40 次'),
(1, CURDATE(),                           '19:30', 'warning', '提交第 4 周盘踢连击作业视频'),
(1, DATE_ADD(CURDATE(), INTERVAL 1 DAY), '16:30', 'warning', '正脚背绷踢发球落点控线练习'),
(1, DATE_ADD(CURDATE(), INTERVAL 2 DAY), '17:00', 'warning', '双人隔网对踢与磕踢二传配合'),
(1, DATE_ADD(CURDATE(), INTERVAL 4 DAY), '16:00', 'warning', '体能核心稳定与下肢爆发力训练');

-- ============================================================================
-- 10. 教师端通知公告、AI 训练计划、动作视频库与推荐
-- ============================================================================

INSERT INTO `teacher_class_notifications` (`id`, `class_id`, `teacher_id`, `title`, `content`, `type`, `created_at`) VALUES
(1, 1, 2, '【重要】第 4 周盘踢连击视频作业截止提醒', '请同学们在明晚 21:00 前完成连续 30 次盘踢正面录像上传，系统将自动进行四关节 AI 初评。', 'urgent', DATE_SUB(NOW(), INTERVAL 3 HOUR)),
(2, 1, 2, '本周五体育馆 A 区阶段性体测安排', '本周五第 3-4 节将开展阶段性体成分与敏捷测试，请穿运动鞋并提前 10 分钟热身。', 'normal', DATE_SUB(NOW(), INTERVAL 1 DAY)),
(3, 1, 2, '拐踢变线纠偏示范视频已上架学习库', '针对上次课普遍存在的侧身慢、髋内旋不足问题，已在视频库补充慢动作拆解，欢迎跟练。', 'normal', DATE_SUB(NOW(), INTERVAL 3 DAY)),
(4, 2, 2, '【重要】提高班周末院队交流赛报名通知', '初一(2)班选拔 6 名主力参加周五下午三人制网毽交流赛，请有意向同学联系班委登记。', 'urgent', DATE_SUB(NOW(), INTERVAL 6 HOUR))
ON DUPLICATE KEY UPDATE `title` = VALUES(`title`), `content` = VALUES(`content`), `type` = VALUES(`type`);

INSERT INTO `ai_training_plans`
(`id`, `student_id`, `class_id`, `lesson_id`, `goal`, `tasks`, `progress`, `review_status`, `reviewer_id`, `reviewed_at`, `review_comment`, `week_start_date`, `week_end_date`, `week_number`, `total_weeks`, `plan_source`, `created_at`)
VALUES
(1, 1, 1, 1, '保持盘踢 90+ 优势，重点攻克脚外侧拐踢变线稳定性，两周内提升至 82 分以上',
 '[{"name":"盘踢连击巩固","spec":"连续60次×3组","duration":15,"day":"周一","content":"左右脚交替盘踢，维持68°出球仰角"},{"name":"拐踢侧身定线","spec":"对墙扫踢40次×4组","duration":25,"day":"周三","content":"提前半步侧身让位，小腿由内向外果断发力"},{"name":"绷踢发球控点","spec":"后场落点30球×3组","duration":20,"day":"周五","content":"脚尖绷直抖腕平抽，提升发球速度"}]',
 78, '批准', 2, DATE_SUB(NOW(), INTERVAL 2 DAY), '方案贴合林逸飞当前短板，拐踢训练量安排合理，批准执行。',
 DATE_FORMAT(DATE_SUB(CURDATE(), INTERVAL WEEKDAY(CURDATE()) DAY), '%Y-%m-%d'),
 DATE_FORMAT(DATE_ADD(DATE_SUB(CURDATE(), INTERVAL WEEKDAY(CURDATE()) DAY), INTERVAL 6 DAY), '%Y-%m-%d'),
 1, 4, 'ai', DATE_SUB(NOW(), INTERVAL 3 DAY)),

(2, 102, 1, 3, '系统补强拐踢、跳踢与踏踢三项弱项，强化单腿落地平衡与髋部灵活度',
 '[{"name":"单腿站立平衡","spec":"左右各60秒×3组","duration":15,"day":"周一","content":"微屈支撑膝保持核心稳定，减少起脚后仰"},{"name":"拐踢分解慢练","spec":"徒手摆腿30次+实球30次","duration":25,"day":"周三","content":"先定动作轨迹再加快击球节奏"},{"name":"基础盘踢打卡","spec":"连续30次×4组","duration":20,"day":"周五","content":"巩固基本球感与节拍"}]',
 42, '待定', NULL, NULL, NULL,
 DATE_FORMAT(DATE_SUB(CURDATE(), INTERVAL WEEKDAY(CURDATE()) DAY), '%Y-%m-%d'),
 DATE_FORMAT(DATE_ADD(DATE_SUB(CURDATE(), INTERVAL WEEKDAY(CURDATE()) DAY), INTERVAL 6 DAY), '%Y-%m-%d'),
 1, 4, 'ai', DATE_SUB(NOW(), INTERVAL 6 HOUR)),

(3, 104, 1, 3, '夯实基础控球动作，优先提升盘踢稳定性与拐踢触球准确率，缩小与班级均分差距',
 '[{"name":"对墙低抛盘踢","spec":"每侧40次×3组","duration":20,"day":"周二","content":"固定足弓平面触球，纠正外偏习惯"},{"name":"拐踢辅助摆腿","spec":"扶栏外摆30次×3组","duration":20,"day":"周四","content":"激活髋内旋肌群并规范出脚路线"}]',
 35, '批准', 2, DATE_SUB(NOW(), INTERVAL 1 DAY), '基础薄弱，先保动作标准度，不求速度。',
 DATE_FORMAT(DATE_SUB(CURDATE(), INTERVAL WEEKDAY(CURDATE()) DAY), '%Y-%m-%d'),
 DATE_FORMAT(DATE_ADD(DATE_SUB(CURDATE(), INTERVAL WEEKDAY(CURDATE()) DAY), INTERVAL 6 DAY), '%Y-%m-%d'),
 1, 4, 'ai', DATE_SUB(NOW(), INTERVAL 2 DAY)),

(4, 101, 1, 1, '高阶综合对抗提速计划：提升网前踏踢与跳踢连贯性，备战校级选拔赛',
 '[{"name":"高速左右盘踢","spec":"65次/分节奏×3组","duration":20,"day":"周一","content":"提升快节奏下控球稳定度"},{"name":"网前跳踢扣杀","spec":"多球喂球25次×3组","duration":25,"day":"周四","content":"强化滞空击球点与变线角度"}]',
 100, '批准', 2, DATE_SUB(NOW(), INTERVAL 4 DAY), '完成度 100%，表现优秀，可直接进入下阶段实战对抗。',
 DATE_FORMAT(DATE_SUB(CURDATE(), INTERVAL WEEKDAY(CURDATE()) DAY), '%Y-%m-%d'),
 DATE_FORMAT(DATE_ADD(DATE_SUB(CURDATE(), INTERVAL WEEKDAY(CURDATE()) DAY), INTERVAL 6 DAY), '%Y-%m-%d'),
 1, 4, 'ai', DATE_SUB(NOW(), INTERVAL 5 DAY)),

(5, 108, 1, 1, '提升支撑腿稳定与跳踢协调性，目标两周内全部六维指标突破 72 分',
 '[{"name":"核心平板支撑","spec":"45秒×4组","duration":12,"day":"周二","content":"加强躯干稳定性"},{"name":"拐踢多球练习","spec":"每侧35次×3组","duration":22,"day":"周五","content":"规范侧向挥摆动作"}]',
 52, '待定', NULL, NULL, NULL,
 DATE_FORMAT(DATE_SUB(CURDATE(), INTERVAL WEEKDAY(CURDATE()) DAY), '%Y-%m-%d'),
 DATE_FORMAT(DATE_ADD(DATE_SUB(CURDATE(), INTERVAL WEEKDAY(CURDATE()) DAY), INTERVAL 6 DAY), '%Y-%m-%d'),
 1, 4, 'ai', DATE_SUB(NOW(), INTERVAL 10 HOUR)),

(6, 109, 2, 5, '三人制网毽攻防协同与发球抢攻专项计划',
 '[{"name":"正脚背强发球","spec":"定点30球×3组","duration":20,"day":"周二","content":"发球压迫对手后场反角"},{"name":"二传网口调球","spec":"配合练习25分钟","duration":25,"day":"周四","content":"稳定喂球弧度与高度"}]',
 85, '批准', 2, DATE_SUB(NOW(), INTERVAL 2 DAY), '执行良好，保持实战强度。',
 DATE_FORMAT(DATE_SUB(CURDATE(), INTERVAL WEEKDAY(CURDATE()) DAY), '%Y-%m-%d'),
 DATE_FORMAT(DATE_ADD(DATE_SUB(CURDATE(), INTERVAL WEEKDAY(CURDATE()) DAY), INTERVAL 6 DAY), '%Y-%m-%d'),
 1, 4, 'ai', DATE_SUB(NOW(), INTERVAL 3 DAY))
ON DUPLICATE KEY UPDATE
  `goal` = VALUES(`goal`), `tasks` = VALUES(`tasks`), `progress` = VALUES(`progress`),
  `review_status` = VALUES(`review_status`), `week_start_date` = VALUES(`week_start_date`), `week_end_date` = VALUES(`week_end_date`);

INSERT INTO `teacher_action_videos` (`id`, `title`, `url`, `duration`, `category`, `description`, `teacher_id`, `class_id`) VALUES
(1, '脚内侧盘踢标准慢动作示范', '/videos/单人专项动作/盘踢.mp4', '03:45', '盘踢', '正侧面双机位拆解支撑膝微屈与内足弓端平锁踝细节。', 2, 1),
(2, '大腿磕踢缓冲二传要点',     '/videos/基本技术/大腿磕踢卸力与二传.mp4', '04:12', '磕踢', '演示高来球卸力缓冲并精准调球至网口。', 2, 1),
(3, '脚外侧拐踢变线纠偏教程',   '/videos/单人专项动作/拐踢.mp4', '05:08', '拐踢', '针对侧身慢、易勾球等常见错误提供 3 组对墙辅助练习。', 2, 1),
(4, '正脚背绷踢发力传导示范',   '/videos/单人专项动作/绷踢.mp4', '04:30', '绷踢', '完整展示送髋、膝鞭打与脚尖绷直的爆发节奏。', 2, 1),
(5, '网前脚踏球扣杀与落地保护', '/videos/基本技术/脚踏球扣杀.mp4', '03:55', '踏踢', '强调起跳击球点选择与落地缓冲保护膝踝。', 2, 1),
(6, '凌空跳踢滞空平衡技巧',     '/videos/基本技术/跳踢滞空.mp4', '04:20', '跳踢', '展示核心收紧、空中转髋与快速回位动作。', 2, 1)
ON DUPLICATE KEY UPDATE `title` = VALUES(`title`), `category` = VALUES(`category`), `description` = VALUES(`description`);

INSERT INTO `teacher_action_video_recommendations` (`id`, `video_id`, `student_id`, `teacher_id`, `comment`) VALUES
(1, 3, 1,   2, '拐踢为当前唯一短板，建议结合本视频每天加练 15 分钟。'),
(2, 3, 102, 2, '重点学习第 1 分钟处的侧身让位步法。'),
(3, 3, 104, 2, '先跟随前两分钟分解动作慢速体会出脚路线。'),
(4, 6, 102, 2, '巩固起跳时机与空中核心控制。'),
(5, 1, 108, 2, '强化支撑腿微屈稳定性。')
ON DUPLICATE KEY UPDATE `comment` = VALUES(`comment`);

-- ============================================================================
-- 11. 教师端作业管理（teacher_homework / submission / feedback）
-- ============================================================================

INSERT INTO `teacher_homework` (`id`, `title`, `requirements`, `demo_video_url`, `deadline`, `class_id`, `teacher_id`, `status`, `created_at`) VALUES
(1, '第 4 周 · 连续盘踢 30 次正面动作打卡', '正面全身入镜，连续完成 30 次脚内侧盘踢，重点考察支撑腿稳定度与出球仰角一致性。', '/videos/单人专项动作/盘踢.mp4', DATE_ADD(NOW(), INTERVAL 2 DAY), 1, 2, 1, DATE_SUB(NOW(), INTERVAL 2 DAY)),
(2, '第 4 周 · 脚外侧拐踢变线专项提交',   '左右侧各完成 15 次脚外侧拐踢，录制侧前方 45° 机位以便 AI 评估髋内旋与扫踢角度。', '/videos/单人专项动作/拐踢.mp4', DATE_ADD(NOW(), INTERVAL 5 DAY), 1, 2, 1, DATE_SUB(NOW(), INTERVAL 1 DAY)),
(3, '第 3 周 · 大腿磕踢卸力二传考核',     '两人一组或对墙完成 20 次磕踢接球缓冲，要求出球弧线高于 1.8 米且落点集中。', '/videos/基本技术/大腿磕踢卸力与二传.mp4', DATE_SUB(NOW(), INTERVAL 2 DAY), 1, 2, 2, DATE_SUB(NOW(), INTERVAL 9 DAY)),
(4, '第 2 周 · 正脚背绷踢发球定点测验',   '发球 10 次记录过网率与后场深区落点准确率。', '/videos/单人专项动作/绷踢.mp4', DATE_SUB(NOW(), INTERVAL 7 DAY), 1, 2, 3, DATE_SUB(NOW(), INTERVAL 14 DAY)),
(5, '提高班 · 三人制攻防衔接演练录像',   '录制 2 分钟三人完整攻防回合，考察一传到位率与主攻补位。', '/videos/战术运用/三人制网毽攻防站位.mp4', DATE_ADD(NOW(), INTERVAL 3 DAY), 2, 2, 1, DATE_SUB(NOW(), INTERVAL 1 DAY))
ON DUPLICATE KEY UPDATE `title` = VALUES(`title`), `deadline` = VALUES(`deadline`), `status` = VALUES(`status`);

INSERT INTO `teacher_homework_submission` (`id`, `homework_id`, `student_id`, `video_url`, `created_at`) VALUES
-- 作业 1（进行中，含今天提交 -> 驱动教师端首页“今日作业”与“待批改作业”）
(1,  1, 1,   '/videos/单人专项动作/盘踢.mp4', NOW()),
(2,  1, 101, '/videos/单人专项动作/盘踢.mp4', NOW()),
(3,  1, 102, '/videos/单人专项动作/盘踢.mp4', NOW()),
(4,  1, 103, '/videos/单人专项动作/盘踢.mp4', DATE_SUB(NOW(), INTERVAL 4 HOUR)),
(5,  1, 105, '/videos/单人专项动作/盘踢.mp4', DATE_SUB(NOW(), INTERVAL 6 HOUR)),
(6,  1, 106, '/videos/单人专项动作/盘踢.mp4', DATE_SUB(NOW(), INTERVAL 1 DAY)),
(7,  1, 107, '/videos/单人专项动作/盘踢.mp4', DATE_SUB(NOW(), INTERVAL 1 DAY)),
-- 作业 2（进行中）
(8,  2, 1,   '/videos/单人专项动作/拐踢.mp4', NOW()),
(9,  2, 101, '/videos/单人专项动作/拐踢.mp4', DATE_SUB(NOW(), INTERVAL 2 HOUR)),
(10, 2, 106, '/videos/单人专项动作/拐踢.mp4', DATE_SUB(NOW(), INTERVAL 5 HOUR)),
-- 作业 3（已批改）
(11, 3, 1,   '/videos/基本技术/大腿磕踢卸力与二传.mp4', DATE_SUB(NOW(), INTERVAL 3 DAY)),
(12, 3, 101, '/videos/基本技术/大腿磕踢卸力与二传.mp4', DATE_SUB(NOW(), INTERVAL 3 DAY)),
(13, 3, 102, '/videos/基本技术/大腿磕踢卸力与二传.mp4', DATE_SUB(NOW(), INTERVAL 4 DAY)),
(14, 3, 103, '/videos/基本技术/大腿磕踢卸力与二传.mp4', DATE_SUB(NOW(), INTERVAL 3 DAY)),
(15, 3, 104, '/videos/基本技术/大腿磕踢卸力与二传.mp4', DATE_SUB(NOW(), INTERVAL 4 DAY)),
(16, 3, 106, '/videos/基本技术/大腿磕踢卸力与二传.mp4', DATE_SUB(NOW(), INTERVAL 3 DAY)),
-- 作业 5（Class 2 进行中）
(17, 5, 109, '/videos/战术运用/三人制网毽攻防站位.mp4', NOW()),
(18, 5, 110, '/videos/战术运用/三人制网毽攻防站位.mp4', DATE_SUB(NOW(), INTERVAL 3 HOUR))
ON DUPLICATE KEY UPDATE `video_url` = VALUES(`video_url`);

INSERT INTO `teacher_homework_feedback`
(`id`, `submission_id`, `homework_id`, `ai_score`, `teacher_score`, `teacher_comment`, `ai_suggestion`, `status`)
VALUES
-- 作业 1：3 份已批改，4 份待批改（status=0）
(1,  1,  1, 91.5, 93.0, '足弓平面端平且节奏非常稳，左侧连击比上周进步明显。', '{"suggestions":["右脚盘踢动作标准","左脚第20踢后抬脚高度微降，建议加强单腿耐力"]}', 1),
(2,  2,  1, 94.0, 95.0, '动作规范流畅，全班示范水准。', '{"suggestions":["左右脚衔接极佳","可尝试加快节奏至60次/分"]}', 1),
(3,  3,  1, 71.0, NULL, NULL, '{"suggestions":["支撑腿略僵直，击球时躯干轻微后仰","建议放慢节拍先稳定触球点"]}', 0),
(4,  4,  1, 87.5, NULL, NULL, '{"suggestions":["动作协调，出球仰角控制良好"]}', 0),
(5,  5,  1, 83.0, NULL, NULL, '{"suggestions":["整体连贯，注意锁紧踝关节避免侧偏"]}', 0),
(6,  6,  1, 89.5, 91.0, '力量与稳定兼备，继续保持。', '{"suggestions":["击球干脆稳定","落地缓冲自然"]}', 1),
(7,  7,  1, 81.0, NULL, NULL, '{"suggestions":["节拍稳定，偶有抬脚高度不足"]}', 0),
-- 作业 2：待批改
(8,  8,  2, 76.5, NULL, NULL, '{"suggestions":["右侧变线较清晰，左侧侧身让位可再提前半拍"]}', 0),
(9,  9,  2, 85.0, NULL, NULL, '{"suggestions":["外侧扫踢连贯，回位速度快"]}', 0),
(10, 10, 2, 82.0, NULL, NULL, '{"suggestions":["发力果断，注意控线角度"]}', 0),
-- 作业 3：已全部批改
(11, 11, 3, 88.5, 90.0, '二传缓冲柔和，高度到位。', '{"suggestions":["大腿上提角度标准"]}', 1),
(12, 12, 3, 92.0, 93.5, '落点集中度极高，优秀！', '{"suggestions":["核心稳定，动作一气呵成"]}', 1),
(13, 13, 3, 69.5, 72.0, '比上次进步，但仍偶有小腿前甩，下周课前再单独演示一次。', '{"suggestions":["减少小腿前摆，用大腿前中段触球"]}', 1),
(14, 14, 3, 89.0, 90.0, '衔接流畅，很有二传潜力。', '{"suggestions":["缓冲卸力节奏极佳"]}', 1),
(15, 15, 3, 64.0, 67.0, '注意保持上身挺拔，避免迎球时后仰。', '{"suggestions":["加强收腹提髋练习"]}', 1),
(16, 16, 3, 87.0, 88.5, '稳定扎实，表现很好。', '{"suggestions":["控球稳定度高"]}', 1),
-- 作业 5：Class 2
(17, 17, 5, 89.0, NULL, NULL, '{"suggestions":["三人轮转默契，一传到位率高"]}', 0),
(18, 18, 5, 86.0, 88.0, '发球抢攻意识很好。', '{"suggestions":["补位反应迅速"]}', 1)
ON DUPLICATE KEY UPDATE
  `ai_score` = VALUES(`ai_score`), `teacher_score` = VALUES(`teacher_score`),
  `teacher_comment` = VALUES(`teacher_comment`), `status` = VALUES(`status`);

-- ============================================================================
-- 12. AI 教学建议（ai_teaching_advice，供教师端学情分析右侧看板展示）
-- ============================================================================

INSERT INTO `ai_teaching_advice`
(`id`, `target_type`, `target_id`, `priority_level`, `title`, `description`, `suggestions`, `week_start_date`)
VALUES
(1, 'CLASS', 1, 'high', '班级共性短板：脚外侧拐踢与跳踢均值偏低',
 '初一(1)班盘踢（81.5）与磕踢（79.4）整体扎实，但拐踢（72.0）与跳踢（74.2）存在明显拉分，王浩然、赵明轩、刘子豪三名同学连续两周低于 70 分。',
 '["下周主课安排 15 分钟分组拐踢对墙定线专项练习","将陈思雨、林逸飞与薄弱同学结对演示侧身让位步法","通过学习管理向 3 名重点学生定向推送拐踢慢动作拆解视频"]',
 DATE_SUB(CURDATE(), INTERVAL WEEKDAY(CURDATE()) DAY)),

(2, 'CLASS', 1, 'medium', '作业批改与打卡均衡度优化建议',
 '本周作业整体均分稳步上升至 83.2 分，但打卡频次两极分化：前 3 名学生月均打卡 12+ 天，后 3 名不足 4 天。',
 '["在下次课前对高频打卡学生进行课堂表扬","为低频打卡学生设置 10 分钟轻量微任务降低启动门槛","及时批改当前 4 份待审第 4 周盘踢作业并给出针对性语音/文字点评"]',
 DATE_SUB(CURDATE(), INTERVAL WEEKDAY(CURDATE()) DAY)),

(3, 'CLASS', 1, 'low', '高水平梯队进阶对抗引导',
 '林逸飞、陈思雨、吴俊杰在盘踢与绷踢单项已突破 89 分，常规基础训练边际收益递减。',
 '["开放网前跳踢扣杀与三人制战术轮转选修任务","鼓励高水平学生担任小组热身领操员与动作纠偏助教"]',
 DATE_SUB(CURDATE(), INTERVAL WEEKDAY(CURDATE()) DAY)),

(4, 'CLASS', 2, 'medium', '提高班实战节奏与发球压迫强化',
 '初一(2)班六维均衡度优秀（均分 82+），重点提升高对抗下发球抢攻与防守反击衔接速度。',
 '["增加限定回合数的三人制快节奏实战演练","结合课堂回放复盘二传站位与保护路线"]',
 DATE_SUB(CURDATE(), INTERVAL WEEKDAY(CURDATE()) DAY)),

(5, 'STUDENT', 1, 'medium', '林逸飞个人进阶建议：补齐拐踢短板冲刺全能 A+',
 '盘踢（92）与绷踢（89）处于班级顶尖梯队，体脂率 14.8%、骨骼肌量 32.6kg 体测状态优秀；仅拐踢（74）略低于其他五项。',
 '["每周增加 2 次脚外侧拐踢侧身定线训练，重点改善弱侧左腿髋内旋幅度","继续保持高出勤率，准备参与校级三人制对抗选拔"]',
 DATE_SUB(CURDATE(), INTERVAL WEEKDAY(CURDATE()) DAY)),

(6, 'STUDENT', 102, 'high', '王浩然重点帮扶建议：先稳支撑腿再提节奏',
 '拐踢（61）、跳踢（62）、踏踢（66）三项低于及格线，且近 14 天打卡仅 4 次，动作回放显示支撑腿缓冲不足。',
 '["批准并启动当前待审的 4 周基础补弱 AI 训练计划","先从单腿站立平衡与对墙慢速拐踢建立正确动作定型","本周课后安排 10 分钟一对一纠偏辅导"]',
 DATE_SUB(CURDATE(), INTERVAL WEEKDAY(CURDATE()) DAY))
ON DUPLICATE KEY UPDATE
  `priority_level` = VALUES(`priority_level`), `title` = VALUES(`title`),
  `description` = VALUES(`description`), `suggestions` = VALUES(`suggestions`),
  `week_start_date` = VALUES(`week_start_date`);
