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

 Date: 28/12/2025 23:30:48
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
) ENGINE = InnoDB AUTO_INCREMENT = 41 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of exam_arrangement
-- ----------------------------
INSERT INTO `exam_arrangement` VALUES (37, '2023期末考试', 59, 1, '1406', '2025-12-28 22:18:35', '2025-12-29 00:00:00', 101, 9999, '2025-12-28 22:18:53', '2025-12-28 22:29:57');
INSERT INTO `exam_arrangement` VALUES (38, '2024期末考试', 28, 1, '1407', '2025-12-28 22:19:55', '2025-12-30 00:00:00', 1540, 9999, '2025-12-28 22:20:04', '2025-12-28 22:20:04');
INSERT INTO `exam_arrangement` VALUES (39, '2023模拟考试', 59, 1, '1407', '2025-12-28 22:21:31', '2025-12-29 00:00:00', 98, 9999, '2025-12-28 22:21:38', '2025-12-28 22:30:08');
INSERT INTO `exam_arrangement` VALUES (40, '2024模拟考试', 28, 1, '1406', '2025-12-28 22:21:59', '2025-12-30 00:00:00', 1538, 9999, '2025-12-28 22:22:15', '2025-12-28 22:22:15');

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
) ENGINE = InnoDB AUTO_INCREMENT = 75 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of exam_record
-- ----------------------------
INSERT INTO `exam_record` VALUES (71, 10, 59, '2023', 1, 100, 100, 5, 5, '2025-12-28 22:30:20', '2025-12-28 22:30:52', 32, 1, '2025-12-28 22:30:20', '2025-12-28 22:30:53', 39, 98);
INSERT INTO `exam_record` VALUES (72, 10, 59, '2023', 1, 100, 60, 5, 3, '2025-12-28 22:31:09', '2025-12-28 22:31:30', 20, 1, '2025-12-28 22:31:10', '2025-12-28 22:31:30', 37, 101);
INSERT INTO `exam_record` VALUES (73, 10, 60, '模拟考试', 2, 100, 90, 10, 9, '2025-12-28 22:33:22', '2025-12-28 22:34:07', 45, 1, '2025-12-28 22:33:23', '2025-12-28 22:34:08', NULL, 10);
INSERT INTO `exam_record` VALUES (74, 10, 61, '模拟考试', 2, 100, 50, 10, 5, '2025-12-28 23:29:04', '2025-12-28 23:29:43', 39, 1, '2025-12-28 23:29:04', '2025-12-28 23:29:44', NULL, 10);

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
) ENGINE = InnoDB AUTO_INCREMENT = 45 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '收藏题目表' ROW_FORMAT = DYNAMIC;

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
INSERT INTO `favorite_questions` VALUES (41, 10, 121, '', '', '2025-12-28 20:29:23');
INSERT INTO `favorite_questions` VALUES (42, 10, 85, '', '', '2025-12-28 20:32:51');
INSERT INTO `favorite_questions` VALUES (43, 10, 88, '中药学', '', '2025-12-28 20:33:48');
INSERT INTO `favorite_questions` VALUES (44, 10, 146, '中医基础理论', '来自错题本', '2025-12-28 20:34:27');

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
) ENGINE = InnoDB AUTO_INCREMENT = 151 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '操作日志表' ROW_FORMAT = Dynamic;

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
INSERT INTO `operation_log` VALUES (57, 10, 'hhh', 'EXAM', '考试', '完成考试', 55, '2025', '127.0.0.1', 1, '2025-12-25 07:57:36');
INSERT INTO `operation_log` VALUES (58, 9999, 'admin', 'DELETE', '成绩', '删除成绩', 32, NULL, '127.0.0.1', 1, '2025-12-25 08:06:54');
INSERT INTO `operation_log` VALUES (59, 9999, 'admin', 'DELETE', '成绩', '删除成绩', 31, NULL, '127.0.0.1', 1, '2025-12-25 08:06:56');
INSERT INTO `operation_log` VALUES (60, 9999, 'admin', 'ADD', '试卷', '添加试卷', 46, '2025模拟卷', '127.0.0.1', 1, '2025-12-25 08:14:04');
INSERT INTO `operation_log` VALUES (61, 9999, 'admin', 'ADD', '试卷', '添加试卷', 47, '2025模拟卷', '127.0.0.1', 1, '2025-12-25 08:15:07');
INSERT INTO `operation_log` VALUES (62, 9999, 'admin', 'ADD', '试卷', '添加试卷', 48, 'aa', '127.0.0.1', 1, '2025-12-25 09:54:00');
INSERT INTO `operation_log` VALUES (63, 9999, 'admin', 'DELETE', '试卷', '删除试卷', 47, '2025模拟卷', '127.0.0.1', 1, '2025-12-25 09:54:19');
INSERT INTO `operation_log` VALUES (64, 9999, 'admin', 'DELETE', '试卷', '删除试卷', 46, '2025模拟卷', '127.0.0.1', 1, '2025-12-25 09:54:25');
INSERT INTO `operation_log` VALUES (65, 9999, 'admin', 'DELETE', '试卷', '删除试卷', 48, 'aa', '127.0.0.1', 1, '2025-12-25 09:54:30');
INSERT INTO `operation_log` VALUES (66, 9999, 'admin', 'ADD', '试卷', '添加试卷', 49, '2025模拟卷', '127.0.0.1', 1, '2025-12-25 09:54:52');
INSERT INTO `operation_log` VALUES (67, 9999, 'admin', 'ADD', '考试安排', '添加考试安排', 31, '2025模拟考试', '127.0.0.1', 1, '2025-12-25 09:57:07');
INSERT INTO `operation_log` VALUES (68, 10, 'hhh', 'EXAM', '考试', '完成考试', 56, '2025模拟卷', '127.0.0.1', 1, '2025-12-25 09:57:53');
INSERT INTO `operation_log` VALUES (69, 10, 'hhh', 'PRACTICE_EXAM', '模拟考试', '开始模拟考试', 57, '模拟考试', '127.0.0.1', 1, '2025-12-25 09:58:39');
INSERT INTO `operation_log` VALUES (70, 10, 'hhh', 'EXAM', '考试', '完成考试', 57, '模拟考试', '127.0.0.1', 1, '2025-12-25 09:59:03');
INSERT INTO `operation_log` VALUES (71, NULL, 'admin', 'LOGIN', '用户', '登录失败：用户名或密码错误', NULL, NULL, '127.0.0.1', 0, '2025-12-25 11:28:49');
INSERT INTO `operation_log` VALUES (72, 9999, 'admin', 'LOGIN', '用户', '用户登录', NULL, NULL, '127.0.0.1', 1, '2025-12-25 11:31:20');
INSERT INTO `operation_log` VALUES (73, 10, 'hhh', 'UPDATE', '用户', '修改用户信息', 10, 'hhh', '127.0.0.1', 1, '2025-12-25 12:14:13');
INSERT INTO `operation_log` VALUES (74, 10, 'hhh', 'LOGIN', '用户', '用户登录', NULL, NULL, '127.0.0.1', 1, '2025-12-25 12:18:33');
INSERT INTO `operation_log` VALUES (75, 10, 'hhh', 'LOGIN', '用户', '用户登录', NULL, NULL, '127.0.0.1', 1, '2025-12-25 15:03:35');
INSERT INTO `operation_log` VALUES (76, 9999, 'admin', 'LOGIN', '用户', '用户登录', NULL, NULL, '127.0.0.1', 1, '2025-12-25 17:12:54');
INSERT INTO `operation_log` VALUES (77, 9999, 'admin', 'ADD', '考试安排', '添加考试安排', 32, '2026', '127.0.0.1', 1, '2025-12-25 17:21:06');
INSERT INTO `operation_log` VALUES (78, 10, 'hhh', 'EXAM', '考试', '完成考试', 58, '2025', '127.0.0.1', 1, '2025-12-25 17:23:37');
INSERT INTO `operation_log` VALUES (79, 9999, 'admin', 'LOGIN', '用户', '用户登录', NULL, NULL, '127.0.0.1', 1, '2025-12-26 23:03:21');
INSERT INTO `operation_log` VALUES (80, 9999, 'admin', 'LOGIN', '用户', '用户登录', NULL, NULL, '127.0.0.1', 1, '2025-12-28 00:38:26');
INSERT INTO `operation_log` VALUES (81, 9999, 'admin', 'LOGIN', '用户', '用户登录', NULL, NULL, '127.0.0.1', 1, '2025-12-28 17:02:29');
INSERT INTO `operation_log` VALUES (82, 10, 'hhh', 'LOGIN', '用户', '用户登录', NULL, NULL, '127.0.0.1', 1, '2025-12-28 17:10:19');
INSERT INTO `operation_log` VALUES (83, 9999, 'admin', 'UPDATE', '考试安排', '更新考试安排', 32, '2026', '127.0.0.1', 1, '2025-12-28 18:43:58');
INSERT INTO `operation_log` VALUES (84, 10007, 'hry', 'REGISTER', '用户', '用户注册', NULL, NULL, '127.0.0.1', 1, '2025-12-28 19:07:10');
INSERT INTO `operation_log` VALUES (85, 10007, 'hry', 'LOGIN', '用户', '用户登录', NULL, NULL, '127.0.0.1', 1, '2025-12-28 19:07:23');
INSERT INTO `operation_log` VALUES (86, 10007, 'hry', 'UPDATE', '用户', '修改用户信息', 10007, 'hry', '127.0.0.1', 1, '2025-12-28 19:15:01');
INSERT INTO `operation_log` VALUES (87, 10, 'hhh', 'PRACTICE_EXAM', '模拟考试', '开始模拟考试', 59, '模拟考试', '127.0.0.1', 1, '2025-12-28 19:16:21');
INSERT INTO `operation_log` VALUES (88, 10, 'hhh', 'EXAM', '考试', '完成考试', 59, '模拟考试', '127.0.0.1', 1, '2025-12-28 19:17:42');
INSERT INTO `operation_log` VALUES (89, 9999, 'admin', 'LOGIN', '用户', '用户登录', NULL, NULL, '127.0.0.1', 1, '2025-12-28 19:53:25');
INSERT INTO `operation_log` VALUES (90, 9999, 'admin', 'UPDATE', '用户', '修改用户信息', 10007, 'hry', '127.0.0.1', 1, '2025-12-28 19:54:02');
INSERT INTO `operation_log` VALUES (91, 10008, 'dhy', 'REGISTER', '用户', '用户注册', NULL, NULL, '127.0.0.1', 1, '2025-12-28 19:59:02');
INSERT INTO `operation_log` VALUES (92, 10008, 'dhy', 'LOGIN', '用户', '用户登录', NULL, NULL, '127.0.0.1', 1, '2025-12-28 19:59:22');
INSERT INTO `operation_log` VALUES (93, 10008, 'dhy', 'UPDATE', '用户', '修改用户信息', 10008, 'dhy', '127.0.0.1', 1, '2025-12-28 19:59:44');
INSERT INTO `operation_log` VALUES (94, 10008, 'dhy', 'UPDATE', '用户', '修改用户信息', 10008, 'dhy', '127.0.0.1', 1, '2025-12-28 20:05:56');
INSERT INTO `operation_log` VALUES (95, 10008, 'dhy', 'UPDATE', '用户', '修改用户信息', 10008, 'dhy', '127.0.0.1', 1, '2025-12-28 20:06:10');
INSERT INTO `operation_log` VALUES (96, 10008, 'dhy', 'UPDATE', '用户', '修改用户信息', 10008, 'dhy', '127.0.0.1', 1, '2025-12-28 20:06:21');
INSERT INTO `operation_log` VALUES (97, 9999, 'admin', 'LOGIN', '用户', '用户登录', NULL, NULL, '127.0.0.1', 1, '2025-12-28 20:07:16');
INSERT INTO `operation_log` VALUES (98, 9999, 'admin', 'LOGIN', '用户', '用户登录', NULL, NULL, '127.0.0.1', 1, '2025-12-28 20:07:52');
INSERT INTO `operation_log` VALUES (99, 9999, 'admin', 'UPDATE', '用户', '修改用户信息', 10008, 'dhy', '127.0.0.1', 1, '2025-12-28 20:08:38');
INSERT INTO `operation_log` VALUES (100, 9999, 'admin', 'DELETE', '用户', '删除用户', 10008, 'dhy', '127.0.0.1', 1, '2025-12-28 20:08:51');
INSERT INTO `operation_log` VALUES (101, 9999, 'admin', 'ADD', '试卷', '添加试卷', 52, '2025期末考试', '127.0.0.1', 1, '2025-12-28 20:12:08');
INSERT INTO `operation_log` VALUES (102, 9999, 'admin', 'ADD', '考试安排', '添加考试安排', 33, '2025期末考试', '127.0.0.1', 1, '2025-12-28 20:13:55');
INSERT INTO `operation_log` VALUES (103, 10, 'hhh', 'LOGIN', '用户', '用户登录', NULL, NULL, '127.0.0.1', 1, '2025-12-28 20:14:08');
INSERT INTO `operation_log` VALUES (104, 9999, 'admin', 'LOGIN', '用户', '用户登录', NULL, NULL, '127.0.0.1', 1, '2025-12-28 20:21:04');
INSERT INTO `operation_log` VALUES (105, 9999, 'admin', 'DELETE', '试卷', '删除试卷', 52, '2025期末考试', '127.0.0.1', 1, '2025-12-28 20:21:34');
INSERT INTO `operation_log` VALUES (106, 9999, 'admin', 'DELETE', '考试安排', '删除考试安排', 33, '2025期末考试', '127.0.0.1', 1, '2025-12-28 20:21:44');
INSERT INTO `operation_log` VALUES (107, 9999, 'admin', 'LOGIN', '用户', '用户登录', NULL, NULL, '127.0.0.1', 1, '2025-12-28 20:22:48');
INSERT INTO `operation_log` VALUES (108, 10, 'hhh', 'LOGIN', '用户', '用户登录', NULL, NULL, '127.0.0.1', 1, '2025-12-28 20:23:03');
INSERT INTO `operation_log` VALUES (109, 9999, 'admin', 'UPDATE', '用户', '修改用户信息', 10007, 'hry', '127.0.0.1', 1, '2025-12-28 20:24:08');
INSERT INTO `operation_log` VALUES (110, 9999, 'admin', 'ADD', '分类', '添加分类', 21, '炮制学', '127.0.0.1', 1, '2025-12-28 20:26:11');
INSERT INTO `operation_log` VALUES (111, 9999, 'admin', 'ADD', '试卷', '添加试卷', 53, '2025期末考试试卷', '127.0.0.1', 1, '2025-12-28 20:26:45');
INSERT INTO `operation_log` VALUES (112, 9999, 'admin', 'ADD', '考试安排', '添加考试安排', 34, '2025期末考试', '127.0.0.1', 1, '2025-12-28 20:28:31');
INSERT INTO `operation_log` VALUES (113, 10, 'hhh', 'EXAM', '考试', '完成考试', 60, '2025期末考试试卷', '127.0.0.1', 1, '2025-12-28 20:31:03');
INSERT INTO `operation_log` VALUES (114, 10, 'hhh', 'PRACTICE_EXAM', '模拟考试', '开始模拟考试', 61, '模拟考试', '127.0.0.1', 1, '2025-12-28 20:32:03');
INSERT INTO `operation_log` VALUES (115, 10, 'hhh', 'EXAM', '考试', '完成考试', 61, '模拟考试', '127.0.0.1', 1, '2025-12-28 20:32:43');
INSERT INTO `operation_log` VALUES (116, 10, 'hhh', 'UPDATE', '用户', '修改用户信息', 10, 'hhh', '127.0.0.1', 1, '2025-12-28 20:35:39');
INSERT INTO `operation_log` VALUES (117, 10, 'hhh', 'UPDATE', '用户', '修改用户信息', 10, 'hhh', '127.0.0.1', 1, '2025-12-28 20:35:41');
INSERT INTO `operation_log` VALUES (118, 10, 'hhh', 'UPDATE', '用户', '修改用户信息', 10, 'hhh', '127.0.0.1', 1, '2025-12-28 20:35:55');
INSERT INTO `operation_log` VALUES (119, 9999, 'admin', 'ADD', '考试安排', '添加考试安排', 35, '2025模拟考', '127.0.0.1', 1, '2025-12-28 21:15:37');
INSERT INTO `operation_log` VALUES (120, 10, 'hhh', 'EXAM', '考试', '完成考试', 62, '2025模拟卷', '127.0.0.1', 1, '2025-12-28 21:17:08');
INSERT INTO `operation_log` VALUES (121, 9999, 'admin', 'ADD', '考试安排', '添加考试安排', 36, '2025模拟考2', '127.0.0.1', 1, '2025-12-28 21:18:02');
INSERT INTO `operation_log` VALUES (122, 10, 'hhh', 'EXAM', '考试', '完成考试', 67, '2025模拟卷', '127.0.0.1', 1, '2025-12-28 21:26:33');
INSERT INTO `operation_log` VALUES (123, 10, 'hhh', 'PRACTICE_EXAM', '模拟考试', '开始模拟考试', 68, '模拟考试', '127.0.0.1', 1, '2025-12-28 21:27:27');
INSERT INTO `operation_log` VALUES (124, 10, '', 'PRACTICE_EXAM', '模拟考试', '删除草稿', 68, '中途退出', '127.0.0.1', 1, '2025-12-28 21:27:38');
INSERT INTO `operation_log` VALUES (125, 10, 'hhh', 'PRACTICE_EXAM', '模拟考试', '开始模拟考试', 69, '模拟考试', '127.0.0.1', 1, '2025-12-28 21:29:08');
INSERT INTO `operation_log` VALUES (126, 10, 'hhh', 'EXAM', '考试', '完成考试', 69, '模拟考试', '127.0.0.1', 1, '2025-12-28 21:30:11');
INSERT INTO `operation_log` VALUES (127, 9999, 'admin', 'LOGIN', '用户', '用户登录', NULL, NULL, '127.0.0.1', 1, '2025-12-28 22:09:37');
INSERT INTO `operation_log` VALUES (128, 10, 'hhh', 'LOGIN', '用户', '用户登录', NULL, NULL, '127.0.0.1', 1, '2025-12-28 22:10:15');
INSERT INTO `operation_log` VALUES (129, NULL, 'admin', 'LOGIN', '用户', '登录失败：用户名或密码错误', NULL, NULL, '127.0.0.1', 0, '2025-12-28 22:13:43');
INSERT INTO `operation_log` VALUES (130, 9999, 'admin', 'LOGIN', '用户', '用户登录', NULL, NULL, '127.0.0.1', 1, '2025-12-28 22:13:50');
INSERT INTO `operation_log` VALUES (131, 9999, 'admin', 'DELETE', '考试安排', '删除考试安排', 30, '2025期末考试', '127.0.0.1', 1, '2025-12-28 22:15:27');
INSERT INTO `operation_log` VALUES (132, 9999, 'admin', 'ADD', '考试安排', '添加考试安排', 37, '2023', '127.0.0.1', 1, '2025-12-28 22:18:53');
INSERT INTO `operation_log` VALUES (133, 9999, 'admin', 'UPDATE', '考试安排', '更新考试安排', 37, '2023', '127.0.0.1', 1, '2025-12-28 22:19:26');
INSERT INTO `operation_log` VALUES (134, 9999, 'admin', 'ADD', '考试安排', '添加考试安排', 38, '2024期末考试', '127.0.0.1', 1, '2025-12-28 22:20:04');
INSERT INTO `operation_log` VALUES (135, 9999, 'admin', 'UPDATE', '考试安排', '更新考试安排', 37, '2023期末考试', '127.0.0.1', 1, '2025-12-28 22:20:39');
INSERT INTO `operation_log` VALUES (136, 9999, 'admin', 'ADD', '考试安排', '添加考试安排', 39, '2023模拟考试', '127.0.0.1', 1, '2025-12-28 22:21:37');
INSERT INTO `operation_log` VALUES (137, 9999, 'admin', 'ADD', '考试安排', '添加考试安排', 40, '2024模拟考试', '127.0.0.1', 1, '2025-12-28 22:22:14');
INSERT INTO `operation_log` VALUES (138, 10, 'hhh', 'LOGIN', '用户', '用户登录', NULL, NULL, '127.0.0.1', 1, '2025-12-28 22:22:33');
INSERT INTO `operation_log` VALUES (139, 10, 'hhh', 'EXAM', '考试', '完成考试', 70, '2023', '127.0.0.1', 1, '2025-12-28 22:23:45');
INSERT INTO `operation_log` VALUES (140, 9999, 'admin', 'LOGIN', '用户', '用户登录', NULL, NULL, '127.0.0.1', 1, '2025-12-28 22:24:26');
INSERT INTO `operation_log` VALUES (141, 9999, 'admin', 'DELETE', '试卷', '删除试卷', 27, '2023', '127.0.0.1', 1, '2025-12-28 22:27:52');
INSERT INTO `operation_log` VALUES (142, 9999, 'admin', 'ADD', '试卷', '添加试卷', 59, '2023', '127.0.0.1', 1, '2025-12-28 22:28:13');
INSERT INTO `operation_log` VALUES (143, 9999, 'admin', 'UPDATE', '考试安排', '更新考试安排', 37, '2023期末考试', '127.0.0.1', 1, '2025-12-28 22:29:57');
INSERT INTO `operation_log` VALUES (144, 9999, 'admin', 'UPDATE', '考试安排', '更新考试安排', 39, '2023模拟考试', '127.0.0.1', 1, '2025-12-28 22:30:07');
INSERT INTO `operation_log` VALUES (145, 10, 'hhh', 'EXAM', '考试', '完成考试', 71, '2023', '127.0.0.1', 1, '2025-12-28 22:30:53');
INSERT INTO `operation_log` VALUES (146, 10, 'hhh', 'EXAM', '考试', '完成考试', 72, '2023', '127.0.0.1', 1, '2025-12-28 22:31:30');
INSERT INTO `operation_log` VALUES (147, 10, 'hhh', 'PRACTICE_EXAM', '模拟考试', '开始模拟考试', 73, '模拟考试', '127.0.0.1', 1, '2025-12-28 22:33:23');
INSERT INTO `operation_log` VALUES (148, 10, 'hhh', 'EXAM', '考试', '完成考试', 73, '模拟考试', '127.0.0.1', 1, '2025-12-28 22:34:09');
INSERT INTO `operation_log` VALUES (149, 10, 'hhh', 'PRACTICE_EXAM', '模拟考试', '开始模拟考试', 74, '模拟考试', '127.0.0.1', 1, '2025-12-28 23:29:04');
INSERT INTO `operation_log` VALUES (150, 10, 'hhh', 'EXAM', '考试', '完成考试', 74, '模拟考试', '127.0.0.1', 1, '2025-12-28 23:29:45');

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
) ENGINE = InnoDB AUTO_INCREMENT = 62 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of paper
-- ----------------------------
INSERT INTO `paper` VALUES (28, '2024', '2024', 2, 120, 100, '2025-12-24 15:27:40', '2025-12-24 15:27:40', 9999, 1);
INSERT INTO `paper` VALUES (29, '2025', '2025', 2, 120, 100, '2025-12-24 15:39:52', '2025-12-24 15:39:52', 9999, 1);
INSERT INTO `paper` VALUES (49, '2025模拟卷', '2025模拟卷', 1, 120, 100, '2025-12-25 09:54:52', '2025-12-25 09:54:52', 9999, 1);
INSERT INTO `paper` VALUES (50, '模拟考试', '模拟考试自动组卷', 1, 60, 100, '2025-12-25 09:58:38', '2025-12-25 09:59:03', 10, 1);
INSERT INTO `paper` VALUES (51, '模拟考试', '模拟考试自动组卷', 1, 60, 100, '2025-12-28 19:16:18', '2025-12-28 19:17:42', 10, 1);
INSERT INTO `paper` VALUES (53, '2025期末考试试卷', '2025期末考试试卷', 2, 30, 100, '2025-12-28 20:26:45', '2025-12-28 20:26:45', 9999, 1);
INSERT INTO `paper` VALUES (54, '模拟考试', '模拟考试自动组卷', 1, 10, 100, '2025-12-28 20:32:01', '2025-12-28 20:32:43', 10, 1);
INSERT INTO `paper` VALUES (56, '模拟考试', '模拟考试自动组卷', 1, 10, 100, '2025-12-28 21:28:00', '2025-12-28 21:28:00', 10, 0);
INSERT INTO `paper` VALUES (57, '模拟考试', '模拟考试自动组卷', 1, 10, 100, '2025-12-28 21:28:09', '2025-12-28 21:28:09', 10, 0);
INSERT INTO `paper` VALUES (58, '模拟考试', '模拟考试自动组卷', 1, 10, 100, '2025-12-28 21:29:08', '2025-12-28 21:30:12', 10, 1);
INSERT INTO `paper` VALUES (59, '2023', '2023', 2, 120, 100, '2025-12-28 22:28:14', '2025-12-28 22:28:14', 9999, 1);
INSERT INTO `paper` VALUES (60, '模拟考试', '模拟考试自动组卷', 1, 10, 100, '2025-12-28 22:33:20', '2025-12-28 22:34:08', 10, 1);
INSERT INTO `paper` VALUES (61, '模拟考试', '模拟考试自动组卷', 1, 10, 100, '2025-12-28 23:29:02', '2025-12-28 23:29:44', 10, 1);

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
) ENGINE = InnoDB AUTO_INCREMENT = 352 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of paper_question
-- ----------------------------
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
INSERT INTO `paper_question` VALUES (233, 28, 3, 20, 1);
INSERT INTO `paper_question` VALUES (234, 28, 4, 20, 2);
INSERT INTO `paper_question` VALUES (235, 28, 6, 20, 3);
INSERT INTO `paper_question` VALUES (236, 28, 7, 20, 4);
INSERT INTO `paper_question` VALUES (237, 28, 8, 20, 5);
INSERT INTO `paper_question` VALUES (243, 29, 30, 20, 1);
INSERT INTO `paper_question` VALUES (244, 29, 31, 20, 2);
INSERT INTO `paper_question` VALUES (245, 29, 33, 20, 3);
INSERT INTO `paper_question` VALUES (246, 29, 37, 20, 4);
INSERT INTO `paper_question` VALUES (247, 29, 42, 20, 5);
INSERT INTO `paper_question` VALUES (260, 49, 6, 20, 1);
INSERT INTO `paper_question` VALUES (261, 49, 4, 20, 2);
INSERT INTO `paper_question` VALUES (262, 49, 14, 20, 3);
INSERT INTO `paper_question` VALUES (263, 49, 17, 20, 4);
INSERT INTO `paper_question` VALUES (264, 49, 19, 20, 5);
INSERT INTO `paper_question` VALUES (265, 50, 16, 20, 1);
INSERT INTO `paper_question` VALUES (266, 50, 19, 20, 2);
INSERT INTO `paper_question` VALUES (267, 50, 7, 20, 3);
INSERT INTO `paper_question` VALUES (268, 50, 17, 20, 4);
INSERT INTO `paper_question` VALUES (269, 50, 14, 20, 5);
INSERT INTO `paper_question` VALUES (270, 51, 5, 5, 1);
INSERT INTO `paper_question` VALUES (271, 51, 20, 5, 2);
INSERT INTO `paper_question` VALUES (272, 51, 50, 5, 3);
INSERT INTO `paper_question` VALUES (273, 51, 24, 5, 4);
INSERT INTO `paper_question` VALUES (274, 51, 76, 5, 5);
INSERT INTO `paper_question` VALUES (275, 51, 39, 5, 6);
INSERT INTO `paper_question` VALUES (276, 51, 95, 5, 7);
INSERT INTO `paper_question` VALUES (277, 51, 97, 5, 8);
INSERT INTO `paper_question` VALUES (278, 51, 68, 5, 9);
INSERT INTO `paper_question` VALUES (279, 51, 88, 5, 10);
INSERT INTO `paper_question` VALUES (280, 51, 144, 5, 11);
INSERT INTO `paper_question` VALUES (281, 51, 108, 5, 12);
INSERT INTO `paper_question` VALUES (282, 51, 129, 5, 13);
INSERT INTO `paper_question` VALUES (283, 51, 104, 5, 14);
INSERT INTO `paper_question` VALUES (284, 51, 146, 5, 15);
INSERT INTO `paper_question` VALUES (285, 51, 189, 5, 16);
INSERT INTO `paper_question` VALUES (286, 51, 175, 5, 17);
INSERT INTO `paper_question` VALUES (287, 51, 159, 5, 18);
INSERT INTO `paper_question` VALUES (288, 51, 185, 5, 19);
INSERT INTO `paper_question` VALUES (289, 51, 197, 5, 20);
INSERT INTO `paper_question` VALUES (307, 53, 1, 20, 1);
INSERT INTO `paper_question` VALUES (308, 53, 3, 20, 2);
INSERT INTO `paper_question` VALUES (309, 53, 120, 20, 3);
INSERT INTO `paper_question` VALUES (310, 53, 121, 20, 4);
INSERT INTO `paper_question` VALUES (311, 53, 167, 20, 5);
INSERT INTO `paper_question` VALUES (312, 54, 25, 20, 1);
INSERT INTO `paper_question` VALUES (313, 54, 85, 20, 2);
INSERT INTO `paper_question` VALUES (314, 54, 94, 20, 3);
INSERT INTO `paper_question` VALUES (315, 54, 117, 20, 4);
INSERT INTO `paper_question` VALUES (316, 54, 196, 20, 5);
INSERT INTO `paper_question` VALUES (321, 58, 7, 20, 1);
INSERT INTO `paper_question` VALUES (327, 59, 3, 20, 1);
INSERT INTO `paper_question` VALUES (328, 59, 4, 20, 2);
INSERT INTO `paper_question` VALUES (329, 59, 111, 20, 3);
INSERT INTO `paper_question` VALUES (330, 59, 157, 20, 4);
INSERT INTO `paper_question` VALUES (331, 59, 158, 20, 5);
INSERT INTO `paper_question` VALUES (332, 60, 95, 10, 1);
INSERT INTO `paper_question` VALUES (333, 60, 92, 10, 2);
INSERT INTO `paper_question` VALUES (334, 60, 39, 10, 3);
INSERT INTO `paper_question` VALUES (335, 60, 97, 10, 4);
INSERT INTO `paper_question` VALUES (336, 60, 86, 10, 5);
INSERT INTO `paper_question` VALUES (337, 60, 123, 10, 6);
INSERT INTO `paper_question` VALUES (338, 60, 120, 10, 7);
INSERT INTO `paper_question` VALUES (339, 60, 178, 10, 8);
INSERT INTO `paper_question` VALUES (340, 60, 177, 10, 9);
INSERT INTO `paper_question` VALUES (341, 60, 179, 10, 10);
INSERT INTO `paper_question` VALUES (342, 61, 75, 10, 1);
INSERT INTO `paper_question` VALUES (343, 61, 83, 10, 2);
INSERT INTO `paper_question` VALUES (344, 61, 6, 10, 3);
INSERT INTO `paper_question` VALUES (345, 61, 33, 10, 4);
INSERT INTO `paper_question` VALUES (346, 61, 40, 10, 5);
INSERT INTO `paper_question` VALUES (347, 61, 108, 10, 6);
INSERT INTO `paper_question` VALUES (348, 61, 127, 10, 7);
INSERT INTO `paper_question` VALUES (349, 61, 185, 10, 8);
INSERT INTO `paper_question` VALUES (350, 61, 159, 10, 9);
INSERT INTO `paper_question` VALUES (351, 61, 176, 10, 10);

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
) ENGINE = InnoDB AUTO_INCREMENT = 201 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of question
-- ----------------------------
INSERT INTO `question` VALUES (3, '具有发散风寒作用的药物大多属于何种药性？', 1, '中药学', 2, '药性与功效的关系', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (4, '以下哪味药具有清热解毒的功效？', 1, '中药学', 2, '清热药知识', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (5, '人参最主要、最独特的功效是？', 1, '中药学', 2, '补气药知识', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (6, '麻黄汤的组成药物中不含以下哪味？', 1, '方剂学', 2, '解表剂组成', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (7, '四君子汤的功效核心是？', 1, '方剂学', 1, '补气剂基础方', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (8, '六味地黄丸的主治证型是？', 1, '方剂学', 2, '补肾阴方剂', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (9, '补中益气汤的君药是？', 1, '方剂学', 3, '方剂配伍分析', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (10, '阴阳学说中，\"阴阳互根\"是指？', 1, '中医基础理论', 3, '阴阳相互关系', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (11, '五行中\"木\"对应的脏腑是？', 1, '中医基础理论', 1, '五行脏腑对应', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (12, '心主血脉，开窍于？', 1, '中医基础理论', 1, '五脏与官窍关系', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (13, '脾主运化，其华在？', 1, '中医基础理论', 2, '脾的生理功能', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (14, '肺主气，司呼吸，开窍于？', 1, '中医基础理论', 1, '肺的生理功能', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (15, '肾藏精，主水，开窍于？', 1, '中医基础理论', 1, '肾的生理功能', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (16, '中医认为\"怒\"伤哪个脏腑？', 1, '中医基础理论', 1, '情志与脏腑关系', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (17, '足三里穴位于犊鼻下几寸处？', 1, '针灸学', 2, '常用腧穴定位', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (18, '合谷穴主要不能治疗哪种病症？', 1, '针灸学', 2, '四总穴知识', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (19, '以下哪个穴位不属于手太阴肺经？', 1, '针灸学', 3, '手太阴肺经腧穴', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (20, '内关穴属于哪条经脉？', 1, '针灸学', 2, '心包经腧穴', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (21, '三阴交穴是哪三条经脉的交会穴？', 1, '针灸学', 3, '交会穴知识', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (22, '以下哪项不属于\"八纲辨证\"的内容？', 1, '中医诊断学', 1, '八纲辨证理论', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (23, '舌苔黄腻多见于何种证型？', 1, '中医诊断学', 2, '舌苔诊察', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (24, '面色苍白多见于？', 1, '中医诊断学', 2, '望面色', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (25, '以下哪项不属于\"闻诊\"的内容？', 1, '中医诊断学', 2, '闻诊范围', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (26, '脉诊时，医生应使用哪几指按脉？', 1, '中医诊断学', 1, '脉诊操作', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (27, '肝火上炎证最常见的表现是？', 1, '中医诊断学', 3, '脏腑辨证', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (28, '黄连最核心的功效是？', 1, '中药学', 2, '清热燥湿药', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (30, '以下哪味药不属于发散风寒药？', 1, '中药学', 2, '解表药分类', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (31, '大黄的主要功效是？', 1, '中药学', 2, '泻下药', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (32, '陈皮的主要功效是？', 1, '中药学', 2, '理气药', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (33, '白术最主要的功效是？', 1, '中药学', 2, '补气健脾药', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (34, '酸枣仁的主要功效是？', 1, '中药学', 2, '安神药', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (35, '半夏的主要功效是？', 1, '中药学', 2, '化痰止咳平喘药', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (37, '川芎的主要功效是？', 1, '中药学', 2, '活血化瘀药', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (38, '五味子的主要功效是？', 1, '中药学', 3, '收涩药', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (39, '银翘散主治？', 1, '方剂学', 2, '辛凉解表剂', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (40, '参苓白术散主治？', 1, '方剂学', 2, '补气健脾剂', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (41, '左归丸主治？', 1, '方剂学', 3, '补肾阴方剂', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (42, '吴茱萸汤主治？', 1, '方剂学', 3, '温中散寒剂', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (43, '龙胆泻肝汤主治？', 1, '方剂学', 2, '清脏腑热剂', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (44, '血府逐瘀汤主治？', 1, '方剂学', 3, '活血祛瘀剂', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (45, '独活寄生汤主治？', 1, '方剂学', 3, '祛风湿剂', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (46, '藿香正气散主治？', 1, '方剂学', 2, '祛湿剂', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (47, '茵陈蒿汤主治？', 1, '方剂学', 2, '清利湿热剂', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (48, '五苓散的主要功效是？', 1, '方剂学', 2, '利水渗湿剂', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (49, '平胃散主治？', 1, '方剂学', 2, '燥湿和胃剂', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (50, '清气化痰丸主治？', 1, '方剂学', 2, '清热化痰剂', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (51, '半夏厚朴汤主治？', 1, '方剂学', 3, '理气剂', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (52, '苏子降气汤主治？', 1, '方剂学', 2, '降气平喘剂', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (53, '小建中汤的主要功效是？', 1, '方剂学', 3, '温中补虚剂', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (54, '四逆汤的组成药物中不含？', 1, '方剂学', 2, '回阳救逆剂', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (55, '阳和汤主治？', 1, '方剂学', 3, '温阳补血散寒剂', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (56, '玉女煎主治？', 1, '方剂学', 3, '清胃热滋肾阴剂', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (57, '导赤散主治？', 1, '方剂学', 2, '清脏腑热剂', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (58, '泻白散主治？', 1, '方剂学', 2, '清肺热剂', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (59, '青蒿鳖甲汤主治？', 1, '方剂学', 3, '清虚热剂', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (60, '五行相生关系中，\"木生\"什么？', 1, '中医基础理论', 1, '五行相生关系', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (61, '五行相克关系中，\"木克\"什么？', 1, '中医基础理论', 1, '五行相克关系', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (62, '以下哪项不属于\"六淫\"？', 1, '中医基础理论', 1, '外感病因', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (63, '七情内伤中，\"喜\"过度会损伤？', 1, '中医基础理论', 1, '情志致病', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (64, '痰饮的形成主要与哪脏关系最密切？', 1, '中医基础理论', 2, '病理产物性病因', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (65, '阴偏胜产生的证候是？', 1, '中医基础理论', 3, '阴阳失调病机', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (66, '\"壮水之主，以制阳光\"的治疗方法属于？', 1, '中医基础理论', 3, '治疗原则', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (67, '关元穴位于前正中线上，脐下几寸？', 1, '针灸学', 2, '任脉腧穴定位', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (68, '神门穴属于哪条经脉？', 1, '针灸学', 2, '手少阴心经', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (69, '太冲穴位于足背何处？', 1, '针灸学', 3, '足厥阴肝经腧穴', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (70, '拔罐时留罐时间一般为多少分钟？', 1, '针灸学', 1, '拔罐操作', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (71, '下列哪个是石膏的主治病证？', 1, '中药学', 2, '清热药', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (72, '下列哪个是知母的主治病证？', 1, '中药学', 2, '清热药', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (73, '下列哪个是黄芩的主治病证？', 1, '中药学', 2, '清热药', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (74, '下列哪个是黄柏的主治病证？', 1, '中药学', 2, '清热药', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (75, '下列哪个是生地黄的主治病证？', 1, '中药学', 2, '清热药', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (76, '下列哪个是牡丹皮的主治病证？', 1, '中药学', 2, '清热药', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (77, '下列哪个是连翘的主治病证？', 1, '中药学', 2, '清热药', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (78, '下列哪个是板蓝根的主治病证？', 1, '中药学', 2, '清热药', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (79, '下列哪个是贯众的主治病证？', 1, '中药学', 2, '清热药', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (80, '下列哪个是鱼腥草的主治病证？', 1, '中药学', 2, '清热药', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (81, '下列哪个是射干的主治病证？', 1, '中药学', 2, '清热药', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (82, '下列哪个是白头翁的主治病证？', 1, '中药学', 2, '清热药', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (83, '下列哪个是青蒿的主治病证？', 1, '中药学', 2, '清热药', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (84, '下列哪个是地骨皮的主治病证？', 1, '中药学', 2, '清热药', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (85, '下列哪个是大青叶的主治病证？', 1, '中药学', 2, '清热药', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (86, '下列哪个是野菊花的主治病证？', 1, '中药学', 2, '清热药', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (87, '下列哪个是红藤的主治病证？', 1, '中药学', 2, '清热药', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (88, '下列哪个是败酱草的主治病证？', 1, '中药学', 2, '清热药', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (89, '下列哪个是鸦胆子的主治病证？', 1, '中药学', 2, '清热药', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (90, '下列哪个是重楼的主治病证？', 1, '中药学', 2, '清热药', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (91, '下列哪个是半边莲的主治病证？', 1, '中药学', 2, '清热药', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (92, '下列哪个是白花蛇舌草的主治病证？', 1, '中药学', 2, '清热药', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (93, '下列哪个是穿心莲的主治病证？', 1, '中药学', 2, '清热药', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (94, '下列哪个是秦皮的主治病证？', 1, '中药学', 2, '清热药', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (95, '下列哪个是垂盆草的主治病证？', 1, '中药学', 2, '清热药', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (96, '下列哪个是马勃的主治病证？', 1, '中药学', 2, '清热药', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (97, '下列哪个是锦灯笼的主治病证？', 1, '中药学', 2, '清热药', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (98, '下列哪个是熊胆的主治病证？', 1, '中药学', 2, '清热药', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (99, '下列哪个是白蔹的主治病证？', 1, '中药学', 2, '清热药', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (100, '下列哪个是绿豆的主治病证？', 1, '中药学', 2, '清热药', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (101, '中药的\"五味\"是指哪些味道？', 2, '中药学', 1, '中药五味理论', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (102, '中药炮制的主要目的包括哪些？', 2, '中药学', 3, '中药炮制学', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (103, '中医学理论体系的主要特点包括哪些？', 2, '中医基础理论', 2, '中医基本特点', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (104, '以下哪些属于发散风寒药？', 2, '中药学', 2, '解表药分类', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (105, '以下哪些属于清热药？', 2, '中药学', 2, '清热药分类', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (106, '泻下药的主要功效包括哪些？', 2, '中药学', 2, '泻下药分类', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (107, '以下哪些属于祛风湿药？', 2, '中药学', 3, '祛风湿药', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (108, '以下哪些属于化湿药？', 2, '中药学', 2, '化湿药', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (109, '以下哪些属于利水渗湿药？', 2, '中药学', 2, '利水渗湿药', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (110, '以下哪些属于温里药？', 2, '中药学', 2, '温里药', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (111, '以下哪些属于理气药？', 2, '中药学', 2, '理气药', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (112, '以下哪些属于消食药？', 2, '中药学', 1, '消食药', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (113, '以下哪些属于驱虫药？', 2, '中药学', 2, '驱虫药', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (114, '以下哪些属于止血药？', 2, '中药学', 3, '止血药分类', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (115, '以下哪些属于活血化瘀药？', 2, '中药学', 2, '活血化瘀药', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (116, '以下哪些属于化痰止咳平喘药？', 2, '中药学', 2, '化痰药', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (117, '以下哪些属于安神药？', 2, '中药学', 2, '安神药分类', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (118, '以下哪些属于平肝息风药？', 2, '中药学', 3, '平肝息风药', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (119, '以下哪些属于开窍药？', 2, '中药学', 3, '开窍药', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (120, '以下哪些属于补气药？', 2, '中药学', 2, '补气药', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (121, '以下哪些属于补血药？', 2, '中药学', 2, '补血药', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (122, '以下哪些属于补阳药？', 2, '中药学', 2, '补阳药', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (123, '以下哪些属于补阴药？', 2, '中药学', 2, '补阴药', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (124, '以下哪些属于收涩药？', 2, '中药学', 3, '收涩药', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (125, '以下哪些属于涌吐药？', 2, '中药学', 3, '涌吐药', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (126, '以下哪些属于攻毒杀虫止痒药？', 2, '中药学', 3, '外用药', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (127, '麻黄汤的主要功效包括哪些？', 2, '方剂学', 2, '解表剂', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (128, '桂枝汤的主要功效包括哪些？', 2, '方剂学', 2, '解表剂', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (129, '银翘散的主要功效包括哪些？', 2, '方剂学', 2, '辛凉解表剂', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (130, '犀角地黄汤的主要功效包括哪些？', 2, '方剂学', 3, '清热凉血剂', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (131, '清气化痰丸的主要功效包括哪些？', 2, '方剂学', 2, '清热化痰剂', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (132, '血府逐瘀汤的主要功效包括哪些？', 2, '方剂学', 3, '活血祛瘀剂', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (133, '补中益气汤的主要功效包括哪些？', 2, '方剂学', 2, '补气剂', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (134, '四物汤的主要功效包括哪些？', 2, '方剂学', 1, '补血剂', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (135, '六味地黄丸的主要功效包括哪些？', 2, '方剂学', 2, '补肾阴剂', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (136, '肾气丸的主要功效包括哪些？', 2, '方剂学', 2, '补肾阳剂', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (137, '五脏的生理功能特点包括哪些？', 2, '中医基础理论', 2, '五脏生理', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (138, '六腑的生理功能特点包括哪些？', 2, '中医基础理论', 2, '六腑生理', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (139, '气的生理功能包括哪些？', 2, '中医基础理论', 2, '气的作用', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (140, '血的生理功能包括哪些？', 2, '中医基础理论', 2, '血的作用', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (141, '津液的功能包括哪些？', 2, '中医基础理论', 2, '津液作用', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (142, '足三里穴的主治包括哪些？', 2, '针灸学', 2, '足阳明胃经腧穴', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (143, '合谷穴的主治包括哪些？', 2, '针灸学', 2, '手阳明大肠经腧穴', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (144, '曲池穴的主治包括哪些？', 2, '针灸学', 2, '手阳明大肠经腧穴', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (145, '八纲辨证包括哪些内容？', 2, '中医诊断学', 1, '八纲辨证理论', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (146, '五行中\"水\"对应的脏腑和特性包括哪些？', 2, '中医基础理论', 2, '五行脏腑对应', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (147, '六淫致病的共同特点包括哪些？', 2, '中医基础理论', 3, '六淫致病特点', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (148, '气虚的临床表现包括哪些？', 2, '中医诊断学', 2, '气虚辨证', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (149, '血虚的临床表现包括哪些？', 2, '中医诊断学', 2, '血虚辨证', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (150, '阴虚的临床表现包括哪些？', 2, '中医诊断学', 2, '阴虚辨证', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (151, '中药十八反是指药物的配伍禁忌。', 3, '中药学', 1, '中药配伍禁忌', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (152, '方剂的君臣佐使中，\"臣药\"的作用是辅助君药加强治疗主病或主证。', 3, '方剂学', 1, '方剂配伍理论', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (153, '针刺深度应根据患者的体型、体质和针刺部位而定。', 3, '针灸学', 1, '针刺操作规范', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (154, '百会穴位于头顶正中线与两耳尖连线的交点处。', 3, '针灸学', 1, '头部腧穴定位', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (155, '正常脉象的特点是\"有胃、有神、有根\"。', 3, '中医诊断学', 1, '正常脉象特征', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (156, '中医诊断要求\"四诊合参\"，即望闻问切综合分析。', 3, '中医诊断学', 1, '诊断原则', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (157, '中药四气是指药物的寒、热、温、凉四种药性。', 3, '中药学', 1, '中药药性理论', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (158, '麻黄汤发汗作用强，适用于表实证；桂枝汤发汗作用弱，适用于表虚证。', 3, '方剂学', 2, '解表剂区别', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (159, '人参主要补的是元气，黄芪主要补的是卫气。', 3, '中药学', 2, '补气药区别', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (160, '中医认为心主血脉，肺主气，脾主运化，肝主疏泄，肾主藏精。', 3, '中医基础理论', 1, '五脏生理功能', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (161, '五行中\"木\"对应肝，\"火\"对应心，\"土\"对应脾，\"金\"对应肺，\"水\"对应肾。', 3, '中医基础理论', 1, '五行脏腑对应', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (162, '中医认为\"喜\"伤心，\"怒\"伤肝，\"思\"伤脾，\"忧伤肺，\"恐\"伤肾。', 3, '中医基础理论', 1, '情志与脏腑关系', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (163, '足三里是足阳明胃经的合穴，具有强壮身体的作用。', 3, '针灸学', 1, '足三里穴知识', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (164, '合谷穴属于手阳明大肠经，是四总穴之一。', 3, '针灸学', 1, '合谷穴知识', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (165, '内关穴是手厥阴心包经的络穴，具有宽胸和胃的作用。', 3, '针灸学', 2, '内关穴知识', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (166, '三阴交是脾经、肝经、肾经三条阴经的交会穴。', 3, '针灸学', 2, '交会穴知识', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (167, '脉诊时医生用食指、中指、无名指三指按脉，分别称为寸、关、尺。', 3, '中医诊断学', 1, '脉诊操作', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (168, '舌苔黄腻多见于湿热内蕴证。', 3, '中医诊断学', 2, '舌苔诊察', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (169, '面色苍白多见于虚寒证。', 3, '中医诊断学', 2, '望面色', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (170, '闻诊包括听声音和嗅气味两个方面。', 3, '中医诊断学', 1, '闻诊范围', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (171, '十问歌包括问寒热、问汗、问头身、问二便等内容。', 3, '中医诊断学', 2, '问诊要点', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (172, '八纲辨证是指阴阳、表里、寒热、虚实八种纲领。', 3, '中医诊断学', 1, '八纲辨证理论', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (173, '肝火上炎证主要表现为头痛、面红目赤、口苦咽干等症状。', 3, '中医诊断学', 2, '脏腑辨证', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (174, '人参具有大补元气、补脾益肺、生津养血、安神益智的功效。', 3, '中药学', 2, '人参功效', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (175, '当归是补血药，同时具有活血调经、止痛、润肠通便的作用。', 3, '中药学', 2, '当归功效', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (176, '麻黄具有发汗解表、宣肺平喘、利水消肿的功效。', 3, '中药学', 2, '麻黄功效', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (177, '桂枝具有发汗解肌、温通经脉、助阳化气的作用。', 3, '中药学', 2, '桂枝功效', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (178, '金银花具有清热解毒、疏散风热的功效。', 3, '中药学', 2, '金银花功效', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (179, '大黄具有泻下攻积、清热泻火、凉血解毒、逐瘀通经的作用。', 3, '中药学', 2, '大黄功效', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (180, '白术具有补气健脾、燥湿利水、止汗、安胎的功效。', 3, '中药学', 2, '白术功效', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (181, '四君子汤由人参、白术、茯苓、甘草组成，是补气的基础方。', 3, '方剂学', 1, '四君子汤组成', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (182, '四物汤由当归、川芎、白芍、熟地组成，是补血的基础方。', 3, '方剂学', 1, '四物汤组成', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (183, '六味地黄丸是补肾阴的代表方，主治肾阴虚证。', 3, '方剂学', 2, '六味地黄丸应用', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (184, '逍遥散具有疏肝解郁、养血健脾的功效，主治肝郁血虚脾弱证。', 3, '方剂学', 2, '逍遥散功效', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (185, '补中益气汤具有补中益气、升阳举陷的功效，主治脾胃气虚、气虚下陷证。', 3, '方剂学', 2, '补中益气汤功效', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (186, '归脾汤具有益气补血、健脾养心的功效，主治心脾气血两虚证。', 3, '方剂学', 2, '归脾汤功效', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (187, '龙胆泻肝汤具有泻肝胆实火、清下焦湿热的功效。', 3, '方剂学', 2, '龙胆泻肝汤功效', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (188, '血府逐瘀汤具有活血祛瘀、行气止痛的功效。', 3, '方剂学', 2, '血府逐瘀汤功效', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (189, '阴阳互根是指阴阳相互依存，任何一方都不能脱离另一方而单独存在。', 3, '中医基础理论', 2, '阴阳相互关系', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (190, '五行相生是指木生火、火生土、土生金、金生水、水生木。', 3, '中医基础理论', 1, '五行相生关系', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (191, '五行相克是指木克土、土克水、水克火、火克金、金克木。', 3, '中医基础理论', 1, '五行相克关系', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (192, '六淫是指风、寒、暑、湿、燥、火六种外感病邪。', 3, '中医基础理论', 1, '六淫概念', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (193, '七情是指喜、怒、忧、思、悲、恐、惊七种情志变化。', 3, '中医基础理论', 1, '七情概念', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (194, '气的推动作用是指气可以促进人体的生长发育和各脏腑组织的生理功能。', 3, '中医基础理论', 2, '气的推动作用', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (195, '气具有温煦作用，可以维持人体体温的恒定。', 3, '中医基础理论', 2, '气的温煦作用', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (196, '气的防御作用是指气可以护卫肌表，防御外邪入侵。', 3, '中医基础理论', 2, '气的防御作用', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (197, '气的固摄作用是指气可以固摄血液、津液等液态物质，防止其无故流失。', 3, '中医基础理论', 2, '气的固摄作用', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (198, '气化作用是指在气的运动作用下，脏腑组织产生的各种生理功能活动。', 3, '中医基础理论', 2, '气化作用', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (199, '中医整体观念认为人体是一个有机整体，人与自然环境密切相关。', 3, '中医基础理论', 1, '整体观念', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);
INSERT INTO `question` VALUES (200, '辨证论治是中医诊断和治疗疾病的基本原则。', 3, '中医基础理论', 1, '辨证论治', '2025-12-28 17:28:37', '2025-12-28 17:28:37', 9999, 1);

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
) ENGINE = InnoDB AUTO_INCREMENT = 22 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of question_category
-- ----------------------------
INSERT INTO `question_category` VALUES (1, '中药学', '研究中药的基本理论、性能功效及临床应用', 9999, 1, '2025-11-15 09:00:00', '2025-11-15 09:00:00');
INSERT INTO `question_category` VALUES (2, '方剂学', '研究方剂的组成、功效、主治及临床运用', 9999, 1, '2025-11-15 09:05:00', '2025-11-15 09:05:00');
INSERT INTO `question_category` VALUES (3, '中医基础理论', '研究中医学的基本理论、基本知识和基本思维方法', 9999, 1, '2025-11-15 09:10:00', '2025-11-15 09:10:00');
INSERT INTO `question_category` VALUES (4, '针灸学', '研究经络腧穴理论及针刺、艾灸等操作技术', 9999, 1, '2025-11-15 09:15:00', '2025-11-15 09:15:00');
INSERT INTO `question_category` VALUES (5, '中医诊断学', '研究中医诊察疾病、判断病情的基本方法', 9999, 1, '2025-11-15 09:20:00', '2025-11-15 09:20:00');
INSERT INTO `question_category` VALUES (21, '炮制学', '炮制学', 9999, 1, '2025-12-28 20:26:11', '2025-12-28 20:26:11');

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
) ENGINE = InnoDB AUTO_INCREMENT = 201 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of question_info
-- ----------------------------
INSERT INTO `question_info` VALUES (3, 3, '寒凉', '温热', '平性', '有毒', NULL, NULL, 'B', '发散风寒的药物多属温热之性。');
INSERT INTO `question_info` VALUES (4, 4, '人参', '黄芪', '金银花', '当归', NULL, NULL, 'C', '金银花具有清热解毒、疏散风热的功效。');
INSERT INTO `question_info` VALUES (5, 5, '大补元气', '补脾益肺', '生津养血', '安神益智', NULL, NULL, 'A', '人参最主要、最独特的功效是大补元气。');
INSERT INTO `question_info` VALUES (6, 6, '麻黄', '桂枝', '杏仁', '茯苓', NULL, NULL, 'D', '麻黄汤由麻黄、桂枝、杏仁、甘草四味药组成。');
INSERT INTO `question_info` VALUES (7, 7, '补气健脾', '补血养血', '温阳散寒', '活血化瘀', NULL, NULL, 'A', '四君子汤是补气的基础方，核心功效是益气健脾。');
INSERT INTO `question_info` VALUES (8, 8, '肾阴虚证', '肾阳虚证', '肾气不固证', '肾精不足证', NULL, NULL, 'A', '六味地黄丸是滋补肝肾阴的代表方。');
INSERT INTO `question_info` VALUES (9, 9, '人参', '黄芪', '白术', '当归', NULL, NULL, 'B', '补中益气汤中黄芪为君药。');
INSERT INTO `question_info` VALUES (10, 10, '阴阳相互对立', '阴阳相互依存', '阴阳相互转化', '阴阳相互消长', NULL, NULL, 'B', '阴阳互根是指阴阳相互依存。');
INSERT INTO `question_info` VALUES (11, 11, '心', '肝', '脾', '肺', NULL, NULL, 'B', '五行中\"木\"对应肝脏。');
INSERT INTO `question_info` VALUES (12, 12, '舌', '鼻', '目', '耳', NULL, NULL, 'A', '心开窍于舌。');
INSERT INTO `question_info` VALUES (13, 13, '毛', '爪', '唇', '面', NULL, NULL, 'C', '脾其华在唇四白。');
INSERT INTO `question_info` VALUES (14, 14, '鼻', '舌', '目', '耳', NULL, NULL, 'A', '肺开窍于鼻。');
INSERT INTO `question_info` VALUES (15, 15, '舌', '鼻', '前后二阴', '耳', NULL, NULL, 'D', '肾开窍于耳及前后二阴。');
INSERT INTO `question_info` VALUES (16, 16, '心', '肝', '脾', '肺', NULL, NULL, 'B', '怒伤肝。');
INSERT INTO `question_info` VALUES (17, 17, '2寸', '3寸', '4寸', '5寸', NULL, NULL, 'B', '足三里位于犊鼻下3寸。');
INSERT INTO `question_info` VALUES (18, 18, '头痛', '口眼歪斜', '发热', '牙痛', NULL, NULL, 'C', '合谷穴主治头痛、牙痛、口眼歪斜等，一般不主治发热。');
INSERT INTO `question_info` VALUES (19, 19, '中府', '尺泽', '孔最', '列缺', NULL, NULL, 'C', '孔最属于手太阴肺经，是肺经的郄穴。');
INSERT INTO `question_info` VALUES (20, 20, '手厥阴心包经', '手少阴心经', '手太阴肺经', '手少阳三焦经', NULL, NULL, 'A', '内关穴属于手厥阴心包经。');
INSERT INTO `question_info` VALUES (21, 21, '脾经、肝经、肾经', '肝经、脾经、肾经', '脾经、胃经、肾经', '肝经、胃经、肾经', NULL, NULL, 'A', '三阴交是足太阴脾经、足厥阴肝经、足少阴肾经的交会穴。');
INSERT INTO `question_info` VALUES (22, 22, '阴阳', '表里', '寒热', '气血', NULL, NULL, 'D', '八纲辨证是指阴阳、表里、寒热、虚实八纲。');
INSERT INTO `question_info` VALUES (23, 23, '湿热内蕴', '寒湿困脾', '食积停滞', '脾胃虚弱', NULL, NULL, 'A', '舌苔黄腻多见于湿热内蕴证。');
INSERT INTO `question_info` VALUES (24, 24, '气虚', '血虚', '阳虚', '阴虚', NULL, NULL, 'C', '面色苍白多见于阳虚证。');
INSERT INTO `question_info` VALUES (25, 25, '听声音', '嗅气味', '问症状', '切脉象', NULL, NULL, 'C', '闻诊包括听声音和嗅气味，问症状属于问诊。');
INSERT INTO `question_info` VALUES (26, 26, '一指', '二指', '三指', '四指', NULL, NULL, 'C', '脉诊时医生常用食指、中指、无名指三指按脉。');
INSERT INTO `question_info` VALUES (27, 27, '头痛眩晕', '面红目赤', '口苦咽干', '畏寒肢冷', NULL, NULL, 'D', '肝火上炎证主要表现为火热上炎症状。');
INSERT INTO `question_info` VALUES (28, 28, '清热燥湿', '泻火解毒', '凉血解毒', '滋阴清热', NULL, NULL, 'A', '黄连最核心的功效是清热燥湿。');
INSERT INTO `question_info` VALUES (30, 30, '麻黄', '桂枝', '菊花', '荆芥', NULL, NULL, 'C', '菊花属于发散风热药。');
INSERT INTO `question_info` VALUES (31, 31, '泻下攻积', '清热泻火', '凉血解毒', '活血化瘀', NULL, NULL, 'A', '大黄主要功效是泻下攻积。');
INSERT INTO `question_info` VALUES (32, 32, '理气健脾', '燥湿化痰', '降逆止呕', '消食化积', NULL, NULL, 'A', '陈皮主要功效是理气健脾。');
INSERT INTO `question_info` VALUES (33, 33, '补气健脾', '燥湿利水', '止汗安胎', '敛肺止咳', NULL, NULL, 'A', '白术最主要功效是补气健脾。');
INSERT INTO `question_info` VALUES (34, 34, '养心安神', '疏肝解郁', '清热解毒', '活血化瘀', NULL, NULL, 'A', '酸枣仁主要功效是养心安神。');
INSERT INTO `question_info` VALUES (35, 35, '燥湿化痰', '降逆止呕', '消痞散结', '以上都是', NULL, NULL, 'A', '半夏主要功效是燥湿化痰。');
INSERT INTO `question_info` VALUES (37, 37, '活血行气', '祛风止痛', '补血活血', '凉血止血', NULL, NULL, 'A', '川芎主要功效是活血行气。');
INSERT INTO `question_info` VALUES (38, 38, '敛肺止咳', '涩肠止泻', '生津止渴', '清热燥湿', NULL, NULL, 'A', '五味子主要功效是敛肺止咳。');
INSERT INTO `question_info` VALUES (39, 39, '外感风寒表证', '外感风热表证', '暑湿证', '风寒湿痹', NULL, NULL, 'B', '银翘散主治外感风热表证。');
INSERT INTO `question_info` VALUES (40, 40, '脾胃气虚证', '脾虚湿盛证', '食积证', '寒湿困脾证', NULL, NULL, 'B', '参苓白术散主治脾虚湿盛证。');
INSERT INTO `question_info` VALUES (41, 41, '肾阴虚证', '肾阳虚证', '肾气不固证', '肾精不足证', NULL, NULL, 'A', '左归丸主治肾阴虚证。');
INSERT INTO `question_info` VALUES (42, 42, '胃中虚寒证', '厥阴头痛证', '两者都是', '两者都不是', NULL, NULL, 'C', '吴茱萸汤主治胃中虚寒、厥阴头痛。');
INSERT INTO `question_info` VALUES (43, 43, '肝胆实火上炎证', '肝胆湿热下注证', '两者都是', '两者都不是', NULL, NULL, 'C', '龙胆泻肝汤主治肝胆实火上炎和肝胆湿热下注证。');
INSERT INTO `question_info` VALUES (44, 44, '胸中血瘀证', '头痛', '两者都是', '两者都不是', NULL, NULL, 'C', '血府逐瘀汤主治胸中血瘀证。');
INSERT INTO `question_info` VALUES (45, 45, '痹证日久', '肝肾两虚', '两者都是', '两者都不是', NULL, NULL, 'C', '独活寄生汤主治痹证日久、肝肾两亏。');
INSERT INTO `question_info` VALUES (46, 46, '外感风寒', '内伤湿滞', '两者都是', '两者都不是', NULL, NULL, 'C', '藿香正气散主治外感风寒、内伤湿滞。');
INSERT INTO `question_info` VALUES (47, 47, '湿热黄疸', '寒湿黄疸', '阳黄', '阴黄', NULL, NULL, 'A', '茵陈蒿汤主治湿热黄疸。');
INSERT INTO `question_info` VALUES (48, 48, '利水渗湿', '温阳化气', '两者都是', '两者都不是', NULL, NULL, 'C', '五苓散具有利水渗湿、温阳化气的功效。');
INSERT INTO `question_info` VALUES (49, 49, '湿滞脾胃证', '脾胃虚弱证', '食积证', '寒湿困脾证', NULL, NULL, 'A', '平胃散主治湿滞脾胃证。');
INSERT INTO `question_info` VALUES (50, 50, '痰热咳嗽', '寒痰咳嗽', '湿痰咳嗽', '燥痰咳嗽', NULL, NULL, 'A', '清气化痰丸主治痰热咳嗽。');
INSERT INTO `question_info` VALUES (51, 51, '梅核气', '脏躁', '郁证', '癫证', NULL, NULL, 'A', '半夏厚朴汤主治梅核气。');
INSERT INTO `question_info` VALUES (52, 52, '上实下虚喘咳证', '肺肾气虚证', '肺脾气虚证', '痰湿阻肺证', NULL, NULL, 'A', '苏子降气汤主治上实下虚之喘咳证。');
INSERT INTO `question_info` VALUES (53, 53, '温中补虚', '和里缓急', '两者都是', '两者都不是', NULL, NULL, 'C', '小建中汤具有温中补虚、和里缓急的功效。');
INSERT INTO `question_info` VALUES (54, 54, '甘草', '干姜', '附子', '肉桂', NULL, NULL, 'D', '四逆汤由附子、干姜、甘草组成。');
INSERT INTO `question_info` VALUES (55, 55, '阴疽', '阳证', '半阴半阳证', '寒证', NULL, NULL, 'A', '阳和汤主治阴疽。');
INSERT INTO `question_info` VALUES (56, 56, '胃热阴虚证', '胃火炽盛证', '胃寒证', '胃阴虚证', NULL, NULL, 'A', '玉女煎主治胃热阴虚证。');
INSERT INTO `question_info` VALUES (57, 57, '心经火热证', '小肠实热证', '心火亢盛证', '心肾不交证', NULL, NULL, 'A', '导赤散主治心经火热证。');
INSERT INTO `question_info` VALUES (58, 58, '肺热喘咳证', '痰热阻肺证', '风寒束肺证', '肺阴虚证', NULL, NULL, 'A', '泻白散主治肺热喘咳证。');
INSERT INTO `question_info` VALUES (59, 59, '温病后期阴虚发热证', '内伤发热证', '外感发热证', '阴虚火旺证', NULL, NULL, 'A', '青蒿鳖甲汤主治温病后期阴虚发热证。');
INSERT INTO `question_info` VALUES (60, 60, '火', '土', '金', '水', NULL, NULL, 'A', '五行相生关系中，木生火。');
INSERT INTO `question_info` VALUES (61, 61, '土', '火', '金', '水', NULL, NULL, 'A', '五行相克关系中，木克土。');
INSERT INTO `question_info` VALUES (62, 62, '风', '寒', '暑', '痰', NULL, NULL, 'D', '六淫是指风、寒、暑、湿、燥、火。');
INSERT INTO `question_info` VALUES (63, 63, '心', '肝', '脾', '肺', NULL, NULL, 'A', '喜过度会损伤心气。');
INSERT INTO `question_info` VALUES (64, 64, '心', '肺', '脾', '肾', NULL, NULL, 'C', '痰饮的形成主要与脾的运化功能失常关系最密切。');
INSERT INTO `question_info` VALUES (65, 65, '实寒证', '虚寒证', '实热证', '虚热证', NULL, NULL, 'A', '阴偏胜产生实寒证。');
INSERT INTO `question_info` VALUES (66, 66, '阳病治阴', '阴病治阳', '阳中求阴', '阴中求阳', NULL, NULL, 'A', '\"壮水之主，以制阳光\"是阳病治阴的方法。');
INSERT INTO `question_info` VALUES (67, 67, '脐下3寸', '脐下2寸', '脐下1.5寸', '脐下1寸', NULL, NULL, 'C', '关元穴位于前正中线上，脐下1.5寸。');
INSERT INTO `question_info` VALUES (68, 68, '手少阴心经', '手厥阴心包经', '手太阴肺经', '手少阳三焦经', NULL, NULL, 'A', '神门穴属于手少阴心经。');
INSERT INTO `question_info` VALUES (69, 69, '足背第1、2跖骨间', '足背第2、3跖骨间', '内踝前缘', '外踝前缘', NULL, NULL, 'A', '太冲穴位于足背第1、2跖骨间。');
INSERT INTO `question_info` VALUES (70, 70, '5-10分钟', '10-15分钟', '15-20分钟', '20-30分钟', NULL, NULL, 'B', '留罐时间一般为10-15分钟。');
INSERT INTO `question_info` VALUES (71, 71, '气分实热证', '血分实热证', '阴虚发热证', '湿热证', NULL, NULL, 'A', '石膏主治气分实热证。');
INSERT INTO `question_info` VALUES (72, 72, '气分实热证', '阴虚火旺证', '湿热证', '血热证', NULL, NULL, 'B', '知母主治阴虚火旺证。');
INSERT INTO `question_info` VALUES (73, 73, '上焦湿热', '中焦湿热', '下焦湿热', '少阳湿热', NULL, NULL, 'A', '黄芩主治上焦湿热。');
INSERT INTO `question_info` VALUES (74, 74, '上焦湿热', '中焦湿热', '下焦湿热', '肾经湿热', NULL, NULL, 'C', '黄柏主治下焦湿热。');
INSERT INTO `question_info` VALUES (75, 75, '气分实热', '血分实热', '阴虚火旺', '湿热', NULL, NULL, 'B', '生地黄主治血分实热。');
INSERT INTO `question_info` VALUES (76, 76, '血分实热', '气分实热', '阴虚火旺', '湿热', NULL, NULL, 'A', '牡丹皮主治血分实热。');
INSERT INTO `question_info` VALUES (77, 77, '风热表证', '热毒疮疡', '两者都是', '两者都不是', NULL, NULL, 'C', '连翘主治风热表证和热毒疮疡。');
INSERT INTO `question_info` VALUES (78, 78, '温病发斑', '热毒疮疡', '两者都是', '两者都不是', NULL, NULL, 'C', '板蓝根主治温病发斑和热毒疮疡。');
INSERT INTO `question_info` VALUES (79, 79, '风热感冒', '温毒发斑', '虫积腹痛', '湿热黄疸', NULL, NULL, 'B', '贯众主治温毒发斑。');
INSERT INTO `question_info` VALUES (80, 80, '肺痈吐脓', '热毒疮疡', '两者都是', '两者都不是', NULL, NULL, 'C', '鱼腥草主治肺痈吐脓和热毒疮疡。');
INSERT INTO `question_info` VALUES (81, 81, '咽喉肿痛', '肺痈吐脓', '两者都是', '两者都不是', NULL, NULL, 'C', '射干主治咽喉肿痛和肺痈吐脓。');
INSERT INTO `question_info` VALUES (82, 82, '热毒血痢', '湿热泻痢', '两者都是', '两者都不是', NULL, NULL, 'A', '白头翁主治热毒血痢。');
INSERT INTO `question_info` VALUES (83, 83, '阴虚发热', '温病后期夜热早凉', '两者都是', '两者都不是', NULL, NULL, 'C', '青蒿主治阴虚发热和温病后期夜热早凉。');
INSERT INTO `question_info` VALUES (84, 84, '阴虚发热', '骨蒸潮热', '两者都是', '两者都不是', NULL, NULL, 'C', '地骨皮主治阴虚发热和骨蒸潮热。');
INSERT INTO `question_info` VALUES (85, 85, '温病发斑', '热毒疮疡', '两者都是', '两者都不是', NULL, NULL, 'C', '大青叶主治温病发斑和热毒疮疡。');
INSERT INTO `question_info` VALUES (86, 86, '风热感冒', '热毒疮疡', '痈肿疔毒', '肠痈', NULL, NULL, 'B', '野菊花主治热毒疮疡和痈肿疔毒。');
INSERT INTO `question_info` VALUES (87, 87, '肠痈', '乳痈', '两者都是', '两者都不是', NULL, NULL, 'C', '红藤主治肠痈和乳痈。');
INSERT INTO `question_info` VALUES (88, 88, '肠痈', '肺痈', '两者都是', '两者都不是', NULL, NULL, 'A', '败酱草主治肠痈。');
INSERT INTO `question_info` VALUES (89, 89, '阿米巴痢疾', '疟疾', '两者都是', '两者都不是', NULL, NULL, 'C', '鸦胆子主治阿米巴痢疾和疟疾。');
INSERT INTO `question_info` VALUES (90, 90, '痈肿疔毒', '毒蛇咬伤', '两者都是', '两者都不是', NULL, NULL, 'C', '重楼主治痈肿疔毒和毒蛇咬伤。');
INSERT INTO `question_info` VALUES (91, 91, '毒蛇咬伤', '水肿腹胀', '两者都是', '两者都不是', NULL, NULL, 'C', '半边莲主治毒蛇咬伤和水肿腹胀。');
INSERT INTO `question_info` VALUES (92, 92, '热毒痈肿', '癌肿', '两者都是', '两者都不是', NULL, NULL, 'C', '白花蛇舌草主治热毒痈肿和癌肿。');
INSERT INTO `question_info` VALUES (93, 93, '痈肿疔毒', '咽喉肿痛', '两者都是', '两者都不是', NULL, NULL, 'C', '穿心莲主治痈肿疔毒和咽喉肿痛。');
INSERT INTO `question_info` VALUES (94, 94, '湿热黄疸', '湿热泻痢', '两者都是', '两者都不是', NULL, NULL, 'C', '秦皮主治湿热黄疸和湿热泻痢。');
INSERT INTO `question_info` VALUES (95, 95, '湿热黄疸', '湿热淋证', '两者都是', '两者都不是', NULL, NULL, 'A', '垂盆草主治湿热黄疸。');
INSERT INTO `question_info` VALUES (96, 96, '肺热咳嗽', '咽喉肿痛', '两者都是', '两者都不是', NULL, NULL, 'C', '马勃主治肺热咳嗽和咽喉肿痛。');
INSERT INTO `question_info` VALUES (97, 97, '热毒疮疡', '肺热咳嗽', '两者都是', '两者都不是', NULL, NULL, 'C', '锦灯笼主治热毒疮疡和肺热咳嗽。');
INSERT INTO `question_info` VALUES (98, 98, '热毒疮疡', '肝火目赤', '两者都是', '两者都不是', NULL, NULL, 'C', '熊胆主治热毒疮疡和肝火目赤。');
INSERT INTO `question_info` VALUES (99, 99, '痈肿疮疡', '水火烫伤', '两者都是', '两者都不是', NULL, NULL, 'C', '白蔹主治痈肿疮疡和水火烫伤。');
INSERT INTO `question_info` VALUES (100, 100, '热毒烦渴', '水肿小便不利', '两者都是', '两者都不是', NULL, NULL, 'C', '绿豆主治热毒烦渴和水肿小便不利。');
INSERT INTO `question_info` VALUES (101, 101, '辛甘酸', '甘酸苦辛咸', '酸苦甘辛咸', '辛甘酸苦咸', NULL, NULL, 'D', '五味是指药物的辛、甘、酸、苦、咸五种味道。');
INSERT INTO `question_info` VALUES (102, 102, '降低毒性', '增强疗效', '改变药性', '便于贮藏制剂', NULL, NULL, 'ABCD', '中药炮制目的包括降低毒性、增强疗效、改变药性、便于贮藏制剂。');
INSERT INTO `question_info` VALUES (103, 103, '整体观念', '辨证论治', '同病异治', '异病同治', NULL, NULL, 'AB', '中医学理论体系的主要特点是整体观念和辨证论治。');
INSERT INTO `question_info` VALUES (104, 104, '麻黄', '桂枝', '荆芥', '防风', NULL, NULL, 'ABCD', '麻黄、桂枝、荆芥、防风都属于发散风寒药。');
INSERT INTO `question_info` VALUES (105, 105, '金银花', '连翘', '蒲公英', '板蓝根', NULL, NULL, 'ABCD', '金银花、连翘、蒲公英、板蓝根都属于清热药。');
INSERT INTO `question_info` VALUES (106, 106, '泻下攻积', '清热泻火', '逐瘀通经', '利尿消肿', NULL, NULL, 'ABC', '泻下药主要具有泻下攻积、清热泻火、逐瘀通经等功效。');
INSERT INTO `question_info` VALUES (107, 107, '独活', '威灵仙', '秦艽', '木瓜', NULL, NULL, 'ABCD', '独活、威灵仙、秦艽、木瓜都属于祛风湿药。');
INSERT INTO `question_info` VALUES (108, 108, '苍术', '厚朴', '藿香', '佩兰', NULL, NULL, 'ABCD', '苍术、厚朴、藿香、佩兰都属于化湿药。');
INSERT INTO `question_info` VALUES (109, 109, '茯苓', '薏苡仁', '泽泻', '车前子', NULL, NULL, 'ABCD', '茯苓、薏苡仁、泽泻、车前子都属于利水渗湿药。');
INSERT INTO `question_info` VALUES (110, 110, '附子', '干姜', '肉桂', '吴茱萸', NULL, NULL, 'ABCD', '附子、干姜、肉桂、吴茱萸都属于温里药。');
INSERT INTO `question_info` VALUES (111, 111, '陈皮', '青皮', '枳实', '香附', NULL, NULL, 'ABCD', '陈皮、青皮、枳实、香附都属于理气药。');
INSERT INTO `question_info` VALUES (112, 112, '山楂', '麦芽', '神曲', '鸡内金', NULL, NULL, 'ABCD', '山楂、麦芽、神曲、鸡内金都属于消食药。');
INSERT INTO `question_info` VALUES (113, 113, '使君子', '南瓜子', '槟榔', '贯众', NULL, NULL, 'ABCD', '使君子、南瓜子、槟榔、贯众都属于驱虫药。');
INSERT INTO `question_info` VALUES (114, 114, '小蓟', '地榆', '槐花', '白及', NULL, NULL, 'ABCD', '小蓟、地榆、槐花、白及都属于止血药。');
INSERT INTO `question_info` VALUES (115, 115, '川芎', '延胡索', '丹参', '红花', NULL, NULL, 'ABCD', '川芎、延胡索、丹参、红花都属于活血化瘀药。');
INSERT INTO `question_info` VALUES (116, 116, '半夏', '天南星', '浙贝母', '川贝母', NULL, NULL, 'ABCD', '半夏、天南星、浙贝母、川贝母都属于化痰止咳平喘药。');
INSERT INTO `question_info` VALUES (117, 117, '酸枣仁', '柏子仁', '远志', '合欢皮', NULL, NULL, 'ABCD', '酸枣仁、柏子仁、远志、合欢皮都属于安神药。');
INSERT INTO `question_info` VALUES (118, 118, '羚羊角', '牛黄', '天麻', '钩藤', NULL, NULL, 'ABCD', '羚羊角、牛黄、天麻、钩藤都属于平肝息风药。');
INSERT INTO `question_info` VALUES (119, 119, '麝香', '冰片', '石菖蒲', '苏合香', NULL, NULL, 'ABCD', '麝香、冰片、石菖蒲、苏合香都属于开窍药。');
INSERT INTO `question_info` VALUES (120, 120, '人参', '黄芪', '白术', '山药', NULL, NULL, 'ABCD', '人参、黄芪、白术、山药都属于补气药。');
INSERT INTO `question_info` VALUES (121, 121, '当归', '熟地黄', '白芍', '阿胶', NULL, NULL, 'ABCD', '当归、熟地黄、白芍、阿胶都属于补血药。');
INSERT INTO `question_info` VALUES (122, 122, '鹿茸', '淫羊藿', '杜仲', '续断', NULL, NULL, 'ABCD', '鹿茸、淫羊藿、杜仲、续断都属于补阳药。');
INSERT INTO `question_info` VALUES (123, 123, '北沙参', '麦冬', '百合', '石斛', NULL, NULL, 'ABCD', '北沙参、麦冬、百合、石斛都属于补阴药。');
INSERT INTO `question_info` VALUES (124, 124, '五味子', '乌梅', '山茱萸', '肉豆蔻', NULL, NULL, 'ABCD', '五味子、乌梅、山茱萸、肉豆蔻都属于收涩药。');
INSERT INTO `question_info` VALUES (125, 125, '瓜蒂', '常山', '藜芦', '胆矾', NULL, NULL, 'ABCD', '瓜蒂、常山、藜芦、胆矾都属于涌吐药。');
INSERT INTO `question_info` VALUES (126, 126, '雄黄', '硫黄', '轻粉', '露蜂房', NULL, NULL, 'ABCD', '雄黄、硫黄、轻粉、露蜂房都属于攻毒杀虫止痒药。');
INSERT INTO `question_info` VALUES (127, 127, '发汗解表', '宣肺平喘', '利水消肿', '温经通阳', NULL, NULL, 'ABC', '麻黄汤具有发汗解表、宣肺平喘、利水消肿等功效。');
INSERT INTO `question_info` VALUES (128, 128, '发汗解肌', '温通经脉', '助阳化气', '调和营卫', NULL, NULL, 'ABCD', '桂枝汤具有发汗解肌、温通经脉、助阳化气、调和营卫等功效。');
INSERT INTO `question_info` VALUES (129, 129, '辛凉解表', '清热解毒', '疏散风热', '凉血消肿', NULL, NULL, 'ABCD', '银翘散具有辛凉解表、清热解毒等功效。');
INSERT INTO `question_info` VALUES (130, 130, '清热解毒', '凉血散瘀', '止血', '活血化瘀', NULL, NULL, 'ABCD', '犀角地黄汤具有清热解毒、凉血散瘀等功效。');
INSERT INTO `question_info` VALUES (131, 131, '清热化痰', '止咳平喘', '宽胸散结', '降气止呕', NULL, NULL, 'ABC', '清气化痰丸具有清热化痰、止咳平喘等功效。');
INSERT INTO `question_info` VALUES (132, 132, '活血祛瘀', '行气止痛', '凉血止血', '通经活络', NULL, NULL, 'AB', '血府逐瘀汤具有活血祛瘀、行气止痛等功效。');
INSERT INTO `question_info` VALUES (133, 133, '补中益气', '升阳举陷', '健脾养胃', '益卫固表', NULL, NULL, 'AB', '补中益气汤具有补中益气、升阳举陷等功效。');
INSERT INTO `question_info` VALUES (134, 134, '补血活血', '调经止痛', '养血和血', '温经散寒', NULL, NULL, 'ABCD', '四物汤具有补血活血、调经止痛等功效。');
INSERT INTO `question_info` VALUES (135, 135, '滋补肝肾', '填精益髓', '清热降火', '固精止遗', NULL, NULL, 'ABC', '六味地黄丸具有滋补肝肾、填精益髓等功效。');
INSERT INTO `question_info` VALUES (136, 136, '补肾助阳', '化水行气', '温阳化气', '固精止遗', NULL, NULL, 'ABC', '肾气丸具有补肾助阳、化水行气等功效。');
INSERT INTO `question_info` VALUES (137, 137, '化生和贮藏精气', '藏精而不泻', '满而不能实', '以上都是', NULL, NULL, 'ABCD', '五脏的共同生理特点是化生和贮藏精气。');
INSERT INTO `question_info` VALUES (138, 138, '受盛和传化水谷', '泻而不藏', '实而不能满', '以上都是', NULL, NULL, 'ABCD', '六腑的共同生理特点是受盛和传化水谷。');
INSERT INTO `question_info` VALUES (139, 139, '推动作用', '温煦作用', '防御作用', '固摄作用', NULL, NULL, 'ABCD', '气具有推动、温煦、防御、固摄等多种作用。');
INSERT INTO `question_info` VALUES (140, 140, '营养全身', '化神', '养筋', '以上都是', NULL, NULL, 'AB', '血的主要生理功能是营养全身和化神。');
INSERT INTO `question_info` VALUES (141, 141, '滋润濡养', '化生血液', '调节体温', '以上都是', NULL, NULL, 'AB', '津液的主要功能是滋润濡养和化生血液。');
INSERT INTO `question_info` VALUES (142, 142, '调理脾胃', '补中益气', '强壮身体', '疏肝解郁', NULL, NULL, 'ABC', '足三里穴具有调理脾胃、补中益气、强壮身体等作用。');
INSERT INTO `question_info` VALUES (143, 143, '镇痛', '清热', '疏风解表', '聪耳明目', NULL, NULL, 'AB', '合谷穴的主要作用包括镇痛、清热。');
INSERT INTO `question_info` VALUES (144, 144, '清热解毒', '凉血', '疏风解表', '活血化瘀', NULL, NULL, 'AB', '曲池穴的主要作用包括清热解毒、凉血。');
INSERT INTO `question_info` VALUES (145, 145, '阴阳', '表里', '寒热', '虚实', NULL, NULL, 'ABCD', '八纲辨证包括阴阳、表里、寒热、虚实八种纲领。');
INSERT INTO `question_info` VALUES (146, 146, '肾', '水', '寒', '润下', NULL, NULL, 'ABC', '五行中\"水\"对应肾，特性为寒、润下。');
INSERT INTO `question_info` VALUES (147, 147, '外感性', '季节性', '地域性', '相兼性', NULL, NULL, 'ABCD', '六淫致病的特点包括外感性、季节性、地域性、相兼性。');
INSERT INTO `question_info` VALUES (148, 148, '少气懒言', '神疲乏力', '自汗', '舌淡脉弱', NULL, NULL, 'ABCD', '气虚的临床表现包括少气懒言、神疲乏力、自汗、舌淡脉弱等。');
INSERT INTO `question_info` VALUES (149, 149, '面色苍白或萎黄', '头晕眼花', '心悸失眠', '手足发麻', NULL, NULL, 'ABCD', '血虚的临床表现包括面色苍白或萎黄、头晕眼花、心悸失眠、手足发麻等。');
INSERT INTO `question_info` VALUES (150, 150, '形体消瘦', '口燥咽干', '五心烦热', '盗汗', NULL, NULL, 'ABCD', '阴虚的临床表现包括形体消瘦、口燥咽干、五心烦热、盗汗等。');
INSERT INTO `question_info` VALUES (151, 151, '正确', '错误', NULL, NULL, NULL, NULL, 'A', '中药十八反是指某些药物合用会产生剧烈的毒副作用。');
INSERT INTO `question_info` VALUES (152, 152, '正确', '错误', NULL, NULL, NULL, NULL, 'A', '方剂配伍中，臣药辅助君药加强治疗主病或主证。');
INSERT INTO `question_info` VALUES (153, 153, '正确', '错误', NULL, NULL, NULL, NULL, 'A', '针刺深度应根据患者的体型、体质、年龄、针刺部位等因素综合考虑。');
INSERT INTO `question_info` VALUES (154, 154, '正确', '错误', NULL, NULL, NULL, NULL, 'A', '百会穴位于头顶正中线与两耳尖连线的交点处。');
INSERT INTO `question_info` VALUES (155, 155, '正确', '错误', NULL, NULL, NULL, NULL, 'A', '正常脉象具有从容和缓、流利利盈的特点。');
INSERT INTO `question_info` VALUES (156, 156, '正确', '错误', NULL, NULL, NULL, NULL, 'A', '四诊合参是中医诊断的基本原则。');
INSERT INTO `question_info` VALUES (157, 157, '正确', '错误', NULL, NULL, NULL, NULL, 'A', '四气是指药物的寒、热、温、凉四种药性。');
INSERT INTO `question_info` VALUES (158, 158, '正确', '错误', NULL, NULL, NULL, NULL, 'A', '麻黄汤发汗力强，适用于表实证；桂枝汤发汗力弱，适用于表虚证。');
INSERT INTO `question_info` VALUES (159, 159, '正确', '错误', NULL, NULL, NULL, NULL, 'A', '人参主要补元气，黄芪主要补卫气。');
INSERT INTO `question_info` VALUES (160, 160, '正确', '错误', NULL, NULL, NULL, NULL, 'A', '五脏的主要生理功能是心主血脉，肺主气，脾主运化，肝主疏泄，肾主藏精。');
INSERT INTO `question_info` VALUES (161, 161, '正确', '错误', NULL, NULL, NULL, NULL, 'A', '五行中木对应肝，火对应心，土对应脾，金对应肺，水对应肾。');
INSERT INTO `question_info` VALUES (162, 162, '正确', '错误', NULL, NULL, NULL, NULL, 'A', '喜伤心，怒伤肝，思伤脾，忧伤肺，恐伤肾。');
INSERT INTO `question_info` VALUES (163, 163, '正确', '错误', NULL, NULL, NULL, NULL, 'A', '足三里是足阳明胃经的合穴，具有强壮身体、调理脾胃的作用。');
INSERT INTO `question_info` VALUES (164, 164, '正确', '错误', NULL, NULL, NULL, NULL, 'A', '合谷穴属于手阳明大肠经，是四总穴之一。');
INSERT INTO `question_info` VALUES (165, 165, '正确', '错误', NULL, NULL, NULL, NULL, 'A', '内关穴是手厥阴心包经的络穴，具有宽胸和胃的作用。');
INSERT INTO `question_info` VALUES (166, 166, '正确', '错误', NULL, NULL, NULL, NULL, 'A', '三阴交是脾经、肝经、肾经三条阴经的交会穴。');
INSERT INTO `question_info` VALUES (167, 167, '正确', '错误', NULL, NULL, NULL, NULL, 'A', '脉诊时医生用食指、中指、无名指三指按脉，分别称为寸、关、尺。');
INSERT INTO `question_info` VALUES (168, 168, '正确', '错误', NULL, NULL, NULL, NULL, 'A', '舌苔黄腻多见于湿热内蕴证。');
INSERT INTO `question_info` VALUES (169, 169, '正确', '错误', NULL, NULL, NULL, NULL, 'A', '面色苍白多见于虚寒证。');
INSERT INTO `question_info` VALUES (170, 170, '正确', '错误', NULL, NULL, NULL, NULL, 'A', '闻诊包括听声音和嗅气味两个方面。');
INSERT INTO `question_info` VALUES (171, 171, '正确', '错误', NULL, NULL, NULL, NULL, 'A', '十问歌包括问寒热、问汗、问头身、问二便、问饮食、问胸腹等内容。');
INSERT INTO `question_info` VALUES (172, 172, '正确', '错误', NULL, NULL, NULL, NULL, 'A', '八纲辨证是指阴阳、表里、寒热、虚实八种纲领。');
INSERT INTO `question_info` VALUES (173, 173, '正确', '错误', NULL, NULL, NULL, NULL, 'A', '肝火上炎证主要表现为头痛、面红目赤、口苦咽干等症状。');
INSERT INTO `question_info` VALUES (174, 174, '正确', '错误', NULL, NULL, NULL, NULL, 'A', '人参具有大补元气、补脾益肺、生津养血、安神益智的功效。');
INSERT INTO `question_info` VALUES (175, 175, '正确', '错误', NULL, NULL, NULL, NULL, 'A', '当归是补血药，同时具有活血调经、止痛、润肠通便的作用。');
INSERT INTO `question_info` VALUES (176, 176, '正确', '错误', NULL, NULL, NULL, NULL, 'A', '麻黄具有发汗解表、宣肺平喘、利水消肿的功效。');
INSERT INTO `question_info` VALUES (177, 177, '正确', '错误', NULL, NULL, NULL, NULL, 'A', '桂枝具有发汗解肌、温通经脉、助阳化气的作用。');
INSERT INTO `question_info` VALUES (178, 178, '正确', '错误', NULL, NULL, NULL, NULL, 'A', '金银花具有清热解毒、疏散风热的功效。');
INSERT INTO `question_info` VALUES (179, 179, '正确', '错误', NULL, NULL, NULL, NULL, 'A', '大黄具有泻下攻积、清热泻火、凉血解毒、逐瘀通经的作用。');
INSERT INTO `question_info` VALUES (180, 180, '正确', '错误', NULL, NULL, NULL, NULL, 'A', '白术具有补气健脾、燥湿利水、止汗、安胎的功效。');
INSERT INTO `question_info` VALUES (181, 181, '正确', '错误', NULL, NULL, NULL, NULL, 'A', '四君子汤由人参、白术、茯苓、甘草组成，是补气的基础方。');
INSERT INTO `question_info` VALUES (182, 182, '正确', '错误', NULL, NULL, NULL, NULL, 'A', '四物汤由当归、川芎、白芍、熟地组成，是补血的基础方。');
INSERT INTO `question_info` VALUES (183, 183, '正确', '错误', NULL, NULL, NULL, NULL, 'A', '六味地黄丸是补肾阴的代表方，主治肾阴虚证。');
INSERT INTO `question_info` VALUES (184, 184, '正确', '错误', NULL, NULL, NULL, NULL, 'A', '逍遥散具有疏肝解郁、养血健脾的功效，主治肝郁血虚脾弱证。');
INSERT INTO `question_info` VALUES (185, 185, '正确', '错误', NULL, NULL, NULL, NULL, 'A', '补中益气汤具有补中益气、升阳举陷的功效，主治脾胃气虚、气虚下陷证。');
INSERT INTO `question_info` VALUES (186, 186, '正确', '错误', NULL, NULL, NULL, NULL, 'A', '归脾汤具有益气补血、健脾养心的功效，主治心脾气血两虚证。');
INSERT INTO `question_info` VALUES (187, 187, '正确', '错误', NULL, NULL, NULL, NULL, 'A', '龙胆泻肝汤具有泻肝胆实火、清下焦湿热的功效。');
INSERT INTO `question_info` VALUES (188, 188, '正确', '错误', NULL, NULL, NULL, NULL, 'A', '血府逐瘀汤具有活血祛瘀、行气止痛的功效。');
INSERT INTO `question_info` VALUES (189, 189, '正确', '错误', NULL, NULL, NULL, NULL, 'A', '阴阳互根是指阴阳相互依存，任何一方都不能脱离另一方而单独存在。');
INSERT INTO `question_info` VALUES (190, 190, '正确', '错误', NULL, NULL, NULL, NULL, 'A', '五行相生是指木生火、火生土、土生金、金生水、水生木。');
INSERT INTO `question_info` VALUES (191, 191, '正确', '错误', NULL, NULL, NULL, NULL, 'A', '五行相克是指木克土、土克水、水克火、火克金、金克木。');
INSERT INTO `question_info` VALUES (192, 192, '正确', '错误', NULL, NULL, NULL, NULL, 'A', '六淫是指风、寒、暑、湿、燥、火六种外感病邪。');
INSERT INTO `question_info` VALUES (193, 193, '正确', '错误', NULL, NULL, NULL, NULL, 'A', '七情是指喜、怒、忧、思、悲、恐、惊七种情志变化。');
INSERT INTO `question_info` VALUES (194, 194, '正确', '错误', NULL, NULL, NULL, NULL, 'A', '气的推动作用是指气可以促进人体的生长发育和各脏腑组织的生理功能。');
INSERT INTO `question_info` VALUES (195, 195, '正确', '错误', NULL, NULL, NULL, NULL, 'A', '气具有温煦作用，可以维持人体体温的恒定。');
INSERT INTO `question_info` VALUES (196, 196, '正确', '错误', NULL, NULL, NULL, NULL, 'A', '气的防御作用是指气可以护卫肌表，防御外邪入侵。');
INSERT INTO `question_info` VALUES (197, 197, '正确', '错误', NULL, NULL, NULL, NULL, 'A', '气的固摄作用是指气可以固摄血液、津液等液态物质，防止其无故流失。');
INSERT INTO `question_info` VALUES (198, 198, '正确', '错误', NULL, NULL, NULL, NULL, 'A', '气化作用是指在气的运动作用下，脏腑组织产生的各种生理功能活动。');
INSERT INTO `question_info` VALUES (199, 199, '正确', '错误', NULL, NULL, NULL, NULL, 'A', '中医整体观念认为人体是一个有机整体，人与自然环境密切相关。');
INSERT INTO `question_info` VALUES (200, 200, '正确', '错误', NULL, NULL, NULL, NULL, 'A', '辨证论治是中医诊断和治疗疾病的基本原则。');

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
) ENGINE = InnoDB AUTO_INCREMENT = 44 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of score
-- ----------------------------
INSERT INTO `score` VALUES (42, 10, 39, 100.00, 1, '2025-12-28 22:30:53', '2025-12-28 22:30:53');
INSERT INTO `score` VALUES (43, 10, 37, 60.00, 1, '2025-12-28 22:31:30', '2025-12-28 22:31:30');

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
) ENGINE = InnoDB AUTO_INCREMENT = 10009 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of user
-- ----------------------------
INSERT INTO `user` VALUES (1, 'zhangsan', '$2a$10$mG5gF5tTRXTxs7O/ppsOF.vHf.QZ3ur4I9RodvftYVtuFtleQ5sU6', 'zhangsan@example.com', '13800000001', 1, 1, '2025-11-10 21:03:37', '2025-12-25 04:30:09');
INSERT INTO `user` VALUES (2, 'lisi', '$2a$10$oi8hhH2kAYvYiMImVGGplOYKRFC5XQ5braGi0C5JhrMjaRfNAh0F6', 'lisi@example.com', '13800000002', 1, 1, '2025-11-10 21:03:37', '2025-12-25 04:30:09');
INSERT INTO `user` VALUES (3, 'wangwu', '$2a$10$7kaZbq3jHVjiBkp6Anw7M.ZMH5po.YfAQquyf9a97b3aJdSO5hYFy', 'wangwu@example.com', '13800000003', 1, 1, '2025-11-10 21:03:37', '2025-12-25 04:30:09');
INSERT INTO `user` VALUES (4, 'zhaoliu', '$2a$10$PUuAsTCinE2bT4ZcRAjXmu6wYIE6x55WG.syowGPC94/9AZJAonLe', 'zhaoliu@example.com', '13800000004', 1, 1, '2025-11-10 21:03:37', '2025-12-25 04:30:09');
INSERT INTO `user` VALUES (5, 'retet', '$2a$10$/XDo9pPqHvr1C5WmX9Vue.vptumkjaYHAqeYDLvOntV36uBkoksRS', 'sad@adaaa', '12541412326', 1, 1, '2025-11-10 21:10:12', '2025-12-25 04:30:09');
INSERT INTO `user` VALUES (10, 'hhh', '$2a$10$rSQLc2cuskC4dUyTW04moOCKQeTmgx22QQ2SoFpw3JDaw4OTkKhcO', 'hh@example.com', '15896365245', 1, 1, '2025-11-10 21:15:03', '2025-12-28 20:35:55');
INSERT INTO `user` VALUES (12, 'hf', '$2a$10$DdAwyvikUkEHiZuFZcttC.yqaYjsHjbbBkqTk62xUCwWntlaqhN3W', '123@aa', '12530302020', 1, 1, '2025-11-11 18:50:31', '2025-12-25 04:30:09');
INSERT INTO `user` VALUES (9999, 'admin', '$2a$10$sAvzx5RJFy7pUq5.lcQcEu6nqJuGnxILU5BNv4UoYPNhps15j5FGa', 'admin@example.com', '13852115200', 0, 1, '2025-11-11 00:06:06', '2025-12-23 22:17:22');
INSERT INTO `user` VALUES (10003, 'zy', '$2a$10$NqbsH59JKSmWHxNmXRQBOe35OW3HL7YRKZxgWYv14m82O8V.NzAlu', 'zy@example.com', '19312145263', 1, 1, '2025-12-21 21:30:39', '2025-12-25 04:30:09');
INSERT INTO `user` VALUES (10004, 'ljw', '$2a$10$fmpvPaQ.LIMoIv5H8BT2dOTiDXqD3JZg8/Od3MvIukcADxi/7eaam', 'ljw@example.com', '15232635896', 1, 1, '2025-12-21 21:42:43', '2025-12-25 04:30:09');
INSERT INTO `user` VALUES (10005, 'shmily', '$2a$10$GKtPxWqOKSNieQjrLEyEmeD1EBfKv1GAfus3UZ5QC7DiKNi4eXzEm', 'shmily@gmail.com', '18256582453', 0, 1, '2025-12-24 22:28:14', '2025-12-24 22:42:36');
INSERT INTO `user` VALUES (10006, 'agoni', '$2a$10$cd2xnmqm9.idT.9RRlPGXuDf6UsZi/dsyqiIwcEOE0JCO14BrEw1y', 'agoni@gg.com', '14252369685', 0, 1, '2025-12-24 22:36:33', '2025-12-24 22:36:33');
INSERT INTO `user` VALUES (10007, 'hry', '$2a$10$WI9PHVSYzDY44F7E5a9agOj98kvHQoqoliDgv96ZWrGxT9jo72NRy', 'hry@250.com', '15258586363', 1, 1, '2025-12-28 19:07:10', '2025-12-28 20:24:09');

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
) ENGINE = InnoDB AUTO_INCREMENT = 388 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of user_answer
-- ----------------------------
INSERT INTO `user_answer` VALUES (353, 71, 111, 'A,B,C,D', 'ABCD', 1, 0, NULL, '2025-12-28 22:30:51', '2025-12-28 22:30:51');
INSERT INTO `user_answer` VALUES (354, 71, 111, 'A,B,C,D', 'ABCD', 1, 0, NULL, '2025-12-28 22:30:51', '2025-12-28 22:30:51');
INSERT INTO `user_answer` VALUES (355, 71, 3, 'B', 'B', 1, 0, NULL, '2025-12-28 22:30:52', '2025-12-28 22:30:52');
INSERT INTO `user_answer` VALUES (356, 71, 3, 'B', 'B', 1, 0, NULL, '2025-12-28 22:30:52', '2025-12-28 22:30:52');
INSERT INTO `user_answer` VALUES (357, 71, 157, 'A', 'A', 1, 0, NULL, '2025-12-28 22:30:52', '2025-12-28 22:30:52');
INSERT INTO `user_answer` VALUES (358, 71, 157, 'A', 'A', 1, 0, NULL, '2025-12-28 22:30:52', '2025-12-28 22:30:52');
INSERT INTO `user_answer` VALUES (359, 71, 4, 'C', 'C', 1, 0, NULL, '2025-12-28 22:30:52', '2025-12-28 22:30:52');
INSERT INTO `user_answer` VALUES (360, 71, 4, 'C', 'C', 1, 0, NULL, '2025-12-28 22:30:52', '2025-12-28 22:30:52');
INSERT INTO `user_answer` VALUES (361, 71, 158, 'A', 'A', 1, 0, NULL, '2025-12-28 22:30:52', '2025-12-28 22:30:52');
INSERT INTO `user_answer` VALUES (362, 71, 158, 'A', 'A', 1, 0, NULL, '2025-12-28 22:30:53', '2025-12-28 22:30:53');
INSERT INTO `user_answer` VALUES (363, 72, 111, 'A,B,C', 'ABCD', 0, 0, NULL, '2025-12-28 22:31:28', '2025-12-28 22:31:28');
INSERT INTO `user_answer` VALUES (364, 72, 3, 'B', 'B', 1, 0, NULL, '2025-12-28 22:31:28', '2025-12-28 22:31:28');
INSERT INTO `user_answer` VALUES (365, 72, 157, 'A', 'A', 1, 0, NULL, '2025-12-28 22:31:29', '2025-12-28 22:31:29');
INSERT INTO `user_answer` VALUES (366, 72, 4, 'B', 'C', 0, 0, NULL, '2025-12-28 22:31:29', '2025-12-28 22:31:29');
INSERT INTO `user_answer` VALUES (367, 72, 158, 'A', 'A', 1, 0, NULL, '2025-12-28 22:31:29', '2025-12-28 22:31:29');
INSERT INTO `user_answer` VALUES (368, 73, 123, 'A,B,C,D', 'ABCD', 1, 0, NULL, '2025-12-28 22:33:55', '2025-12-28 22:34:05');
INSERT INTO `user_answer` VALUES (369, 73, 39, 'B', 'B', 1, 0, NULL, '2025-12-28 22:33:55', '2025-12-28 22:34:06');
INSERT INTO `user_answer` VALUES (370, 73, 92, 'C', 'C', 1, 0, NULL, '2025-12-28 22:33:56', '2025-12-28 22:34:06');
INSERT INTO `user_answer` VALUES (371, 73, 95, 'C', 'A', 0, 0, NULL, '2025-12-28 22:33:56', '2025-12-28 22:34:06');
INSERT INTO `user_answer` VALUES (372, 73, 86, 'B', 'B', 1, 0, NULL, '2025-12-28 22:33:56', '2025-12-28 22:34:07');
INSERT INTO `user_answer` VALUES (373, 73, 97, 'C', 'C', 1, 0, NULL, '2025-12-28 22:33:57', '2025-12-28 22:34:07');
INSERT INTO `user_answer` VALUES (374, 73, 120, 'A,B,C,D', 'ABCD', 1, 0, NULL, '2025-12-28 22:33:57', '2025-12-28 22:34:07');
INSERT INTO `user_answer` VALUES (375, 73, 177, 'A', 'A', 1, 0, NULL, '2025-12-28 22:34:05', '2025-12-28 22:34:05');
INSERT INTO `user_answer` VALUES (376, 73, 178, 'A', 'A', 1, 0, NULL, '2025-12-28 22:34:05', '2025-12-28 22:34:05');
INSERT INTO `user_answer` VALUES (377, 73, 179, 'A', 'A', 1, 0, NULL, '2025-12-28 22:34:06', '2025-12-28 22:34:06');
INSERT INTO `user_answer` VALUES (378, 74, 33, 'A', 'A', 1, 10, 10, '2025-12-28 23:29:37', '2025-12-28 23:29:40');
INSERT INTO `user_answer` VALUES (379, 74, 159, 'A', 'A', 1, 10, 10, '2025-12-28 23:29:37', '2025-12-28 23:29:40');
INSERT INTO `user_answer` VALUES (380, 74, 6, 'A', 'D', 0, 0, 10, '2025-12-28 23:29:37', '2025-12-28 23:29:40');
INSERT INTO `user_answer` VALUES (381, 74, 127, 'A,B,C,D', 'ABC', 0, 0, 10, '2025-12-28 23:29:38', '2025-12-28 23:29:41');
INSERT INTO `user_answer` VALUES (382, 74, 108, 'B,A,C,D', 'ABCD', 1, 10, 10, '2025-12-28 23:29:38', '2025-12-28 23:29:41');
INSERT INTO `user_answer` VALUES (383, 74, 83, 'B', 'C', 0, 0, 10, '2025-12-28 23:29:38', '2025-12-28 23:29:41');
INSERT INTO `user_answer` VALUES (384, 74, 40, 'A', 'B', 0, 0, 10, '2025-12-28 23:29:38', '2025-12-28 23:29:41');
INSERT INTO `user_answer` VALUES (385, 74, 75, 'C', 'B', 0, 0, 10, '2025-12-28 23:29:39', '2025-12-28 23:29:42');
INSERT INTO `user_answer` VALUES (386, 74, 185, 'A', 'A', 1, 10, 10, '2025-12-28 23:29:39', '2025-12-28 23:29:42');
INSERT INTO `user_answer` VALUES (387, 74, 176, 'A', 'A', 1, 10, 10, '2025-12-28 23:29:40', '2025-12-28 23:29:40');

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
) ENGINE = InnoDB AUTO_INCREMENT = 28 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of user_info
-- ----------------------------
INSERT INTO `user_info` VALUES (1, 9999, '超级管理员', 1, '25448dd3-9950-4160-815d-6bf304d369eb831fe44e77c78e29411ddf4d6a9cf031.jpg');
INSERT INTO `user_info` VALUES (2, 1, '张三', 0, '84bb2781-fd84-48bd-8180-b3a9bb1f00df微信图片_20250924190304_3836_16.jpg');
INSERT INTO `user_info` VALUES (3, 2, '李四', 0, '2f70957d-6351-4834-8915-3932a29e212200be283988b9686a4ec359c833d26d9e.jpg');
INSERT INTO `user_info` VALUES (4, 3, '王五', 1, 'ea723df7-326b-4f97-b4ee-e2b6ed9dcd55ba7a80e416736ec44185d923224a1171.jpg');
INSERT INTO `user_info` VALUES (5, 4, '赵六', 0, '9c2351e3-6b8d-4ae1-b37f-44047e06105d404312a26de5af6713e779843022267b.jpg');
INSERT INTO `user_info` VALUES (7, 5, 'aaa', 0, 'abf830fa-6ee7-446e-8869-a1c4af1bffb1289a8c7092e333c5f2bc99822cbc14fe.jpg');
INSERT INTO `user_info` VALUES (9, 10, 'hh', 2, '53e7b635-35a3-4adf-b32b-1775042b16cc289a8c7092e333c5f2bc99822cbc14fe.jpg');
INSERT INTO `user_info` VALUES (11, 12, 'aaa', 1, '95a55ebc-7530-4d31-9668-e9f1ab9974d1微信图片_20240716160959.jpg');
INSERT INTO `user_info` VALUES (16, 10003, 'zhangyuan', 1, 'c9d76a94-3733-4ee5-9ec1-b1e0675d8b7f00be283988b9686a4ec359c833d26d9e.jpg');
INSERT INTO `user_info` VALUES (17, 10004, 'longjingwei', 1, '362f3ff9-c02b-4cf6-9080-61dd0e5f0e94IMG_20250108_232011.jpg');
INSERT INTO `user_info` VALUES (18, 10006, 'agoni', 0, '0c7e4d09-729f-466b-b92c-6f96b5e3f1cd00be283988b9686a4ec359c833d26d9e.jpg');
INSERT INTO `user_info` VALUES (20, 10005, 'shmily', 1, '0dc8e230-374b-4ec2-beea-47979a59f80d831fe44e77c78e29411ddf4d6a9cf031.jpg');
INSERT INTO `user_info` VALUES (22, 10, 'hh', 2, '53e7b635-35a3-4adf-b32b-1775042b16cc289a8c7092e333c5f2bc99822cbc14fe.jpg');
INSERT INTO `user_info` VALUES (25, 10007, 'hurenyi', 1, 'c45b2bc7-e4dd-41e6-b845-7d49b3def50a289a8c7092e333c5f2bc99822cbc14fe.jpg');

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
) ENGINE = InnoDB AUTO_INCREMENT = 78 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '错题本表' ROW_FORMAT = DYNAMIC;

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
INSERT INTO `wrong_questions` VALUES (51, 10, 10, '2025-12-23 23:27:25', '2025-12-28 22:23:44', 2, 0, 1, '考试中答错，已自动加入错题本', '2025-12-23 23:27:27', '2025-12-28 22:23:45');
INSERT INTO `wrong_questions` VALUES (52, 10, 15, '2025-12-23 23:27:26', '2025-12-23 23:27:26', 1, 0, 1, '考试中答错，已自动加入错题本', '2025-12-23 23:27:27', '2025-12-23 23:27:27');
INSERT INTO `wrong_questions` VALUES (53, 10, 1, '2025-12-24 11:28:42', '2025-12-25 05:01:58', 3, 0, 1, '考试中答错，已自动加入错题本', '2025-12-24 11:28:43', '2025-12-25 05:01:58');
INSERT INTO `wrong_questions` VALUES (54, 10, 5, '2025-12-24 11:28:42', '2025-12-24 11:28:42', 1, 0, 1, '考试中答错，已自动加入错题本', '2025-12-24 11:28:44', '2025-12-24 11:28:44');
INSERT INTO `wrong_questions` VALUES (55, 10, 20, '2025-12-24 11:30:40', '2025-12-24 12:47:49', 2, 0, 1, '考试中答错，已自动加入错题本', '2025-12-24 11:30:42', '2025-12-24 12:47:49');
INSERT INTO `wrong_questions` VALUES (56, 10, 21, '2025-12-24 12:47:50', '2025-12-24 20:26:31', 2, 0, 2, '考试中答错，已自动加入错题本', '2025-12-24 12:47:49', '2025-12-24 21:20:57');
INSERT INTO `wrong_questions` VALUES (57, 10, 2, '2025-12-25 01:16:20', '2025-12-25 05:56:25', 3, 1, 1, '考试中答错，已自动加入错题本', '2025-12-25 01:16:20', '2025-12-25 06:10:41');
INSERT INTO `wrong_questions` VALUES (58, 10, 11, '2025-12-25 04:15:39', '2025-12-25 04:15:39', 1, 0, 1, '考试中答错，已自动加入错题本', '2025-12-25 04:15:39', '2025-12-25 04:15:39');
INSERT INTO `wrong_questions` VALUES (59, 10, 37, '2025-12-25 07:57:36', '2025-12-25 07:57:36', 1, 0, 1, '考试中答错，已自动加入错题本', '2025-12-25 07:57:36', '2025-12-25 07:57:36');
INSERT INTO `wrong_questions` VALUES (60, 10, 6, '2025-12-25 09:57:51', '2025-12-28 23:29:42', 4, 0, 1, '考试中答错，已自动加入错题本', '2025-12-25 09:57:51', '2025-12-28 23:29:43');
INSERT INTO `wrong_questions` VALUES (61, 10, 17, '2025-12-25 09:57:52', '2025-12-25 17:28:56', 3, 0, 1, '考试中答错，已自动加入错题本', '2025-12-25 09:57:52', '2025-12-25 17:28:56');
INSERT INTO `wrong_questions` VALUES (62, 10, 19, '2025-12-25 09:57:52', '2025-12-28 21:26:32', 4, 0, 1, '考试中答错，已自动加入错题本', '2025-12-25 09:57:52', '2025-12-28 21:26:33');
INSERT INTO `wrong_questions` VALUES (64, 10, 7, '2025-12-25 09:59:02', '2025-12-28 21:30:11', 2, 0, 1, '考试中答错，已自动加入错题本', '2025-12-25 09:59:02', '2025-12-28 21:30:11');
INSERT INTO `wrong_questions` VALUES (65, 10, 24, '2025-12-28 19:17:41', '2025-12-28 19:17:41', 1, 0, 1, '考试中答错，已自动加入错题本', '2025-12-28 19:17:41', '2025-12-28 19:17:41');
INSERT INTO `wrong_questions` VALUES (66, 10, 39, '2025-12-28 19:17:41', '2025-12-28 19:17:41', 1, 0, 1, '考试中答错，已自动加入错题本', '2025-12-28 19:17:41', '2025-12-28 19:17:41');
INSERT INTO `wrong_questions` VALUES (67, 10, 97, '2025-12-28 19:17:41', '2025-12-28 19:17:41', 1, 0, 1, '考试中答错，已自动加入错题本', '2025-12-28 19:17:42', '2025-12-28 19:17:42');
INSERT INTO `wrong_questions` VALUES (68, 10, 144, '2025-12-28 19:17:41', '2025-12-28 19:17:41', 1, 1, 1, '考试中答错，已自动加入错题本', '2025-12-28 19:17:42', '2025-12-28 20:35:02');
INSERT INTO `wrong_questions` VALUES (69, 10, 146, '2025-12-28 19:17:42', '2025-12-28 19:17:42', 1, 0, 2, '考试中答错，已自动加入错题本', '2025-12-28 19:17:42', '2025-12-28 20:34:25');
INSERT INTO `wrong_questions` VALUES (70, 10, 25, '2025-12-28 20:32:42', '2025-12-28 20:34:54', 2, 0, 2, '考试中答错，已自动加入错题本', '2025-12-28 20:32:43', '2025-12-28 20:34:58');
INSERT INTO `wrong_questions` VALUES (71, 10, 4, '2025-12-28 21:17:07', '2025-12-28 22:31:29', 3, 0, 1, '考试中答错，已自动加入错题本', '2025-12-28 21:17:08', '2025-12-28 22:31:30');
INSERT INTO `wrong_questions` VALUES (72, 10, 111, '2025-12-28 22:31:29', '2025-12-28 22:31:29', 1, 0, 1, '考试中答错，已自动加入错题本', '2025-12-28 22:31:30', '2025-12-28 22:31:30');
INSERT INTO `wrong_questions` VALUES (73, 10, 95, '2025-12-28 22:34:07', '2025-12-28 22:34:07', 1, 0, 1, '考试中答错，已自动加入错题本', '2025-12-28 22:34:08', '2025-12-28 22:34:08');
INSERT INTO `wrong_questions` VALUES (74, 10, 75, '2025-12-28 23:29:42', '2025-12-28 23:29:42', 1, 0, 1, '考试中答错，已自动加入错题本', '2025-12-28 23:29:43', '2025-12-28 23:29:43');
INSERT INTO `wrong_questions` VALUES (75, 10, 83, '2025-12-28 23:29:42', '2025-12-28 23:29:42', 1, 0, 1, '考试中答错，已自动加入错题本', '2025-12-28 23:29:43', '2025-12-28 23:29:43');
INSERT INTO `wrong_questions` VALUES (76, 10, 40, '2025-12-28 23:29:43', '2025-12-28 23:29:43', 1, 0, 1, '考试中答错，已自动加入错题本', '2025-12-28 23:29:43', '2025-12-28 23:29:43');
INSERT INTO `wrong_questions` VALUES (77, 10, 127, '2025-12-28 23:29:43', '2025-12-28 23:29:43', 1, 0, 1, '考试中答错，已自动加入错题本', '2025-12-28 23:29:44', '2025-12-28 23:29:44');

SET FOREIGN_KEY_CHECKS = 1;
