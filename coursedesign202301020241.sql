/*
 Navicat Premium Dump SQL

 Source Server         : javaEE
 Source Server Type    : MySQL
 Source Server Version : 80025 (8.0.25)
 Source Host           : 106.53.194.250:43306
 Source Schema         : coursedesign202301020241

 Target Server Type    : MySQL
 Target Server Version : 80025 (8.0.25)
 File Encoding         : 65001

 Date: 25/12/2025 06:57:47
*/

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ----------------------------
-- Table structure for discussion_replies
-- ----------------------------
DROP TABLE IF EXISTS `discussion_replies`;
CREATE TABLE `discussion_replies`  (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '回复ID',
  `discussion_id` int NOT NULL COMMENT '讨论ID',
  `parent_id` int NULL DEFAULT 0 COMMENT '父回复ID（0表示直接回复主题）',
  `user_id` int NOT NULL COMMENT '回复用户ID',
  `content` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '回复内容',
  `like_count` int NULL DEFAULT 0 COMMENT '点赞次数',
  `is_best` tinyint NULL DEFAULT 0 COMMENT '是否最佳答案：0-否，1-是',
  `status` tinyint NOT NULL DEFAULT 1 COMMENT '状态：0-删除，1-正常',
  `create_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_discussion_id`(`discussion_id` ASC) USING BTREE,
  INDEX `idx_parent_id`(`parent_id` ASC) USING BTREE,
  INDEX `idx_user_id`(`user_id` ASC) USING BTREE,
  INDEX `idx_status`(`status` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 51 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '讨论回复表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of discussion_replies
-- ----------------------------
INSERT INTO `discussion_replies` VALUES (1, 1, 0, 2, '四气指的是药物的寒、热、温、凉四种药性，是中药药性理论的核心内容之一。', 5, 1, 1, '2025-12-15 10:30:00', '2025-12-15 10:30:00');
INSERT INTO `discussion_replies` VALUES (2, 1, 1, 1, '感谢解答，很清楚！', 2, 0, 1, '2025-12-15 11:00:00', '2025-12-15 11:00:00');
INSERT INTO `discussion_replies` VALUES (3, 2, 0, 3, '这个问题我也有疑惑，麻黄汤和桂枝汤都用于治疗风寒感冒，但麻黄汤发汗力更强，适用于无汗的表实证。', 8, 0, 1, '2025-12-16 09:20:00', '2025-12-16 09:20:00');
INSERT INTO `discussion_replies` VALUES (4, 3, 0, 9999, '从中医角度讲，气虚主要是脾肺气虚，表现为乏力、气短、自汗等症状。', 12, 1, 1, '2025-12-17 14:15:00', '2025-12-17 14:15:00');
INSERT INTO `discussion_replies` VALUES (5, 3, 4, 1, '老师，那气虚应该用什么方子调理呢？', 3, 0, 1, '2025-12-17 15:30:00', '2025-12-17 15:30:00');
INSERT INTO `discussion_replies` VALUES (6, 4, 0, 2, '足三里是胃经合穴，主要调理脾胃功能。', 6, 0, 1, '2025-12-18 10:00:00', '2025-12-18 10:00:00');

-- ----------------------------
-- Table structure for discussions
-- ----------------------------
DROP TABLE IF EXISTS `discussions`;
CREATE TABLE `discussions`  (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '讨论ID',
  `question_id` int NOT NULL COMMENT '题目ID',
  `user_id` int NOT NULL COMMENT '发起用户ID',
  `title` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '讨论标题',
  `content` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '讨论内容',
  `view_count` int NULL DEFAULT 0 COMMENT '浏览次数',
  `like_count` int NULL DEFAULT 0 COMMENT '点赞次数',
  `reply_count` int NULL DEFAULT 0 COMMENT '回复次数',
  `is_top` tinyint NULL DEFAULT 0 COMMENT '是否置顶：0-否，1-是',
  `is_resolved` tinyint NULL DEFAULT 0 COMMENT '是否已解决：0-未解决，1-已解决',
  `status` tinyint NOT NULL DEFAULT 1 COMMENT '状态：0-删除，1-正常',
  `create_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_question_id`(`question_id` ASC) USING BTREE,
  INDEX `idx_user_id`(`user_id` ASC) USING BTREE,
  INDEX `idx_status`(`status` ASC) USING BTREE,
  INDEX `idx_create_time`(`create_time` ASC) USING BTREE,
  INDEX `idx_is_top`(`is_top` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 26 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '讨论主题表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of discussions
-- ----------------------------
INSERT INTO `discussions` VALUES (1, 1, 1, '关于中药\"四气\"的理解', '请问中药的\"四气\"具体指的是什么？和\"五味\"有什么区别？', 45, 8, 2, 0, 1, 1, '2025-12-15 09:00:00', '2025-12-15 11:00:00');
INSERT INTO `discussions` VALUES (2, 8, 3, '麻黄汤与桂枝汤的区别', '这两首方剂都是治疗风寒感冒的，临床上应该如何选择使用？', 32, 5, 1, 0, 1, 1, '2025-12-16 08:30:00', '2025-12-16 09:20:00');
INSERT INTO `discussions` VALUES (3, 15, 1, '中医诊断中的气虚表现', '气虚在临床上有哪些典型表现？如何诊断？', 28, 4, 2, 1, 1, 1, '2025-12-17 13:00:00', '2025-12-17 15:30:00');
INSERT INTO `discussions` VALUES (4, 22, 2, '足三里穴的作用', '足三里穴是足阳明胃经的合穴，主要功效有哪些？', 25, 6, 1, 0, 0, 1, '2025-12-18 09:00:00', '2025-12-18 10:00:00');

-- ----------------------------
-- Table structure for exam_arrangement
-- ----------------------------
DROP TABLE IF EXISTS `exam_arrangement`;
CREATE TABLE `exam_arrangement`  (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `paper_id` int NOT NULL,
  `status` int NULL DEFAULT 0 COMMENT '考试状态 0-未开始 1-进行中 2-已结束',
  `exam_place` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `start_time` timestamp NULL DEFAULT NULL,
  `end_time` timestamp NULL DEFAULT NULL,
  `total_time` int NULL DEFAULT NULL,
  `creator_id` int NULL DEFAULT NULL,
  `create_time` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 31 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of exam_arrangement
-- ----------------------------
INSERT INTO `exam_arrangement` VALUES (30, '2025期末考试', 29, 1, '1407', '2025-12-25 04:07:35', '2025-12-26 00:00:00', 1192, 9999, '2025-12-25 04:07:40', '2025-12-25 04:07:40');

-- ----------------------------
-- Table structure for exam_record
-- ----------------------------
DROP TABLE IF EXISTS `exam_record`;
CREATE TABLE `exam_record`  (
  `id` int NOT NULL AUTO_INCREMENT,
  `user_id` int NOT NULL,
  `paper_id` int NOT NULL,
  `paper_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `exam_type` int NULL DEFAULT 1 COMMENT 'Exam type 1-Official exam 2-Practice exam 3-Chapter practice',
  `total_score` int NULL DEFAULT 100,
  `user_score` int NULL DEFAULT 0,
  `question_count` int NULL DEFAULT 0,
  `correct_count` int NULL DEFAULT 0,
  `start_time` timestamp NULL DEFAULT NULL,
  `end_time` timestamp NULL DEFAULT NULL,
  `time_used` int NULL DEFAULT 0 COMMENT 'Time used (seconds)',
  `status` int NULL DEFAULT 0 COMMENT 'Status 0-Unfinished 1-Completed 2-Graded',
  `create_time` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `exam_arrangement_id` int NULL DEFAULT NULL COMMENT '考试安排ID',
  `total_time` int NULL DEFAULT NULL COMMENT '考试总时长(分钟)',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_user_id`(`user_id` ASC) USING BTREE,
  INDEX `idx_paper_id`(`paper_id` ASC) USING BTREE,
  INDEX `idx_exam_type`(`exam_type` ASC) USING BTREE,
  INDEX `idx_status`(`status` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 55 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of exam_record
-- ----------------------------
INSERT INTO `exam_record` VALUES (52, 10, 29, '2025', 1, 100, 60, 5, 3, '2025-12-25 04:07:51', '2025-12-25 04:15:40', 468, 1, '2025-12-25 04:07:51', '2025-12-25 04:15:40', 30, 1192);
INSERT INTO `exam_record` VALUES (53, 10, 44, '模拟考试', 2, 100, 80, 5, 4, '2025-12-25 05:50:55', '2025-12-25 05:56:25', 329, 1, '2025-12-25 05:50:55', '2025-12-25 05:56:25', NULL, 60);

-- ----------------------------
-- Table structure for favorite_questions
-- ----------------------------
DROP TABLE IF EXISTS `favorite_questions`;
CREATE TABLE `favorite_questions`  (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '收藏记录ID',
  `user_id` int NOT NULL COMMENT '用户ID',
  `question_id` int NOT NULL COMMENT '题目ID',
  `category` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '收藏分类',
  `note` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '收藏备注',
  `create_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '收藏时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_user_question`(`user_id` ASC, `question_id` ASC) USING BTREE,
  INDEX `idx_user_id`(`user_id` ASC) USING BTREE,
  INDEX `idx_question_id`(`question_id` ASC) USING BTREE,
  INDEX `idx_category`(`category` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 40 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '收藏题目表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of favorite_questions
-- ----------------------------
INSERT INTO `favorite_questions` VALUES (1, 1, 1, '重点题型', '中药四气五味的基础知识，需要牢记', '2025-12-01 10:00:00');
INSERT INTO `favorite_questions` VALUES (2, 1, 5, '易错题', '这个题目容易混淆，需要注意', '2025-12-02 14:30:00');
INSERT INTO `favorite_questions` VALUES (3, 2, 8, '方剂重点', '麻黄汤的组成和主治', '2025-12-03 09:15:00');
INSERT INTO `favorite_questions` VALUES (4, 2, 12, '重点题型', '四君子汤是补气基础方', '2025-12-04 16:20:00');
INSERT INTO `favorite_questions` VALUES (5, 3, 15, '诊断学', '中医诊断基础', '2025-12-05 11:00:00');
INSERT INTO `favorite_questions` VALUES (6, 3, 18, '针灸学', '腧穴定位很重要', '2025-12-06 13:45:00');
INSERT INTO `favorite_questions` VALUES (7, 1, 22, '针灸重点', '足三里穴的定位和主治', '2025-12-07 10:30:00');
INSERT INTO `favorite_questions` VALUES (8, 10, 25, '诊断学', '脉象辨别', '2025-12-08 15:00:00');
INSERT INTO `favorite_questions` VALUES (33, 10, 9, '中药学', '', '2025-12-25 05:02:21');
INSERT INTO `favorite_questions` VALUES (34, 10, 2, '', '', '2025-12-25 05:04:48');
INSERT INTO `favorite_questions` VALUES (35, 10, 10, '', '', '2025-12-25 05:05:56');

-- ----------------------------
-- Table structure for operation_log
-- ----------------------------
DROP TABLE IF EXISTS `operation_log`;
CREATE TABLE `operation_log`  (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '日志ID',
  `user_id` int NULL DEFAULT NULL COMMENT '操作用户ID',
  `username` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '操作用户名',
  `operation` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '操作类型：LOGIN/REGISTER/ADD/UPDATE/DELETE/EXPORT/IMPORT等',
  `module` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '模块名称：用户/题目/试卷/考试/成绩等',
  `description` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '操作描述',
  `target_id` int NULL DEFAULT NULL COMMENT '操作对象ID',
  `target_name` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '操作对象名称',
  `ip` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT 'IP地址',
  `status` tinyint NULL DEFAULT 1 COMMENT '操作状态：0-失败 1-成功',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '操作时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_user_id`(`user_id` ASC) USING BTREE,
  INDEX `idx_create_time`(`create_time` ASC) USING BTREE,
  INDEX `idx_operation`(`operation` ASC) USING BTREE,
  INDEX `idx_module`(`module` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 57 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '操作日志表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of operation_log
-- ----------------------------
INSERT INTO `operation_log` VALUES (1, 10, 'hhh', 'LOGIN', '用户', '用户登录', 10, 'hhh', '127.0.0.1', 1, '2025-12-25 00:28:44');
INSERT INTO `operation_log` VALUES (2, 9999, 'admin', 'DELETE', '用户', '删除用户', 14, 'bvbn', '127.0.0.1', 1, '2025-12-25 00:29:32');
INSERT INTO `operation_log` VALUES (3, 9999, 'admin', 'UPDATE', '考试安排', '更新考试安排', 25, '2025期末考试', '127.0.0.1', 1, '2025-12-25 01:04:31');
INSERT INTO `operation_log` VALUES (4, 10, 'hhh', 'EXAM', '考试', '完成考试', 43, '2025', '127.0.0.1', 1, '2025-12-25 01:16:21');
INSERT INTO `operation_log` VALUES (5, 10, 'hhh', 'LOGIN', '用户', '用户登录', NULL, NULL, '127.0.0.1', 1, '2025-12-25 01:41:29');
INSERT INTO `operation_log` VALUES (6, 10, 'hhh', 'UPDATE', '用户', '修改用户信息', 10, 'hhh', '127.0.0.1', 1, '2025-12-25 01:41:29');
INSERT INTO `operation_log` VALUES (7, 10, 'hhh', 'LOGIN', '用户', '用户登录', NULL, NULL, '127.0.0.1', 1, '2025-12-25 01:41:45');
INSERT INTO `operation_log` VALUES (8, 9999, 'admin', 'UPDATE', '用户', '重置密码失败', NULL, NULL, '127.0.0.1', 0, '2025-12-25 01:42:12');
INSERT INTO `operation_log` VALUES (9, 9999, 'admin', 'UPDATE', '用户', '重置密码失败', NULL, NULL, '127.0.0.1', 0, '2025-12-25 01:43:49');
INSERT INTO `operation_log` VALUES (10, 9999, 'admin', 'UPDATE', '用户', '重置密码失败', NULL, NULL, '127.0.0.1', 0, '2025-12-25 01:45:01');
INSERT INTO `operation_log` VALUES (11, 10, 'hhh', 'LOGIN', '用户', '用户登录', NULL, NULL, '127.0.0.1', 1, '2025-12-25 01:45:26');
INSERT INTO `operation_log` VALUES (12, NULL, 'hhh', 'LOGIN', '用户', '登录失败：用户名或密码错误', NULL, NULL, '127.0.0.1', 0, '2025-12-25 01:45:47');
INSERT INTO `operation_log` VALUES (13, 10, 'hhh', 'LOGIN', '用户', '用户登录', NULL, NULL, '127.0.0.1', 1, '2025-12-25 01:55:41');
INSERT INTO `operation_log` VALUES (14, 9999, 'admin', 'ADD', '试卷', '添加试卷', 33, '2025模拟卷', '127.0.0.1', 1, '2025-12-25 02:14:23');
INSERT INTO `operation_log` VALUES (15, 9999, 'admin', 'DELETE', '试卷', '删除试卷失败，ID: null', NULL, NULL, '127.0.0.1', 0, '2025-12-25 02:14:24');
INSERT INTO `operation_log` VALUES (16, 9999, 'admin', 'ADD', '试卷', '添加试卷', 34, '2025模拟卷', '127.0.0.1', 1, '2025-12-25 02:15:51');
INSERT INTO `operation_log` VALUES (17, 9999, 'admin', 'DELETE', '试卷', '删除试卷失败，ID: null', NULL, NULL, '127.0.0.1', 0, '2025-12-25 02:15:51');
INSERT INTO `operation_log` VALUES (18, 9999, 'admin', 'ADD', '试卷', '添加试卷', 35, '2025模拟卷', '127.0.0.1', 1, '2025-12-25 02:17:15');
INSERT INTO `operation_log` VALUES (19, 9999, 'admin', 'DELETE', '试卷', '删除试卷失败，ID: null', NULL, NULL, '127.0.0.1', 0, '2025-12-25 02:17:15');
INSERT INTO `operation_log` VALUES (20, 9999, 'admin', 'ADD', '试卷', '添加试卷', 36, '2025模拟卷', '127.0.0.1', 1, '2025-12-25 02:17:41');
INSERT INTO `operation_log` VALUES (21, 9999, 'admin', 'DELETE', '试卷', '删除试卷失败，ID: null', NULL, NULL, '127.0.0.1', 0, '2025-12-25 02:17:41');
INSERT INTO `operation_log` VALUES (22, 9999, 'admin', 'ADD', '试卷', '添加试卷', 37, '2025模拟卷', '127.0.0.1', 1, '2025-12-25 02:19:56');
INSERT INTO `operation_log` VALUES (23, 9999, 'admin', 'DELETE', '试卷', '删除试卷失败，ID: null', NULL, NULL, '127.0.0.1', 0, '2025-12-25 02:19:57');
INSERT INTO `operation_log` VALUES (24, 9999, 'admin', 'ADD', '试卷', '添加试卷', 38, '2025模拟卷', '127.0.0.1', 1, '2025-12-25 02:23:24');
INSERT INTO `operation_log` VALUES (25, 9999, 'admin', 'DELETE', '试卷', '删除试卷失败，ID: null', NULL, NULL, '127.0.0.1', 0, '2025-12-25 02:23:24');
INSERT INTO `operation_log` VALUES (26, 9999, 'admin', 'LOGIN', '用户', '用户登录', NULL, NULL, '127.0.0.1', 1, '2025-12-25 02:24:09');
INSERT INTO `operation_log` VALUES (27, 9999, 'admin', 'DELETE', '试卷', '删除试卷', 33, '2025模拟卷', '127.0.0.1', 1, '2025-12-25 02:27:37');
INSERT INTO `operation_log` VALUES (28, 9999, 'admin', 'DELETE', '试卷', '删除试卷', 34, '2025模拟卷', '127.0.0.1', 1, '2025-12-25 02:27:40');
INSERT INTO `operation_log` VALUES (29, 9999, 'admin', 'DELETE', '试卷', '删除试卷', 35, '2025模拟卷', '127.0.0.1', 1, '2025-12-25 02:27:43');
INSERT INTO `operation_log` VALUES (30, 9999, 'admin', 'DELETE', '试卷', '删除试卷', 36, '2025模拟卷', '127.0.0.1', 1, '2025-12-25 02:27:47');
INSERT INTO `operation_log` VALUES (31, 9999, 'admin', 'DELETE', '试卷', '删除试卷', 37, '2025模拟卷', '127.0.0.1', 1, '2025-12-25 02:27:50');
INSERT INTO `operation_log` VALUES (32, 9999, 'admin', 'DELETE', '试卷', '删除试卷', 38, '2025模拟卷', '127.0.0.1', 1, '2025-12-25 02:27:55');
INSERT INTO `operation_log` VALUES (33, 9999, 'admin', 'ADD', '试卷', '添加试卷', 39, '2025模拟卷', '127.0.0.1', 1, '2025-12-25 02:28:13');
INSERT INTO `operation_log` VALUES (34, 10, 'hhh', 'PRACTICE_EXAM', '模拟考试', '开始模拟考试', 44, '模拟考试', '127.0.0.1', 1, '2025-12-25 03:05:03');
INSERT INTO `operation_log` VALUES (35, 10, 'hhh', 'PRACTICE_EXAM', '模拟考试', '开始模拟考试', 45, '模拟考试', '127.0.0.1', 1, '2025-12-25 03:07:49');
INSERT INTO `operation_log` VALUES (36, 9999, 'admin', 'ADD', '考试安排', '添加考试安排', 28, '2025练习', '127.0.0.1', 1, '2025-12-25 03:16:08');
INSERT INTO `operation_log` VALUES (37, 10, 'hhh', 'PRACTICE_EXAM', '模拟考试', '开始模拟考试', 46, '模拟考试', '127.0.0.1', 1, '2025-12-25 03:17:33');
INSERT INTO `operation_log` VALUES (38, 10, 'hhh', 'EXAM', '考试', '完成考试', 46, '模拟考试', '127.0.0.1', 1, '2025-12-25 03:17:53');
INSERT INTO `operation_log` VALUES (39, 9999, 'admin', 'UPDATE', '考试安排', '更新考试安排', 28, '2025练习', '127.0.0.1', 1, '2025-12-25 03:32:10');
INSERT INTO `operation_log` VALUES (40, 10, 'hhh', 'PRACTICE_EXAM', '模拟考试', '开始模拟考试', 49, '模拟考试1', '127.0.0.1', 1, '2025-12-25 03:35:30');
INSERT INTO `operation_log` VALUES (41, 10, 'hhh', 'EXAM', '考试', '完成考试', 49, '模拟考试1', '127.0.0.1', 1, '2025-12-25 03:39:24');
INSERT INTO `operation_log` VALUES (42, 9999, 'admin', 'ADD', '考试安排', '添加考试安排', 29, 'aaa', '127.0.0.1', 1, '2025-12-25 03:55:58');
INSERT INTO `operation_log` VALUES (43, 10, 'hhh', 'EXAM', '考试', '完成考试', 51, '2023', '127.0.0.1', 1, '2025-12-25 03:57:08');
INSERT INTO `operation_log` VALUES (44, 9999, 'admin', 'ADD', '考试安排', '添加考试安排', 30, '2025期末考试', '127.0.0.1', 1, '2025-12-25 04:07:40');
INSERT INTO `operation_log` VALUES (45, 10, 'hhh', 'EXAM', '考试', '完成考试', 52, '2025', '127.0.0.1', 1, '2025-12-25 04:15:40');
INSERT INTO `operation_log` VALUES (46, 9999, 'admin', 'UPDATE', '用户', '重置密码失败，用户：lisi', NULL, NULL, '127.0.0.1', 0, '2025-12-25 04:30:09');
INSERT INTO `operation_log` VALUES (47, 9999, 'admin', 'UPDATE', '用户', '重置密码失败，用户：ljw', NULL, NULL, '127.0.0.1', 0, '2025-12-25 04:30:09');
INSERT INTO `operation_log` VALUES (48, 9999, 'admin', 'UPDATE', '用户', '重置密码失败，用户：zy', NULL, NULL, '127.0.0.1', 0, '2025-12-25 04:30:09');
INSERT INTO `operation_log` VALUES (49, 9999, 'admin', 'UPDATE', '用户', '重置密码失败，用户：hf', NULL, NULL, '127.0.0.1', 0, '2025-12-25 04:30:09');
INSERT INTO `operation_log` VALUES (50, 9999, 'admin', 'UPDATE', '用户', '重置密码失败，用户：retet', NULL, NULL, '127.0.0.1', 0, '2025-12-25 04:30:09');
INSERT INTO `operation_log` VALUES (51, 9999, 'admin', 'UPDATE', '用户', '重置密码失败，用户：zhangsan', NULL, NULL, '127.0.0.1', 0, '2025-12-25 04:30:09');
INSERT INTO `operation_log` VALUES (52, 9999, 'admin', 'UPDATE', '用户', '重置密码失败，用户：zhaoliu', NULL, NULL, '127.0.0.1', 0, '2025-12-25 04:30:09');
INSERT INTO `operation_log` VALUES (53, 9999, 'admin', 'UPDATE', '用户', '重置密码失败，用户：wangwu', NULL, NULL, '127.0.0.1', 0, '2025-12-25 04:30:09');
INSERT INTO `operation_log` VALUES (54, 10, 'hhh', 'PRACTICE_EXAM', '模拟考试', '开始模拟考试', 53, '模拟考试', '127.0.0.1', 1, '2025-12-25 05:50:55');
INSERT INTO `operation_log` VALUES (55, 10, 'hhh', 'EXAM', '考试', '完成考试', 53, '模拟考试', '127.0.0.1', 1, '2025-12-25 05:56:25');
INSERT INTO `operation_log` VALUES (56, 10, 'hhh', 'PRACTICE_EXAM', '模拟考试', '开始模拟考试', 54, '模拟考试', '127.0.0.1', 1, '2025-12-25 06:17:23');

-- ----------------------------
-- Table structure for paper
-- ----------------------------
DROP TABLE IF EXISTS `paper`;
CREATE TABLE `paper`  (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL,
  `type` int NOT NULL COMMENT '试卷类型 1-固定试卷 2-随机试卷',
  `total_time` int NULL DEFAULT NULL COMMENT '考试时长(分钟)',
  `total_score` int NULL DEFAULT 100,
  `create_time` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `creator_id` int NULL DEFAULT NULL,
  `status` int NULL DEFAULT 1 COMMENT '状态 0-禁用 1-启用',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 46 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of paper
-- ----------------------------
INSERT INTO `paper` VALUES (27, '2023', '2023', 2, 120, 100, '2025-12-24 11:25:25', '2025-12-24 15:27:50', 9999, 1);
INSERT INTO `paper` VALUES (28, '2024', '2024', 2, 120, 100, '2025-12-24 15:27:40', '2025-12-24 15:27:40', 9999, 1);
INSERT INTO `paper` VALUES (29, '2025', '2025', 2, 120, 100, '2025-12-24 15:39:52', '2025-12-24 15:39:52', 9999, 1);
INSERT INTO `paper` VALUES (39, '2025模拟卷', '2025模拟卷', 1, 120, 100, '2025-12-25 02:28:13', '2025-12-25 02:28:13', 9999, 1);
INSERT INTO `paper` VALUES (44, '模拟考试', '模拟考试自动组卷', 1, 60, 100, '2025-12-25 05:50:53', '2025-12-25 05:56:25', 10, 1);
INSERT INTO `paper` VALUES (45, '模拟考试', '模拟考试自动组卷', 1, 60, 100, '2025-12-25 06:17:22', '2025-12-25 06:17:22', 10, 0);

-- ----------------------------
-- Table structure for paper_question
-- ----------------------------
DROP TABLE IF EXISTS `paper_question`;
CREATE TABLE `paper_question`  (
  `id` int NOT NULL AUTO_INCREMENT,
  `paper_id` int NOT NULL,
  `question_id` int NOT NULL,
  `score` int NULL DEFAULT 1,
  `sort` int NULL DEFAULT 0,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_paper_id`(`paper_id` ASC) USING BTREE,
  INDEX `idx_question_id`(`question_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 218 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of paper_question
-- ----------------------------
INSERT INTO `paper_question` VALUES (156, 27, 1, 20, 1);
INSERT INTO `paper_question` VALUES (157, 27, 5, 20, 2);
INSERT INTO `paper_question` VALUES (158, 27, 10, 20, 3);
INSERT INTO `paper_question` VALUES (159, 27, 20, 20, 4);
INSERT INTO `paper_question` VALUES (160, 27, 21, 20, 5);
INSERT INTO `paper_question` VALUES (166, 28, 1, 20, 1);
INSERT INTO `paper_question` VALUES (167, 28, 5, 20, 2);
INSERT INTO `paper_question` VALUES (168, 28, 6, 20, 3);
INSERT INTO `paper_question` VALUES (169, 28, 20, 20, 4);
INSERT INTO `paper_question` VALUES (170, 28, 33, 20, 5);
INSERT INTO `paper_question` VALUES (176, 29, 1, 20, 1);
INSERT INTO `paper_question` VALUES (177, 29, 2, 20, 2);
INSERT INTO `paper_question` VALUES (178, 29, 10, 20, 3);
INSERT INTO `paper_question` VALUES (179, 29, 11, 20, 4);
INSERT INTO `paper_question` VALUES (180, 29, 20, 20, 5);
INSERT INTO `paper_question` VALUES (181, 39, 18, 5, 1);
INSERT INTO `paper_question` VALUES (182, 39, 9, 5, 2);
INSERT INTO `paper_question` VALUES (183, 39, 34, 5, 3);
INSERT INTO `paper_question` VALUES (184, 39, 13, 5, 4);
INSERT INTO `paper_question` VALUES (185, 39, 49, 5, 5);
INSERT INTO `paper_question` VALUES (186, 39, 39, 5, 6);
INSERT INTO `paper_question` VALUES (187, 39, 22, 5, 7);
INSERT INTO `paper_question` VALUES (188, 39, 47, 5, 8);
INSERT INTO `paper_question` VALUES (189, 39, 5, 5, 9);
INSERT INTO `paper_question` VALUES (190, 39, 15, 5, 10);
INSERT INTO `paper_question` VALUES (191, 39, 25, 5, 11);
INSERT INTO `paper_question` VALUES (192, 40, 26, 20, 1);
INSERT INTO `paper_question` VALUES (193, 40, 28, 20, 2);
INSERT INTO `paper_question` VALUES (194, 40, 43, 20, 3);
INSERT INTO `paper_question` VALUES (195, 40, 33, 20, 4);
INSERT INTO `paper_question` VALUES (196, 41, 46, 20, 1);
INSERT INTO `paper_question` VALUES (197, 41, 16, 20, 2);
INSERT INTO `paper_question` VALUES (198, 41, 24, 20, 3);
INSERT INTO `paper_question` VALUES (199, 41, 37, 20, 4);
INSERT INTO `paper_question` VALUES (200, 42, 12, 20, 1);
INSERT INTO `paper_question` VALUES (201, 42, 30, 20, 2);
INSERT INTO `paper_question` VALUES (202, 42, 2, 20, 3);
INSERT INTO `paper_question` VALUES (203, 42, 42, 20, 4);
INSERT INTO `paper_question` VALUES (204, 43, 30, 20, 1);
INSERT INTO `paper_question` VALUES (205, 43, 12, 20, 2);
INSERT INTO `paper_question` VALUES (206, 43, 23, 20, 3);
INSERT INTO `paper_question` VALUES (207, 43, 42, 20, 4);
INSERT INTO `paper_question` VALUES (208, 44, 23, 20, 1);
INSERT INTO `paper_question` VALUES (209, 44, 26, 20, 2);
INSERT INTO `paper_question` VALUES (210, 44, 2, 20, 3);
INSERT INTO `paper_question` VALUES (211, 44, 48, 20, 4);
INSERT INTO `paper_question` VALUES (212, 44, 1, 20, 5);
INSERT INTO `paper_question` VALUES (213, 45, 8, 20, 1);
INSERT INTO `paper_question` VALUES (214, 45, 3, 20, 2);
INSERT INTO `paper_question` VALUES (215, 45, 6, 20, 3);
INSERT INTO `paper_question` VALUES (216, 45, 40, 20, 4);
INSERT INTO `paper_question` VALUES (217, 45, 44, 20, 5);

-- ----------------------------
-- Table structure for question
-- ----------------------------
DROP TABLE IF EXISTS `question`;
CREATE TABLE `question`  (
  `id` int NOT NULL AUTO_INCREMENT,
  `content` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `type` int NOT NULL COMMENT '题目类型 1-单选 2-多选 3-判断',
  `subject` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '所属学科分类',
  `difficulty` int NULL DEFAULT 1 COMMENT '难度系数 1-5级',
  `description` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '题目描述信息（来源、知识点等）',
  `create_time` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `creator_id` int NULL DEFAULT NULL,
  `status` int NULL DEFAULT 1 COMMENT '状态 0-禁用 1-启用',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 51 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of question
-- ----------------------------
INSERT INTO `question` VALUES (1, '中药的\"四气\"是指药物的什么性质？', 1, '中药学', 1, '中药药性理论基础知识', '2025-11-20 09:00:00', '2025-11-20 09:00:00', 9999, 1);
INSERT INTO `question` VALUES (2, '以下哪项属于中药的\"五味\"？', 1, '中药学', 1, '中药五味理论', '2025-11-20 09:05:00', '2025-11-20 09:05:00', 9999, 1);
INSERT INTO `question` VALUES (3, '具有发散风寒作用的药物大多属于何种药性？', 1, '中药学', 2, '药性与功效的关系', '2025-11-20 09:10:00', '2025-11-20 09:10:00', 9999, 1);
INSERT INTO `question` VALUES (4, '以下哪味药具有清热解毒的功效？', 1, '中药学', 2, '清热药知识', '2025-11-20 09:15:00', '2025-11-20 09:15:00', 9999, 1);
INSERT INTO `question` VALUES (5, '中药的归经是指什么？', 2, '中药学', 3, '中药归经理论', '2025-11-20 09:20:00', '2025-11-20 09:20:00', 9999, 1);
INSERT INTO `question` VALUES (6, '人参的主要功效是什么？', 1, '中药学', 2, '补气药知识', '2025-11-20 09:25:00', '2025-11-20 09:25:00', 9999, 1);
INSERT INTO `question` VALUES (7, '具有活血化瘀作用的药物是？', 1, '中药学', 2, '活血化瘀药', '2025-11-20 09:30:00', '2025-11-20 09:30:00', 9999, 1);
INSERT INTO `question` VALUES (8, '麻黄的功效不包括以下哪项？', 1, '中药学', 2, '解表药知识', '2025-11-20 09:35:00', '2025-11-20 09:35:00', 9999, 1);
INSERT INTO `question` VALUES (9, '以下哪项不是中药的炮制目的？', 1, '中药学', 3, '中药炮制学', '2025-11-20 09:40:00', '2025-11-20 09:40:00', 9999, 1);
INSERT INTO `question` VALUES (10, '中药十八反是指药物的配伍禁忌。', 3, '中药学', 1, '中药配伍禁忌', '2025-11-20 09:45:00', '2025-11-20 09:45:00', 9999, 1);
INSERT INTO `question` VALUES (11, '麻黄汤的组成药物不包括以下哪味？', 1, '方剂学', 2, '解表剂组成', '2025-11-20 10:00:00', '2025-11-20 10:00:00', 9999, 1);
INSERT INTO `question` VALUES (12, '四君子汤的功效是？', 1, '方剂学', 1, '补气剂基础方', '2025-11-20 10:05:00', '2025-11-20 10:05:00', 9999, 1);
INSERT INTO `question` VALUES (13, '以下哪项不属于桂枝汤的主治证候？', 1, '方剂学', 3, '桂枝汤适应症', '2025-11-20 10:10:00', '2025-11-20 10:10:00', 9999, 1);
INSERT INTO `question` VALUES (14, '六味地黄丸的主治证型是？', 1, '方剂学', 2, '补肾阴方剂', '2025-11-20 10:15:00', '2025-11-20 10:15:00', 9999, 1);
INSERT INTO `question` VALUES (15, '下列方剂中，具有疏肝解郁功效的是？', 2, '方剂学', 3, '理气剂分类', '2025-11-20 10:20:00', '2025-11-20 10:20:00', 9999, 1);
INSERT INTO `question` VALUES (16, '逍遥散的主治不包括以下哪项？', 1, '方剂学', 2, '逍遥散适应症', '2025-11-20 10:25:00', '2025-11-20 10:25:00', 9999, 1);
INSERT INTO `question` VALUES (17, '具有清热燥湿作用的方剂是？', 1, '方剂学', 2, '清热剂分类', '2025-11-20 10:30:00', '2025-11-20 10:30:00', 9999, 1);
INSERT INTO `question` VALUES (18, '补中益气汤的君药是？', 1, '方剂学', 3, '方剂配伍分析', '2025-11-20 10:35:00', '2025-11-20 10:35:00', 9999, 1);
INSERT INTO `question` VALUES (19, '下列哪首方剂不属于\"消导剂\"范畴？', 1, '方剂学', 2, '方剂分类', '2025-11-20 10:40:00', '2025-11-20 10:40:00', 9999, 1);
INSERT INTO `question` VALUES (20, '方剂的君臣佐使中，\"臣药\"的作用是辅助君药加强治疗主病或主证。', 3, '方剂学', 1, '方剂配伍理论', '2025-11-20 10:45:00', '2025-11-20 10:45:00', 9999, 1);
INSERT INTO `question` VALUES (21, '中医学理论体系的主要特点是？', 2, '中医基础理论', 2, '中医基本特点', '2025-11-20 11:00:00', '2025-11-20 11:00:00', 9999, 1);
INSERT INTO `question` VALUES (22, '阴阳学说中，\"阴阳互根\"是指？', 1, '中医基础理论', 3, '阴阳相互关系', '2025-11-20 11:05:00', '2025-11-20 11:05:00', 9999, 1);
INSERT INTO `question` VALUES (23, '五行中\"木\"对应的脏腑是？', 1, '中医基础理论', 1, '五行脏腑对应', '2025-11-20 11:10:00', '2025-11-20 11:10:00', 9999, 1);
INSERT INTO `question` VALUES (24, '气的功能不包括以下哪项？', 1, '中医基础理论', 2, '气的作用', '2025-11-20 11:15:00', '2025-11-20 11:15:00', 9999, 1);
INSERT INTO `question` VALUES (25, '以下哪项不属于\"六淫\"致病特点？', 2, '中医基础理论', 3, '外感病因特点', '2025-11-20 11:20:00', '2025-11-20 11:20:00', 9999, 1);
INSERT INTO `question` VALUES (26, '心主血脉，开窍于？', 1, '中医基础理论', 1, '五脏与官窍关系', '2025-11-20 11:25:00', '2025-11-20 11:25:00', 9999, 1);
INSERT INTO `question` VALUES (27, '脾主运化，开窍于口，其华在？', 1, '中医基础理论', 2, '脾的生理功能', '2025-11-20 11:30:00', '2025-11-20 11:30:00', 9999, 1);
INSERT INTO `question` VALUES (28, '肺主气，司呼吸，开窍于？', 1, '中医基础理论', 1, '肺的生理功能', '2025-11-20 11:35:00', '2025-11-20 11:35:00', 9999, 1);
INSERT INTO `question` VALUES (29, '肾藏精，主水，开窍于？', 1, '中医基础理论', 1, '肾的生理功能', '2025-11-20 11:40:00', '2025-11-20 11:40:00', 9999, 1);
INSERT INTO `question` VALUES (30, '中医认为\'怒\'伤哪个脏腑？', 1, '中医基础理论', 1, '情志与脏腑关系', '2025-11-20 11:45:00', '2025-11-20 11:45:00', 9999, 1);
INSERT INTO `question` VALUES (31, '足三里穴位于小腿前外侧，当犊鼻下几寸处？', 1, '针灸学', 2, '常用腧穴定位', '2025-11-20 14:00:00', '2025-11-20 14:00:00', 9999, 1);
INSERT INTO `question` VALUES (32, '合谷穴的主治不包括以下哪项？', 1, '针灸学', 2, '四总穴知识', '2025-11-20 14:05:00', '2025-11-20 14:05:00', 9999, 1);
INSERT INTO `question` VALUES (33, '针刺深度应根据患者的体型、体质和针刺部位而定。', 3, '针灸学', 1, '针刺操作规范', '2025-11-20 14:10:00', '2025-11-20 14:10:00', 9999, 1);
INSERT INTO `question` VALUES (34, '以下哪个穴位不属于手太阴肺经？', 1, '针灸学', 3, '手太阴肺经腧穴', '2025-11-20 14:15:00', '2025-11-20 14:15:00', 9999, 1);
INSERT INTO `question` VALUES (35, '艾灸的方法不包括以下哪项？', 1, '针灸学', 2, '艾灸操作方法', '2025-11-20 14:20:00', '2025-11-20 14:20:00', 9999, 1);
INSERT INTO `question` VALUES (36, '百会穴位于头顶正中线与两耳尖连线的交点处。', 3, '针灸学', 1, '头部腧穴定位', '2025-11-20 14:25:00', '2025-11-20 14:25:00', 9999, 1);
INSERT INTO `question` VALUES (37, '内关穴的主治病症包括？', 2, '针灸学', 2, '心包经腧穴应用', '2025-11-20 14:30:00', '2025-11-20 14:30:00', 9999, 1);
INSERT INTO `question` VALUES (38, '以下哪项不是针刺的异常情况？', 1, '针灸学', 2, '针刺异常处理', '2025-11-20 14:35:00', '2025-11-20 14:35:00', 9999, 1);
INSERT INTO `question` VALUES (39, '三阴交穴是哪三条经脉的交会穴？', 1, '针灸学', 3, '交会穴知识', '2025-11-20 14:40:00', '2025-11-20 14:40:00', 9999, 1);
INSERT INTO `question` VALUES (40, '电针治疗时，常用的波形不包括以下哪项？', 1, '针灸学', 2, '电针治疗参数', '2025-11-20 14:45:00', '2025-11-20 14:45:00', 9999, 1);
INSERT INTO `question` VALUES (41, '中医诊断学的基本原则包括？', 2, '中医诊断学', 2, '诊法原则', '2025-11-20 15:00:00', '2025-11-20 15:00:00', 9999, 1);
INSERT INTO `question` VALUES (42, '正常脉象的特点是\"有胃、有神、有根\"。', 3, '中医诊断学', 1, '正常脉象特征', '2025-11-20 15:05:00', '2025-11-20 15:05:00', 9999, 1);
INSERT INTO `question` VALUES (43, '以下哪项不属于\"八纲辨证\"的内容？', 1, '中医诊断学', 1, '八纲辨证理论', '2025-11-20 15:10:00', '2025-11-20 15:10:00', 9999, 1);
INSERT INTO `question` VALUES (44, '舌苔黄腻多见于何种证型？', 1, '中医诊断学', 2, '舌苔诊察', '2025-11-20 15:15:00', '2025-11-20 15:15:00', 9999, 1);
INSERT INTO `question` VALUES (45, '面色苍白多见于？', 1, '中医诊断学', 2, '望面色', '2025-11-20 15:20:00', '2025-11-20 15:20:00', 9999, 1);
INSERT INTO `question` VALUES (46, '以下哪项不属于\"闻诊\"的内容？', 1, '中医诊断学', 2, '闻诊范围', '2025-11-20 15:25:00', '2025-11-20 15:25:00', 9999, 1);
INSERT INTO `question` VALUES (47, '问诊中的\"十问歌\"包括哪些内容？', 2, '中医诊断学', 3, '问诊要点', '2025-11-20 15:30:00', '2025-11-20 15:30:00', 9999, 1);
INSERT INTO `question` VALUES (48, '脉诊时，医生应使用哪几指按脉？', 1, '中医诊断学', 1, '脉诊操作', '2025-11-20 15:35:00', '2025-11-20 15:35:00', 9999, 1);
INSERT INTO `question` VALUES (49, '肝火上炎证的常见临床表现不包括？', 1, '中医诊断学', 3, '脏腑辨证', '2025-11-20 15:40:00', '2025-11-20 15:40:00', 9999, 1);
INSERT INTO `question` VALUES (50, '中医诊断要求\"四诊合参\"，即望闻问切综合分析。', 3, '中医诊断学', 1, '诊断原则', '2025-11-20 15:45:00', '2025-11-20 15:45:00', 9999, 1);

-- ----------------------------
-- Table structure for question_category
-- ----------------------------
DROP TABLE IF EXISTS `question_category`;
CREATE TABLE `question_category`  (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL,
  `creator_id` int NULL DEFAULT NULL,
  `status` int NULL DEFAULT 1 COMMENT 'Status 0-Disabled 1-Enabled',
  `create_time` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 21 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of question_category
-- ----------------------------
INSERT INTO `question_category` VALUES (1, '中药学', '研究中药的基本理论、性能功效及临床应用', 9999, 1, '2025-11-15 09:00:00', '2025-11-15 09:00:00');
INSERT INTO `question_category` VALUES (2, '方剂学', '研究方剂的组成、功效、主治及临床运用', 9999, 1, '2025-11-15 09:05:00', '2025-11-15 09:05:00');
INSERT INTO `question_category` VALUES (3, '中医基础理论', '研究中医学的基本理论、基本知识和基本思维方法', 9999, 1, '2025-11-15 09:10:00', '2025-11-15 09:10:00');
INSERT INTO `question_category` VALUES (4, '针灸学', '研究经络腧穴理论及针刺、艾灸等操作技术', 9999, 1, '2025-11-15 09:15:00', '2025-11-15 09:15:00');
INSERT INTO `question_category` VALUES (5, '中医诊断学', '研究中医诊察疾病、判断病情的基本方法', 9999, 1, '2025-11-15 09:20:00', '2025-11-15 09:20:00');

-- ----------------------------
-- Table structure for question_info
-- ----------------------------
DROP TABLE IF EXISTS `question_info`;
CREATE TABLE `question_info`  (
  `id` int NOT NULL AUTO_INCREMENT,
  `question_id` int NOT NULL,
  `option_a` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `option_b` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `option_c` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `option_d` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `option_e` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `option_f` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `answer` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `analysis` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 51 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of question_info
-- ----------------------------
INSERT INTO `question_info` VALUES (1, 1, '寒热温凉', '酸苦甘辛咸', '升降浮沉', '有毒无毒', NULL, NULL, 'A', '四气是指药物的寒、热、温、凉四种药性，是中药药性理论的核心内容。');
INSERT INTO `question_info` VALUES (2, 2, '辛甘酸苦', '甘酸苦辛咸', '酸苦甘辛咸', '辛甘酸咸涩', NULL, NULL, 'B', '五味是指药物的辛、甘、酸、苦、咸五种味道，还有涩味附于酸。');
INSERT INTO `question_info` VALUES (3, 3, '寒凉', '温热', '平性', '温', NULL, NULL, 'B', '发散风寒的药物多属温热之性，能温通阳气、发散风寒。');
INSERT INTO `question_info` VALUES (4, 4, '人参', '黄芪', '金银花', '当归', NULL, NULL, 'C', '金银花具有清热解毒、疏散风热的功效，是常用的清热药。');
INSERT INTO `question_info` VALUES (5, 5, '药物对脏腑经络的选择性作用', '药物的四气五味', '药物的升降浮沉', '药物的毒性', NULL, NULL, 'ABCD', '归经是指药物对机体某些脏腑、经络的选择性作用，是药性理论的重要组成部分。');
INSERT INTO `question_info` VALUES (6, 6, '大补元气', '补脾益肺', '生津养血', '以上都是', NULL, NULL, 'D', '人参为\"补气第一要药\"，具有大补元气、补脾益肺、生津养血、安神益智等多种功效。');
INSERT INTO `question_info` VALUES (7, 7, '丹参', '红花', '桃仁', '以上都是', NULL, NULL, 'D', '活血化瘀药具有疏通经络、活血化瘀、消肿止痛等功效，丹参、红花、桃仁都是常用药物。');
INSERT INTO `question_info` VALUES (8, 8, '发汗解表', '宣肺平喘', '利水消肿', '清热解毒', NULL, NULL, 'D', '麻黄具有发汗解表、宣肺平喘、利水消肿的功效，不具有清热解毒作用。');
INSERT INTO `question_info` VALUES (9, 9, '降低毒性', '增强疗效', '改变药性', '增加成本', NULL, NULL, 'D', '中药炮制的目的包括降低毒性、增强疗效、改变药性、便于贮藏等，不包括增加成本。');
INSERT INTO `question_info` VALUES (10, 10, '正确', '错误', NULL, NULL, NULL, NULL, 'A', '中药十八反是指某些药物合用会产生剧烈的毒副作用，属于中药配伍禁忌的重要内容。');
INSERT INTO `question_info` VALUES (11, 11, '麻黄', '桂枝', '杏仁', '茯苓', NULL, NULL, 'D', '麻黄汤由麻黄、桂枝、杏仁、甘草四味药组成，不含茯苓。');
INSERT INTO `question_info` VALUES (12, 12, '补气健脾', '补血养血', '温阳散寒', '以上都不是', NULL, NULL, 'A', '四君子汤是补气的基础方，具有益气健脾的功效。');
INSERT INTO `question_info` VALUES (13, 13, '发热头痛', '汗出恶风', '鼻鸣干呕', '无汗而喘', NULL, NULL, 'D', '桂枝汤主治外感风寒表虚证，表现为发热头痛、汗出恶风、鼻鸣干呕等，无汗而喘是麻黄汤的主治。');
INSERT INTO `question_info` VALUES (14, 14, '肾阴虚证', '肾阳虚证', '肾气不固证', '肾精不足证', NULL, NULL, 'A', '六味地黄丸是滋补肝肾阴的代表方，主治肾阴虚证。');
INSERT INTO `question_info` VALUES (15, 15, '柴胡疏肝散', '逍遥散', '越鞠丸', '以上都是', NULL, NULL, 'D', '柴胡疏肝散、逍遥散、越鞠丸都具有疏肝解郁的功效，适用于肝气郁结证。');
INSERT INTO `question_info` VALUES (16, 16, '肝郁血虚脾弱证', '肝郁脾虚证', '肝气郁结证', '月经不调', NULL, NULL, 'C', '逍遥散主治肝郁血虚脾弱证，单纯肝气郁结证不是其主治。');
INSERT INTO `question_info` VALUES (17, 17, '黄连解毒汤', '龙胆泻肝汤', '以上都是', '以上都不是', NULL, NULL, 'C', '黄连解毒汤、龙胆泻肝汤都具有清热燥湿的功效。');
INSERT INTO `question_info` VALUES (18, 18, '人参', '黄芪', '白术', '当归', NULL, NULL, 'B', '补中益气汤中黄芪为君药，补中益气，升阳固表。');
INSERT INTO `question_info` VALUES (19, 19, '保和丸', '枳实导滞丸', '健脾丸', '参苓白术散', NULL, NULL, 'D', '参苓白术散属于补益剂，不属于消导剂范畴。');
INSERT INTO `question_info` VALUES (20, 20, '正确', '错误', NULL, NULL, NULL, NULL, 'A', '方剂配伍中，臣药辅助君药加强治疗主病或主证，或针对兼病或兼证起治疗作用。');
INSERT INTO `question_info` VALUES (21, 21, '整体观念', '辨证论治', '以上都是', '以上都不是', NULL, NULL, 'C', '中医学理论体系的主要特点是整体观念和辨证论治。');
INSERT INTO `question_info` VALUES (22, 22, '阴阳相互对立', '阴阳相互依存', '阴阳相互转化', '阴阳相互消长', NULL, NULL, 'B', '阴阳互根是指阴阳相互依存，任何一方都不能脱离另一方而单独存在。');
INSERT INTO `question_info` VALUES (23, 23, '心', '肝', '脾', '肺', NULL, NULL, 'B', '五行中\"木\"对应肝脏，具有生长、升发、条达舒畅的特性。');
INSERT INTO `question_info` VALUES (24, 24, '推动作用', '温煦作用', '防御作用', '以上都不是', NULL, NULL, 'D', '气具有推动、温煦、防御、固摄、气化、营养等多种作用。');
INSERT INTO `question_info` VALUES (25, 25, '外感性', '季节性', '地域性', '以上都不是', NULL, NULL, 'D', '六淫致病的特点包括外感性、季节性、地域性、相兼性等，\"以上都不是\"不是特点。');
INSERT INTO `question_info` VALUES (26, 26, '舌', '鼻', '目', '耳', NULL, NULL, 'A', '心开窍于舌，舌为心之苗，心气通于舌。');
INSERT INTO `question_info` VALUES (27, 27, '毛', '爪', '唇', '面', NULL, NULL, 'C', '脾其华在唇四白，脾开窍于口。');
INSERT INTO `question_info` VALUES (28, 28, '鼻', '舌', '目', '耳', NULL, NULL, 'A', '肺开窍于鼻，鼻为肺之窍，肺气通于鼻。');
INSERT INTO `question_info` VALUES (29, 29, '舌', '鼻', '前后二阴', '耳', NULL, NULL, 'D', '肾开窍于耳及前后二阴，耳为肾之窍。');
INSERT INTO `question_info` VALUES (30, 30, '心', '肝', '脾', '肺', NULL, NULL, 'B', '怒伤肝，喜伤心，思伤脾，忧伤肺，恐伤肾。');
INSERT INTO `question_info` VALUES (31, 31, '2寸', '3寸', '4寸', '5寸', NULL, NULL, 'B', '足三里位于犊鼻下3寸，胫骨前嵴外1横指处。');
INSERT INTO `question_info` VALUES (32, 32, '头痛', '口眼歪斜', '发热', '牙痛', NULL, NULL, 'C', '合谷穴主治头痛、牙痛、口眼歪斜、发热等多种病症，但一般不主治发热（需辨证使用）。');
INSERT INTO `question_info` VALUES (33, 33, '正确', '错误', NULL, NULL, NULL, NULL, 'A', '针刺深度应根据患者的体型、体质、年龄、针刺部位和病情需要等因素综合考虑。');
INSERT INTO `question_info` VALUES (34, 34, '中府', '尺泽', '孔最', '列缺', NULL, NULL, 'C', '孔最属于手太阴肺经，是肺经的郄穴。注意：此题需确认选项设置。');
INSERT INTO `question_info` VALUES (35, 35, '艾条灸', '艾柱灸', '温针灸', '以上都不是', NULL, NULL, 'D', '艾灸的常用方法包括艾条灸、艾柱灸、温针灸等。');
INSERT INTO `question_info` VALUES (36, 36, '正确', '错误', NULL, NULL, NULL, NULL, 'A', '百会穴位于头顶正中线与两耳尖连线的交点处，是督脉的重要穴位。');
INSERT INTO `question_info` VALUES (37, 37, '心痛', '胃痛', '呕吐', '以上都是', NULL, NULL, 'D', '内关穴是手厥阴心包经的络穴，具有宽胸和胃、宁心安神的功效，主治心痛、胃痛、呕吐等。');
INSERT INTO `question_info` VALUES (38, 38, '滞针', '弯针', '出血', '以上都不是', NULL, NULL, 'D', '针刺的异常情况包括滞针、弯针、断针、晕针、血肿等。');
INSERT INTO `question_info` VALUES (39, 39, '脾经、肝经、肾经', '肝经、脾经、肾经', '脾经、胃经、肾经', '肝经、胃经、肾经', NULL, NULL, 'A', '三阴交是足太阴脾经、足厥阴肝经、足少阴肾经三条阴经的交会穴。');
INSERT INTO `question_info` VALUES (40, 40, '连续波', '疏密波', '断续波', '以上都不是', NULL, NULL, 'D', '电针常用的波形包括连续波、疏密波、断续波等。');
INSERT INTO `question_info` VALUES (41, 41, '审内外', '辨寒热', '以上都是', '以上都不是', NULL, NULL, 'A', '中医诊断学的基本原则包括审内外、察阴阳、辨虚实、别标本等。');
INSERT INTO `question_info` VALUES (42, 42, '正确', '错误', NULL, NULL, NULL, NULL, 'A', '正常脉象具有从容和缓、流利利盈的特点，概括为\"有胃、有神、有根\"。');
INSERT INTO `question_info` VALUES (43, 43, '阴阳', '表里', '寒热', '气血', NULL, NULL, 'D', '八纲辨证是指阴阳、表里、寒热、虚实八纲，不包括气血。');
INSERT INTO `question_info` VALUES (44, 44, '湿热内蕴', '寒湿困脾', '食积停滞', '脾胃虚弱', NULL, NULL, 'A', '舌苔黄腻多见于湿热内蕴证，黄主热，腻主湿。');
INSERT INTO `question_info` VALUES (45, 45, '气虚', '血虚', '阳虚', '以上都是', NULL, NULL, 'D', '面色苍白多见于气虚、血虚、阳虚等虚寒证候。');
INSERT INTO `question_info` VALUES (46, 46, '听声音', '嗅气味', '问症状', '以上都是', NULL, NULL, 'C', '闻诊包括听声音和嗅气味，问症状属于问诊的内容。');
INSERT INTO `question_info` VALUES (47, 47, '寒热', '汗', '二便', '以上都是', NULL, NULL, 'D', '十问歌包括问寒热、问汗、问头身、问二便、问饮食、问胸腹等内容。');
INSERT INTO `question_info` VALUES (48, 48, '一指', '二指', '三指', '四指', NULL, NULL, 'C', '脉诊时医生常用食指、中指、无名指三指按脉，分别称为寸、关、尺三部。');
INSERT INTO `question_info` VALUES (49, 49, '头痛眩晕', '面红目赤', '口苦咽干', '畏寒肢冷', NULL, NULL, 'D', '肝火上炎证主要表现为火热上炎症状，畏寒肢冷属于虚寒证的表现。');
INSERT INTO `question_info` VALUES (50, 50, '正确', '错误', NULL, NULL, NULL, NULL, 'A', '四诊合参是中医诊断的基本原则，要求将望闻问切四种诊法综合运用分析。');

-- ----------------------------
-- Table structure for score
-- ----------------------------
DROP TABLE IF EXISTS `score`;
CREATE TABLE `score`  (
  `id` int NOT NULL AUTO_INCREMENT,
  `user_id` int NOT NULL,
  `exam_arrangement_id` int NOT NULL,
  `score` decimal(5, 2) NOT NULL,
  `status` int NULL DEFAULT 0 COMMENT 'Status 0-Unpublished 1-Published',
  `create_time` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_user_exam`(`user_id` ASC, `exam_arrangement_id` ASC) USING BTREE,
  INDEX `idx_user_id`(`user_id` ASC) USING BTREE,
  INDEX `idx_exam_arrangement_id`(`exam_arrangement_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 35 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of score
-- ----------------------------
INSERT INTO `score` VALUES (31, 10, 23, 60.00, 1, '2025-12-24 12:47:50', '2025-12-24 12:47:50');
INSERT INTO `score` VALUES (32, 10, 25, 80.00, 1, '2025-12-25 01:16:21', '2025-12-25 01:16:21');
INSERT INTO `score` VALUES (34, 10, 30, 60.00, 1, '2025-12-25 04:15:40', '2025-12-25 04:15:40');

-- ----------------------------
-- Table structure for study_statistics
-- ----------------------------
DROP TABLE IF EXISTS `study_statistics`;
CREATE TABLE `study_statistics`  (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '统计ID',
  `user_id` int NOT NULL COMMENT '用户ID',
  `stat_date` date NOT NULL COMMENT '统计日期',
  `category_id` int NULL DEFAULT NULL COMMENT '分类ID（NULL表示全部）',
  `practice_time` int NULL DEFAULT 0 COMMENT '练习时长（分钟）',
  `question_count` int NULL DEFAULT 0 COMMENT '答题数量',
  `correct_count` int NULL DEFAULT 0 COMMENT '正确数量',
  `wrong_count` int NULL DEFAULT 0 COMMENT '错误数量',
  `create_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_user_date_category`(`user_id` ASC, `stat_date` ASC, `category_id` ASC) USING BTREE,
  INDEX `idx_user_id`(`user_id` ASC) USING BTREE,
  INDEX `idx_stat_date`(`stat_date` ASC) USING BTREE,
  INDEX `idx_category_id`(`category_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 31 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '学习统计表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of study_statistics
-- ----------------------------

-- ----------------------------
-- Table structure for user
-- ----------------------------
DROP TABLE IF EXISTS `user`;
CREATE TABLE `user`  (
  `id` int NOT NULL AUTO_INCREMENT,
  `username` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `password` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `email` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `phone` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `role` int NULL DEFAULT 1 COMMENT '用户角色 0-管理员 1-普通用户',
  `status` int NULL DEFAULT 1 COMMENT '用户状态 0-禁用 1-启用',
  `create_time` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `username`(`username` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 10007 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of user
-- ----------------------------
INSERT INTO `user` VALUES (1, 'zhangsan', '$2a$10$mG5gF5tTRXTxs7O/ppsOF.vHf.QZ3ur4I9RodvftYVtuFtleQ5sU6', 'zhangsan@example.com', '13800000001', 1, 1, '2025-11-10 21:03:37', '2025-12-25 04:30:09');
INSERT INTO `user` VALUES (2, 'lisi', '$2a$10$oi8hhH2kAYvYiMImVGGplOYKRFC5XQ5braGi0C5JhrMjaRfNAh0F6', 'lisi@example.com', '13800000002', 1, 1, '2025-11-10 21:03:37', '2025-12-25 04:30:09');
INSERT INTO `user` VALUES (3, 'wangwu', '$2a$10$7kaZbq3jHVjiBkp6Anw7M.ZMH5po.YfAQquyf9a97b3aJdSO5hYFy', 'wangwu@example.com', '13800000003', 1, 1, '2025-11-10 21:03:37', '2025-12-25 04:30:09');
INSERT INTO `user` VALUES (4, 'zhaoliu', '$2a$10$PUuAsTCinE2bT4ZcRAjXmu6wYIE6x55WG.syowGPC94/9AZJAonLe', 'zhaoliu@example.com', '13800000004', 1, 1, '2025-11-10 21:03:37', '2025-12-25 04:30:09');
INSERT INTO `user` VALUES (5, 'retet', '$2a$10$/XDo9pPqHvr1C5WmX9Vue.vptumkjaYHAqeYDLvOntV36uBkoksRS', 'sad@adaaa', '12541412326', 1, 1, '2025-11-10 21:10:12', '2025-12-25 04:30:09');
INSERT INTO `user` VALUES (10, 'hhh', '$2a$10$rSQLc2cuskC4dUyTW04moOCKQeTmgx22QQ2SoFpw3JDaw4OTkKhcO', 'hh@example.com', '15896365245', 1, 1, '2025-11-10 21:15:03', '2025-12-25 01:45:01');
INSERT INTO `user` VALUES (12, 'hf', '$2a$10$DdAwyvikUkEHiZuFZcttC.yqaYjsHjbbBkqTk62xUCwWntlaqhN3W', '123@aa', '12530302020', 1, 1, '2025-11-11 18:50:31', '2025-12-25 04:30:09');
INSERT INTO `user` VALUES (9999, 'admin', '$2a$10$sAvzx5RJFy7pUq5.lcQcEu6nqJuGnxILU5BNv4UoYPNhps15j5FGa', 'admin@example.com', '13852115200', 0, 1, '2025-11-11 00:06:06', '2025-12-23 22:17:22');
INSERT INTO `user` VALUES (10003, 'zy', '$2a$10$NqbsH59JKSmWHxNmXRQBOe35OW3HL7YRKZxgWYv14m82O8V.NzAlu', 'zy@example.com', '19312145263', 1, 1, '2025-12-21 21:30:39', '2025-12-25 04:30:09');
INSERT INTO `user` VALUES (10004, 'ljw', '$2a$10$fmpvPaQ.LIMoIv5H8BT2dOTiDXqD3JZg8/Od3MvIukcADxi/7eaam', 'ljw@example.com', '15232635896', 1, 1, '2025-12-21 21:42:43', '2025-12-25 04:30:09');
INSERT INTO `user` VALUES (10005, 'shmily', '$2a$10$GKtPxWqOKSNieQjrLEyEmeD1EBfKv1GAfus3UZ5QC7DiKNi4eXzEm', 'shmily@gmail.com', '18256582453', 0, 1, '2025-12-24 22:28:14', '2025-12-24 22:42:36');
INSERT INTO `user` VALUES (10006, 'agoni', '$2a$10$cd2xnmqm9.idT.9RRlPGXuDf6UsZi/dsyqiIwcEOE0JCO14BrEw1y', 'agoni@gg.com', '14252369685', 0, 1, '2025-12-24 22:36:33', '2025-12-24 22:36:33');

-- ----------------------------
-- Table structure for user_answer
-- ----------------------------
DROP TABLE IF EXISTS `user_answer`;
CREATE TABLE `user_answer`  (
  `id` int NOT NULL AUTO_INCREMENT,
  `exam_record_id` int NOT NULL,
  `question_id` int NOT NULL,
  `user_answer` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL,
  `correct_answer` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL,
  `is_correct` int NULL DEFAULT 0 COMMENT 'Whether correct 0-Wrong 1-Correct',
  `score` int NULL DEFAULT 0,
  `question_score` int NULL DEFAULT 1,
  `create_time` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_exam_record_id`(`exam_record_id` ASC) USING BTREE,
  INDEX `idx_question_id`(`question_id` ASC) USING BTREE,
  INDEX `idx_is_correct`(`is_correct` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 293 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of user_answer
-- ----------------------------
INSERT INTO `user_answer` VALUES (264, 42, 1, 'A', NULL, NULL, NULL, NULL, '2025-12-24 12:47:29', '2025-12-24 12:47:48');
INSERT INTO `user_answer` VALUES (265, 42, 5, 'A,B,C,D', NULL, NULL, NULL, NULL, '2025-12-24 12:47:29', '2025-12-24 12:47:48');
INSERT INTO `user_answer` VALUES (266, 42, 20, 'B', NULL, NULL, NULL, NULL, '2025-12-24 12:47:48', '2025-12-24 12:47:48');
INSERT INTO `user_answer` VALUES (267, 42, 10, 'A', NULL, NULL, NULL, NULL, '2025-12-24 12:47:48', '2025-12-24 12:47:48');
INSERT INTO `user_answer` VALUES (268, 42, 21, 'A', NULL, NULL, NULL, NULL, '2025-12-24 12:47:48', '2025-12-24 12:47:48');
INSERT INTO `user_answer` VALUES (269, 43, 11, 'D', NULL, NULL, NULL, NULL, '2025-12-25 01:16:19', '2025-12-25 01:16:19');
INSERT INTO `user_answer` VALUES (270, 43, 1, 'A', NULL, NULL, NULL, NULL, '2025-12-25 01:16:19', '2025-12-25 01:16:19');
INSERT INTO `user_answer` VALUES (271, 43, 2, 'C', NULL, NULL, NULL, NULL, '2025-12-25 01:16:19', '2025-12-25 01:16:19');
INSERT INTO `user_answer` VALUES (272, 43, 20, 'A', NULL, NULL, NULL, NULL, '2025-12-25 01:16:20', '2025-12-25 01:16:20');
INSERT INTO `user_answer` VALUES (273, 43, 10, 'A', NULL, NULL, NULL, NULL, '2025-12-25 01:16:20', '2025-12-25 01:16:20');
INSERT INTO `user_answer` VALUES (274, 44, 26, 'A', NULL, NULL, NULL, NULL, '2025-12-25 03:05:34', '2025-12-25 03:06:11');
INSERT INTO `user_answer` VALUES (275, 46, 12, 'A', NULL, NULL, NULL, NULL, '2025-12-25 03:17:52', '2025-12-25 03:17:52');
INSERT INTO `user_answer` VALUES (276, 46, 2, 'C', NULL, NULL, NULL, NULL, '2025-12-25 03:17:52', '2025-12-25 03:17:52');
INSERT INTO `user_answer` VALUES (277, 46, 30, 'B', NULL, NULL, NULL, NULL, '2025-12-25 03:17:52', '2025-12-25 03:17:52');
INSERT INTO `user_answer` VALUES (278, 46, 42, 'A', NULL, NULL, NULL, NULL, '2025-12-25 03:17:52', '2025-12-25 03:17:52');
INSERT INTO `user_answer` VALUES (279, 49, 12, 'A', NULL, NULL, NULL, NULL, '2025-12-25 03:39:23', '2025-12-25 03:39:23');
INSERT INTO `user_answer` VALUES (280, 49, 23, 'B', NULL, NULL, NULL, NULL, '2025-12-25 03:39:23', '2025-12-25 03:39:23');
INSERT INTO `user_answer` VALUES (281, 49, 30, 'B', NULL, NULL, NULL, NULL, '2025-12-25 03:39:23', '2025-12-25 03:39:23');
INSERT INTO `user_answer` VALUES (282, 49, 42, 'A', NULL, NULL, NULL, NULL, '2025-12-25 03:39:23', '2025-12-25 03:39:23');
INSERT INTO `user_answer` VALUES (283, 52, 11, 'C', NULL, NULL, NULL, NULL, '2025-12-25 04:15:22', '2025-12-25 04:15:38');
INSERT INTO `user_answer` VALUES (284, 52, 1, 'B', NULL, NULL, NULL, NULL, '2025-12-25 04:15:22', '2025-12-25 04:15:38');
INSERT INTO `user_answer` VALUES (285, 52, 2, 'B', NULL, NULL, NULL, NULL, '2025-12-25 04:15:22', '2025-12-25 04:15:38');
INSERT INTO `user_answer` VALUES (286, 52, 20, 'A', NULL, NULL, NULL, NULL, '2025-12-25 04:15:23', '2025-12-25 04:15:38');
INSERT INTO `user_answer` VALUES (287, 52, 10, 'A', NULL, NULL, NULL, NULL, '2025-12-25 04:15:23', '2025-12-25 04:15:39');
INSERT INTO `user_answer` VALUES (288, 53, 23, 'B', 'B', 1, 0, NULL, '2025-12-25 05:51:27', '2025-12-25 05:56:23');
INSERT INTO `user_answer` VALUES (289, 53, 2, 'D', 'B', 0, 0, NULL, '2025-12-25 05:51:27', '2025-12-25 05:56:24');
INSERT INTO `user_answer` VALUES (290, 53, 26, 'A', 'A', 1, 0, NULL, '2025-12-25 05:51:27', '2025-12-25 05:56:24');
INSERT INTO `user_answer` VALUES (291, 53, 1, 'A', 'A', 1, 0, NULL, '2025-12-25 05:51:57', '2025-12-25 05:56:23');
INSERT INTO `user_answer` VALUES (292, 53, 48, 'C', 'C', 1, 0, NULL, '2025-12-25 05:51:58', '2025-12-25 05:56:24');

-- ----------------------------
-- Table structure for user_info
-- ----------------------------
DROP TABLE IF EXISTS `user_info`;
CREATE TABLE `user_info`  (
  `id` int NOT NULL AUTO_INCREMENT,
  `user_id` int NOT NULL,
  `real_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `gender` int NULL DEFAULT 0 COMMENT '性别 0-未知 1-男 2-女',
  `avatar` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 22 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of user_info
-- ----------------------------
INSERT INTO `user_info` VALUES (1, 9999, '超级管理员', 1, '25448dd3-9950-4160-815d-6bf304d369eb831fe44e77c78e29411ddf4d6a9cf031.jpg');
INSERT INTO `user_info` VALUES (2, 1, '张三', 0, '84bb2781-fd84-48bd-8180-b3a9bb1f00df微信图片_20250924190304_3836_16.jpg');
INSERT INTO `user_info` VALUES (3, 2, '李四', 0, '2f70957d-6351-4834-8915-3932a29e212200be283988b9686a4ec359c833d26d9e.jpg');
INSERT INTO `user_info` VALUES (4, 3, '王五', 1, 'ea723df7-326b-4f97-b4ee-e2b6ed9dcd55ba7a80e416736ec44185d923224a1171.jpg');
INSERT INTO `user_info` VALUES (5, 4, '赵六', 0, '9c2351e3-6b8d-4ae1-b37f-44047e06105d404312a26de5af6713e779843022267b.jpg');
INSERT INTO `user_info` VALUES (7, 5, 'aaa', 0, 'abf830fa-6ee7-446e-8869-a1c4af1bffb1289a8c7092e333c5f2bc99822cbc14fe.jpg');
INSERT INTO `user_info` VALUES (9, 10, 'hh', 0, 'ea723df7-326b-4f97-b4ee-e2b6ed9dcd55ba7a80e416736ec44185d923224a1171.jpg');
INSERT INTO `user_info` VALUES (11, 12, 'aaa', 1, '95a55ebc-7530-4d31-9668-e9f1ab9974d1微信图片_20240716160959.jpg');
INSERT INTO `user_info` VALUES (16, 10003, 'zhangyuan', 1, 'c9d76a94-3733-4ee5-9ec1-b1e0675d8b7f00be283988b9686a4ec359c833d26d9e.jpg');
INSERT INTO `user_info` VALUES (17, 10004, 'longjingwei', 1, '362f3ff9-c02b-4cf6-9080-61dd0e5f0e94IMG_20250108_232011.jpg');
INSERT INTO `user_info` VALUES (18, 10006, 'agoni', 0, '0c7e4d09-729f-466b-b92c-6f96b5e3f1cd00be283988b9686a4ec359c833d26d9e.jpg');
INSERT INTO `user_info` VALUES (19, 10005, 'shmily', 0, '0dc8e230-374b-4ec2-beea-47979a59f80d831fe44e77c78e29411ddf4d6a9cf031.jpg');
INSERT INTO `user_info` VALUES (20, 10005, 'shmily', 1, '0dc8e230-374b-4ec2-beea-47979a59f80d831fe44e77c78e29411ddf4d6a9cf031.jpg');
INSERT INTO `user_info` VALUES (21, 10, 'hh', 0, 'ea723df7-326b-4f97-b4ee-e2b6ed9dcd55ba7a80e416736ec44185d923224a1171.jpg');

-- ----------------------------
-- Table structure for wrong_questions
-- ----------------------------
DROP TABLE IF EXISTS `wrong_questions`;
CREATE TABLE `wrong_questions`  (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '错题记录ID',
  `user_id` int NOT NULL COMMENT '用户ID',
  `question_id` int NOT NULL COMMENT '题目ID',
  `first_wrong_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '首次错误时间',
  `last_wrong_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '最近错误时间',
  `wrong_count` int NOT NULL DEFAULT 1 COMMENT '错误次数',
  `corrected_count` int NULL DEFAULT 0 COMMENT '改正次数',
  `status` tinyint NOT NULL DEFAULT 1 COMMENT '状态：0-已移除，1-仍需练习，2-已掌握',
  `note` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '学习笔记',
  `create_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_user_question`(`user_id` ASC, `question_id` ASC) USING BTREE,
  INDEX `idx_user_id`(`user_id` ASC) USING BTREE,
  INDEX `idx_question_id`(`question_id` ASC) USING BTREE,
  INDEX `idx_status`(`status` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 59 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '错题本表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of wrong_questions
-- ----------------------------
INSERT INTO `wrong_questions` VALUES (1, 1, 5, '2025-06-15 09:30:00', '2025-06-15 09:30:00', 1, 0, 1, '中药归经理论需要重点复习', '2025-06-15 09:30:00', '2025-06-15 09:30:00');
INSERT INTO `wrong_questions` VALUES (2, 1, 8, '2025-06-15 09:40:00', '2025-06-15 09:40:00', 1, 0, 1, '混淆了麻黄的功效，需要记忆', '2025-06-15 09:40:00', '2025-06-15 09:40:00');
INSERT INTO `wrong_questions` VALUES (3, 1, 9, '2025-06-15 09:50:00', '2025-06-15 09:50:00', 1, 0, 1, '中药炮制目的不熟悉', '2025-06-15 09:50:00', '2025-06-15 09:50:00');
INSERT INTO `wrong_questions` VALUES (4, 2, 3, '2025-06-15 09:25:00', '2025-06-15 09:25:00', 1, 0, 1, '药性与功效对应关系不清', '2025-06-15 09:25:00', '2025-06-15 09:25:00');
INSERT INTO `wrong_questions` VALUES (5, 2, 6, '2025-06-15 09:45:00', '2025-06-15 09:45:00', 1, 0, 1, '人参功效记忆不全面', '2025-06-15 09:45:00', '2025-06-15 09:45:00');
INSERT INTO `wrong_questions` VALUES (6, 2, 9, '2025-06-15 09:55:00', '2025-06-15 09:55:00', 1, 0, 1, '炮制目的理解有误', '2025-06-15 09:55:00', '2025-06-15 09:55:00');
INSERT INTO `wrong_questions` VALUES (7, 1, 13, '2025-07-10 14:20:00', '2025-07-10 14:20:00', 1, 0, 1, '桂枝汤主治证候混淆', '2025-07-10 14:20:00', '2025-07-10 14:20:00');
INSERT INTO `wrong_questions` VALUES (8, 1, 15, '2025-07-10 14:30:00', '2025-07-10 14:30:00', 1, 0, 1, '疏肝解郁方剂记忆不全', '2025-07-10 14:30:00', '2025-07-10 14:30:00');
INSERT INTO `wrong_questions` VALUES (9, 1, 16, '2025-07-10 14:35:00', '2025-07-10 14:35:00', 1, 0, 1, '逍遥散主治不熟悉', '2025-07-10 14:35:00', '2025-07-10 14:35:00');
INSERT INTO `wrong_questions` VALUES (10, 3, 24, '2025-12-10 10:10:00', '2025-12-10 10:10:00', 1, 0, 1, '气的功能需要全面复习', '2025-12-10 10:10:00', '2025-12-10 10:10:00');
INSERT INTO `wrong_questions` VALUES (51, 10, 10, '2025-12-23 23:27:25', '2025-12-23 23:27:25', 1, 0, 1, '考试中答错，已自动加入错题本', '2025-12-23 23:27:27', '2025-12-23 23:27:27');
INSERT INTO `wrong_questions` VALUES (52, 10, 15, '2025-12-23 23:27:26', '2025-12-23 23:27:26', 1, 0, 1, '考试中答错，已自动加入错题本', '2025-12-23 23:27:27', '2025-12-23 23:27:27');
INSERT INTO `wrong_questions` VALUES (53, 10, 1, '2025-12-24 11:28:42', '2025-12-25 05:01:58', 3, 0, 1, '考试中答错，已自动加入错题本', '2025-12-24 11:28:43', '2025-12-25 05:01:58');
INSERT INTO `wrong_questions` VALUES (54, 10, 5, '2025-12-24 11:28:42', '2025-12-24 11:28:42', 1, 0, 1, '考试中答错，已自动加入错题本', '2025-12-24 11:28:44', '2025-12-24 11:28:44');
INSERT INTO `wrong_questions` VALUES (55, 10, 20, '2025-12-24 11:30:40', '2025-12-24 12:47:49', 2, 0, 1, '考试中答错，已自动加入错题本', '2025-12-24 11:30:42', '2025-12-24 12:47:49');
INSERT INTO `wrong_questions` VALUES (56, 10, 21, '2025-12-24 12:47:50', '2025-12-24 20:26:31', 2, 0, 2, '考试中答错，已自动加入错题本', '2025-12-24 12:47:49', '2025-12-24 21:20:57');
INSERT INTO `wrong_questions` VALUES (57, 10, 2, '2025-12-25 01:16:20', '2025-12-25 05:56:25', 3, 1, 1, '考试中答错，已自动加入错题本', '2025-12-25 01:16:20', '2025-12-25 06:10:41');
INSERT INTO `wrong_questions` VALUES (58, 10, 11, '2025-12-25 04:15:39', '2025-12-25 04:15:39', 1, 0, 1, '考试中答错，已自动加入错题本', '2025-12-25 04:15:39', '2025-12-25 04:15:39');

SET FOREIGN_KEY_CHECKS = 1;
