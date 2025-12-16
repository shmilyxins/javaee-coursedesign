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

 Date: 16/12/2025 18:07:41
*/

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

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
) ENGINE = InnoDB AUTO_INCREMENT = 6 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of exam_arrangement
-- ----------------------------
INSERT INTO `exam_arrangement` VALUES (2, '中药学专项练习', 2, 0, '实验楼102', '2025-11-01 13:00:00', '2025-11-01 15:00:00', 120, 12, '2025-11-11 16:09:28', '2025-11-22 21:39:57');
INSERT INTO `exam_arrangement` VALUES (3, '2025中医药知识测试', 1, 0, '立德楼2407机房', '2025-11-24 08:00:00', '2025-11-24 10:00:00', 120, 12, '2025-11-22 21:47:09', '2025-11-22 21:47:09');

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
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_user_id`(`user_id` ASC) USING BTREE,
  INDEX `idx_paper_id`(`paper_id` ASC) USING BTREE,
  INDEX `idx_exam_type`(`exam_type` ASC) USING BTREE,
  INDEX `idx_status`(`status` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 8 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of exam_record
-- ----------------------------
INSERT INTO `exam_record` VALUES (1, 2, 1, '中医药基础知识测试卷', 1, 100, 85, 12, 10, '2025-11-01 09:00:00', '2025-11-01 09:55:00', 3300, 2, '2025-11-23 00:10:13', '2025-11-23 00:10:13');
INSERT INTO `exam_record` VALUES (2, 3, 1, '中医药基础知识测试卷', 1, 100, 92, 12, 11, '2025-11-01 09:05:00', '2025-11-01 09:58:00', 3180, 2, '2025-11-23 00:10:13', '2025-11-23 00:10:13');
INSERT INTO `exam_record` VALUES (3, 4, 1, '中医药基础知识测试卷', 1, 100, 78, 12, 9, '2025-11-01 09:10:00', '2025-11-01 10:00:00', 3000, 2, '2025-11-23 00:10:13', '2025-11-23 00:10:13');
INSERT INTO `exam_record` VALUES (4, 2, 2, '中药学专项练习卷', 2, 100, 95, 10, 9, '2025-11-02 14:00:00', '2025-11-02 14:40:00', 2400, 2, '2025-11-23 00:10:13', '2025-11-23 00:10:13');
INSERT INTO `exam_record` VALUES (5, 5, 2, '中药学专项练习卷', 2, 100, 87, 10, 8, '2025-11-02 14:15:00', '2025-11-02 14:55:00', 2400, 2, '2025-11-23 00:10:13', '2025-11-23 10:31:20');
INSERT INTO `exam_record` VALUES (7, 1, 1, 'ew', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2025-11-23 18:27:05', '2025-11-23 18:27:05');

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
) ENGINE = InnoDB AUTO_INCREMENT = 5 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Dynamic;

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
) ENGINE = InnoDB AUTO_INCREMENT = 96 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Dynamic;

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
) ENGINE = InnoDB AUTO_INCREMENT = 52 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Dynamic;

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
) ENGINE = InnoDB AUTO_INCREMENT = 11 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Dynamic;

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
) ENGINE = InnoDB AUTO_INCREMENT = 30 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Dynamic;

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
) ENGINE = InnoDB AUTO_INCREMENT = 18 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Dynamic;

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
) ENGINE = InnoDB AUTO_INCREMENT = 10003 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of user
-- ----------------------------
INSERT INTO `user` VALUES (1, 'zhangsan', 'user123', 'zhangsan@example.com', '13800000001', 1, 1, '2025-11-10 21:03:37', '2025-11-22 16:43:08');
INSERT INTO `user` VALUES (2, 'lisi', 'user123', 'lisi@example.com', '13800000002', 1, 1, '2025-11-10 21:03:37', '2025-11-22 16:43:11');
INSERT INTO `user` VALUES (3, 'wangwu', 'user123', 'wangwu@example.com', '13800000003', 1, 1, '2025-11-10 21:03:37', '2025-11-22 16:43:13');
INSERT INTO `user` VALUES (4, 'zhaoliu', '123456', 'zhaoliu@example.com', '13800000004', 1, 1, '2025-11-10 21:03:37', '2025-11-22 16:44:12');
INSERT INTO `user` VALUES (5, 'retet', 'retgr', 'sad@adaaa', '12541412326', 1, 1, '2025-11-10 21:10:12', '2025-11-22 16:43:27');
INSERT INTO `user` VALUES (10, 'hry', '', 'ad@wde', '15896365245', 1, 1, '2025-11-10 21:15:03', '2025-11-22 16:13:11');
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
) ENGINE = InnoDB AUTO_INCREMENT = 25 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Dynamic;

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
) ENGINE = InnoDB AUTO_INCREMENT = 16 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Dynamic;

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

SET FOREIGN_KEY_CHECKS = 1;
