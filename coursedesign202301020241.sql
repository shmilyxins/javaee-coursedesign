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

 Date: 23/12/2025 00:07:28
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
INSERT INTO `discussions` VALUES (1, 1, 1, '关于中药"四气"的理解', '请问中药的"四气"具体指的是什么？和"五味"有什么区别？', 45, 8, 2, 0, 1, 1, '2025-12-15 09:00:00', '2025-12-15 11:00:00');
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
) ENGINE = InnoDB AUTO_INCREMENT = 21 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of exam_arrangement
-- ----------------------------
INSERT INTO `exam_arrangement` VALUES (1, '2025年春季中药学期末考试', 1, 2, '教学楼301教室', '2025-06-15 09:00:00', '2025-06-15 11:00:00', 120, 9999, '2025-05-20 10:00:00', '2025-06-15 11:00:00');
INSERT INTO `exam_arrangement` VALUES (2, '方剂学阶段性测试', 2, 2, '教学楼205教室', '2025-07-10 14:00:00', '2025-07-10 15:30:00', 90, 9999, '2025-06-25 09:00:00', '2025-07-10 15:30:00');
INSERT INTO `exam_arrangement` VALUES (3, '中医基础理论月考', 3, 1, '线上考试', '2025-12-25 09:00:00', '2025-12-25 10:30:00', 90, 9999, '2025-12-20 10:00:00', '2025-12-20 10:00:00');
INSERT INTO `exam_arrangement` VALUES (4, '针灸学实践操作考试', 4, 2, '针灸实训室', '2025-11-20 08:30:00', '2025-11-20 10:30:00', 120, 9999, '2025-11-10 08:00:00', '2025-11-20 10:30:00');
INSERT INTO `exam_arrangement` VALUES (5, '中医诊断学综合测试', 5, 0, '待定', '2026-01-10 09:00:00', '2026-01-10 11:00:00', 120, 9999, '2025-12-18 14:00:00', '2025-12-18 14:00:00');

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
) ENGINE = InnoDB AUTO_INCREMENT = 38 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of exam_record
-- ----------------------------
INSERT INTO `exam_record` VALUES (1, 1, 1, '中药学基础测试卷', 1, 100, 85, 10, 8, '2025-06-15 09:00:00', '2025-06-15 10:45:00', 6300, 1, '2025-06-15 09:00:00', '2025-06-15 10:45:00', 1, 120);
INSERT INTO `exam_record` VALUES (2, 2, 1, '中药学基础测试卷', 1, 100, 72, 10, 7, '2025-06-15 09:00:00', '2025-06-15 10:50:00', 6600, 1, '2025-06-15 09:00:00', '2025-06-15 10:50:00', 1, 120);
INSERT INTO `exam_record` VALUES (3, 3, 1, '中药学基础测试卷', 1, 100, 90, 10, 9, '2025-06-15 09:00:00', '2025-06-15 10:30:00', 5400, 1, '2025-06-15 09:00:00', '2025-06-15 10:30:00', 1, 120);
INSERT INTO `exam_record` VALUES (4, 4, 1, '中药学基础测试卷', 1, 100, 68, 10, 6, '2025-06-15 09:00:00', '2025-06-15 10:55:00', 6900, 1, '2025-06-15 09:00:00', '2025-06-15 10:55:00', 1, 120);
INSERT INTO `exam_record` VALUES (5, 1, 2, '方剂学综合测试卷', 1, 100, 78, 10, 8, '2025-07-10 14:00:00', '2025-07-10 15:15:00', 4500, 1, '2025-07-10 14:00:00', '2025-07-10 15:15:00', 2, 90);
INSERT INTO `exam_record` VALUES (6, 2, 2, '方剂学综合测试卷', 1, 100, 88, 10, 9, '2025-07-10 14:00:00', '2025-07-10 15:10:00', 4200, 1, '2025-07-10 14:00:00', '2025-07-10 15:10:00', 2, 90);
INSERT INTO `exam_record` VALUES (7, 3, 2, '方剂学综合测试卷', 1, 100, 82, 10, 8, '2025-07-10 14:00:00', '2025-07-10 15:20:00', 4800, 1, '2025-07-10 14:00:00', '2025-07-10 15:20:00', 2, 90);
INSERT INTO `exam_record` VALUES (8, 1, 3, '中医基础理论月考卷', 2, 100, 65, 10, 6, '2025-12-10 10:00:00', '2025-12-10 11:00:00', 3600, 1, '2025-12-10 10:00:00', '2025-12-10 11:00:00', NULL, 90);
INSERT INTO `exam_record` VALUES (9, 2, 3, '中医基础理论月考卷', 2, 100, 70, 10, 7, '2025-12-10 14:00:00', '2025-12-10 14:55:00', 3300, 1, '2025-12-10 14:00:00', '2025-12-10 14:55:00', NULL, 90);
INSERT INTO `exam_record` VALUES (10, 3, 4, '针灸学实践操作考试卷', 1, 100, 92, 8, 7, '2025-11-20 08:30:00', '2025-11-20 10:00:00', 5400, 1, '2025-11-20 08:30:00', '2025-11-20 10:00:00', 4, 120);
INSERT INTO `exam_record` VALUES (11, 1, 5, '中医诊断学综合测试卷', 2, 100, 0, 10, 0, '2025-12-12 09:00:00', NULL, 0, 0, '2025-12-12 09:00:00', '2025-12-12 09:05:00', NULL, 120);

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
) ENGINE = InnoDB AUTO_INCREMENT = 31 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '收藏题目表' ROW_FORMAT = DYNAMIC;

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
INSERT INTO `favorite_questions` VALUES (8, 4, 25, '诊断学', '脉象辨别', '2025-12-08 15:00:00');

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
) ENGINE = InnoDB AUTO_INCREMENT = 21 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '操作日志表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of operation_logs
-- ----------------------------
INSERT INTO `operation_logs` VALUES (1, 9999, '用户管理', '登录', '管理员登录系统', 'POST', '/api/login', '{\"username\":\"admin\",\"password\":\"***\"}', '{\"code\":200,\"msg\":\"登录成功\"}', '192.168.1.100', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36', 125, 1, '2025-12-01 08:00:00');
INSERT INTO `operation_logs` VALUES (2, 9999, '试卷管理', '创建', '创建新试卷：中药学基础测试卷', 'POST', '/api/paper/create', '{\"name\":\"中药学基础测试卷\",\"type\":1}', '{\"code\":200,\"msg\":\"创建成功\",\"id\":1}', '192.168.1.100', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36', 230, 1, '2025-12-01 09:15:00');
INSERT INTO `operation_logs` VALUES (3, 9999, '考试管理', '发布', '发布考试：2025年春季中药学期末考试', 'POST', '/api/exam/publish', '{\"examId\":1}', '{\"code\":200,\"msg\":\"发布成功\"}', '192.168.1.100', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36', 180, 1, '2025-12-01 10:30:00');
INSERT INTO `operation_logs` VALUES (4, 1, '考试模块', '开始考试', '开始参加中药学基础测试', 'POST', '/api/exam/start', '{\"paperId\":1}', '{\"code\":200,\"msg\":\"开始成功\"}', '192.168.1.105', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36', 95, 1, '2025-12-01 14:00:00');
INSERT INTO `operation_logs` VALUES (5, 1, '考试模块', '提交试卷', '提交中药学基础测试答案', 'POST', '/api/exam/submit', '{\"recordId\":1}', '{\"code\":200,\"msg\":\"提交成功\",\"score\":85}', '192.168.1.105', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36', 320, 1, '2025-12-01 15:45:00');
INSERT INTO `operation_logs` VALUES (6, 1, '错题本', '添加', '添加题目到错题本', 'POST', '/api/wrong/add', '{\"questionId\":5}', '{\"code\":200,\"msg\":\"添加成功\"}', '192.168.1.105', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36', 85, 1, '2025-12-01 16:00:00');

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
) ENGINE = InnoDB AUTO_INCREMENT = 26 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of paper
-- ----------------------------
INSERT INTO `paper` VALUES (1, '中药学基础测试卷', '涵盖中药四气五味、升降浮沉、归经等基础知识的测试', 1, 120, 100, '2025-11-20 09:00:00', '2025-11-20 09:00:00', 9999, 1);
INSERT INTO `paper` VALUES (2, '方剂学综合测试卷', '测试常用方剂的组成、功效、主治等知识', 1, 90, 100, '2025-11-20 10:00:00', '2025-11-20 10:00:00', 9999, 1);
INSERT INTO `paper` VALUES (3, '中医基础理论月考卷', '阴阳学说、五行学说、气血津液等基础理论', 1, 90, 100, '2025-11-20 11:00:00', '2025-11-20 11:00:00', 9999, 1);
INSERT INTO `paper` VALUES (4, '针灸学实践操作考试卷', '腧穴定位、针刺操作、艾灸应用等内容', 1, 120, 100, '2025-11-20 14:00:00', '2025-11-20 14:00:00', 9999, 1);
INSERT INTO `paper` VALUES (5, '中医诊断学综合测试卷', '四诊、八纲辨证、脏腑辨证等诊断方法', 2, 120, 100, '2025-11-20 15:00:00', '2025-11-20 15:00:00', 9999, 1);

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
) ENGINE = InnoDB AUTO_INCREMENT = 106 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of paper_question
-- ----------------------------
-- 试卷1：中药学基础测试卷 (题目1-10)
INSERT INTO `paper_question` VALUES (1, 1, 1, 10, 1);
INSERT INTO `paper_question` VALUES (2, 1, 2, 10, 2);
INSERT INTO `paper_question` VALUES (3, 1, 3, 10, 3);
INSERT INTO `paper_question` VALUES (4, 1, 4, 10, 4);
INSERT INTO `paper_question` VALUES (5, 1, 5, 15, 5);
INSERT INTO `paper_question` VALUES (6, 1, 6, 10, 6);
INSERT INTO `paper_question` VALUES (7, 1, 7, 10, 7);
INSERT INTO `paper_question` VALUES (8, 1, 8, 10, 8);
INSERT INTO `paper_question` VALUES (9, 1, 9, 10, 9);
INSERT INTO `paper_question` VALUES (10, 1, 10, 5, 10);

-- 试卷2：方剂学综合测试卷 (题目11-20)
INSERT INTO `paper_question` VALUES (11, 2, 11, 10, 1);
INSERT INTO `paper_question` VALUES (12, 2, 12, 10, 2);
INSERT INTO `paper_question` VALUES (13, 2, 13, 10, 3);
INSERT INTO `paper_question` VALUES (14, 2, 14, 10, 4);
INSERT INTO `paper_question` VALUES (15, 2, 15, 15, 5);
INSERT INTO `paper_question` VALUES (16, 2, 16, 10, 6);
INSERT INTO `paper_question` VALUES (17, 2, 17, 10, 7);
INSERT INTO `paper_question` VALUES (18, 2, 18, 10, 8);
INSERT INTO `paper_question` VALUES (19, 2, 19, 10, 9);
INSERT INTO `paper_question` VALUES (20, 2, 20, 5, 10);

-- 试卷3：中医基础理论月考卷 (题目21-25, 11, 12, 26, 27, 28)
INSERT INTO `paper_question` VALUES (21, 3, 21, 10, 1);
INSERT INTO `paper_question` VALUES (22, 3, 22, 10, 2);
INSERT INTO `paper_question` VALUES (23, 3, 23, 10, 3);
INSERT INTO `paper_question` VALUES (24, 3, 24, 10, 4);
INSERT INTO `paper_question` VALUES (25, 3, 25, 15, 5);
INSERT INTO `paper_question` VALUES (26, 3, 26, 10, 6);
INSERT INTO `paper_question` VALUES (27, 3, 27, 10, 7);
INSERT INTO `paper_question` VALUES (28, 3, 28, 10, 8);
INSERT INTO `paper_question` VALUES (29, 3, 29, 10, 9);
INSERT INTO `paper_question` VALUES (30, 3, 30, 5, 10);

-- 试卷4：针灸学实践操作考试卷 (题目26-30, 1, 2, 3, 31, 32, 33)
INSERT INTO `paper_question` VALUES (31, 4, 26, 12, 1);
INSERT INTO `paper_question` VALUES (32, 4, 27, 12, 2);
INSERT INTO `paper_question` VALUES (33, 4, 28, 12, 3);
INSERT INTO `paper_question` VALUES (34, 4, 29, 13, 4);
INSERT INTO `paper_question` VALUES (35, 4, 30, 13, 5);
INSERT INTO `paper_question` VALUES (36, 4, 31, 10, 6);
INSERT INTO `paper_question` VALUES (37, 4, 32, 10, 7);
INSERT INTO `paper_question` VALUES (38, 4, 33, 8, 8);

-- 试卷5：中医诊断学综合测试卷 (随机) - 题目由系统随机生成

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
-- 中药学题目 (1-10)
INSERT INTO `question` VALUES (1, '中药的"四气"是指药物的什么性质？', 1, '中药学', 1, '中药药性理论基础知识', '2025-11-20 09:00:00', '2025-11-20 09:00:00', 9999, 1);
INSERT INTO `question` VALUES (2, '以下哪项属于中药的"五味"？', 1, '中药学', 1, '中药五味理论', '2025-11-20 09:05:00', '2025-11-20 09:05:00', 9999, 1);
INSERT INTO `question` VALUES (3, '具有发散风寒作用的药物大多属于何种药性？', 1, '中药学', 2, '药性与功效的关系', '2025-11-20 09:10:00', '2025-11-20 09:10:00', 9999, 1);
INSERT INTO `question` VALUES (4, '以下哪味药具有清热解毒的功效？', 1, '中药学', 2, '清热药知识', '2025-11-20 09:15:00', '2025-11-20 09:15:00', 9999, 1);
INSERT INTO `question` VALUES (5, '中药的归经是指什么？', 2, '中药学', 3, '中药归经理论', '2025-11-20 09:20:00', '2025-11-20 09:20:00', 9999, 1);
INSERT INTO `question` VALUES (6, '人参的主要功效是什么？', 1, '中药学', 2, '补气药知识', '2025-11-20 09:25:00', '2025-11-20 09:25:00', 9999, 1);
INSERT INTO `question` VALUES (7, '具有活血化瘀作用的药物是？', 1, '中药学', 2, '活血化瘀药', '2025-11-20 09:30:00', '2025-11-20 09:30:00', 9999, 1);
INSERT INTO `question` VALUES (8, '麻黄的功效不包括以下哪项？', 1, '中药学', 2, '解表药知识', '2025-11-20 09:35:00', '2025-11-20 09:35:00', 9999, 1);
INSERT INTO `question` VALUES (9, '以下哪项不是中药的炮制目的？', 1, '中药学', 3, '中药炮制学', '2025-11-20 09:40:00', '2025-11-20 09:40:00', 9999, 1);
INSERT INTO `question` VALUES (10, '中药十八反是指药物的配伍禁忌。', 3, '中药学', 1, '中药配伍禁忌', '2025-11-20 09:45:00', '2025-11-20 09:45:00', 9999, 1);

-- 方剂学题目 (11-20)
INSERT INTO `question` VALUES (11, '麻黄汤的组成药物不包括以下哪味？', 1, '方剂学', 2, '解表剂组成', '2025-11-20 10:00:00', '2025-11-20 10:00:00', 9999, 1);
INSERT INTO `question` VALUES (12, '四君子汤的功效是？', 1, '方剂学', 1, '补气剂基础方', '2025-11-20 10:05:00', '2025-11-20 10:05:00', 9999, 1);
INSERT INTO `question` VALUES (13, '以下哪项不属于桂枝汤的主治证候？', 1, '方剂学', 3, '桂枝汤适应症', '2025-11-20 10:10:00', '2025-11-20 10:10:00', 9999, 1);
INSERT INTO `question` VALUES (14, '六味地黄丸的主治证型是？', 1, '方剂学', 2, '补肾阴方剂', '2025-11-20 10:15:00', '2025-11-20 10:15:00', 9999, 1);
INSERT INTO `question` VALUES (15, '下列方剂中，具有疏肝解郁功效的是？', 2, '方剂学', 3, '理气剂分类', '2025-11-20 10:20:00', '2025-11-20 10:20:00', 9999, 1);
INSERT INTO `question` VALUES (16, '逍遥散的主治不包括以下哪项？', 1, '方剂学', 2, '逍遥散适应症', '2025-11-20 10:25:00', '2025-11-20 10:25:00', 9999, 1);
INSERT INTO `question` VALUES (17, '具有清热燥湿作用的方剂是？', 1, '方剂学', 2, '清热剂分类', '2025-11-20 10:30:00', '2025-11-20 10:30:00', 9999, 1);
INSERT INTO `question` VALUES (18, '补中益气汤的君药是？', 1, '方剂学', 3, '方剂配伍分析', '2025-11-20 10:35:00', '2025-11-20 10:35:00', 9999, 1);
INSERT INTO `question` VALUES (19, '下列哪首方剂不属于"消导剂"范畴？', 1, '方剂学', 2, '方剂分类', '2025-11-20 10:40:00', '2025-11-20 10:40:00', 9999, 1);
INSERT INTO `question` VALUES (20, '方剂的君臣佐使中，"臣药"的作用是辅助君药加强治疗主病或主证。', 3, '方剂学', 1, '方剂配伍理论', '2025-11-20 10:45:00', '2025-11-20 10:45:00', 9999, 1);

-- 中医基础理论题目 (21-30)
INSERT INTO `question` VALUES (21, '中医学理论体系的主要特点是？', 2, '中医基础理论', 2, '中医基本特点', '2025-11-20 11:00:00', '2025-11-20 11:00:00', 9999, 1);
INSERT INTO `question` VALUES (22, '阴阳学说中，"阴阳互根"是指？', 1, '中医基础理论', 3, '阴阳相互关系', '2025-11-20 11:05:00', '2025-11-20 11:05:00', 9999, 1);
INSERT INTO `question` VALUES (23, '五行中"木"对应的脏腑是？', 1, '中医基础理论', 1, '五行脏腑对应', '2025-11-20 11:10:00', '2025-11-20 11:10:00', 9999, 1);
INSERT INTO `question` VALUES (24, '气的功能不包括以下哪项？', 1, '中医基础理论', 2, '气的作用', '2025-11-20 11:15:00', '2025-11-20 11:15:00', 9999, 1);
INSERT INTO `question` VALUES (25, '以下哪项不属于"六淫"致病特点？', 2, '中医基础理论', 3, '外感病因特点', '2025-11-20 11:20:00', '2025-11-20 11:20:00', 9999, 1);
INSERT INTO `question` VALUES (26, '心主血脉，开窍于？', 1, '中医基础理论', 1, '五脏与官窍关系', '2025-11-20 11:25:00', '2025-11-20 11:25:00', 9999, 1);
INSERT INTO `question` VALUES (27, '脾主运化，开窍于口，其华在？', 1, '中医基础理论', 2, '脾的生理功能', '2025-11-20 11:30:00', '2025-11-20 11:30:00', 9999, 1);
INSERT INTO `question` VALUES (28, '肺主气，司呼吸，开窍于？', 1, '中医基础理论', 1, '肺的生理功能', '2025-11-20 11:35:00', '2025-11-20 11:35:00', 9999, 1);
INSERT INTO `question` VALUES (29, '肾藏精，主水，开窍于？', 1, '中医基础理论', 1, '肾的生理功能', '2025-11-20 11:40:00', '2025-11-20 11:40:00', 9999, 1);
INSERT INTO `question` VALUES (30, "中医认为'怒'伤哪个脏腑？", 1, '中医基础理论', 1, '情志与脏腑关系', '2025-11-20 11:45:00', '2025-11-20 11:45:00', 9999, 1);

-- 针灸学题目 (31-40)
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

-- 中医诊断学题目 (41-50)
INSERT INTO `question` VALUES (41, '中医诊断学的基本原则包括？', 2, '中医诊断学', 2, '诊法原则', '2025-11-20 15:00:00', '2025-11-20 15:00:00', 9999, 1);
INSERT INTO `question` VALUES (42, '正常脉象的特点是"有胃、有神、有根"。', 3, '中医诊断学', 1, '正常脉象特征', '2025-11-20 15:05:00', '2025-11-20 15:05:00', 9999, 1);
INSERT INTO `question` VALUES (43, '以下哪项不属于"八纲辨证"的内容？', 1, '中医诊断学', 1, '八纲辨证理论', '2025-11-20 15:10:00', '2025-11-20 15:10:00', 9999, 1);
INSERT INTO `question` VALUES (44, '舌苔黄腻多见于何种证型？', 1, '中医诊断学', 2, '舌苔诊察', '2025-11-20 15:15:00', '2025-11-20 15:15:00', 9999, 1);
INSERT INTO `question` VALUES (45, '面色苍白多见于？', 1, '中医诊断学', 2, '望面色', '2025-11-20 15:20:00', '2025-11-20 15:20:00', 9999, 1);
INSERT INTO `question` VALUES (46, '以下哪项不属于"闻诊"的内容？', 1, '中医诊断学', 2, '闻诊范围', '2025-11-20 15:25:00', '2025-11-20 15:25:00', 9999, 1);
INSERT INTO `question` VALUES (47, '问诊中的"十问歌"包括哪些内容？', 2, '中医诊断学', 3, '问诊要点', '2025-11-20 15:30:00', '2025-11-20 15:30:00', 9999, 1);
INSERT INTO `question` VALUES (48, '脉诊时，医生应使用哪几指按脉？', 1, '中医诊断学', 1, '脉诊操作', '2025-11-20 15:35:00', '2025-11-20 15:35:00', 9999, 1);
INSERT INTO `question` VALUES (49, '肝火上炎证的常见临床表现不包括？', 1, '中医诊断学', 3, '脏腑辨证', '2025-11-20 15:40:00', '2025-11-20 15:40:00', 9999, 1);
INSERT INTO `question` VALUES (50, '中医诊断要求"四诊合参"，即望闻问切综合分析。', 3, '中医诊断学', 1, '诊断原则', '2025-11-20 15:45:00', '2025-11-20 15:45:00', 9999, 1);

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
-- 中药学题目选项 (1-10)
INSERT INTO `question_info` VALUES (1, 1, '寒热温凉', '酸苦甘辛咸', '升降浮沉', '有毒无毒', NULL, NULL, 'A', '四气是指药物的寒、热、温、凉四种药性，是中药药性理论的核心内容。');
INSERT INTO `question_info` VALUES (2, 2, '辛甘酸苦', '甘酸苦辛咸', '酸苦甘辛咸', '辛甘酸咸涩', NULL, NULL, 'B', '五味是指药物的辛、甘、酸、苦、咸五种味道，还有涩味附于酸。');
INSERT INTO `question_info` VALUES (3, 3, '寒凉', '温热', '平性', '温', NULL, NULL, 'B', '发散风寒的药物多属温热之性，能温通阳气、发散风寒。');
INSERT INTO `question_info` VALUES (4, 4, '人参', '黄芪', '金银花', '当归', NULL, NULL, 'C', '金银花具有清热解毒、疏散风热的功效，是常用的清热药。');
INSERT INTO `question_info` VALUES (5, 5, '药物对脏腑经络的选择性作用', '药物的四气五味', '药物的升降浮沉', '药物的毒性', NULL, NULL, 'A', '归经是指药物对机体某些脏腑、经络的选择性作用，是药性理论的重要组成部分。');
INSERT INTO `question_info` VALUES (6, 6, '大补元气', '补脾益肺', '生津养血', '以上都是', NULL, NULL, 'D', '人参为"补气第一要药"，具有大补元气、补脾益肺、生津养血、安神益智等多种功效。');
INSERT INTO `question_info` VALUES (7, 7, '丹参', '红花', '桃仁', '以上都是', NULL, NULL, 'D', '活血化瘀药具有疏通经络、活血化瘀、消肿止痛等功效，丹参、红花、桃仁都是常用药物。');
INSERT INTO `question_info` VALUES (8, 8, '发汗解表', '宣肺平喘', '利水消肿', '清热解毒', NULL, NULL, 'D', '麻黄具有发汗解表、宣肺平喘、利水消肿的功效，不具有清热解毒作用。');
INSERT INTO `question_info` VALUES (9, 9, '降低毒性', '增强疗效', '改变药性', '增加成本', NULL, NULL, 'D', '中药炮制的目的包括降低毒性、增强疗效、改变药性、便于贮藏等，不包括增加成本。');
INSERT INTO `question_info` VALUES (10, 10, '正确', '错误', NULL, NULL, NULL, NULL, 'A', '中药十八反是指某些药物合用会产生剧烈的毒副作用，属于中药配伍禁忌的重要内容。');

-- 方剂学题目选项 (11-20)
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

-- 中医基础理论题目选项 (21-30)
INSERT INTO `question_info` VALUES (21, 21, '整体观念', '辨证论治', '以上都是', '以上都不是', NULL, NULL, 'C', '中医学理论体系的主要特点是整体观念和辨证论治。');
INSERT INTO `question_info` VALUES (22, 22, '阴阳相互对立', '阴阳相互依存', '阴阳相互转化', '阴阳相互消长', NULL, NULL, 'B', '阴阳互根是指阴阳相互依存，任何一方都不能脱离另一方而单独存在。');
INSERT INTO `question_info` VALUES (23, 23, '心', '肝', '脾', '肺', NULL, NULL, 'B', '五行中"木"对应肝脏，具有生长、升发、条达舒畅的特性。');
INSERT INTO `question_info` VALUES (24, 24, '推动作用', '温煦作用', '防御作用', '以上都不是', NULL, NULL, 'D', '气具有推动、温煦、防御、固摄、气化、营养等多种作用。');
INSERT INTO `question_info` VALUES (25, 25, '外感性', '季节性', '地域性', '以上都不是', NULL, NULL, 'D', '六淫致病的特点包括外感性、季节性、地域性、相兼性等，"以上都不是"不是特点。');
INSERT INTO `question_info` VALUES (26, 26, '舌', '鼻', '目', '耳', NULL, NULL, 'A', '心开窍于舌，舌为心之苗，心气通于舌。');
INSERT INTO `question_info` VALUES (27, 27, '毛', '爪', '唇', '面', NULL, NULL, 'C', '脾其华在唇四白，脾开窍于口。');
INSERT INTO `question_info` VALUES (28, 28, '鼻', '舌', '目', '耳', NULL, NULL, 'A', '肺开窍于鼻，鼻为肺之窍，肺气通于鼻。');
INSERT INTO `question_info` VALUES (29, 29, '舌', '鼻', '前后二阴', '耳', NULL, NULL, 'D', '肾开窍于耳及前后二阴，耳为肾之窍。');
INSERT INTO `question_info` VALUES (30, 30, '心', '肝', '脾', '肺', NULL, NULL, 'B', '怒伤肝，喜伤心，思伤脾，忧伤肺，恐伤肾。');

-- 针灸学题目选项 (31-40)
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

-- 中医诊断学题目选项 (41-50)
INSERT INTO `question_info` VALUES (41, 41, '审内外', '辨寒热', '以上都是', '以上都不是', NULL, NULL, 'A', '中医诊断学的基本原则包括审内外、察阴阳、辨虚实、别标本等。');
INSERT INTO `question_info` VALUES (42, 42, '正确', '错误', NULL, NULL, NULL, NULL, 'A', '正常脉象具有从容和缓、流利利盈的特点，概括为"有胃、有神、有根"。');
INSERT INTO `question_info` VALUES (43, 43, '阴阳', '表里', '寒热', '气血', NULL, NULL, 'D', '八纲辨证是指阴阳、表里、寒热、虚实八纲，不包括气血。');
INSERT INTO `question_info` VALUES (44, 44, '湿热内蕴', '寒湿困脾', '食积停滞', '脾胃虚弱', NULL, NULL, 'A', '舌苔黄腻多见于湿热内蕴证，黄主热，腻主湿。');
INSERT INTO `question_info` VALUES (45, 45, '气虚', '血虚', '阳虚', '以上都是', NULL, NULL, 'D', '面色苍白多见于气虚、血虚、阳虚等虚寒证候。');
INSERT INTO `question_info` VALUES (46, 46, '听声音', '嗅气味', '问症状', '以上都是', NULL, NULL, 'C', '闻诊包括听声音和嗅气味，问症状属于问诊的内容。');
INSERT INTO `question_info` VALUES (47, 47, '寒热', '汗', '二便', '以上都是', NULL, NULL, 'D', '十问歌包括问寒热、问汗、问头身、问二便、问饮食、问胸腹等内容。');
INSERT INTO `question_info` VALUES (48, 48, '一指', '二指', '三指', '四指', NULL, NULL, 'C', '脉诊时医生常用食指、中指、无名指三指按脉，分别称为寸、关、尺三部。');
INSERT INTO `question_info` VALUES (49, 49, '头痛眩晕', '面红目赤', '口苦咽干', '畏寒肢冷', NULL, NULL, 'D', '肝火上炎证主要表现为火热上炎症状，畏寒肢冷属于虚寒证的表现。');
INSERT INTO `question_info` VALUES (50, 50, '正确', '错误', NULL, NULL, NULL, NULL, 'A', '四诊合参是中医诊断的基本原则，要求将望闻问切四种诊法综合运用分析。');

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
) ENGINE = InnoDB AUTO_INCREMENT = 51 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '题目标签关联表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of question_tag_relations
-- ----------------------------
INSERT INTO `question_tag_relations` VALUES (1, 1, 1, '2025-11-20 09:00:00');
INSERT INTO `question_tag_relations` VALUES (2, 2, 1, '2025-11-20 09:05:00');
INSERT INTO `question_tag_relations` VALUES (3, 5, 2, '2025-11-20 09:20:00');
INSERT INTO `question_tag_relations` VALUES (4, 8, 3, '2025-11-20 09:35:00');
INSERT INTO `question_tag_relations` VALUES (5, 12, 1, '2025-11-20 10:05:00');
INSERT INTO `question_tag_relations` VALUES (6, 15, 2, '2025-11-20 10:20:00');
INSERT INTO `question_tag_relations` VALUES (7, 18, 3, '2025-11-20 10:35:00');
INSERT INTO `question_tag_relations` VALUES (8, 22, 2, '2025-11-20 11:05:00');
INSERT INTO `question_tag_relations` VALUES (9, 25, 2, '2025-11-20 11:20:00');
INSERT INTO `question_tag_relations` VALUES (10, 31, 1, '2025-11-20 14:00:00');
INSERT INTO `question_tag_relations` VALUES (11, 35, 3, '2025-11-20 14:20:00');
INSERT INTO `question_tag_relations` VALUES (12, 39, 2, '2025-11-20 14:40:00');
INSERT INTO `question_tag_relations` VALUES (13, 43, 1, '2025-11-20 15:10:00');
INSERT INTO `question_tag_relations` VALUES (14, 47, 2, '2025-11-20 15:30:00');
INSERT INTO `question_tag_relations` VALUES (15, 49, 3, '2025-11-20 15:40:00');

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
) ENGINE = InnoDB AUTO_INCREMENT = 26 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '题目标签表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of question_tags
-- ----------------------------
INSERT INTO `question_tags` VALUES (1, '重点', '#ff4d4f', '重要知识点，需要重点掌握', 6, 9999, '2025-11-15 09:00:00');
INSERT INTO `question_tags` VALUES (2, '难点', '#faad14', '较难理解的内容', 6, 9999, '2025-11-15 09:05:00');
INSERT INTO `question_tags` VALUES (3, '常考', '#52c41a', '考试经常涉及的内容', 4, 9999, '2025-11-15 09:10:00');
INSERT INTO `question_tags` VALUES (4, '基础', '#1890ff', '基础知识内容', 0, 9999, '2025-11-15 09:15:00');
INSERT INTO `question_tags` VALUES (5, '进阶', '#722ed1', '需要深入理解的内容', 0, 9999, '2025-11-15 09:20:00');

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
) ENGINE = InnoDB AUTO_INCREMENT = 31 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of score
-- ----------------------------
INSERT INTO `score` VALUES (1, 1, 1, 85.00, 1, '2025-06-15 11:00:00', '2025-06-15 11:30:00');
INSERT INTO `score` VALUES (2, 2, 1, 72.00, 1, '2025-06-15 11:00:00', '2025-06-15 11:30:00');
INSERT INTO `score` VALUES (3, 3, 1, 90.00, 1, '2025-06-15 11:00:00', '2025-06-15 11:30:00');
INSERT INTO `score` VALUES (4, 4, 1, 68.00, 1, '2025-06-15 11:00:00', '2025-06-15 11:30:00');
INSERT INTO `score` VALUES (5, 1, 2, 78.00, 1, '2025-07-10 15:30:00', '2025-07-10 16:00:00');
INSERT INTO `score` VALUES (6, 2, 2, 88.00, 1, '2025-07-10 15:30:00', '2025-07-10 16:00:00');
INSERT INTO `score` VALUES (7, 3, 2, 82.00, 1, '2025-07-10 15:30:00', '2025-07-10 16:00:00');
INSERT INTO `score` VALUES (8, 3, 4, 92.00, 1, '2025-11-20 10:30:00', '2025-11-20 11:00:00');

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
INSERT INTO `study_statistics` VALUES (1, 1, '2025-12-01', 1, 45, 20, 16, 4, '2025-12-01 23:59:59', '2025-12-01 23:59:59');
INSERT INTO `study_statistics` VALUES (2, 1, '2025-12-02', 2, 60, 25, 20, 5, '2025-12-02 23:59:59', '2025-12-02 23:59:59');
INSERT INTO `study_statistics` VALUES (3, 1, '2025-12-03', 3, 30, 15, 12, 3, '2025-12-03 23:59:59', '2025-12-03 23:59:59');
INSERT INTO `study_statistics` VALUES (4, 2, '2025-12-01', 1, 50, 22, 17, 5, '2025-12-01 23:59:59', '2025-12-01 23:59:59');
INSERT INTO `study_statistics` VALUES (5, 2, '2025-12-02', 2, 55, 24, 19, 5, '2025-12-02 23:59:59', '2025-12-02 23:59:59');
INSERT INTO `study_statistics` VALUES (6, 3, '2025-12-01', NULL, 90, 40, 35, 5, '2025-12-01 23:59:59', '2025-12-01 23:59:59');
INSERT INTO `study_statistics` VALUES (7, 3, '2025-12-02', 4, 40, 18, 16, 2, '2025-12-02 23:59:59', '2025-12-02 23:59:59');
INSERT INTO `study_statistics` VALUES (8, 4, '2025-12-01', 5, 35, 16, 12, 4, '2025-12-01 23:59:59', '2025-12-01 23:59:59');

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
) ENGINE = InnoDB AUTO_INCREMENT = 21 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '系统配置表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of system_configs
-- ----------------------------
INSERT INTO `system_configs` VALUES (1, 'system.name', '中医药知识测试系统', 'string', '系统名称', 1, '2025-11-01 09:00:00', '2025-11-01 09:00:00');
INSERT INTO `system_configs` VALUES (2, 'system.version', '1.0.0', 'string', '系统版本号', 1, '2025-11-01 09:00:00', '2025-11-01 09:00:00');
INSERT INTO `system_configs` VALUES (3, 'exam.default_duration', '120', 'number', '默认考试时长（分钟）', 1, '2025-11-01 09:00:00', '2025-11-01 09:00:00');
INSERT INTO `system_configs` VALUES (4, 'exam.auto_submit_enabled', 'true', 'boolean', '是否启用自动交卷', 0, '2025-11-01 09:00:00', '2025-11-01 09:00:00');
INSERT INTO `system_configs` VALUES (5, 'user.daily_login_points', '5', 'number', '每日登录积分奖励', 1, '2025-11-01 09:00:00', '2025-11-01 09:00:00');
INSERT INTO `system_configs` VALUES (6, 'user.correct_answer_points', '2', 'number', '答对一题积分奖励', 1, '2025-11-01 09:00:00', '2025-11-01 09:00:00');
INSERT INTO `system_configs` VALUES (7, 'user.publish_discussion_points', '10', 'number', '发布讨论积分奖励', 1, '2025-11-01 09:00:00', '2025-11-01 09:00:00');
INSERT INTO `system_configs` VALUES (8, 'user.reply_discussion_points', '5', 'number', '回复讨论积分奖励', 1, '2025-11-01 09:00:00', '2025-11-01 09:00:00');
INSERT INTO `system_configs` VALUES (9, 'user.best_answer_points', '20', 'number', '被选为最佳答案积分奖励', 1, '2025-11-01 09:00:00', '2025-11-01 09:00:00');
INSERT INTO `system_configs` VALUES (10, 'system.maintenance_mode', 'false', 'boolean', '系统维护模式', 0, '2025-11-01 09:00:00', '2025-11-01 09:00:00');
INSERT INTO `system_configs` VALUES (11, 'system.notice', '欢迎使用中医药知识测试系统！', 'string', '系统公告', 1, '2025-11-01 09:00:00', '2025-12-01 09:00:00');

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
) ENGINE = InnoDB AUTO_INCREMENT = 10005 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of user
-- ----------------------------
INSERT INTO `user` VALUES (1, 'zhangsan', 'user123', 'zhangsan@example.com', '13800000001', 1, 1, '2025-11-10 21:03:37', '2025-12-22 18:42:33');
INSERT INTO `user` VALUES (2, 'lisi', 'user123', 'lisi@example.com', '13800000002', 1, 1, '2025-11-10 21:03:37', '2025-12-22 18:42:33');
INSERT INTO `user` VALUES (3, 'wangwu', 'user123', 'wangwu@example.com', '13800000003', 1, 1, '2025-11-10 21:03:37', '2025-12-22 18:42:33');
INSERT INTO `user` VALUES (4, 'zhaoliu', '123456', 'zhaoliu@example.com', '13800000004', 1, 1, '2025-11-10 21:03:37', '2025-12-22 18:42:33');
INSERT INTO `user` VALUES (5, 'retet', 'retgr', 'sad@adaaa', '12541412326', 1, 1, '2025-11-10 21:10:12', '2025-12-22 18:42:33');
INSERT INTO `user` VALUES (10, 'hhh', '123456', 'ad@wde', '15896365245', 1, 1, '2025-11-10 21:15:03', '2025-12-22 18:42:33');
INSERT INTO `user` VALUES (12, 'hf', '123456', '123@aa', '12530302020', 1, 1, '2025-11-11 18:50:31', '2025-12-22 18:42:33');
INSERT INTO `user` VALUES (14, 'bvbn', '123456', '996@dff', '14575849685', 1, 1, '2025-11-11 20:14:01', '2025-12-22 18:42:33');
INSERT INTO `user` VALUES (9999, 'admin', 'admin123', 'admin@example.com', '13800000000', 0, 1, '2025-11-11 00:06:06', '2025-11-22 16:43:01');
INSERT INTO `user` VALUES (10003, 'zy', '', 'zy@example.com', NULL, 1, 1, '2025-12-21 21:30:39', '2025-12-22 18:42:33');
INSERT INTO `user` VALUES (10004, 'ljw', '', 'ljw@example.com', NULL, 1, 1, '2025-12-21 21:42:43', '2025-12-22 18:42:33');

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
) ENGINE = InnoDB AUTO_INCREMENT = 244 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of user_answer
-- ----------------------------
-- exam_record_id 1 的答题记录 (张三 - 中药学基础测试)
INSERT INTO `user_answer` VALUES (1, 1, 1, 'A', 'A', 1, 10, 10, '2025-06-15 09:00:00', '2025-06-15 09:00:00');
INSERT INTO `user_answer` VALUES (2, 1, 2, 'B', 'B', 1, 10, 10, '2025-06-15 09:00:00', '2025-06-15 09:00:00');
INSERT INTO `user_answer` VALUES (3, 1, 3, 'B', 'B', 1, 10, 10, '2025-06-15 09:00:00', '2025-06-15 09:00:00');
INSERT INTO `user_answer` VALUES (4, 1, 4, 'C', 'C', 1, 10, 10, '2025-06-15 09:00:00', '2025-06-15 09:00:00');
INSERT INTO `user_answer` VALUES (5, 1, 5, 'A', 'A', 0, 0, 15, '2025-06-15 09:00:00', '2025-06-15 09:00:00');
INSERT INTO `user_answer` VALUES (6, 1, 6, 'D', 'D', 1, 10, 10, '2025-06-15 09:00:00', '2025-06-15 09:00:00');
INSERT INTO `user_answer` VALUES (7, 1, 7, 'D', 'D', 1, 10, 10, '2025-06-15 09:00:00', '2025-06-15 09:00:00');
INSERT INTO `user_answer` VALUES (8, 1, 8, 'A', 'D', 0, 0, 10, '2025-06-15 09:00:00', '2025-06-15 09:00:00');
INSERT INTO `user_answer` VALUES (9, 1, 9, 'B', 'D', 0, 0, 10, '2025-06-15 09:00:00', '2025-06-15 09:00:00');
INSERT INTO `user_answer` VALUES (10, 1, 10, 'B', 'A', 0, 0, 5, '2025-06-15 09:00:00', '2025-06-15 09:00:00');

-- exam_record_id 2 的答题记录 (李四 - 中药学基础测试)
INSERT INTO `user_answer` VALUES (11, 2, 1, 'A', 'A', 1, 10, 10, '2025-06-15 09:00:00', '2025-06-15 09:00:00');
INSERT INTO `user_answer` VALUES (12, 2, 2, 'B', 'B', 1, 10, 10, '2025-06-15 09:00:00', '2025-06-15 09:00:00');
INSERT INTO `user_answer` VALUES (13, 2, 3, 'A', 'B', 0, 0, 10, '2025-06-15 09:00:00', '2025-06-15 09:00:00');
INSERT INTO `user_answer` VALUES (14, 2, 4, 'C', 'C', 1, 10, 10, '2025-06-15 09:00:00', '2025-06-15 09:00:00');
INSERT INTO `user_answer` VALUES (15, 2, 5, 'A', 'A', 1, 15, 15, '2025-06-15 09:00:00', '2025-06-15 09:00:00');
INSERT INTO `user_answer` VALUES (16, 2, 6, 'A', 'D', 0, 0, 10, '2025-06-15 09:00:00', '2025-06-15 09:00:00');
INSERT INTO `user_answer` VALUES (17, 2, 7, 'D', 'D', 1, 10, 10, '2025-06-15 09:00:00', '2025-06-15 09:00:00');
INSERT INTO `user_answer` VALUES (18, 2, 8, 'D', 'D', 1, 10, 10, '2025-06-15 09:00:00', '2025-06-15 09:00:00');
INSERT INTO `user_answer` VALUES (19, 2, 9, 'C', 'D', 0, 0, 10, '2025-06-15 09:00:00', '2025-06-15 09:00:00');
INSERT INTO `user_answer` VALUES (20, 2, 10, 'A', 'A', 1, 5, 5, '2025-06-15 09:00:00', '2025-06-15 09:00:00');

-- exam_record_id 3 的答题记录 (王五 - 中药学基础测试)
INSERT INTO `user_answer` VALUES (21, 3, 1, 'A', 'A', 1, 10, 10, '2025-06-15 09:00:00', '2025-06-15 09:00:00');
INSERT INTO `user_answer` VALUES (22, 3, 2, 'B', 'B', 1, 10, 10, '2025-06-15 09:00:00', '2025-06-15 09:00:00');
INSERT INTO `user_answer` VALUES (23, 3, 3, 'B', 'B', 1, 10, 10, '2025-06-15 09:00:00', '2025-06-15 09:00:00');
INSERT INTO `user_answer` VALUES (24, 3, 4, 'C', 'C', 1, 10, 10, '2025-06-15 09:00:00', '2025-06-15 09:00:00');
INSERT INTO `user_answer` VALUES (25, 3, 5, 'A', 'A', 1, 15, 15, '2025-06-15 09:00:00', '2025-06-15 09:00:00');
INSERT INTO `user_answer` VALUES (26, 3, 6, 'D', 'D', 1, 10, 10, '2025-06-15 09:00:00', '2025-06-15 09:00:00');
INSERT INTO `user_answer` VALUES (27, 3, 7, 'D', 'D', 1, 10, 10, '2025-06-15 09:00:00', '2025-06-15 09:00:00');
INSERT INTO `user_answer` VALUES (28, 3, 8, 'D', 'D', 1, 10, 10, '2025-06-15 09:00:00', '2025-06-15 09:00:00');
INSERT INTO `user_answer` VALUES (29, 3, 9, 'D', 'D', 1, 10, 10, '2025-06-15 09:00:00', '2025-06-15 09:00:00');
INSERT INTO `user_answer` VALUES (30, 3, 10, 'A', 'A', 1, 5, 5, '2025-06-15 09:00:00', '2025-06-15 09:00:00');

-- exam_record_id 5 的答题记录 (张三 - 方剂学综合测试)
INSERT INTO `user_answer` VALUES (31, 5, 11, 'D', 'D', 1, 10, 10, '2025-07-10 14:00:00', '2025-07-10 14:00:00');
INSERT INTO `user_answer` VALUES (32, 5, 12, 'A', 'A', 1, 10, 10, '2025-07-10 14:00:00', '2025-07-10 14:00:00');
INSERT INTO `user_answer` VALUES (33, 5, 13, 'A', 'D', 0, 0, 10, '2025-07-10 14:00:00', '2025-07-10 14:00:00');
INSERT INTO `user_answer` VALUES (34, 5, 14, 'A', 'A', 1, 10, 10, '2025-07-10 14:00:00', '2025-07-10 14:00:00');
INSERT INTO `user_answer` VALUES (35, 5, 15, 'A', 'D', 0, 0, 15, '2025-07-10 14:00:00', '2025-07-10 14:00:00');
INSERT INTO `user_answer` VALUES (36, 5, 16, 'A', 'C', 0, 0, 10, '2025-07-10 14:00:00', '2025-07-10 14:00:00');
INSERT INTO `user_answer` VALUES (37, 5, 17, 'C', 'C', 1, 10, 10, '2025-07-10 14:00:00', '2025-07-10 14:00:00');
INSERT INTO `user_answer` VALUES (38, 5, 18, 'B', 'B', 1, 10, 10, '2025-07-10 14:00:00', '2025-07-10 14:00:00');
INSERT INTO `user_answer` VALUES (39, 5, 19, 'D', 'D', 1, 10, 10, '2025-07-10 14:00:00', '2025-07-10 14:00:00');
INSERT INTO `user_answer` VALUES (40, 5, 20, 'A', 'A', 1, 5, 5, '2025-07-10 14:00:00', '2025-07-10 14:00:00');

-- exam_record_id 8 的答题记录 (张三 - 中医基础理论月考)
INSERT INTO `user_answer` VALUES (41, 8, 21, 'C', 'C', 1, 10, 10, '2025-12-10 10:00:00', '2025-12-10 10:00:00');
INSERT INTO `user_answer` VALUES (42, 8, 22, 'B', 'B', 1, 10, 10, '2025-12-10 10:00:00', '2025-12-10 10:00:00');
INSERT INTO `user_answer` VALUES (43, 8, 23, 'B', 'B', 1, 10, 10, '2025-12-10 10:00:00', '2025-12-10 10:00:00');
INSERT INTO `user_answer` VALUES (44, 8, 24, 'D', 'D', 0, 0, 10, '2025-12-10 10:00:00', '2025-12-10 10:00:00');
INSERT INTO `user_answer` VALUES (45, 8, 25, 'A', 'D', 0, 0, 15, '2025-12-10 10:00:00', '2025-12-10 10:00:00');
INSERT INTO `user_answer` VALUES (46, 8, 26, 'A', 'A', 1, 10, 10, '2025-12-10 10:00:00', '2025-12-10 10:00:00');
INSERT INTO `user_answer` VALUES (47, 8, 27, 'C', 'C', 1, 10, 10, '2025-12-10 10:00:00', '2025-12-10 10:00:00');
INSERT INTO `user_answer` VALUES (48, 8, 28, 'A', 'A', 1, 10, 10, '2025-12-10 10:00:00', '2025-12-10 10:00:00');
INSERT INTO `user_answer` VALUES (49, 8, 29, 'D', 'D', 1, 10, 10, '2025-12-10 10:00:00', '2025-12-10 10:00:00');
INSERT INTO `user_answer` VALUES (50, 8, 30, 'B', 'B', 1, 5, 5, '2025-12-10 10:00:00', '2025-12-10 10:00:00');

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
) ENGINE = InnoDB AUTO_INCREMENT = 18 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of user_info
-- ----------------------------
INSERT INTO `user_info` VALUES (1, 9999, 'shmily', 1, '1dac02b0-0a97-4f35-823d-ac0d755c3d4f289a8c7092e333c5f2bc99822cbc14fe.jpg');
INSERT INTO `user_info` VALUES (2, 1, '张三', 0, '84bb2781-fd84-48bd-8180-b3a9bb1f00df微信图片_20250924190304_3836_16.jpg');
INSERT INTO `user_info` VALUES (3, 2, '李四', 0, '2f70957d-6351-4834-8915-3932a29e212200be283988b9686a4ec359c833d26d9e.jpg');
INSERT INTO `user_info` VALUES (4, 3, '王五', 1, 'ea723df7-326b-4f97-b4ee-e2b6ed9dcd55ba7a80e416736ec44185d923224a1171.jpg');
INSERT INTO `user_info` VALUES (5, 4, '赵六', 0, '9c2351e3-6b8d-4ae1-b37f-44047e06105d404312a26de5af6713e779843022267b.jpg');
INSERT INTO `user_info` VALUES (7, 5, 'aaa', 0, 'abf830fa-6ee7-446e-8869-a1c4af1bffb1289a8c7092e333c5f2bc99822cbc14fe.jpg');
INSERT INTO `user_info` VALUES (9, 10, 'hh', 0, 'ea723df7-326b-4f97-b4ee-e2b6ed9dcd55ba7a80e416736ec44185d923224a1171.jpg');
INSERT INTO `user_info` VALUES (11, 12, 'aaa', 1, '95a55ebc-7530-4d31-9668-e9f1ab9974d1微信图片_20240716160959.jpg');
INSERT INTO `user_info` VALUES (13, 14, 'scacd', 0, 'e7799698-734a-4842-a1dd-ab771d68b3a8e5f1eb86-dac1-487b-bbad-850b5b5eb7a9_AI看图.jpg');
INSERT INTO `user_info` VALUES (16, 10003, 'zhangyuan', 1, 'c9d76a94-3733-4ee5-9ec1-b1e0675d8b7f00be283988b9686a4ec359c833d26d9e.jpg');
INSERT INTO `user_info` VALUES (17, 10004, 'longjingwei', 1, '362f3ff9-c02b-4cf6-9080-61dd0e5f0e94IMG_20250108_232011.jpg');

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
INSERT INTO `user_levels` VALUES (1, 1, '初学者', 0, 99, '🌱', '刚刚开始学习中医药知识', '2025-11-01 09:00:00');
INSERT INTO `user_levels` VALUES (2, 2, '入门者', 100, 299, '🌿', '对中医药有初步了解', '2025-11-01 09:00:00');
INSERT INTO `user_levels` VALUES (3, 3, '学徒', 300, 599, '🍃', '正在学习中医药知识', '2025-11-01 09:00:00');
INSERT INTO `user_levels` VALUES (4, 4, '学者', 600, 999, '🌸', '掌握了较多中医药知识', '2025-11-01 09:00:00');
INSERT INTO `user_levels` VALUES (5, 5, '医师', 1000, 1499, '💊', '具备较深的中医药功底', '2025-11-01 09:00:00');
INSERT INTO `user_levels` VALUES (6, 6, '专家', 1500, 2499, '🏥', '中医药知识丰富', '2025-11-01 09:00:00');
INSERT INTO `user_levels` VALUES (7, 7, '大师', 2500, 4999, '🎓', '中医药造诣深厚', '2025-11-01 09:00:00');
INSERT INTO `user_levels` VALUES (8, 8, '宗师', 5000, 0, '👑', '中医药知识的集大成者', '2025-11-01 09:00:00');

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
) ENGINE = InnoDB AUTO_INCREMENT = 26 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '用户登录日志表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of user_login_logs
-- ----------------------------
INSERT INTO `user_login_logs` VALUES (1, 1, '2025-12-01 08:30:00', '2025-12-01 18:00:00', '192.168.1.105', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36', 1, 1);
INSERT INTO `user_login_logs` VALUES (2, 1, '2025-12-02 08:45:00', '2025-12-02 17:30:00', '192.168.1.105', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36', 1, 1);
INSERT INTO `user_login_logs` VALUES (3, 2, '2025-12-01 09:00:00', '2025-12-01 18:30:00', '192.168.1.108', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36', 1, 1);
INSERT INTO `user_login_logs` VALUES (4, 2, '2025-12-02 09:15:00', '2025-12-02 17:45:00', '192.168.1.108', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36', 1, 1);
INSERT INTO `user_login_logs` VALUES (5, 3, '2025-12-01 08:00:00', '2025-12-01 19:00:00', '192.168.1.112', 'Mozilla/5.0 (iPhone; CPU iPhone OS 14_0 like Mac OS X) AppleWebKit/605.1.15', 1, 1);
INSERT INTO `user_login_logs` VALUES (6, 3, '2025-12-02 08:30:00', '2025-12-02 18:15:00', '192.168.1.112', 'Mozilla/5.0 (iPhone; CPU iPhone OS 14_0 like Mac OS X) AppleWebKit/605.1.15', 1, 1);
INSERT INTO `user_login_logs` VALUES (7, 9999, '2025-12-01 08:00:00', '2025-12-01 22:00:00', '192.168.1.100', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36', 1, 1);
INSERT INTO `user_login_logs` VALUES (8, 9999, '2025-12-02 08:00:00', '2025-12-02 23:00:00', '192.168.1.100', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36', 1, 1);
INSERT INTO `user_login_logs` VALUES (9, 4, '2025-12-01 10:00:00', '2025-12-01 16:30:00', '192.168.1.115', 'Mozilla/5.0 (iPad; CPU OS 14_0 like Mac OS X) AppleWebKit/605.1.15', 1, 1);
INSERT INTO `user_login_logs` VALUES (10, 1, '2025-12-03 09:00:00', NULL, '192.168.1.105', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36', 1, 1);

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
) ENGINE = InnoDB AUTO_INCREMENT = 41 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '用户积分表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of user_points
-- ----------------------------
-- 张三的积分记录
INSERT INTO `user_points` VALUES (1, 1, 1, 5, '每日登录积分', NULL, '2025-12-01 08:30:00');
INSERT INTO `user_points` VALUES (2, 1, 2, 40, '中药学基础测试答对8题', 1, '2025-06-15 10:45:00');
INSERT INTO `user_points` VALUES (3, 1, 3, 10, '发布讨论：关于中药"四气"的理解', 1, '2025-12-15 09:00:00');
INSERT INTO `user_points` VALUES (4, 1, 1, 5, '每日登录积分', NULL, '2025-12-02 08:45:00');
INSERT INTO `user_points` VALUES (5, 1, 2, 36, '方剂学综合测试答对8题', 2, '2025-07-10 15:15:00');
INSERT INTO `user_points` VALUES (6, 1, 1, 5, '每日登录积分', NULL, '2025-12-03 09:00:00');

-- 李四的积分记录
INSERT INTO `user_points` VALUES (7, 2, 1, 5, '每日登录积分', NULL, '2025-12-01 09:00:00');
INSERT INTO `user_points` VALUES (8, 2, 2, 34, '中药学基础测试答对7题', 1, '2025-06-15 10:50:00');
INSERT INTO `user_points` VALUES (9, 2, 4, 5, '回复讨论：关于麻黄汤与桂枝汤的区别', 2, '2025-12-16 09:20:00');
INSERT INTO `user_points` VALUES (10, 2, 1, 5, '每日登录积分', NULL, '2025-12-02 09:15:00');
INSERT INTO `user_points` VALUES (11, 2, 4, 5, '回复讨论：足三里穴的作用', 4, '2025-12-18 10:00:00');

-- 王五的积分记录
INSERT INTO `user_points` VALUES (12, 3, 1, 5, '每日登录积分', NULL, '2025-12-01 08:00:00');
INSERT INTO `user_points` VALUES (13, 3, 2, 45, '中药学基础测试答对9题', 1, '2025-06-15 10:30:00');
INSERT INTO `user_points` VALUES (14, 3, 2, 36, '方剂学综合测试答对8题', 2, '2025-07-10 15:20:00');
INSERT INTO `user_points` VALUES (15, 3, 1, 5, '每日登录积分', NULL, '2025-12-02 08:30:00');

-- 管理员的积分记录
INSERT INTO `user_points` VALUES (16, 9999, 1, 5, '每日登录积分', NULL, '2025-12-01 08:00:00');
INSERT INTO `user_points` VALUES (17, 9999, 5, 20, '被选为最佳答案：中医诊断中的气虚表现', 3, '2025-12-17 14:15:00');
INSERT INTO `user_points` VALUES (18, 9999, 1, 5, '每日登录积分', NULL, '2025-12-02 08:00:00');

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
) ENGINE = InnoDB AUTO_INCREMENT = 51 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '错题本表' ROW_FORMAT = DYNAMIC;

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

SET FOREIGN_KEY_CHECKS = 1;
