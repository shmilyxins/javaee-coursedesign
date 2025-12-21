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

 Date: 21/12/2025 16:54:44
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
) ENGINE = InnoDB AUTO_INCREMENT = 9 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '讨论回复表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of discussion_replies
-- ----------------------------
INSERT INTO `discussion_replies` VALUES (1, 1, 0, 1, '桂枝性温，主要适用于风寒表证，肺热咳喘属于热证，用桂枝会加重病情。', 5, 1, 1, '2025-12-16 20:46:05', '2025-12-16 20:46:05');
INSERT INTO `discussion_replies` VALUES (2, 1, 3, 6, '老师解释得很清楚，受教了！', 1, 0, 1, '2025-12-16 20:46:05', '2025-12-16 20:46:05');
INSERT INTO `discussion_replies` VALUES (3, 2, 0, 6, '原方的比例是等量的，即人参、白术、茯苓、甘草各等分。', 3, 1, 1, '2025-12-16 20:46:05', '2025-12-16 20:46:05');
INSERT INTO `discussion_replies` VALUES (4, 3, 0, 1, '六味地黄丸主要适用于肾阴虚证，包括腰膝酸软、头晕耳鸣、盗汗遗精等症状。', 4, 0, 1, '2025-12-16 20:46:05', '2025-12-16 20:46:05');
INSERT INTO `discussion_replies` VALUES (5, 3, 0, 2, '还可以用于小儿发育迟缓、更年期综合征等属于肾阴虚的情况。', 2, 0, 1, '2025-12-16 20:46:05', '2025-12-16 20:46:05');
INSERT INTO `discussion_replies` VALUES (6, 3, 5, 1, '补充一下，使用时应注意脾胃虚弱、便溏者慎用。', 3, 0, 1, '2025-12-16 20:46:05', '2025-12-16 20:46:05');
INSERT INTO `discussion_replies` VALUES (7, 4, 0, 1, '木克土是正常的生理关系，肝木乘脾土是病理状态。在肝气郁结或肝火旺盛时，会过度克制脾胃，导致脾胃功能失调。', 6, 0, 1, '2025-12-16 20:46:05', '2025-12-16 20:46:05');
INSERT INTO `discussion_replies` VALUES (8, 4, 7, 3, '这就是中医\"见肝之病，知肝传脾，当先实脾\"的理论依据。', 8, 1, 1, '2025-12-16 20:46:05', '2025-12-16 20:46:05');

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
) ENGINE = InnoDB AUTO_INCREMENT = 5 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '讨论主题表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of discussions
-- ----------------------------
INSERT INTO `discussions` VALUES (1, 4, 2, '关于桂枝的疑问', '桂枝为什么不能治疗肺热咳喘？它和麻黄有什么区别？', 25, 3, 2, 0, 1, 1, '2025-12-16 20:46:05', '2025-12-16 20:46:05');
INSERT INTO `discussions` VALUES (2, 6, 3, '四君子汤的组成', '请问四君子汤中四味药的配伍比例是多少？', 18, 1, 1, 0, 1, 1, '2025-12-16 20:46:05', '2025-12-16 20:46:05');
INSERT INTO `discussions` VALUES (3, 12, 4, '六味地黄丸的适应症', '六味地黄丸除了治疗肝肾阴虚，还有其他适应症吗？', 32, 5, 4, 1, 0, 1, '2025-12-16 20:46:05', '2025-12-16 20:46:05');
INSERT INTO `discussions` VALUES (4, 15, 2, '五行学说的理解', '五行中木克土，但在临床上为什么说肝木乘脾土？', 45, 8, 6, 0, 0, 1, '2025-12-16 20:46:05', '2025-12-16 20:46:05');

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
) ENGINE = InnoDB AUTO_INCREMENT = 6 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of exam_arrangement
-- ----------------------------
INSERT INTO `exam_arrangement` VALUES (2, '中药学专项练习', 2, 0, '实验楼102', '2025-11-01 13:00:00', '2025-11-01 15:00:00', 120, 12, '2025-11-11 16:09:28', '2025-11-22 21:39:57');
INSERT INTO `exam_arrangement` VALUES (3, '2025中医药知识测试', 1, 1, '立德楼2407机房', '2025-12-21 08:00:00', '2025-12-25 10:00:00', 44760, 9999, '2025-11-22 21:47:09', '2025-12-21 16:52:42');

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
) ENGINE = InnoDB AUTO_INCREMENT = 9 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of exam_record
-- ----------------------------
INSERT INTO `exam_record` VALUES (1, 2, 1, '中医药基础知识测试卷', 1, 100, 85, 12, 10, '2025-11-01 09:00:00', '2025-11-01 09:55:00', 3300, 2, '2025-11-23 00:10:13', '2025-11-23 00:10:13', NULL, NULL);
INSERT INTO `exam_record` VALUES (2, 3, 1, '中医药基础知识测试卷', 1, 100, 92, 12, 11, '2025-11-01 09:05:00', '2025-11-01 09:58:00', 3180, 2, '2025-11-23 00:10:13', '2025-11-23 00:10:13', NULL, NULL);
INSERT INTO `exam_record` VALUES (3, 4, 1, '中医药基础知识测试卷', 1, 100, 78, 12, 9, '2025-11-01 09:10:00', '2025-11-01 10:00:00', 3000, 2, '2025-11-23 00:10:13', '2025-11-23 00:10:13', NULL, NULL);
INSERT INTO `exam_record` VALUES (4, 2, 2, '中药学专项练习卷', 2, 100, 95, 10, 9, '2025-11-02 14:00:00', '2025-11-02 14:40:00', 2400, 2, '2025-11-23 00:10:13', '2025-11-23 00:10:13', NULL, NULL);
INSERT INTO `exam_record` VALUES (5, 5, 2, '中药学专项练习卷', 2, 100, 87, 10, 8, '2025-11-02 14:15:00', '2025-11-02 14:55:00', 2400, 2, '2025-11-23 00:10:13', '2025-11-23 10:31:20', NULL, NULL);
INSERT INTO `exam_record` VALUES (7, 1, 1, 'ew', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2025-11-23 18:27:05', '2025-11-23 18:27:05', NULL, NULL);
INSERT INTO `exam_record` VALUES (8, 10, 1, '中医药基础知识测试卷', 1, 100, NULL, 0, 0, '2025-12-21 16:34:11', NULL, 0, 0, '2025-12-21 16:34:12', '2025-12-21 16:34:12', 3, 44760);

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
) ENGINE = InnoDB AUTO_INCREMENT = 7 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '收藏题目表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of favorite_questions
-- ----------------------------
INSERT INTO `favorite_questions` VALUES (1, 2, 1, '解表药', '重点药物，需要牢记', '2025-12-16 20:46:05');
INSERT INTO `favorite_questions` VALUES (2, 2, 5, '清热药', '常用清热药物', '2025-12-16 20:46:05');
INSERT INTO `favorite_questions` VALUES (3, 3, 6, '补益剂', '基础方剂，很重要', '2025-12-16 20:46:05');
INSERT INTO `favorite_questions` VALUES (4, 3, 13, '补血药', '妇科要药', '2025-12-16 20:46:05');
INSERT INTO `favorite_questions` VALUES (5, 4, 15, '基础理论', '五行学说基础', '2025-12-16 20:46:05');
INSERT INTO `favorite_questions` VALUES (6, 4, 14, '基础知识', '中药四气是基础', '2025-12-16 20:46:05');

-- ----------------------------
-- Table structure for operation_logs
-- ----------------------------
DROP TABLE IF EXISTS `operation_logs`;
CREATE TABLE `operation_logs`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '日志ID',
  `user_id` int NULL DEFAULT NULL COMMENT '操作用户ID',
  `module` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '操作模块',
  `operation` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '操作类型',
  `description` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '操作描述',
  `request_method` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '请求方法',
  `request_url` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '请求URL',
  `request_params` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '请求参数',
  `response_result` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '响应结果',
  `ip_address` varchar(45) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT 'IP地址',
  `user_agent` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '浏览器信息',
  `execution_time` int NULL DEFAULT 0 COMMENT '执行时长（毫秒）',
  `status` tinyint NULL DEFAULT 1 COMMENT '执行状态：0-失败，1-成功',
  `create_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '操作时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_user_id`(`user_id` ASC) USING BTREE,
  INDEX `idx_module`(`module` ASC) USING BTREE,
  INDEX `idx_operation`(`operation` ASC) USING BTREE,
  INDEX `idx_create_time`(`create_time` ASC) USING BTREE,
  INDEX `idx_status`(`status` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '操作日志表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of operation_logs
-- ----------------------------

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
) ENGINE = InnoDB AUTO_INCREMENT = 5 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of paper
-- ----------------------------
INSERT INTO `paper` VALUES (1, '中医药基础知识测试卷', '包含中药学、方剂学等基础知识', 2, 60, 100, '2025-11-11 16:08:29', '2025-11-22 19:46:49', 1, 1);
INSERT INTO `paper` VALUES (2, '中药学专项练习卷', '专门针对中药学知识点的练习', 2, 45, 100, '2025-11-11 16:08:29', '2025-11-11 16:08:29', 1, 1);
INSERT INTO `paper` VALUES (3, 'sdd', 'sdsd', 1, 120, 100, '2025-11-22 19:28:23', '2025-11-22 19:28:23', 12, 1);
INSERT INTO `paper` VALUES (4, 'aa', 'dsa', 2, 120, 100, '2025-11-23 17:39:48', '2025-11-23 17:39:48', 12, 1);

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
) ENGINE = InnoDB AUTO_INCREMENT = 96 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of paper_question
-- ----------------------------
INSERT INTO `paper_question` VALUES (1, 1, 39, 1, 2);
INSERT INTO `paper_question` VALUES (2, 1, 40, 1, 3);
INSERT INTO `paper_question` VALUES (41, 1, 1, 2, 1);
INSERT INTO `paper_question` VALUES (45, 3, 1, 5, 1);
INSERT INTO `paper_question` VALUES (46, 3, 2, 5, 2);
INSERT INTO `paper_question` VALUES (47, 3, 3, 5, 3);
INSERT INTO `paper_question` VALUES (64, 2, 3, 1, 6);
INSERT INTO `paper_question` VALUES (65, 2, 7, 1, 7);
INSERT INTO `paper_question` VALUES (66, 2, 8, 1, 8);
INSERT INTO `paper_question` VALUES (67, 2, 10, 1, 9);
INSERT INTO `paper_question` VALUES (68, 2, 9, 1, 10);
INSERT INTO `paper_question` VALUES (69, 2, 11, 1, 11);
INSERT INTO `paper_question` VALUES (70, 2, 39, 1, 12);
INSERT INTO `paper_question` VALUES (71, 2, 40, 1, 13);
INSERT INTO `paper_question` VALUES (72, 2, 41, 1, 14);
INSERT INTO `paper_question` VALUES (73, 2, 42, 1, 15);
INSERT INTO `paper_question` VALUES (74, 2, 43, 1, 16);
INSERT INTO `paper_question` VALUES (75, 2, 1, 1, 1);
INSERT INTO `paper_question` VALUES (76, 2, 2, 1, 2);
INSERT INTO `paper_question` VALUES (77, 2, 5, 1, 3);
INSERT INTO `paper_question` VALUES (78, 2, 6, 1, 4);
INSERT INTO `paper_question` VALUES (79, 2, 4, 1, 5);
INSERT INTO `paper_question` VALUES (80, 3, 4, 5, 4);
INSERT INTO `paper_question` VALUES (81, 3, 5, 5, 5);
INSERT INTO `paper_question` VALUES (92, 4, 1, 5, 1);
INSERT INTO `paper_question` VALUES (93, 4, 2, 5, 2);
INSERT INTO `paper_question` VALUES (94, 4, 3, 5, 3);
INSERT INTO `paper_question` VALUES (95, 4, 4, 5, 4);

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
) ENGINE = InnoDB AUTO_INCREMENT = 52 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of question
-- ----------------------------
INSERT INTO `question` VALUES (1, '麻黄具有以下哪种功效？', 1, '解表药', 2, '考查麻黄的功效', '2025-11-11 16:24:46', '2025-11-11 16:24:46', 1, 1);
INSERT INTO `question` VALUES (2, '以下哪些是清热药？（多选）', 2, '清热药', 1, '考查清热药的种类', '2025-11-11 16:24:46', '2025-11-11 16:24:46', 1, 1);
INSERT INTO `question` VALUES (3, '人参的主要功效是补气固脱。', 3, '中药学', 3, '考查人参的功效', '2025-11-11 16:24:46', '2025-11-11 16:24:46', 1, 1);
INSERT INTO `question` VALUES (4, '下列哪项不是桂枝的主治证？', 1, '解表药', 3, '考查桂枝的主治证', '2025-11-11 16:24:46', '2025-11-11 16:24:46', 1, 1);
INSERT INTO `question` VALUES (5, '黄连的主要功效是什么？', 1, '清热药', 2, '考查黄连的功效', '2025-11-11 16:24:46', '2025-11-11 16:24:46', 1, 1);
INSERT INTO `question` VALUES (6, '四君子汤的组成药物有哪些？（多选）', 2, '方剂学', 2, '考查四君子汤的组成', '2025-11-11 16:24:46', '2025-11-11 16:24:46', 1, 1);
INSERT INTO `question` VALUES (7, '中医认为人体的生理活动和病理变化与自然界的变化无关。', 3, '中医基础理论', 1, '考查中医学基本观念', '2025-11-11 16:24:46', '2025-11-11 16:24:46', 1, 1);
INSERT INTO `question` VALUES (8, '下列哪味药属于辛温解表药？', 1, '解表药', 2, '考查解表药的分类', '2025-11-11 16:24:46', '2025-11-11 16:24:46', 1, 1);
INSERT INTO `question` VALUES (9, '柴胡善于治疗少阳证。', 3, '中药学', 2, '考查柴胡的主治证', '2025-11-11 16:24:46', '2025-11-11 16:24:46', 1, 1);
INSERT INTO `question` VALUES (10, '以下哪些是银翘散的组成药物？（多选）', 2, '方剂学', 3, '考查银翘散的组成', '2025-11-11 16:24:46', '2025-11-11 16:24:46', 1, 1);
INSERT INTO `question` VALUES (11, '中医的\"阴虚\"是指体内津液不足。', 3, '中医基础理论', 2, '考查中医基础概念', '2025-11-11 16:24:46', '2025-11-11 16:24:46', 1, 1);
INSERT INTO `question` VALUES (12, 'ewdsewed', 2, 'dwesc', 5, 'weds', '2025-11-11 20:15:58', '2025-11-23 11:08:02', 1, 1);
INSERT INTO `question` VALUES (40, 'aas', 1, '中药学', 1, 'sad', '2025-11-22 17:20:57', '2025-11-22 17:20:57', 1, 1);
INSERT INTO `question` VALUES (41, 'a\'s\'z\'d\'ca', 1, 'zyx', 1, 'aszdcaa', '2025-11-22 17:26:14', '2025-11-22 17:26:14', 1, 1);
INSERT INTO `question` VALUES (42, 'ewaf', 1, 'faedsr', 1, 'easdrf', '2025-11-22 17:27:49', '2025-11-22 17:27:49', 1, 1);
INSERT INTO `question` VALUES (43, 'weds', 1, 'dcsz', 1, 'dsc', '2025-11-22 17:34:30', '2025-11-22 17:34:30', 12, 1);
INSERT INTO `question` VALUES (44, 'wqde', 1, 'dcsfzx', 1, 'dscfz', '2025-11-22 19:47:29', '2025-11-22 19:47:29', 12, 1);
INSERT INTO `question` VALUES (45, 'wqde', 1, 'dcsfzx', 1, 'dscfz', '2025-11-22 19:47:32', '2025-11-22 19:47:32', 12, 1);
INSERT INTO `question` VALUES (46, 'wqde', 1, 'dcsfzx', 1, 'dscfz', '2025-11-22 19:47:36', '2025-11-22 19:47:36', 12, 1);
INSERT INTO `question` VALUES (47, 'wd', 1, '中药学', 4, 'qd', '2025-11-23 09:25:56', '2025-11-23 09:41:41', 9999, 1);
INSERT INTO `question` VALUES (48, 'asda', 1, '炮制学', 1, 'sd', '2025-11-23 09:30:14', '2025-11-23 09:30:14', 9999, 1);
INSERT INTO `question` VALUES (49, 'erfd', 3, '炮制学', 1, 'dcsx', '2025-11-23 09:30:35', '2025-11-23 09:30:35', 9999, 1);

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
) ENGINE = InnoDB AUTO_INCREMENT = 11 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of question_category
-- ----------------------------
INSERT INTO `question_category` VALUES (1, '中药学', '中药学相关的题目', 1, 1, '2025-11-22 13:38:18', '2025-11-22 14:10:11');
INSERT INTO `question_category` VALUES (2, '方剂学', '方剂学相关题目', 1, 1, '2025-11-22 13:38:18', '2025-11-22 13:38:18');
INSERT INTO `question_category` VALUES (3, '中医基础理论', '中医基础理论相关题目', 1, 1, '2025-11-22 13:38:18', '2025-11-22 13:38:18');
INSERT INTO `question_category` VALUES (4, '炮制学', '啊啊啊', 1, 1, '2025-11-22 13:51:21', '2025-11-22 14:14:01');
INSERT INTO `question_category` VALUES (6, '一头热', '第十五次', 12, 1, '2025-11-22 14:45:07', '2025-11-22 16:45:52');
INSERT INTO `question_category` VALUES (7, 'qq', 'qqqqqqqq', 1, 1, '2025-11-22 16:46:31', '2025-11-22 16:46:31');
INSERT INTO `question_category` VALUES (8, 'as', 'sacx', 1, 1, '2025-11-22 16:48:39', '2025-11-22 16:48:39');
INSERT INTO `question_category` VALUES (9, 'wads', 'dwasc', 1, 1, '2025-11-22 16:51:02', '2025-11-22 16:51:02');
INSERT INTO `question_category` VALUES (10, 'qwed', 'weads', 12, 1, '2025-11-22 16:58:47', '2025-11-22 16:58:47');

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
) ENGINE = InnoDB AUTO_INCREMENT = 30 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of question_info
-- ----------------------------
INSERT INTO `question_info` VALUES (1, 1, '清热解毒', '发汗解表', '活血化瘀', '利水消肿', NULL, NULL, 'B', '麻黄具有发汗解表的功效，是治疗外感风寒的重要药物。');
INSERT INTO `question_info` VALUES (2, 2, '金银花', '连翘', '附子', '干姜', NULL, NULL, 'AB', '金银花和连翘都是常用的清热解毒药物。');
INSERT INTO `question_info` VALUES (3, 3, '正确', '错误', NULL, NULL, NULL, NULL, 'A', '人参具有大补元气、复脉固脱、益气摄血的功效。');
INSERT INTO `question_info` VALUES (4, 4, '风寒感冒', '寒凝血滞诸痛证', '痰饮蓄水证', '肺热咳喘', NULL, NULL, 'D', '桂枝主要用于治疗风寒感冒、寒凝血滞诸痛证、痰饮蓄水证等，不适用于肺热咳喘。');
INSERT INTO `question_info` VALUES (5, 5, '清热燥湿', '补气养血', '温中散寒', '活血化瘀', NULL, NULL, 'A', '黄连具有清热燥湿、泻火解毒的功效，是治疗湿热病的重要药物。');
INSERT INTO `question_info` VALUES (6, 6, '人参', '白术', '茯苓', '甘草', NULL, NULL, 'ABCD', '四君子汤由人参、白术、茯苓、甘草组成。');
INSERT INTO `question_info` VALUES (7, 7, '正确', '错误', NULL, NULL, NULL, NULL, 'B', '中医强调人与自然的统一性，认为人体的生理活动和病理变化与自然界的变化密切相关。');
INSERT INTO `question_info` VALUES (8, 8, '薄荷', '菊花', '紫苏', '桑叶', NULL, NULL, 'C', '紫苏性味辛温，具有解表散寒的功效。');
INSERT INTO `question_info` VALUES (9, 9, '正确', '错误', NULL, NULL, NULL, NULL, 'A', '柴胡具有和解少阳的功效，是治疗少阳证的要药。');
INSERT INTO `question_info` VALUES (10, 10, '金银花', '连翘', '荆芥', '淡豆豉', NULL, NULL, 'ABCD', '银翘散由金银花、连翘、荆芥、淡豆豉等药物组成。');
INSERT INTO `question_info` VALUES (11, 11, '正确', '错误', NULL, NULL, NULL, NULL, 'A', '阴虚是指机体阴液不足，濡润滋养功能减退，出现虚热内扰的证候。');
INSERT INTO `question_info` VALUES (17, 39, 'ewdf', 'ewadff', 'waefdc', 'weaf', 'wdAEC', 'WAC', 'ewfd', 'wedsf');
INSERT INTO `question_info` VALUES (18, 40, '阿萨', '大扫除', '网上调查', '我的车是', '', '', 'A', '稳定');
INSERT INTO `question_info` VALUES (19, 41, 'sad', 'asd', 's', 'dsax', '', '', 'ads', 'asd');
INSERT INTO `question_info` VALUES (20, 42, 'aszedf', 'dsfzcdz', 'fzc ', 'd cx', '', '', 'dscxx', 'dcx ');
INSERT INTO `question_info` VALUES (21, 43, 'sdxcz', 'sdzxccdx', 'dcs', 'xc ', '', '', 'dcsx ', 'xc ');
INSERT INTO `question_info` VALUES (22, 44, 'dczxf', 'dxcz vcd', 'v dxzc', 'dcx', '', '', 'c dx', 'dcx');
INSERT INTO `question_info` VALUES (23, 45, 'dczxf', 'dxcz vcd', 'v dxzc', 'dcx', '', '', 'c dx', 'dcx');
INSERT INTO `question_info` VALUES (24, 46, 'dczxf', 'dxcz vcd', 'v dxzc', 'dcx', '', '', 'c dx', 'dcx');
INSERT INTO `question_info` VALUES (25, 47, 'qwd', 'qawde', 'daw', 'ads', '', '', 'des', 'ds');
INSERT INTO `question_info` VALUES (26, 48, 'as', 'sdsd', 'zcx', 'zxc', '', '', 'zxv', 'vzdx');
INSERT INTO `question_info` VALUES (27, 49, 'dc', '', '', '', '', '', 's', 'ds');

-- ----------------------------
-- Table structure for question_tag_relations
-- ----------------------------
DROP TABLE IF EXISTS `question_tag_relations`;
CREATE TABLE `question_tag_relations`  (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '关联ID',
  `question_id` int NOT NULL COMMENT '题目ID',
  `tag_id` int NOT NULL COMMENT '标签ID',
  `create_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_question_tag`(`question_id` ASC, `tag_id` ASC) USING BTREE,
  INDEX `idx_question_id`(`question_id` ASC) USING BTREE,
  INDEX `idx_tag_id`(`tag_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 35 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '题目标签关联表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of question_tag_relations
-- ----------------------------
INSERT INTO `question_tag_relations` VALUES (1, 1, 4, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (2, 1, 5, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (3, 1, 6, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (4, 2, 4, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (5, 2, 5, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (6, 3, 4, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (7, 3, 8, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (8, 4, 2, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (9, 4, 7, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (10, 5, 2, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (11, 5, 5, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (12, 6, 4, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (13, 6, 8, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (14, 6, 9, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (15, 7, 1, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (16, 7, 4, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (17, 8, 4, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (18, 8, 5, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (19, 9, 3, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (20, 9, 7, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (21, 10, 2, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (22, 10, 8, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (23, 10, 9, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (24, 11, 1, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (25, 11, 4, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (26, 12, 2, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (27, 12, 7, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (28, 12, 8, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (29, 13, 4, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (30, 13, 6, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (31, 14, 1, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (32, 14, 5, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (33, 15, 1, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (34, 15, 4, '2025-12-16 20:46:05');

-- ----------------------------
-- Table structure for question_tags
-- ----------------------------
DROP TABLE IF EXISTS `question_tags`;
CREATE TABLE `question_tags`  (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '标签ID',
  `name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '标签名称',
  `color` varchar(7) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT '#1890ff' COMMENT '标签颜色',
  `description` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '标签描述',
  `usage_count` int NOT NULL DEFAULT 0 COMMENT '使用次数',
  `creator_id` int NULL DEFAULT NULL COMMENT '创建者ID',
  `create_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_name`(`name` ASC) USING BTREE,
  INDEX `idx_usage_count`(`usage_count` ASC) USING BTREE,
  INDEX `idx_creator_id`(`creator_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 11 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '题目标签表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of question_tags
-- ----------------------------
INSERT INTO `question_tags` VALUES (1, '重点', '#ff4d4f', '重要知识点，需要重点掌握', 0, 9999, '2025-12-16 20:46:05');
INSERT INTO `question_tags` VALUES (2, '难点', '#fa8c16', '较难理解的知识点', 0, 9999, '2025-12-16 20:46:05');
INSERT INTO `question_tags` VALUES (3, '易错', '#fadb14', '容易出错的知识点', 0, 9999, '2025-12-16 20:46:05');
INSERT INTO `question_tags` VALUES (4, '基础', '#52c41a', '基础知识点', 0, 9999, '2025-12-16 20:46:05');
INSERT INTO `question_tags` VALUES (5, '药性', '#1890ff', '与药物性质相关', 0, 9999, '2025-12-16 20:46:05');
INSERT INTO `question_tags` VALUES (6, '功效', '#722ed1', '与药物功效相关', 0, 9999, '2025-12-16 20:46:05');
INSERT INTO `question_tags` VALUES (7, '主治', '#13c2c2', '与主治病症相关', 0, 9999, '2025-12-16 20:46:05');
INSERT INTO `question_tags` VALUES (8, '配伍', '#eb2f96', '与药物配伍相关', 0, 9999, '2025-12-16 20:46:05');
INSERT INTO `question_tags` VALUES (9, '用量', '#fa541c', '与药物用量相关', 0, 9999, '2025-12-16 20:46:05');
INSERT INTO `question_tags` VALUES (10, '禁忌', '#a0d911', '与使用禁忌相关', 0, 9999, '2025-12-16 20:46:05');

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
) ENGINE = InnoDB AUTO_INCREMENT = 18 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of score
-- ----------------------------
INSERT INTO `score` VALUES (1, 2, 1, 85.00, 1, '2025-11-23 14:20:00', '2025-11-23 14:20:00');
INSERT INTO `score` VALUES (2, 3, 1, 92.00, 1, '2025-11-23 14:20:00', '2025-11-23 14:20:00');
INSERT INTO `score` VALUES (3, 4, 1, 78.00, 1, '2025-11-23 14:20:00', '2025-11-23 14:20:00');
INSERT INTO `score` VALUES (4, 2, 2, 95.00, 1, '2025-11-23 14:20:00', '2025-11-23 14:20:00');
INSERT INTO `score` VALUES (5, 5, 2, 88.00, 1, '2025-11-23 14:20:00', '2025-11-23 14:20:00');
INSERT INTO `score` VALUES (6, 3, 2, 91.50, 1, '2025-11-23 14:20:00', '2025-11-23 14:20:00');
INSERT INTO `score` VALUES (7, 4, 2, 82.00, 1, '2025-11-23 14:20:00', '2025-11-23 14:20:00');
INSERT INTO `score` VALUES (9, 1, 2, 90.00, 1, '2025-11-23 14:20:00', '2025-11-23 16:47:51');
INSERT INTO `score` VALUES (10, 3, 3, 94.00, 1, '2025-11-23 14:20:00', '2025-11-23 14:20:00');
INSERT INTO `score` VALUES (11, 6, 3, 76.50, 1, '2025-11-23 14:20:00', '2025-11-23 14:20:00');
INSERT INTO `score` VALUES (12, 5, 3, 100.00, 1, '2025-11-23 14:20:00', '2025-11-23 17:43:40');
INSERT INTO `score` VALUES (15, 1, 1, 95.00, 1, '2025-11-23 17:11:56', '2025-11-23 17:11:56');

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
) ENGINE = InnoDB AUTO_INCREMENT = 9 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '学习统计表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of study_statistics
-- ----------------------------
INSERT INTO `study_statistics` VALUES (1, 2, '2025-01-15', NULL, 45, 15, 12, 3, '2025-12-16 20:46:05', '2025-12-16 20:46:05');
INSERT INTO `study_statistics` VALUES (2, 2, '2025-01-15', 1, 20, 8, 7, 1, '2025-12-16 20:46:05', '2025-12-16 20:46:05');
INSERT INTO `study_statistics` VALUES (3, 2, '2025-01-16', NULL, 30, 10, 8, 2, '2025-12-16 20:46:05', '2025-12-16 20:46:05');
INSERT INTO `study_statistics` VALUES (4, 3, '2025-01-15', NULL, 60, 20, 15, 5, '2025-12-16 20:46:05', '2025-12-16 20:46:05');
INSERT INTO `study_statistics` VALUES (5, 3, '2025-01-15', 2, 35, 12, 10, 2, '2025-12-16 20:46:05', '2025-12-16 20:46:05');
INSERT INTO `study_statistics` VALUES (6, 3, '2025-01-16', NULL, 40, 15, 13, 2, '2025-12-16 20:46:05', '2025-12-16 20:46:05');
INSERT INTO `study_statistics` VALUES (7, 4, '2025-01-15', NULL, 55, 18, 14, 4, '2025-12-16 20:46:05', '2025-12-16 20:46:05');
INSERT INTO `study_statistics` VALUES (8, 4, '2025-01-15', 4, 30, 10, 8, 2, '2025-12-16 20:46:05', '2025-12-16 20:46:05');

-- ----------------------------
-- Table structure for system_configs
-- ----------------------------
DROP TABLE IF EXISTS `system_configs`;
CREATE TABLE `system_configs`  (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '配置ID',
  `config_key` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '配置键',
  `config_value` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '配置值',
  `config_type` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT 'string' COMMENT '配置类型：string、number、boolean、json',
  `description` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '配置说明',
  `is_public` tinyint NULL DEFAULT 0 COMMENT '是否公开：0-否，1-是',
  `create_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_config_key`(`config_key` ASC) USING BTREE,
  INDEX `idx_is_public`(`is_public` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 13 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '系统配置表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of system_configs
-- ----------------------------
INSERT INTO `system_configs` VALUES (1, 'site_name', '中医药知识测试系统', 'string', '网站名称', 1, '2025-12-16 20:46:04', '2025-12-16 20:46:04');
INSERT INTO `system_configs` VALUES (2, 'site_description', '专业的中医药知识学习和测试平台', 'string', '网站描述', 1, '2025-12-16 20:46:04', '2025-12-16 20:46:04');
INSERT INTO `system_configs` VALUES (3, 'register_enabled', '1', 'boolean', '是否允许用户注册', 1, '2025-12-16 20:46:04', '2025-12-16 20:46:04');
INSERT INTO `system_configs` VALUES (4, 'email_verify_enabled', '0', 'boolean', '是否开启邮箱验证', 1, '2025-12-16 20:46:04', '2025-12-16 20:46:04');
INSERT INTO `system_configs` VALUES (5, 'max_login_attempts', '5', 'number', '最大登录尝试次数', 0, '2025-12-16 20:46:04', '2025-12-16 20:46:04');
INSERT INTO `system_configs` VALUES (6, 'login_lock_time', '30', 'number', '登录锁定时间（分钟）', 0, '2025-12-16 20:46:04', '2025-12-16 20:46:04');
INSERT INTO `system_configs` VALUES (7, 'upload_max_size', '10', 'number', '文件上传最大大小（MB）', 0, '2025-12-16 20:46:04', '2025-12-16 20:46:04');
INSERT INTO `system_configs` VALUES (8, 'point_daily_login', '5', 'number', '每日登录积分', 1, '2025-12-16 20:46:04', '2025-12-16 20:46:04');
INSERT INTO `system_configs` VALUES (9, 'point_practice_question', '1', 'number', '答题积分', 1, '2025-12-16 20:46:04', '2025-12-16 20:46:04');
INSERT INTO `system_configs` VALUES (10, 'point_discussion', '10', 'number', '发布讨论积分', 1, '2025-12-16 20:46:04', '2025-12-16 20:46:04');
INSERT INTO `system_configs` VALUES (11, 'point_reply', '5', 'number', '回复讨论积分', 1, '2025-12-16 20:46:04', '2025-12-16 20:46:04');
INSERT INTO `system_configs` VALUES (12, 'point_best_answer', '50', 'number', '最佳答案积分', 1, '2025-12-16 20:46:04', '2025-12-16 20:46:04');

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
) ENGINE = InnoDB AUTO_INCREMENT = 10003 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of user
-- ----------------------------
INSERT INTO `user` VALUES (1, 'zhangsan', 'user123', 'zhangsan@example.com', '13800000001', 1, 1, '2025-11-10 21:03:37', '2025-11-22 16:43:08');
INSERT INTO `user` VALUES (2, 'lisi', 'user123', 'lisi@example.com', '13800000002', 1, 1, '2025-11-10 21:03:37', '2025-11-22 16:43:11');
INSERT INTO `user` VALUES (3, 'wangwu', 'user123', 'wangwu@example.com', '13800000003', 1, 1, '2025-11-10 21:03:37', '2025-11-22 16:43:13');
INSERT INTO `user` VALUES (4, 'zhaoliu', '123456', 'zhaoliu@example.com', '13800000004', 1, 1, '2025-11-10 21:03:37', '2025-11-22 16:44:12');
INSERT INTO `user` VALUES (5, 'retet', 'retgr', 'sad@adaaa', '12541412326', 1, 1, '2025-11-10 21:10:12', '2025-11-22 16:43:27');
INSERT INTO `user` VALUES (10, 'hry', '123456', 'ad@wde', '15896365245', 1, 1, '2025-11-10 21:15:03', '2025-12-16 21:26:17');
INSERT INTO `user` VALUES (12, 'hf', 'admin123', '123@aa', '12530302020', 0, 1, '2025-11-11 18:50:31', '2025-11-22 16:45:05');
INSERT INTO `user` VALUES (14, 'bvbn', '123456', '996@dff', '14575849685', 1, 1, '2025-11-11 20:14:01', '2025-11-22 16:44:16');
INSERT INTO `user` VALUES (9999, 'admin', 'admin123', 'admin@example.com', '13800000000', 0, 1, '2025-11-11 00:06:06', '2025-11-22 16:43:01');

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
) ENGINE = InnoDB AUTO_INCREMENT = 27 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of user_answer
-- ----------------------------
INSERT INTO `user_answer` VALUES (1, 1, 1, 'B', 'B', 1, 10, 10, '2025-11-23 00:54:47', '2025-11-23 00:54:47');
INSERT INTO `user_answer` VALUES (2, 1, 2, 'AB', 'AB', 1, 10, 10, '2025-11-23 00:54:47', '2025-11-23 00:54:47');
INSERT INTO `user_answer` VALUES (3, 1, 3, 'A', 'A', 1, 10, 10, '2025-11-23 00:54:47', '2025-11-23 00:54:47');
INSERT INTO `user_answer` VALUES (4, 1, 4, 'D', 'D', 1, 10, 10, '2025-11-23 00:54:47', '2025-11-23 00:54:47');
INSERT INTO `user_answer` VALUES (5, 1, 5, 'A', 'A', 1, 10, 10, '2025-11-23 00:54:47', '2025-11-23 00:54:47');
INSERT INTO `user_answer` VALUES (6, 1, 6, 'ABCD', 'ABCD', 1, 10, 10, '2025-11-23 00:54:47', '2025-11-23 00:54:47');
INSERT INTO `user_answer` VALUES (7, 1, 7, 'B', 'B', 1, 10, 10, '2025-11-23 00:54:47', '2025-11-23 00:54:47');
INSERT INTO `user_answer` VALUES (8, 1, 8, 'C', 'C', 1, 10, 10, '2025-11-23 00:54:47', '2025-11-23 00:54:47');
INSERT INTO `user_answer` VALUES (9, 1, 9, 'A', 'A', 1, 10, 10, '2025-11-23 00:54:47', '2025-11-23 00:54:47');
INSERT INTO `user_answer` VALUES (10, 1, 10, 'ABCD', 'ABCD', 1, 10, 10, '2025-11-23 00:54:47', '2025-11-23 00:54:47');
INSERT INTO `user_answer` VALUES (11, 1, 11, 'A', 'A', 1, 10, 10, '2025-11-23 00:54:47', '2025-11-23 00:54:47');
INSERT INTO `user_answer` VALUES (12, 1, 12, 'D', 'D', 1, 10, 10, '2025-11-23 00:54:47', '2025-11-23 00:54:47');
INSERT INTO `user_answer` VALUES (13, 2, 1, 'B', 'B', 1, 10, 10, '2025-11-23 00:54:47', '2025-11-23 00:54:47');
INSERT INTO `user_answer` VALUES (14, 2, 2, 'AB', 'AB', 1, 10, 10, '2025-11-23 00:54:47', '2025-11-23 00:54:47');
INSERT INTO `user_answer` VALUES (15, 2, 3, 'A', 'A', 1, 10, 10, '2025-11-23 00:54:47', '2025-11-23 00:54:47');
INSERT INTO `user_answer` VALUES (16, 2, 4, 'D', 'D', 1, 10, 10, '2025-11-23 00:54:47', '2025-11-23 00:54:47');
INSERT INTO `user_answer` VALUES (17, 2, 5, 'A', 'A', 1, 10, 10, '2025-11-23 00:54:47', '2025-11-23 00:54:47');
INSERT INTO `user_answer` VALUES (18, 2, 6, 'ABCD', 'ABCD', 1, 10, 10, '2025-11-23 00:54:47', '2025-11-23 00:54:47');
INSERT INTO `user_answer` VALUES (19, 2, 7, 'B', 'B', 1, 10, 10, '2025-11-23 00:54:47', '2025-11-23 00:54:47');
INSERT INTO `user_answer` VALUES (20, 2, 8, 'C', 'C', 1, 10, 10, '2025-11-23 00:54:47', '2025-11-23 00:54:47');
INSERT INTO `user_answer` VALUES (21, 2, 9, 'A', 'A', 1, 10, 10, '2025-11-23 00:54:47', '2025-11-23 00:54:47');
INSERT INTO `user_answer` VALUES (22, 2, 10, 'ABCD', 'ABCD', 1, 10, 10, '2025-11-23 00:54:47', '2025-11-23 00:54:47');
INSERT INTO `user_answer` VALUES (23, 2, 11, 'A', 'A', 1, 10, 10, '2025-11-23 00:54:47', '2025-11-23 00:54:47');
INSERT INTO `user_answer` VALUES (24, 2, 12, 'D', 'D', 1, 10, 10, '2025-11-23 00:54:47', '2025-11-23 00:54:47');
INSERT INTO `user_answer` VALUES (25, 8, 1, 'A', NULL, NULL, NULL, NULL, '2025-12-21 16:34:28', '2025-12-21 16:54:52');
INSERT INTO `user_answer` VALUES (26, 8, 40, 'A', NULL, NULL, NULL, NULL, '2025-12-21 16:34:29', '2025-12-21 16:54:52');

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
) ENGINE = InnoDB AUTO_INCREMENT = 16 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of user_info
-- ----------------------------
INSERT INTO `user_info` VALUES (1, 9999, 'shmily', 1, '1dac02b0-0a97-4f35-823d-ac0d755c3d4f289a8c7092e333c5f2bc99822cbc14fe.jpg');
INSERT INTO `user_info` VALUES (2, 1, '张三', 0, '84bb2781-fd84-48bd-8180-b3a9bb1f00df微信图片_20250924190304_3836_16.jpg');
INSERT INTO `user_info` VALUES (3, 2, '李四', 0, '2f70957d-6351-4834-8915-3932a29e212200be283988b9686a4ec359c833d26d9e.jpg');
INSERT INTO `user_info` VALUES (4, 3, '王五', 1, 'ea723df7-326b-4f97-b4ee-e2b6ed9dcd55ba7a80e416736ec44185d923224a1171.jpg');
INSERT INTO `user_info` VALUES (5, 4, '赵六', 0, '9c2351e3-6b8d-4ae1-b37f-44047e06105d404312a26de5af6713e779843022267b.jpg');
INSERT INTO `user_info` VALUES (7, 5, 'aaa', 0, 'abf830fa-6ee7-446e-8869-a1c4af1bffb1289a8c7092e333c5f2bc99822cbc14fe.jpg');
INSERT INTO `user_info` VALUES (9, 10, 'hurenyi', 0, 'ea723df7-326b-4f97-b4ee-e2b6ed9dcd55ba7a80e416736ec44185d923224a1171.jpg');
INSERT INTO `user_info` VALUES (11, 12, 'aaa', 1, '95a55ebc-7530-4d31-9668-e9f1ab9974d1微信图片_20240716160959.jpg');
INSERT INTO `user_info` VALUES (13, 14, 'scacd', 0, 'e7799698-734a-4842-a1dd-ab771d68b3a8e5f1eb86-dac1-487b-bbad-850b5b5eb7a9_AI看图.jpg');

-- ----------------------------
-- Table structure for user_levels
-- ----------------------------
DROP TABLE IF EXISTS `user_levels`;
CREATE TABLE `user_levels`  (
  `id` tinyint NOT NULL AUTO_INCREMENT COMMENT 'ID',
  `level` tinyint NOT NULL COMMENT '等级',
  `name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '等级名称',
  `min_points` int NOT NULL COMMENT '最低积分要求',
  `max_points` int NULL DEFAULT 0 COMMENT '最高积分（0表示无上限）',
  `icon` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '等级图标',
  `description` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '等级描述',
  `create_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_level`(`level` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 9 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '用户等级表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of user_levels
-- ----------------------------
INSERT INTO `user_levels` VALUES (1, 1, '初学者', 0, 99, NULL, '刚开始学习中医药', '2025-12-16 20:46:04');
INSERT INTO `user_levels` VALUES (2, 2, '入门者', 100, 299, NULL, '对中医药有初步了解', '2025-12-16 20:46:04');
INSERT INTO `user_levels` VALUES (3, 3, '学徒', 300, 699, NULL, '正在学习中医药知识', '2025-12-16 20:46:04');
INSERT INTO `user_levels` VALUES (4, 4, '熟练者', 700, 1499, NULL, '掌握了较多中医药知识', '2025-12-16 20:46:04');
INSERT INTO `user_levels` VALUES (5, 5, '精通者', 1500, 2999, NULL, '对中医药有深入了解', '2025-12-16 20:46:04');
INSERT INTO `user_levels` VALUES (6, 6, '专家', 3000, 5999, NULL, '中医药领域的专家', '2025-12-16 20:46:04');
INSERT INTO `user_levels` VALUES (7, 7, '大师', 6000, 9999, NULL, '中医药领域的大师', '2025-12-16 20:46:04');
INSERT INTO `user_levels` VALUES (8, 8, '宗师', 10000, 0, NULL, '中医药领域的宗师', '2025-12-16 20:46:04');

-- ----------------------------
-- Table structure for user_login_logs
-- ----------------------------
DROP TABLE IF EXISTS `user_login_logs`;
CREATE TABLE `user_login_logs`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '登录日志ID',
  `user_id` int NOT NULL COMMENT '用户ID',
  `login_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '登录时间',
  `logout_time` timestamp NULL DEFAULT NULL COMMENT '登出时间',
  `ip_address` varchar(45) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '登录IP地址',
  `user_agent` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '浏览器信息',
  `login_type` tinyint NULL DEFAULT 1 COMMENT '登录类型：1-正常登录，2-强制登出',
  `status` tinyint NULL DEFAULT 1 COMMENT '状态：0-失败，1-成功',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_user_id`(`user_id` ASC) USING BTREE,
  INDEX `idx_login_time`(`login_time` ASC) USING BTREE,
  INDEX `idx_ip_address`(`ip_address` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '用户登录日志表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of user_login_logs
-- ----------------------------

-- ----------------------------
-- Table structure for user_points
-- ----------------------------
DROP TABLE IF EXISTS `user_points`;
CREATE TABLE `user_points`  (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '积分记录ID',
  `user_id` int NOT NULL COMMENT '用户ID',
  `type` tinyint NOT NULL COMMENT '积分类型：1-每日登录，2-答题，3-发布讨论，4-回复讨论，5-最佳答案',
  `points` int NOT NULL COMMENT '积分数值',
  `description` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '积分说明',
  `related_id` int NULL DEFAULT NULL COMMENT '关联ID（题目ID、讨论ID等）',
  `create_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '获得时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_user_id`(`user_id` ASC) USING BTREE,
  INDEX `idx_type`(`type` ASC) USING BTREE,
  INDEX `idx_create_time`(`create_time` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 11 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '用户积分表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of user_points
-- ----------------------------
INSERT INTO `user_points` VALUES (1, 2, 1, 5, '每日登录奖励', NULL, '2025-12-16 20:46:05');
INSERT INTO `user_points` VALUES (2, 2, 2, 1, '答题获得积分', 1, '2025-12-16 20:46:05');
INSERT INTO `user_points` VALUES (3, 3, 1, 5, '每日登录奖励', NULL, '2025-12-16 20:46:05');
INSERT INTO `user_points` VALUES (4, 3, 3, 10, '发布讨论', 1, '2025-12-16 20:46:05');
INSERT INTO `user_points` VALUES (5, 3, 4, 5, '回复讨论', 2, '2025-12-16 20:46:05');
INSERT INTO `user_points` VALUES (6, 3, 5, 50, '最佳答案', 5, '2025-12-16 20:46:05');
INSERT INTO `user_points` VALUES (7, 4, 1, 5, '每日登录奖励', NULL, '2025-12-16 20:46:05');
INSERT INTO `user_points` VALUES (8, 4, 3, 10, '发布讨论', 3, '2025-12-16 20:46:05');
INSERT INTO `user_points` VALUES (9, 4, 4, 5, '回复讨论', 6, '2025-12-16 20:46:05');
INSERT INTO `user_points` VALUES (10, 4, 5, 50, '最佳答案', 8, '2025-12-16 20:46:05');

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
) ENGINE = InnoDB AUTO_INCREMENT = 6 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '错题本表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of wrong_questions
-- ----------------------------
INSERT INTO `wrong_questions` VALUES (1, 2, 4, '2025-12-16 20:46:05', '2025-12-16 20:46:05', 2, 0, 1, '需要记忆桂枝的主治证', '2025-12-16 20:46:05', '2025-12-16 20:46:05');
INSERT INTO `wrong_questions` VALUES (2, 2, 7, '2025-12-16 20:46:05', '2025-12-16 20:46:05', 1, 0, 1, '天人相应观念需要理解', '2025-12-16 20:46:05', '2025-12-16 20:46:05');
INSERT INTO `wrong_questions` VALUES (3, 3, 6, '2025-12-16 20:46:05', '2025-12-16 20:46:05', 3, 0, 1, '四君子汤的组成经常记错', '2025-12-16 20:46:05', '2025-12-16 20:46:05');
INSERT INTO `wrong_questions` VALUES (4, 3, 10, '2025-12-16 20:46:05', '2025-12-16 20:46:05', 1, 0, 1, '银翘散的组成药物较多', '2025-12-16 20:46:05', '2025-12-16 20:46:05');
INSERT INTO `wrong_questions` VALUES (5, 4, 12, '2025-12-16 20:46:05', '2025-12-16 20:46:05', 2, 0, 1, '六味地黄丸的主治证需要掌握', '2025-12-16 20:46:05', '2025-12-16 20:46:05');

SET FOREIGN_KEY_CHECKS = 1;
