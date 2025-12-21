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

 Date: 21/12/2025 19:53:33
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
INSERT INTO `discussion_replies` VALUES (1, 1, 0, 1, '桂枝性温，主要适用于风寒表证，肺热咳喘属于热证，用桂枝会加重病情。', 12, 1, 1, '2025-12-16 20:46:05', '2025-12-16 20:46:05');
INSERT INTO `discussion_replies` VALUES (2, 1, 1, 6, '老师解释得很清楚，受教了！', 3, 0, 1, '2025-12-16 20:46:05', '2025-12-16 20:46:05');
INSERT INTO `discussion_replies` VALUES (3, 1, 2, 3, '补充一下，桂枝还能温通经脉，用于寒凝血滞诸痛证。', 5, 0, 1, '2025-12-16 20:46:05', '2025-12-16 20:46:05');
INSERT INTO `discussion_replies` VALUES (4, 2, 0, 6, '原方的比例是等量的，即人参、白术、茯苓、甘草各等分。', 8, 1, 1, '2025-12-16 20:46:05', '2025-12-16 20:46:05');
INSERT INTO `discussion_replies` VALUES (5, 2, 4, 1, '如果调整比例会有什么影响呢？', 2, 0, 1, '2025-12-16 20:46:05', '2025-12-16 20:46:05');
INSERT INTO `discussion_replies` VALUES (6, 2, 5, 6, '调整比例会影响君臣佐使的关系，建议在专业医师指导下使用。', 4, 0, 1, '2025-12-16 20:46:05', '2025-12-16 20:46:05');
INSERT INTO `discussion_replies` VALUES (7, 3, 0, 1, '六味地黄丸主要适用于肾阴虚证，包括腰膝酸软、头晕耳鸣、盗汗遗精等症状。', 9, 0, 1, '2025-12-16 20:46:05', '2025-12-16 20:46:05');
INSERT INTO `discussion_replies` VALUES (8, 3, 7, 2, '还可以用于小儿发育迟缓、更年期综合征等属于肾阴虚的情况。', 3, 0, 1, '2025-12-16 20:46:05', '2025-12-16 20:46:05');
INSERT INTO `discussion_replies` VALUES (9, 3, 7, 1, '补充一下，使用时应注意脾胃虚弱、便溏者慎用。', 6, 0, 1, '2025-12-16 20:46:05', '2025-12-16 20:46:05');
INSERT INTO `discussion_replies` VALUES (10, 3, 9, 4, '儿童可以服用，但需要减量，建议在医师指导下使用。', 4, 0, 1, '2025-12-16 20:46:05', '2025-12-16 20:46:05');
INSERT INTO `discussion_replies` VALUES (11, 4, 0, 1, '木克土是正常的生理关系，肝木乘脾土是病理状态。', 11, 0, 1, '2025-12-16 20:46:05', '2025-12-16 20:46:05');
INSERT INTO `discussion_replies` VALUES (12, 4, 11, 3, '在肝气郁结或肝火旺盛时，会过度克制脾胃，导致脾胃功能失调。', 8, 1, 1, '2025-12-16 20:46:05', '2025-12-16 20:46:05');
INSERT INTO `discussion_replies` VALUES (13, 4, 12, 2, '这就是中医\"见肝之病，知肝传脾，当先实脾\"的理论依据。', 7, 0, 1, '2025-12-16 20:46:05', '2025-12-16 20:46:05');
INSERT INTO `discussion_replies` VALUES (14, 5, 0, 1, '甘草性甘平，能调和诸药，还能缓急止痛、清热解毒。', 5, 0, 1, '2025-12-17 09:05:00', '2025-12-17 09:05:00');
INSERT INTO `discussion_replies` VALUES (15, 5, 14, 5, '需要注意的是甘草大量长期使用可能导致水肿。', 3, 0, 1, '2025-12-17 09:06:00', '2025-12-17 09:06:00');
INSERT INTO `discussion_replies` VALUES (16, 6, 0, 3, '湿邪重浊粘滞，易伤阳气，阻滞气机，病程缠绵难愈。', 7, 0, 1, '2025-12-17 10:05:00', '2025-12-17 10:05:00');
INSERT INTO `discussion_replies` VALUES (17, 6, 16, 1, '临床上表现为头身困重、纳呆腹胀、舌苔厚腻等。', 4, 0, 1, '2025-12-17 10:06:00', '2025-12-17 10:06:00');
INSERT INTO `discussion_replies` VALUES (18, 7, 0, 4, '气的主要功能包括推动、温煦、防御、固摄、气化等。', 8, 0, 1, '2025-12-17 11:05:00', '2025-12-17 11:05:00');
INSERT INTO `discussion_replies` VALUES (19, 7, 18, 2, '气为血之帅，血为气之母，二者相互依存。', 5, 0, 1, '2025-12-17 11:06:00', '2025-12-17 11:06:00');
INSERT INTO `discussion_replies` VALUES (20, 8, 0, 1, '八纲辨证是基础，适用于所有疾病；脏腑辨证主要用于内科杂病。', 9, 0, 1, '2025-12-17 14:05:00', '2025-12-17 14:05:00');
INSERT INTO `discussion_replies` VALUES (21, 8, 20, 5, '六经辨证主要用于外感热病，卫气营血辨证用于温病。', 6, 0, 1, '2025-12-17 14:06:00', '2025-12-17 14:06:00');
INSERT INTO `discussion_replies` VALUES (22, 9, 0, 2, '百会穴位于头顶正中线，两耳尖连线的中点处。', 4, 0, 1, '2025-12-17 15:05:00', '2025-12-17 15:05:00');
INSERT INTO `discussion_replies` VALUES (23, 9, 22, 4, '主要作用是醒脑开窍、安神定志、升阳举陷。', 3, 0, 1, '2025-12-17 15:06:00', '2025-12-17 15:06:00');
INSERT INTO `discussion_replies` VALUES (24, 10, 0, 3, '六腑包括胆、胃、小肠、大肠、膀胱、三焦。', 7, 0, 1, '2025-12-17 16:05:00', '2025-12-17 16:05:00');
INSERT INTO `discussion_replies` VALUES (25, 10, 24, 1, '六腑以传化物而不藏为生理特点，以通为用。', 5, 0, 1, '2025-12-17 16:06:00', '2025-12-17 16:06:00');
INSERT INTO `discussion_replies` VALUES (26, 11, 0, 5, '天麻偏于平肝潜阳，钩藤偏于清热熄风，两者常配伍使用。', 6, 0, 1, '2025-12-18 09:05:00', '2025-12-18 09:05:00');
INSERT INTO `discussion_replies` VALUES (27, 11, 26, 2, '注意天麻不宜长期大量使用，可能引起头晕。', 3, 0, 1, '2025-12-18 09:06:00', '2025-12-18 09:06:00');
INSERT INTO `discussion_replies` VALUES (28, 12, 0, 3, '辨证论治包括收集资料、分析病机、确定证型、立法处方四个步骤。', 10, 0, 1, '2025-12-18 10:05:00', '2025-12-18 10:05:00');
INSERT INTO `discussion_replies` VALUES (29, 12, 28, 4, '关键是四诊合参，全面分析，才能准确辨证。', 4, 0, 1, '2025-12-18 10:06:00', '2025-12-18 10:06:00');
INSERT INTO `discussion_replies` VALUES (30, 13, 0, 1, '人参大补元气，黄芪补气升阳，白术补气健脾，山药益气养阴。', 8, 0, 1, '2025-12-18 11:05:00', '2025-12-18 11:05:00');
INSERT INTO `discussion_replies` VALUES (31, 13, 30, 5, '选择时要根据具体证型和患者体质来决定。', 5, 0, 1, '2025-12-18 11:06:00', '2025-12-18 11:06:00');
INSERT INTO `discussion_replies` VALUES (32, 14, 0, 2, '血府逐瘀汤由桃红四物汤合四逆散加减而成。', 9, 0, 1, '2025-12-18 14:05:00', '2025-12-18 14:05:00');
INSERT INTO `discussion_replies` VALUES (33, 14, 32, 1, '活血化瘀兼以疏肝理气，主治胸中血瘀证。', 6, 0, 1, '2025-12-18 14:06:00', '2025-12-18 14:06:00');
INSERT INTO `discussion_replies` VALUES (34, 15, 0, 4, '平和体质表现为体形匀称、面色润泽、精力充沛等。', 7, 0, 1, '2025-12-18 15:05:00', '2025-12-18 15:05:00');
INSERT INTO `discussion_replies` VALUES (35, 15, 34, 3, '可以通过观察面色、精神状态、睡眠质量等来判断。', 4, 0, 1, '2025-12-18 15:06:00', '2025-12-18 15:06:00');
INSERT INTO `discussion_replies` VALUES (36, 16, 0, 1, '陈皮理气健脾，青皮疏肝理气，枳实破气消积，厚朴燥湿化痰。', 8, 0, 1, '2025-12-18 16:05:00', '2025-12-18 16:05:00');
INSERT INTO `discussion_replies` VALUES (37, 16, 36, 5, '临床使用时要根据气滞的部位和程度来选择。', 5, 0, 1, '2025-12-18 16:06:00', '2025-12-18 16:06:00');
INSERT INTO `discussion_replies` VALUES (38, 17, 0, 3, '春季养肝，宜舒畅情志，适当运动，饮食清淡。', 6, 0, 1, '2025-12-19 09:05:00', '2025-12-19 09:05:00');
INSERT INTO `discussion_replies` VALUES (39, 17, 38, 2, '可以多吃绿色蔬菜，早睡早起，避免过度劳累。', 4, 0, 1, '2025-12-19 09:06:00', '2025-12-19 09:06:00');
INSERT INTO `discussion_replies` VALUES (40, 18, 0, 4, '曲池穴位于肘横纹外侧端，屈肘时当尺泽与肱骨外上髁连线的中点。', 7, 0, 1, '2025-12-19 10:05:00', '2025-12-19 10:05:00');
INSERT INTO `discussion_replies` VALUES (41, 18, 40, 1, '主要用于治疗热病、肘臂挛痛、高血压等。', 5, 0, 1, '2025-12-19 10:06:00', '2025-12-19 10:06:00');
INSERT INTO `discussion_replies` VALUES (42, 19, 0, 2, '君药起主导作用，臣药辅助君药，佐药制约毒性，使药调和诸药。', 9, 0, 1, '2025-12-19 11:05:00', '2025-12-19 11:05:00');
INSERT INTO `discussion_replies` VALUES (43, 19, 42, 5, '现代临床中要灵活应用，不能拘泥于传统形式。', 4, 0, 1, '2025-12-19 11:06:00', '2025-12-19 11:06:00');
INSERT INTO `discussion_replies` VALUES (44, 20, 0, 1, '望诊观察神色形态，闻诊听声音嗅气味，问诊询问病情，切诊诊脉。', 10, 0, 1, '2025-12-19 14:05:00', '2025-12-19 14:05:00');
INSERT INTO `discussion_replies` VALUES (45, 20, 44, 3, '四诊各有侧重，需要结合使用才能全面了解病情。', 6, 0, 1, '2025-12-19 14:06:00', '2025-12-19 14:06:00');
INSERT INTO `discussion_replies` VALUES (46, 21, 0, 5, '首先要辨表里，再辨寒热，然后辨虚实，最后总归于阴阳。', 8, 0, 1, '2025-12-19 15:05:00', '2025-12-19 15:05:00');
INSERT INTO `discussion_replies` VALUES (47, 21, 46, 2, '关键是抓住主要矛盾，分清主次缓急。', 5, 0, 1, '2025-12-19 15:06:00', '2025-12-19 15:06:00');
INSERT INTO `discussion_replies` VALUES (48, 22, 0, 3, '正常脉象应具有胃、神、根三个特点，即和缓有力、节律均匀。', 7, 0, 1, '2025-12-19 16:05:00', '2025-12-19 16:05:00');
INSERT INTO `discussion_replies` VALUES (49, 22, 48, 4, '脉象有胃气则和缓，有神则有力，有根则沉取可见。', 4, 0, 1, '2025-12-19 16:06:00', '2025-12-19 16:06:00');
INSERT INTO `discussion_replies` VALUES (50, 23, 0, 1, '临床常见气滞血瘀、气虚血瘀、气血两虚等气血同病证型。', 9, 0, 1, '2025-12-20 09:05:00', '2025-12-20 09:05:00');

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
INSERT INTO `discussions` VALUES (1, 4, 2, '关于桂枝的疑问', '桂枝为什么不能治疗肺热咳喘？它和麻黄有什么区别？在临床上如何正确使用桂枝？', 156, 12, 8, 0, 1, 1, '2025-12-16 20:46:05', '2025-12-16 20:46:05');
INSERT INTO `discussions` VALUES (2, 6, 3, '四君子汤的组成', '请问四君子汤中四味药的配伍比例是多少？不同比例会有什么影响？', 98, 8, 5, 0, 1, 1, '2025-12-16 20:46:05', '2025-12-16 20:46:05');
INSERT INTO `discussions` VALUES (3, 12, 4, '六味地黄丸的适应症', '六味地黄丸除了治疗肝肾阴虚，还有其他适应症吗？儿童可以服用吗？', 234, 18, 12, 1, 0, 1, '2025-12-16 20:46:05', '2025-12-16 20:46:05');
INSERT INTO `discussions` VALUES (4, 15, 2, '五行学说的理解', '五行中木克土，但在临床上为什么说肝木乘脾土？两者有什么区别？', 178, 15, 9, 0, 0, 1, '2025-12-16 20:46:05', '2025-12-16 20:46:05');
INSERT INTO `discussions` VALUES (5, 21, 1, '甘草的调和作用', '甘草在方剂中起调和作用，具体是如何调和的？有什么注意事项？', 89, 6, 4, 0, 1, 1, '2025-12-17 09:00:00', '2025-12-17 09:00:00');
INSERT INTO `discussions` VALUES (6, 23, 5, '六淫致病的特点', '中医六淫中的湿邪有什么特点？在临床上如何识别湿邪致病？', 145, 11, 7, 0, 1, 1, '2025-12-17 10:00:00', '2025-12-17 10:00:00');
INSERT INTO `discussions` VALUES (7, 24, 3, '气的生理功能', '中医理论中气的主要功能有哪些？气和血的关系如何？', 167, 13, 6, 0, 1, 1, '2025-12-17 11:00:00', '2025-12-17 11:00:00');
INSERT INTO `discussions` VALUES (8, 13, 4, '辨证方法的选择', '八纲辨证、脏腑辨证、六经辨证等如何选择使用？各自的适用范围是什么？', 201, 16, 10, 0, 1, 1, '2025-12-17 14:00:00', '2025-12-17 14:00:00');
INSERT INTO `discussions` VALUES (9, 33, 1, '督脉腧穴定位', '百会穴的准确定位在哪里？临床上有什么重要作用？', 134, 9, 5, 0, 1, 1, '2025-12-17 15:00:00', '2025-12-17 15:00:00');
INSERT INTO `discussions` VALUES (10, 34, 2, '六腑的生理功能', '中医六腑各自的生理功能是什么？六腑以通为用的理论如何理解？', 189, 14, 8, 0, 1, 1, '2025-12-17 16:00:00', '2025-12-17 16:00:00');
INSERT INTO `discussions` VALUES (11, 41, 5, '平肝熄风药的应用', '天麻和钩藤都是平肝熄风药，临床上如何区别使用？有哪些配伍禁忌？', 156, 12, 7, 0, 1, 1, '2025-12-18 09:00:00', '2025-12-18 09:00:00');
INSERT INTO `discussions` VALUES (12, 42, 3, '辨证论治的步骤', '中医辨证论治的具体步骤是什么？如何从辨证到处方？', 223, 17, 11, 0, 1, 1, '2025-12-18 10:00:00', '2025-12-18 10:00:00');
INSERT INTO `discussions` VALUES (13, 43, 4, '补气药的分类', '人参、黄芪、白术、山药都是补气药，各自的功效特点有什么不同？', 178, 15, 9, 0, 1, 1, '2025-12-18 11:00:00', '2025-12-18 11:00:00');
INSERT INTO `discussions` VALUES (14, 45, 2, '血瘀证的治疗', '血府逐瘀汤是治疗血瘀证的代表方，其组成和配伍意义是什么？', 198, 16, 8, 0, 1, 1, '2025-12-18 14:00:00', '2025-12-18 14:00:00');
INSERT INTO `discussions` VALUES (15, 46, 1, '平和体质的特征', '什么是平和体质？如何判断自己是否为平和体质？', 145, 11, 6, 0, 1, 1, '2025-12-18 15:00:00', '2025-12-18 15:00:00');
INSERT INTO `discussions` VALUES (16, 47, 5, '理气药的选择', '陈皮、青皮、枳实、厚朴都是理气药，临床上如何选择使用？', 167, 13, 7, 0, 1, 1, '2025-12-18 16:00:00', '2025-12-18 16:00:00');
INSERT INTO `discussions` VALUES (17, 48, 3, '春季养生要点', '中医理论中春季养生应该注意什么？有哪些具体的养生方法？', 134, 10, 5, 0, 1, 1, '2025-12-19 09:00:00', '2025-12-19 09:00:00');
INSERT INTO `discussions` VALUES (18, 49, 4, '大肠经腧穴', '曲池穴属于手阳明大肠经，其准确定位和主治作用是什么？', 156, 12, 6, 0, 1, 1, '2025-12-19 10:00:00', '2025-12-19 10:00:00');
INSERT INTO `discussions` VALUES (19, 50, 2, '方剂配伍原则', '君臣佐使的配伍原则如何理解？在现代临床中如何应用？', 189, 14, 8, 0, 1, 1, '2025-12-19 11:00:00', '2025-12-19 11:00:00');
INSERT INTO `discussions` VALUES (20, 17, 1, '四诊合参的方法', '望闻问切四诊在临床中如何结合使用？各自的侧重点是什么？', 201, 16, 9, 0, 1, 1, '2025-12-19 14:00:00', '2025-12-19 14:00:00');
INSERT INTO `discussions` VALUES (21, 28, 5, '八纲辨证的要点', '表里、寒热、虚实、阴阳八纲如何综合分析？有什么技巧？', 178, 13, 7, 0, 1, 1, '2025-12-19 15:00:00', '2025-12-19 15:00:00');
INSERT INTO `discussions` VALUES (22, 29, 3, '正常脉象的特点', '正常脉象应该具备哪些特点？如何判断脉象是否正常？', 145, 11, 5, 0, 1, 1, '2025-12-19 16:00:00', '2025-12-19 16:00:00');
INSERT INTO `discussions` VALUES (23, 32, 4, '气血关系临床应用', '气和血的关系在临床上如何应用？有哪些典型的气血同病？', 167, 14, 8, 0, 1, 1, '2025-12-20 09:00:00', '2025-12-20 09:00:00');
INSERT INTO `discussions` VALUES (24, 38, 2, '内伤病因的范围', '内伤病因主要包括哪些内容？与外感病因如何区分？', 134, 10, 6, 0, 1, 1, '2025-12-20 10:00:00', '2025-12-20 10:00:00');
INSERT INTO `discussions` VALUES (25, 40, 1, '心主血脉的意义', '心主血脉理论对临床有什么指导意义？心血虚证如何辨证？', 189, 15, 9, 0, 1, 1, '2025-12-20 11:00:00', '2025-12-20 11:00:00');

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
INSERT INTO `exam_arrangement` VALUES (1, '2025年中医药基础知识期末考试', 1, 1, '立德楼2407机房', '2025-12-21 09:00:00', '2025-12-25 11:00:00', 120, 9999, '2025-12-01 08:00:00', '2025-12-21 19:52:43');
INSERT INTO `exam_arrangement` VALUES (2, '中药学专业水平测试', 2, 1, '实验楼302教室', '2025-12-22 14:00:00', '2025-12-22 15:30:00', 90, 9999, '2025-12-02 09:00:00', '2025-12-21 16:52:42');
INSERT INTO `exam_arrangement` VALUES (3, '方剂学专题考试', 3, 0, '文华楼201教室', '2025-12-23 10:00:00', '2025-12-23 12:00:00', 120, 9999, '2025-12-03 10:00:00', '2025-12-21 16:52:42');
INSERT INTO `exam_arrangement` VALUES (4, '中医基础理论摸底测试', 4, 2, '网络考试平台', '2025-11-25 09:00:00', '2025-11-25 11:00:00', 120, 9999, '2025-11-20 14:00:00', '2025-12-21 16:52:42');
INSERT INTO `exam_arrangement` VALUES (5, '中医诊断学技能考核', 5, 2, '模拟诊室', '2025-11-26 14:00:00', '2025-11-26 16:00:00', 120, 9999, '2025-11-21 10:00:00', '2025-12-21 16:52:42');
INSERT INTO `exam_arrangement` VALUES (6, '针灸学实操考试', 6, 1, '针灸实训室', '2025-12-24 09:00:00', '2025-12-24 11:30:00', 150, 9999, '2025-12-05 11:00:00', '2025-12-21 16:52:42');
INSERT INTO `exam_arrangement` VALUES (7, '中医内科学病例分析考试', 7, 0, '临床技能中心', '2025-12-25 14:00:00', '2025-12-25 17:00:00', 180, 9999, '2025-12-06 15:00:00', '2025-12-21 16:52:42');
INSERT INTO `exam_arrangement` VALUES (8, '中药药理学期中测试', 8, 2, '药学实验室', '2025-11-20 10:00:00', '2025-11-20 11:00:00', 60, 9999, '2025-11-15 09:00:00', '2025-12-21 16:52:42');
INSERT INTO `exam_arrangement` VALUES (9, '中医养生学知识竞赛', 9, 1, '多功能报告厅', '2025-12-26 19:00:00', '2025-12-26 20:30:00', 90, 9999, '2025-12-10 16:00:00', '2025-12-21 16:52:42');
INSERT INTO `exam_arrangement` VALUES (10, '经典医著诵读比赛', 10, 1, '图书馆报告厅', '2025-12-27 14:00:00', '2025-12-27 16:00:00', 120, 9999, '2025-12-11 13:00:00', '2025-12-21 16:52:42');
INSERT INTO `exam_arrangement` VALUES (11, '中药炮制技术考核', 11, 2, '炮制实训室', '2025-12-28 09:00:00', '2025-12-28 11:00:00', 120, 9999, '2025-12-12 10:00:00', '2025-12-21 16:52:42');
INSERT INTO `exam_arrangement` VALUES (12, '方剂配伍应用考试', 12, 0, '方剂学教研室', '2025-12-29 14:00:00', '2025-12-29 16:00:00', 120, 9999, '2025-12-13 14:00:00', '2025-12-21 16:52:42');
INSERT INTO `exam_arrangement` VALUES (13, '中医妇科临床病例考试', 13, 2, '妇产科示教室', '2025-12-30 10:00:00', '2025-12-30 12:00:00', 120, 9999, '2025-12-14 11:00:00', '2025-12-21 16:52:42');
INSERT INTO `exam_arrangement` VALUES (14, '儿科常见病辨证考试', 14, 2, '儿科实训室', '2025-12-31 14:00:00', '2025-12-31 16:00:00', 120, 9999, '2025-12-15 15:00:00', '2025-12-21 16:52:42');
INSERT INTO `exam_arrangement` VALUES (15, '外科手法技能考试', 15, 1, '外科实训室', '2026-01-05 09:00:00', '2026-01-05 11:30:00', 150, 9999, '2025-12-20 12:00:00', '2025-12-21 16:52:42');
INSERT INTO `exam_arrangement` VALUES (16, '骨伤科技术考核', 16, 2, '骨伤科实训室', '2026-01-06 14:00:00', '2026-01-06 17:00:00', 180, 9999, '2025-12-20 13:00:00', '2025-12-21 16:52:42');
INSERT INTO `exam_arrangement` VALUES (17, '眼科疾病诊治考试', 17, 1, '眼科实训室', '2026-01-07 09:00:00', '2026-01-07 11:00:00', 120, 9999, '2025-12-20 14:00:00', '2025-12-21 16:52:42');
INSERT INTO `exam_arrangement` VALUES (18, '中西医结合方案设计考试', 18, 0, '中西医结合教研室', '2026-01-08 14:00:00', '2026-01-08 17:00:00', 180, 9999, '2025-12-20 15:00:00', '2025-12-21 16:52:42');
INSERT INTO `exam_arrangement` VALUES (19, '中药化学成分分析考试', 19, 2, '化学分析实验室', '2026-01-09 10:00:00', '2026-01-09 12:00:00', 120, 9999, '2025-12-20 16:00:00', '2025-12-21 16:52:42');
INSERT INTO `exam_arrangement` VALUES (20, '古医籍阅读理解考试', 20, 1, '图书馆古籍阅览室', '2026-01-10 14:00:00', '2026-01-10 17:00:00', 180, 9999, '2025-12-20 17:00:00', '2025-12-21 16:52:42');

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
) ENGINE = InnoDB AUTO_INCREMENT = 32 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of exam_record
-- ----------------------------
INSERT INTO `exam_record` VALUES (1, 1, 1, '中医药基础知识测试卷', 1, 100, 85, 20, 17, '2025-12-21 09:00:00', '2025-12-21 10:45:00', 6300, 2, '2025-12-21 10:45:00', '2025-12-21 10:45:00', 1, 120);
INSERT INTO `exam_record` VALUES (2, 2, 1, '中医药基础知识测试卷', 1, 100, 92, 20, 18, '2025-12-21 09:05:00', '2025-12-21 10:40:00', 5700, 2, '2025-12-21 10:40:00', '2025-12-21 10:40:00', 1, 120);
INSERT INTO `exam_record` VALUES (3, 3, 1, '中医药基础知识测试卷', 1, 100, 78, 20, 16, '2025-12-21 09:10:00', '2025-12-21 11:00:00', 6600, 2, '2025-12-21 11:00:00', '2025-12-21 11:00:00', 1, 120);
INSERT INTO `exam_record` VALUES (4, 4, 1, '中医药基础知识测试卷', 1, 100, 88, 20, 18, '2025-12-21 09:15:00', '2025-12-21 10:50:00', 6300, 2, '2025-12-21 10:50:00', '2025-12-21 10:50:00', 1, 120);
INSERT INTO `exam_record` VALUES (5, 5, 2, '中药学专项练习卷', 1, 100, 95, 15, 15, '2025-12-22 14:00:00', '2025-12-22 15:20:00', 4800, 2, '2025-12-22 15:20:00', '2025-12-22 15:20:00', 2, 90);
INSERT INTO `exam_record` VALUES (6, 1, 3, '方剂学综合测试卷', 1, 100, 72, 18, 13, '2025-12-23 10:00:00', '2025-12-23 12:00:00', 7200, 2, '2025-12-23 12:00:00', '2025-12-23 12:00:00', 3, 120);
INSERT INTO `exam_record` VALUES (7, 2, 4, '中医基础理论卷', 2, 100, 65, 20, 13, '2025-11-25 09:00:00', '2025-11-25 10:30:00', 5400, 2, '2025-11-25 10:30:00', '2025-11-25 10:30:00', 4, 120);
INSERT INTO `exam_record` VALUES (8, 3, 5, '中医诊断学测试卷', 2, 100, 83, 16, 13, '2025-11-26 14:00:00', '2025-11-26 15:45:00', 6300, 2, '2025-11-26 15:45:00', '2025-11-26 15:45:00', 5, 120);
INSERT INTO `exam_record` VALUES (9, 4, 6, '针灸学基础卷', 1, 100, 91, 15, 14, '2025-12-24 09:00:00', '2025-12-24 11:15:00', 8100, 2, '2025-12-24 11:15:00', '2025-12-24 11:15:00', 6, 150);
INSERT INTO `exam_record` VALUES (10, 5, 7, '中医内科学卷', 1, 100, 77, 15, 12, '2025-12-25 14:00:00', '2025-12-25 16:45:00', 9900, 2, '2025-12-25 16:45:00', '2025-12-25 16:45:00', 7, 180);
INSERT INTO `exam_record` VALUES (11, 1, 8, '中药药理学卷', 2, 100, 89, 10, 9, '2025-11-20 10:00:00', '2025-11-20 10:50:00', 3000, 2, '2025-11-20 10:50:00', '2025-11-20 10:50:00', 8, 60);
INSERT INTO `exam_record` VALUES (12, 2, 9, '中医养生学卷', 1, 100, 94, 12, 11, '2025-12-26 19:00:00', '2025-12-26 20:15:00', 4500, 2, '2025-12-26 20:15:00', '2025-12-26 20:15:00', 9, 90);
INSERT INTO `exam_record` VALUES (13, 3, 10, '中医经典著作卷', 1, 100, 68, 15, 10, '2025-12-27 14:00:00', '2025-12-27 16:30:00', 9000, 2, '2025-12-27 16:30:00', '2025-12-27 16:30:00', 10, 120);
INSERT INTO `exam_record` VALUES (14, 4, 11, '中药炮制学卷', 2, 100, 85, 10, 9, '2025-12-28 09:00:00', '2025-12-28 10:40:00', 6000, 2, '2025-12-28 10:40:00', '2025-12-28 10:40:00', 11, 120);
INSERT INTO `exam_record` VALUES (15, 5, 12, '方剂配伍学卷', 1, 100, 73, 14, 10, '2025-12-29 14:00:00', '2025-12-29 16:20:00', 8000, 2, '2025-12-29 16:20:00', '2025-12-29 16:20:00', 12, 120);
INSERT INTO `exam_record` VALUES (16, 1, 13, '中医妇科学卷', 2, 100, 82, 12, 10, '2025-12-30 10:00:00', '2025-12-30 11:40:00', 6000, 2, '2025-12-30 11:40:00', '2025-12-30 11:40:00', 13, 120);
INSERT INTO `exam_record` VALUES (17, 2, 14, '中医儿科学卷', 2, 100, 88, 12, 11, '2025-12-31 14:00:00', '2025-12-31 15:30:00', 5400, 2, '2025-12-31 15:30:00', '2025-12-31 15:30:00', 14, 120);
INSERT INTO `exam_record` VALUES (18, 3, 15, '中医外科学卷', 1, 100, 79, 10, 8, '2026-01-05 09:00:00', '2026-01-05 11:00:00', 7200, 2, '2026-01-05 11:00:00', '2026-01-05 11:00:00', 15, 150);
INSERT INTO `exam_record` VALUES (19, 4, 16, '中医骨伤科学卷', 2, 100, 86, 10, 9, '2026-01-06 14:00:00', '2026-01-06 16:30:00', 9000, 2, '2026-01-06 16:30:00', '2026-01-06 16:30:00', 16, 180);
INSERT INTO `exam_record` VALUES (20, 5, 17, '中医眼科学卷', 1, 100, 92, 8, 7, '2026-01-07 09:00:00', '2026-01-07 10:30:00', 5400, 2, '2026-01-07 10:30:00', '2026-01-07 10:30:00', 17, 120);
INSERT INTO `exam_record` VALUES (21, 1, 18, '中西医结合卷', 1, 100, 75, 12, 9, '2026-01-08 14:00:00', '2026-01-08 17:00:00', 10800, 2, '2026-01-08 17:00:00', '2026-01-08 17:00:00', 18, 180);
INSERT INTO `exam_record` VALUES (22, 2, 19, '中药化学卷', 2, 100, 81, 10, 8, '2026-01-09 10:00:00', '2026-01-09 11:45:00', 6300, 2, '2026-01-09 11:45:00', '2026-01-09 11:45:00', 19, 120);
INSERT INTO `exam_record` VALUES (23, 3, 20, '医古文卷', 1, 100, 90, 12, 11, '2026-01-10 14:00:00', '2026-01-10 16:45:00', 9900, 2, '2026-01-10 16:45:00', '2026-01-10 16:45:00', 20, 180);
INSERT INTO `exam_record` VALUES (24, 4, 2, '中药学专项练习卷', 3, 100, 0, 15, 0, '2025-12-22 14:30:00', NULL, 0, 0, '2025-12-22 14:30:00', '2025-12-22 14:30:00', 2, 90);
INSERT INTO `exam_record` VALUES (25, 5, 3, '方剂学综合测试卷', 3, 100, 0, 18, 0, '2025-12-23 10:15:00', NULL, 0, 0, '2025-12-23 10:15:00', '2025-12-23 10:15:00', 3, 120);
INSERT INTO `exam_record` VALUES (26, 1, 4, '中医基础理论卷', 3, 100, 0, 20, 0, '2025-11-25 09:20:00', NULL, 0, 0, '2025-11-25 09:20:00', '2025-11-25 09:20:00', 4, 120);
INSERT INTO `exam_record` VALUES (27, 2, 5, '中医诊断学测试卷', 3, 100, 0, 16, 0, '2025-11-26 14:30:00', NULL, 0, 0, '2025-11-26 14:30:00', '2025-11-26 14:30:00', 5, 120);
INSERT INTO `exam_record` VALUES (28, 3, 6, '针灸学基础卷', 3, 100, 0, 15, 0, '2025-12-24 09:15:00', NULL, 0, 0, '2025-12-24 09:15:00', '2025-12-24 09:15:00', 6, 150);
INSERT INTO `exam_record` VALUES (29, 4, 7, '中医内科学卷', 3, 100, 0, 15, 0, '2025-12-25 14:20:00', NULL, 0, 0, '2025-12-25 14:20:00', '2025-12-25 14:20:00', 7, 180);
INSERT INTO `exam_record` VALUES (30, 5, 8, '中药药理学卷', 3, 100, 0, 10, 0, '2025-11-20 10:10:00', NULL, 0, 0, '2025-11-20 10:10:00', '2025-11-20 10:10:00', 8, 60);
INSERT INTO `exam_record` VALUES (31, 10, 1, '中医药基础知识测试卷', 1, 100, NULL, 0, 0, '2025-12-21 19:52:53', NULL, 0, 0, '2025-12-21 19:52:53', '2025-12-21 19:52:53', 1, 5880);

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
INSERT INTO `favorite_questions` VALUES (1, 1, 1, '解表药', '麻黄是发汗解表的要药，需要重点掌握', '2025-12-01 08:00:00');
INSERT INTO `favorite_questions` VALUES (2, 1, 6, '补益剂', '四君子汤是补气健脾的基础方，很重要', '2025-12-01 08:05:00');
INSERT INTO `favorite_questions` VALUES (3, 1, 15, '基础理论', '五行学说是中医基础理论的核心', '2025-12-01 08:10:00');
INSERT INTO `favorite_questions` VALUES (4, 1, 22, '基础理论', '五行相生关系需要牢记', '2025-12-01 08:15:00');
INSERT INTO `favorite_questions` VALUES (5, 1, 30, '基础理论', '肾主骨生髓是重要理论', '2025-12-01 08:20:00');
INSERT INTO `favorite_questions` VALUES (6, 2, 2, '清热药', '清热解毒药分类很重要', '2025-12-01 09:00:00');
INSERT INTO `favorite_questions` VALUES (7, 2, 5, '清热药', '黄连是清热燥湿的要药', '2025-12-01 09:05:00');
INSERT INTO `favorite_questions` VALUES (8, 2, 16, '活血化瘀药', '当归是妇科要药', '2025-12-01 09:10:00');
INSERT INTO `favorite_questions` VALUES (9, 2, 25, '安神药', '安神药在临床应用广泛', '2025-12-01 09:15:00');
INSERT INTO `favorite_questions` VALUES (10, 2, 31, '清热药', '清热解毒药的种类要掌握', '2025-12-01 09:20:00');
INSERT INTO `favorite_questions` VALUES (11, 3, 3, '补气药', '人参是补气要药', '2025-12-01 10:00:00');
INSERT INTO `favorite_questions` VALUES (12, 3, 10, '解表剂', '银翘散是治疗风热感冒的代表方', '2025-12-01 10:05:00');
INSERT INTO `favorite_questions` VALUES (13, 3, 12, '补阴剂', '六味地黄丸是补肾阴的基础方', '2025-12-01 10:10:00');
INSERT INTO `favorite_questions` VALUES (14, 3, 18, '祛湿剂', '羌活胜湿汤适用于外感风湿', '2025-12-01 10:15:00');
INSERT INTO `favorite_questions` VALUES (15, 3, 27, '补气剂', '四君子汤是脾胃气虚的基础方', '2025-12-01 10:20:00');
INSERT INTO `favorite_questions` VALUES (16, 4, 4, '解表药', '桂枝的主治证要重点记忆', '2025-12-01 11:00:00');
INSERT INTO `favorite_questions` VALUES (17, 4, 7, '基础理论', '天人相应是中医整体观体现', '2025-12-01 11:05:00');
INSERT INTO `favorite_questions` VALUES (18, 4, 11, '基础理论', '阴虚的概念要理解', '2025-12-01 11:10:00');
INSERT INTO `favorite_questions` VALUES (19, 4, 19, '养生理论', '治未病是中医特色', '2025-12-01 11:15:00');
INSERT INTO `favorite_questions` VALUES (20, 4, 21, '调和药', '甘草的调和作用很重要', '2025-12-01 11:20:00');
INSERT INTO `favorite_questions` VALUES (21, 5, 8, '解表药', '紫苏是辛温解表药', '2025-12-01 14:00:00');
INSERT INTO `favorite_questions` VALUES (22, 5, 9, '和解药', '柴胡善于和解少阳', '2025-12-01 14:05:00');
INSERT INTO `favorite_questions` VALUES (23, 5, 14, '针灸学', '腧穴定位要准确掌握', '2025-12-01 14:10:00');
INSERT INTO `favorite_questions` VALUES (24, 5, 17, '诊断方法', '四诊合参是中医诊断特色', '2025-12-01 14:15:00');
INSERT INTO `favorite_questions` VALUES (25, 5, 26, '基础理论', '经络系统的作用很关键', '2025-12-01 14:20:00');
INSERT INTO `favorite_questions` VALUES (26, 1, 32, '基础理论', '气血关系需要深入理解', '2025-12-01 15:00:00');
INSERT INTO `favorite_questions` VALUES (27, 2, 35, '利尿药', '利尿通淋药在肾病中应用多', '2025-12-01 15:05:00');
INSERT INTO `favorite_questions` VALUES (28, 3, 37, '疏肝健脾', '逍遥散是调经要方', '2025-12-01 15:10:00');
INSERT INTO `favorite_questions` VALUES (29, 4, 39, '治法', '中医八法要掌握', '2025-12-01 15:15:00');
INSERT INTO `favorite_questions` VALUES (30, 5, 41, '平肝熄风', '天麻是治疗头痛要药', '2025-12-01 15:20:00');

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
INSERT INTO `operation_logs` VALUES (1, 1, '用户管理', '用户登录', '用户登录系统', 'POST', '/api/login', '{\"username\":\"zhangsan\",\"password\":\"***\"}', '{\"code\":0,\"msg\":\"登录成功\"}', '192.168.1.100', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36', 150, 1, '2025-12-21 08:00:00');
INSERT INTO `operation_logs` VALUES (2, 1, '考试管理', '开始考试', '用户开始参加中医药基础知识测试卷', 'POST', '/api/exam/start', '{\"examId\":1,\"paperId\":1}', '{\"examRecordId\":1,\"questions\":[]}', '192.168.1.100', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36', 200, 1, '2025-12-21 09:00:00');
INSERT INTO `operation_logs` VALUES (3, 1, '答题管理', '提交答案', '用户提交第1题答案', 'POST', '/api/exam/answer', '{\"questionId\":1,\"answer\":\"B\"}', '{\"success\":true}', '192.168.1.100', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36', 100, 1, '2025-12-21 09:15:00');
INSERT INTO `operation_logs` VALUES (4, 1, '考试管理', '提交考试', '用户提交考试完成', 'POST', '/api/exam/submit', '{\"examRecordId\":1}', '{\"score\":85,\"status\":\"completed\"}', '192.168.1.100', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36', 300, 1, '2025-12-21 10:45:00');
INSERT INTO `operation_logs` VALUES (5, 1, '题目管理', '收藏题目', '用户收藏第1题', 'POST', '/api/favorite/add', '{\"questionId\":1}', '{\"success\":true}', '192.168.1.100', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36', 80, 1, '2025-12-21 11:00:00');
INSERT INTO `operation_logs` VALUES (6, 2, '用户管理', '用户登录', '用户登录系统', 'POST', '/api/login', '{\"username\":\"lisi\",\"password\":\"***\"}', '{\"code\":0,\"msg\":\"登录成功\"}', '192.168.1.101', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36', 120, 1, '2025-12-21 08:30:00');
INSERT INTO `operation_logs` VALUES (7, 2, '讨论管理', '发布讨论', '用户发布讨论主题', 'POST', '/api/discussion/create', '{\"title\":\"关于桂枝的疑问\",\"content\":\"...\"}', '{\"discussionId\":1}', '192.168.1.101', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36', 250, 1, '2025-12-21 14:00:00');
INSERT INTO `operation_logs` VALUES (8, 2, '讨论管理', '回复讨论', '用户回复讨论', 'POST', '/api/discussion/reply', '{\"discussionId\":1,\"content\":\"...\"}', '{\"replyId\":1}', '192.168.1.101', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36', 180, 1, '2025-12-21 14:30:00');
INSERT INTO `operation_logs` VALUES (9, 3, '用户管理', '用户登录', '用户登录系统', 'POST', '/api/login', '{\"username\":\"wangwu\",\"password\":\"***\"}', '{\"code\":0,\"msg\":\"登录成功\"}', '192.168.1.102', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36', 130, 1, '2025-12-21 09:00:00');
INSERT INTO `operation_logs` VALUES (10, 3, '错题管理', '添加错题', '系统自动添加错题记录', 'POST', '/api/wrongQuestion/add', '{\"questionId\":4,\"examRecordId\":1}', '{\"success\":true}', '192.168.1.102', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36', 90, 1, '2025-12-21 09:42:00');
INSERT INTO `operation_logs` VALUES (11, 4, '用户管理', '用户登录', '用户登录系统', 'POST', '/api/login', '{\"username\":\"zhaoliu\",\"password\":\"***\"}', '{\"code\":0,\"msg\":\"登录成功\"}', '192.168.1.103', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36', 140, 1, '2025-12-21 09:20:00');
INSERT INTO `operation_logs` VALUES (12, 4, '成绩管理', '查看成绩', '用户查看考试成绩', 'GET', '/api/score/list', '{\"userId\":4}', '{\"scores\":[]}', '192.168.1.103', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36', 110, 1, '2025-12-21 11:00:00');
INSERT INTO `operation_logs` VALUES (13, 5, '用户管理', '用户登录', '用户登录系统', 'POST', '/api/login', '{\"username\":\"retet\",\"password\":\"***\"}', '{\"code\":0,\"msg\":\"登录成功\"}', '192.168.1.104', 'Mozilla/5.0 (iPhone; CPU iPhone OS 14_7_1 like Mac OS X) AppleWebKit/605.1.15', 160, 1, '2025-12-21 10:00:00');
INSERT INTO `operation_logs` VALUES (14, 5, '考试管理', '开始考试', '用户开始参加中药学专项练习卷', 'POST', '/api/exam/start', '{\"examId\":2,\"paperId\":2}', '{\"examRecordId\":5,\"questions\":[]}', '192.168.1.104', 'Mozilla/5.0 (iPhone; CPU iPhone OS 14_7_1 like Mac OS X) AppleWebKit/605.1.15', 220, 1, '2025-12-22 14:00:00');
INSERT INTO `operation_logs` VALUES (15, 5, '考试管理', '提交考试', '用户提交考试完成', 'POST', '/api/exam/submit', '{\"examRecordId\":5}', '{\"score\":95,\"status\":\"completed\"}', '192.168.1.104', 'Mozilla/5.0 (iPhone; CPU iPhone OS 14_7_1 like Mac OS X) AppleWebKit/605.1.15', 280, 1, '2025-12-22 15:20:00');
INSERT INTO `operation_logs` VALUES (16, 1, '统计分析', '查看学习统计', '用户查看学习统计数据', 'GET', '/api/statistics/study', '{\"userId\":1,\"date\":\"2025-12-01\"}', '{\"statistics\":[]}', '192.168.1.100', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36', 120, 1, '2025-12-22 09:00:00');
INSERT INTO `operation_logs` VALUES (17, 2, '错题管理', '查看错题', '用户查看错题列表', 'GET', '/api/wrongQuestion/list', '{\"userId\":2}', '{\"wrongQuestions\":[]}', '192.168.1.101', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36', 100, 1, '2025-12-22 10:00:00');
INSERT INTO `operation_logs` VALUES (18, 3, '收藏管理', '查看收藏', '用户查看收藏题目', 'GET', '/api/favorite/list', '{\"userId\":3}', '{\"favorites\":[]}', '192.168.1.102', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36', 90, 1, '2025-12-22 11:00:00');
INSERT INTO `operation_logs` VALUES (19, 4, '积分管理', '查看积分', '用户查看积分记录', 'GET', '/api/points/list', '{\"userId\":4}', '{\"points\":[]}', '192.168.1.103', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36', 80, 1, '2025-12-22 12:00:00');
INSERT INTO `operation_logs` VALUES (20, 5, '用户管理', '用户登出', '用户退出登录', 'POST', '/api/logout', '{}', '{\"success\":true}', '192.168.1.104', 'Mozilla/5.0 (iPhone; CPU iPhone OS 14_7_1 like Mac OS X) AppleWebKit/605.1.15', 70, 1, '2025-12-22 16:00:00');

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
INSERT INTO `paper` VALUES (1, '中医药基础知识测试卷', '包含中药学、方剂学、中医基础理论等基础知识的综合测试', 2, 60, 100, '2025-11-11 16:08:29', '2025-11-22 19:46:49', 1, 1);
INSERT INTO `paper` VALUES (2, '中药学专项练习卷', '专门针对中药学知识点的专项练习，包括药物性味、功效、主治等', 2, 45, 100, '2025-11-11 16:08:29', '2025-11-11 16:08:29', 1, 1);
INSERT INTO `paper` VALUES (3, '方剂学综合测试卷', '涵盖各类方剂的组成、功效、主治及配伍意义的综合测试', 1, 90, 100, '2025-11-11 16:08:29', '2025-11-11 16:08:29', 1, 1);
INSERT INTO `paper` VALUES (4, '中医基础理论卷', '测试阴阳五行、脏腑经络、气血津液等基础理论掌握程度', 1, 120, 100, '2025-11-11 16:08:29', '2025-11-11 16:08:29', 1, 1);
INSERT INTO `paper` VALUES (5, '中医诊断学测试卷', '望闻问切四诊及八纲辨证、脏腑辨证等诊断方法的测试', 2, 75, 100, '2025-11-11 16:08:29', '2025-11-11 16:08:29', 1, 1);
INSERT INTO `paper` VALUES (6, '针灸学基础卷', '经络腧穴、针刺方法、治疗选穴等针灸基础知识的测试', 1, 80, 100, '2025-11-11 16:08:29', '2025-11-11 16:08:29', 1, 1);
INSERT INTO `paper` VALUES (7, '中医内科学卷', '内科常见病证的辨证论治，包括感冒、咳嗽、胃痛等疾病', 2, 90, 100, '2025-11-11 16:08:29', '2025-11-11 16:08:29', 1, 1);
INSERT INTO `paper` VALUES (8, '中药药理学卷', '中药材的现代药理作用、有效成分、临床应用等内容', 1, 60, 100, '2025-11-11 16:08:29', '2025-11-11 16:08:29', 1, 1);
INSERT INTO `paper` VALUES (9, '中医养生学卷', '四季养生、情志养生、饮食养生等传统养生理论测试', 1, 45, 100, '2025-11-11 16:08:29', '2025-11-11 16:08:29', 1, 1);
INSERT INTO `paper` VALUES (10, '中医经典著作卷', '黄帝内经、伤寒论、金匮要略等经典医著的基础内容', 2, 120, 100, '2025-11-11 16:08:29', '2025-11-11 16:08:29', 1, 1);
INSERT INTO `paper` VALUES (11, '中药炮制学卷', '中药材的炮制方法、炮制作用、质量控制等内容', 1, 60, 100, '2025-11-11 16:08:29', '2025-11-11 16:08:29', 1, 1);
INSERT INTO `paper` VALUES (12, '方剂配伍学卷', '方剂的君臣佐使配伍原理、加减变化、临床应用等内容', 2, 75, 100, '2025-11-11 16:08:29', '2025-11-11 16:08:29', 1, 1);
INSERT INTO `paper` VALUES (13, '中医妇科学卷', '妇科常见病如月经不调、带下病、胎产疾病等的辨证论治', 1, 80, 100, '2025-11-11 16:08:29', '2025-11-11 16:08:29', 1, 1);
INSERT INTO `paper` VALUES (14, '中医儿科学卷', '儿科常见病如感冒、咳喘、疳积等的中医治疗', 2, 60, 100, '2025-11-11 16:08:29', '2025-11-11 16:08:29', 1, 1);
INSERT INTO `paper` VALUES (15, '中医外科学卷', '疮疡、皮肤病、跌打损伤等外科疾病的中医治疗', 1, 70, 100, '2025-11-11 16:08:29', '2025-11-11 16:08:29', 1, 1);
INSERT INTO `paper` VALUES (16, '中医骨伤科学卷', '骨折、脱位、软组织损伤等骨伤科疾病的中医诊治', 2, 75, 100, '2025-11-11 16:08:29', '2025-11-11 16:08:29', 1, 1);
INSERT INTO `paper` VALUES (17, '中医眼科学卷', '眼部常见疾病如结膜炎、青光眼、白内障等的中医治疗', 1, 50, 100, '2025-11-11 16:08:29', '2025-11-11 16:08:29', 1, 1);
INSERT INTO `paper` VALUES (18, '中西医结合卷', '中西医结合诊疗方案、优势互补等内容', 2, 90, 100, '2025-11-11 16:08:29', '2025-11-11 16:08:29', 1, 1);
INSERT INTO `paper` VALUES (19, '中药化学卷', '中药材有效成分的提取、分离、鉴定等内容', 1, 80, 100, '2025-11-11 16:08:29', '2025-11-11 16:08:29', 1, 1);
INSERT INTO `paper` VALUES (20, '医古文卷', '古代医籍文献的阅读理解、名词解释、内容分析', 2, 100, 100, '2025-11-11 16:08:29', '2025-11-11 16:08:29', 1, 1);
INSERT INTO `paper` VALUES (21, '中医体质学卷', '九种体质的辨识、特点、养生方法等内容', 1, 45, 100, '2025-11-11 16:08:29', '2025-11-11 16:08:29', 1, 1);
INSERT INTO `paper` VALUES (22, '中医康复医学卷', '推拿按摩、功能锻炼、康复评定等内容', 2, 60, 100, '2025-11-11 16:08:29', '2025-11-11 16:08:29', 1, 1);
INSERT INTO `paper` VALUES (23, '中医营养学卷', '食疗药膳、营养配餐、饮食调养等内容', 1, 50, 100, '2025-11-11 16:08:29', '2025-11-11 16:08:29', 1, 1);
INSERT INTO `paper` VALUES (24, '中医时间医学卷', '子午流注、灵龟八法、时间针灸等内容', 2, 70, 100, '2025-11-11 16:08:29', '2025-11-11 16:08:29', 1, 1);
INSERT INTO `paper` VALUES (25, '全科中医综合卷', '涵盖中医各学科知识的综合性测试试卷', 1, 150, 100, '2025-11-11 16:08:29', '2025-11-11 16:08:29', 1, 1);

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
INSERT INTO `paper_question` VALUES (1, 1, 1, 5, 1);
INSERT INTO `paper_question` VALUES (2, 1, 2, 5, 2);
INSERT INTO `paper_question` VALUES (3, 1, 3, 5, 3);
INSERT INTO `paper_question` VALUES (4, 1, 4, 5, 4);
INSERT INTO `paper_question` VALUES (5, 1, 5, 5, 5);
INSERT INTO `paper_question` VALUES (6, 1, 6, 5, 6);
INSERT INTO `paper_question` VALUES (7, 1, 7, 5, 7);
INSERT INTO `paper_question` VALUES (8, 1, 8, 5, 8);
INSERT INTO `paper_question` VALUES (9, 1, 9, 5, 9);
INSERT INTO `paper_question` VALUES (10, 1, 10, 5, 10);
INSERT INTO `paper_question` VALUES (11, 1, 11, 5, 11);
INSERT INTO `paper_question` VALUES (12, 1, 12, 5, 12);
INSERT INTO `paper_question` VALUES (13, 1, 13, 5, 13);
INSERT INTO `paper_question` VALUES (14, 1, 14, 5, 14);
INSERT INTO `paper_question` VALUES (15, 1, 15, 5, 15);
INSERT INTO `paper_question` VALUES (16, 1, 16, 5, 16);
INSERT INTO `paper_question` VALUES (17, 1, 17, 5, 17);
INSERT INTO `paper_question` VALUES (18, 1, 18, 5, 18);
INSERT INTO `paper_question` VALUES (19, 1, 19, 5, 19);
INSERT INTO `paper_question` VALUES (20, 1, 20, 5, 20);
INSERT INTO `paper_question` VALUES (21, 2, 1, 6, 1);
INSERT INTO `paper_question` VALUES (22, 2, 2, 7, 2);
INSERT INTO `paper_question` VALUES (23, 2, 3, 7, 3);
INSERT INTO `paper_question` VALUES (24, 2, 4, 7, 4);
INSERT INTO `paper_question` VALUES (25, 2, 5, 6, 5);
INSERT INTO `paper_question` VALUES (26, 2, 8, 6, 6);
INSERT INTO `paper_question` VALUES (27, 2, 16, 7, 7);
INSERT INTO `paper_question` VALUES (28, 2, 25, 6, 8);
INSERT INTO `paper_question` VALUES (29, 2, 31, 7, 9);
INSERT INTO `paper_question` VALUES (30, 2, 35, 7, 10);
INSERT INTO `paper_question` VALUES (31, 2, 41, 6, 11);
INSERT INTO `paper_question` VALUES (32, 2, 43, 7, 12);
INSERT INTO `paper_question` VALUES (33, 2, 47, 6, 13);
INSERT INTO `paper_question` VALUES (34, 2, 49, 7, 14);
INSERT INTO `paper_question` VALUES (35, 2, 50, 6, 15);
INSERT INTO `paper_question` VALUES (36, 3, 6, 6, 1);
INSERT INTO `paper_question` VALUES (37, 3, 10, 5, 2);
INSERT INTO `paper_question` VALUES (38, 3, 12, 6, 3);
INSERT INTO `paper_question` VALUES (39, 3, 18, 5, 4);
INSERT INTO `paper_question` VALUES (40, 3, 21, 6, 5);
INSERT INTO `paper_question` VALUES (41, 3, 27, 6, 6);
INSERT INTO `paper_question` VALUES (42, 3, 37, 5, 7);
INSERT INTO `paper_question` VALUES (43, 3, 39, 6, 8);
INSERT INTO `paper_question` VALUES (44, 3, 45, 5, 9);
INSERT INTO `paper_question` VALUES (45, 3, 50, 6, 10);
INSERT INTO `paper_question` VALUES (46, 3, 2, 5, 11);
INSERT INTO `paper_question` VALUES (47, 3, 5, 6, 12);
INSERT INTO `paper_question` VALUES (48, 3, 9, 5, 13);
INSERT INTO `paper_question` VALUES (49, 3, 16, 6, 14);
INSERT INTO `paper_question` VALUES (50, 3, 22, 5, 15);
INSERT INTO `paper_question` VALUES (51, 3, 24, 6, 16);
INSERT INTO `paper_question` VALUES (52, 3, 30, 5, 17);
INSERT INTO `paper_question` VALUES (53, 3, 32, 6, 18);
INSERT INTO `paper_question` VALUES (54, 4, 7, 5, 1);
INSERT INTO `paper_question` VALUES (55, 4, 11, 5, 2);
INSERT INTO `paper_question` VALUES (56, 4, 15, 5, 3);
INSERT INTO `paper_question` VALUES (57, 4, 19, 5, 4);
INSERT INTO `paper_question` VALUES (58, 4, 20, 5, 5);
INSERT INTO `paper_question` VALUES (59, 4, 22, 5, 6);
INSERT INTO `paper_question` VALUES (60, 4, 23, 5, 7);
INSERT INTO `paper_question` VALUES (61, 4, 24, 5, 8);
INSERT INTO `paper_question` VALUES (62, 4, 26, 5, 9);
INSERT INTO `paper_question` VALUES (63, 4, 30, 5, 10);
INSERT INTO `paper_question` VALUES (64, 4, 32, 5, 11);
INSERT INTO `paper_question` VALUES (65, 4, 34, 5, 12);
INSERT INTO `paper_question` VALUES (66, 4, 38, 5, 13);
INSERT INTO `paper_question` VALUES (67, 4, 40, 5, 14);
INSERT INTO `paper_question` VALUES (68, 4, 44, 5, 15);
INSERT INTO `paper_question` VALUES (69, 4, 46, 5, 16);
INSERT INTO `paper_question` VALUES (70, 4, 1, 5, 17);
INSERT INTO `paper_question` VALUES (71, 4, 3, 5, 18);
INSERT INTO `paper_question` VALUES (72, 4, 8, 5, 19);
INSERT INTO `paper_question` VALUES (73, 4, 13, 5, 20);
INSERT INTO `paper_question` VALUES (74, 5, 13, 6, 1);
INSERT INTO `paper_question` VALUES (75, 5, 17, 6, 2);
INSERT INTO `paper_question` VALUES (76, 5, 28, 6, 3);
INSERT INTO `paper_question` VALUES (77, 5, 29, 7, 4);
INSERT INTO `paper_question` VALUES (78, 5, 38, 6, 5);
INSERT INTO `paper_question` VALUES (79, 5, 42, 6, 6);
INSERT INTO `paper_question` VALUES (80, 5, 7, 7, 7);
INSERT INTO `paper_question` VALUES (81, 5, 11, 6, 8);
INSERT INTO `paper_question` VALUES (82, 5, 19, 6, 9);
INSERT INTO `paper_question` VALUES (83, 5, 23, 7, 10);
INSERT INTO `paper_question` VALUES (84, 5, 24, 6, 11);
INSERT INTO `paper_question` VALUES (85, 5, 32, 6, 12);
INSERT INTO `paper_question` VALUES (86, 5, 1, 7, 13);
INSERT INTO `paper_question` VALUES (87, 5, 3, 6, 14);
INSERT INTO `paper_question` VALUES (88, 5, 5, 7, 15);
INSERT INTO `paper_question` VALUES (89, 5, 9, 6, 16);
INSERT INTO `paper_question` VALUES (90, 6, 14, 6, 1);
INSERT INTO `paper_question` VALUES (91, 6, 26, 5, 2);
INSERT INTO `paper_question` VALUES (92, 6, 33, 6, 3);
INSERT INTO `paper_question` VALUES (93, 6, 49, 5, 4);
INSERT INTO `paper_question` VALUES (94, 7, 35, 5, 1);
INSERT INTO `paper_question` VALUES (95, 7, 12, 6, 2);
INSERT INTO `paper_question` VALUES (96, 7, 27, 5, 3);
INSERT INTO `paper_question` VALUES (97, 7, 37, 6, 4);
INSERT INTO `paper_question` VALUES (98, 8, 31, 6, 1);
INSERT INTO `paper_question` VALUES (99, 8, 43, 5, 2);
INSERT INTO `paper_question` VALUES (100, 8, 47, 6, 3);
INSERT INTO `paper_question` VALUES (101, 8, 49, 5, 4);
INSERT INTO `paper_question` VALUES (102, 9, 19, 7, 1);
INSERT INTO `paper_question` VALUES (103, 9, 36, 6, 2);
INSERT INTO `paper_question` VALUES (104, 9, 46, 7, 3);
INSERT INTO `paper_question` VALUES (105, 9, 48, 6, 4);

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
INSERT INTO `question` VALUES (1, '麻黄具有以下哪种功效？', 1, '中药学', 2, '考查麻黄的功效主治', '2025-11-11 16:24:46', '2025-11-11 16:24:46', 1, 1);
INSERT INTO `question` VALUES (2, '以下哪些是清热药？（多选）', 2, '中药学', 1, '考查清热药的分类鉴别', '2025-11-11 16:24:46', '2025-11-11 16:24:46', 1, 1);
INSERT INTO `question` VALUES (3, '人参的主要功效是补气固脱。', 3, '中药学', 3, '考查人参的功效应用', '2025-11-11 16:24:46', '2025-11-11 16:24:46', 1, 1);
INSERT INTO `question` VALUES (4, '下列哪项不是桂枝的主治证？', 1, '中药学', 3, '考查桂枝的主治禁忌', '2025-11-11 16:24:46', '2025-11-11 16:24:46', 1, 1);
INSERT INTO `question` VALUES (5, '黄连的主要功效是什么？', 1, '中药学', 2, '考查黄连的清热燥湿作用', '2025-11-11 16:24:46', '2025-11-11 16:24:46', 1, 1);
INSERT INTO `question` VALUES (6, '四君子汤的组成药物有哪些？（多选）', 2, '方剂学', 2, '考查四君子汤的组成配伍', '2025-11-11 16:24:46', '2025-11-11 16:24:46', 1, 1);
INSERT INTO `question` VALUES (7, '中医认为人体的生理活动和病理变化与自然界的变化无关。', 3, '中医基础理论', 1, '考查中医天人相应理论', '2025-11-11 16:24:46', '2025-11-11 16:24:46', 1, 1);
INSERT INTO `question` VALUES (8, '下列哪味药属于辛温解表药？', 1, '中药学', 2, '考查解表药的性味分类', '2025-11-11 16:24:46', '2025-11-11 16:24:46', 1, 1);
INSERT INTO `question` VALUES (9, '柴胡善于治疗少阳证。', 3, '中药学', 2, '考查柴胡的和解少阳功效', '2025-11-11 16:24:46', '2025-11-11 16:24:46', 1, 1);
INSERT INTO `question` VALUES (10, '以下哪些是银翘散的组成药物？（多选）', 2, '方剂学', 3, '考查银翘散的组成药物', '2025-11-11 16:24:46', '2025-11-11 16:24:46', 1, 1);
INSERT INTO `question` VALUES (11, '中医的\"阴虚\"是指体内津液不足。', 3, '中医基础理论', 2, '考查阴虚的病机概念', '2025-11-11 16:24:46', '2025-11-11 16:24:46', 1, 1);
INSERT INTO `question` VALUES (12, '六味地黄丸的主治不包括下列哪项？', 1, '方剂学', 4, '考查六味地黄丸的主治范围', '2025-11-11 16:24:46', '2025-11-11 16:24:46', 1, 1);
INSERT INTO `question` VALUES (13, '下列哪项不是中医的辨证方法？', 1, '中医诊断学', 1, '考查中医辨证方法分类', '2025-11-11 16:24:46', '2025-11-11 16:24:46', 1, 1);
INSERT INTO `question` VALUES (14, '下列哪个穴位属于足太阴脾经？', 1, '针灸学', 3, '考查脾经腧穴定位', '2025-11-11 16:24:46', '2025-11-11 16:24:46', 1, 1);
INSERT INTO `question` VALUES (15, '五行中\"木\"对应的脏器是什么？', 1, '中医基础理论', 1, '考查五行脏器对应关系', '2025-11-11 16:24:46', '2025-11-11 16:24:46', 1, 1);
INSERT INTO `question` VALUES (16, '下列哪味药具有活血调经的功效？', 1, '中药学', 2, '考查活血化瘀药的应用', '2025-11-11 16:24:46', '2025-11-11 16:24:46', 1, 1);
INSERT INTO `question` VALUES (17, '中医诊断的基本方法包括哪些？（多选）', 2, '中医诊断学', 1, '考查中医四诊合参', '2025-11-11 16:24:46', '2025-11-11 16:24:46', 1, 1);
INSERT INTO `question` VALUES (18, '下列哪个方剂适用于治疗外感风寒湿邪？', 1, '方剂学', 3, '考查祛湿剂的主治病证', '2025-11-11 16:24:46', '2025-11-11 16:24:46', 1, 1);
INSERT INTO `question` VALUES (19, '中医\"治未病\"理论主要体现在哪些方面？（多选）', 2, '中医基础理论', 3, '考查治未病的内涵', '2025-11-11 16:24:46', '2025-11-11 16:24:46', 1, 1);
INSERT INTO `question` VALUES (20, '下列哪项不是中医\"七情\"的内容？', 1, '中医基础理论', 2, '考查七情致病的范围', '2025-11-11 16:24:46', '2025-11-11 16:24:46', 1, 1);
INSERT INTO `question` VALUES (21, '甘草在方剂中常起什么作用？', 1, '方剂学', 2, '考查甘草的调和作用', '2025-11-11 16:24:46', '2025-11-11 16:24:46', 1, 1);
INSERT INTO `question` VALUES (22, '中医\"五行相生\"关系中，木生什么？', 1, '中医基础理论', 1, '考查五行相生关系', '2025-11-11 16:24:46', '2025-11-11 16:24:46', 1, 1);
INSERT INTO `question` VALUES (23, '下列哪些属于中医\"六淫\"致病因素？（多选）', 2, '中医基础理论', 2, '考查六淫的致病特点', '2025-11-11 16:24:46', '2025-11-11 16:24:46', 1, 1);
INSERT INTO `question` VALUES (24, '中医的\"气\"主要具有哪些功能？（多选）', 2, '中医基础理论', 3, '考查气的生理功能', '2025-11-11 16:24:46', '2025-11-11 16:24:46', 1, 1);
INSERT INTO `question` VALUES (25, '下列哪味药是临床上常用的安神药？', 1, '中药学', 2, '考查安神药的临床应用', '2025-11-11 16:24:46', '2025-11-11 16:24:46', 1, 1);
INSERT INTO `question` VALUES (26, '中医\"经络\"系统的主要作用是什么？', 1, '中医基础理论', 2, '考查经络的生理功能', '2025-11-11 16:24:46', '2025-11-11 16:24:46', 1, 1);
INSERT INTO `question` VALUES (27, '下列哪个方剂是治疗脾胃气虚的基础方？', 1, '方剂学', 1, '考查补气剂的基础方', '2025-11-11 16:24:46', '2025-11-11 16:24:46', 1, 1);
INSERT INTO `question` VALUES (28, '中医\"八纲辨证\"包括哪些内容？（多选）', 2, '中医诊断学', 2, '考查八纲辨证的要素', '2025-11-11 16:24:46', '2025-11-11 16:24:46', 1, 1);
INSERT INTO `question` VALUES (29, '下列哪项不是中医\"脉诊\"的正常脉象？', 1, '中医诊断学', 3, '考查正常脉象的特点', '2025-11-11 16:24:46', '2025-11-11 16:24:46', 1, 1);
INSERT INTO `question` VALUES (30, '中医认为\"肾主骨生髓\"，这个理论说明了什么？', 1, '中医基础理论', 3, '考查肾与骨的关系', '2025-11-11 16:24:46', '2025-11-11 16:24:46', 1, 1);
INSERT INTO `question` VALUES (31, '下列哪些药物具有清热解毒功效？（多选）', 2, '中药学', 2, '考查清热解毒药的应用', '2025-11-11 16:24:46', '2025-11-11 16:24:46', 1, 1);
INSERT INTO `question` VALUES (32, '中医\"气血关系\"中，气和血的关系如何？', 1, '中医基础理论', 3, '考查气血相互关系', '2025-11-11 16:24:46', '2025-11-11 16:24:46', 1, 1);
INSERT INTO `question` VALUES (33, '下列哪个穴位属于督脉？', 1, '针灸学', 3, '考查督脉腧穴定位', '2025-11-11 16:24:46', '2025-11-11 16:24:46', 1, 1);
INSERT INTO `question` VALUES (34, '中医\"六腑\"包括下列哪些器官？（多选）', 2, '中医基础理论', 1, '考查六腑的组成', '2025-11-11 16:24:46', '2025-11-11 16:24:46', 1, 1);
INSERT INTO `question` VALUES (35, '下列哪味药具有利尿通淋的功效？', 1, '中药学', 2, '考查利尿通淋药的应用', '2025-11-11 16:24:46', '2025-11-11 16:24:46', 1, 1);
INSERT INTO `question` VALUES (36, '中医\"养生\"的基本原则包括哪些？（多选）', 2, '中医养生学', 2, '考查养生的基本原则', '2025-11-11 16:24:46', '2025-11-11 16:24:46', 1, 1);
INSERT INTO `question` VALUES (37, '下列哪个方剂适用于治疗肝郁脾虚证？', 1, '方剂学', 3, '考查疏肝健脾剂的应用', '2025-11-11 16:24:46', '2025-11-11 16:24:46', 1, 1);
INSERT INTO `question` VALUES (38, '中医\"病因学\"中，内伤病因主要指什么？', 1, '中医基础理论', 2, '考查内伤病因的范畴', '2025-11-11 16:24:46', '2025-11-11 16:24:46', 1, 1);
INSERT INTO `question` VALUES (39, '下列哪些属于中医\"治法\"的内容？（多选）', 2, '方剂学', 3, '考查中医治法分类', '2025-11-11 16:24:46', '2025-11-11 16:24:46', 1, 1);
INSERT INTO `question` VALUES (40, '中医\"藏象学说\"中，\"心主血脉\"说明什么？', 1, '中医基础理论', 3, '考查心的生理功能', '2025-11-11 16:24:46', '2025-11-11 16:24:46', 1, 1);
INSERT INTO `question` VALUES (41, '下列哪味药具有熄风止痉的功效？', 1, '中药学', 4, '考查平肝熄风药的应用', '2025-11-11 16:24:46', '2025-11-11 16:24:46', 1, 1);
INSERT INTO `question` VALUES (42, '中医\"辨证论治\"的基本步骤是什么？', 1, '中医诊断学', 3, '考查辨证论治的过程', '2025-11-11 16:24:46', '2025-11-11 16:24:46', 1, 1);
INSERT INTO `question` VALUES (43, '下列哪些药物具有补气作用？（多选）', 2, '中药学', 1, '考查补气药的分类', '2025-11-11 16:24:46', '2025-11-11 16:24:46', 1, 1);
INSERT INTO `question` VALUES (44, '中医\"五行相克\"关系中，木克什么？', 1, '中医基础理论', 1, '考查五行相克关系', '2025-11-11 16:24:46', '2025-11-11 16:24:46', 1, 1);
INSERT INTO `question` VALUES (45, '下列哪个方剂是治疗血瘀证的代表方？', 1, '方剂学', 2, '考查活血化瘀剂的应用', '2025-11-11 16:24:46', '2025-11-11 16:24:46', 1, 1);
INSERT INTO `question` VALUES (46, '中医\"体质学说\"中，平和体质的特征是什么？', 1, '中医基础理论', 3, '考查平和体质的特点', '2025-11-11 16:24:46', '2025-11-11 16:24:46', 1, 1);
INSERT INTO `question` VALUES (47, '下列哪些药物具有理气作用？（多选）', 2, '中药学', 2, '考查理气药的分类应用', '2025-11-11 16:24:46', '2025-11-11 16:24:46', 1, 1);
INSERT INTO `question` VALUES (48, '中医\"时间医学\"中，春季养生应注意什么？', 1, '中医养生学', 2, '考查春季养生要点', '2025-11-11 16:24:46', '2025-11-11 16:24:46', 1, 1);
INSERT INTO `question` VALUES (49, '下列哪个穴位属于手阳明大肠经？', 1, '针灸学', 3, '考查大肠经腧穴定位', '2025-11-11 16:24:46', '2025-11-11 16:24:46', 1, 1);
INSERT INTO `question` VALUES (50, '中医\"方剂配伍\"中，君臣佐使的作用是什么？', 1, '方剂学', 4, '考查方剂配伍原则', '2025-11-11 16:24:46', '2025-11-11 16:24:46', 1, 1);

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
INSERT INTO `question_category` VALUES (1, '中药学', '中药学相关题目，包括药物性味归经、功效主治等', 1, 1, '2025-11-22 13:38:18', '2025-11-22 14:10:11');
INSERT INTO `question_category` VALUES (2, '方剂学', '方剂学相关题目，包括方剂组成、功效主治、配伍意义等', 1, 1, '2025-11-22 13:38:18', '2025-11-22 13:38:18');
INSERT INTO `question_category` VALUES (3, '中医基础理论', '中医基础理论相关题目，包括阴阳五行、脏腑经络等', 1, 1, '2025-11-22 13:38:18', '2025-11-22 13:38:18');
INSERT INTO `question_category` VALUES (4, '中医诊断学', '中医诊断学相关题目，包括望闻问切、八纲辨证等', 1, 1, '2025-11-22 13:51:21', '2025-11-22 14:14:01');
INSERT INTO `question_category` VALUES (5, '针灸学', '针灸学相关题目，包括腧穴定位、针刺手法、治疗选穴等', 1, 1, '2025-11-22 14:45:07', '2025-11-22 16:45:52');
INSERT INTO `question_category` VALUES (6, '中医内科学', '中医内科学相关题目，包括常见病证辨证论治等', 1, 1, '2025-11-22 16:46:31', '2025-11-22 16:46:31');
INSERT INTO `question_category` VALUES (7, '中医外科学', '中医外科学相关题目，包括疮疡、皮肤病、外伤等', 1, 1, '2025-11-22 16:48:39', '2025-11-22 16:48:39');
INSERT INTO `question_category` VALUES (8, '中医妇科学', '中医妇科学相关题目，包括妇科常见病证等', 1, 1, '2025-11-22 16:51:02', '2025-11-22 16:51:02');
INSERT INTO `question_category` VALUES (9, '中医儿科学', '中医儿科学相关题目，包括儿科常见病证等', 1, 1, '2025-11-22 16:58:47', '2025-11-22 16:58:47');
INSERT INTO `question_category` VALUES (10, '中药炮制学', '中药炮制学相关题目，包括炮制方法、炮制作用等', 1, 1, '2025-11-22 17:05:23', '2025-11-22 17:05:23');
INSERT INTO `question_category` VALUES (11, '中药化学', '中药化学相关题目，包括有效成分、提取分离等', 1, 1, '2025-11-22 17:10:15', '2025-11-22 17:10:15');
INSERT INTO `question_category` VALUES (12, '中医养生学', '中医养生学相关题目，包括养生方法、四季养生等', 1, 1, '2025-11-22 17:15:30', '2025-11-22 17:15:30');
INSERT INTO `question_category` VALUES (13, '医古文', '医古文相关题目，包括古文阅读理解、名词解释等', 1, 1, '2025-11-22 17:20:45', '2025-11-22 17:20:45');
INSERT INTO `question_category` VALUES (14, '中医各家学说', '中医各家学说相关题目，包括历代名医学术思想等', 1, 1, '2025-11-22 17:25:18', '2025-11-22 17:25:18');
INSERT INTO `question_category` VALUES (15, '中药药理学', '中药药理学相关题目，包括药理作用、现代研究等', 1, 1, '2025-11-22 17:30:22', '2025-11-22 17:30:22');
INSERT INTO `question_category` VALUES (16, '中医骨伤科学', '中医骨伤科学相关题目，包括骨折、脱位、软组织损伤等', 1, 1, '2025-11-22 17:35:40', '2025-11-22 17:35:40');
INSERT INTO `question_category` VALUES (17, '中医眼科学', '中医眼科学相关题目，包括眼部常见病证等', 1, 1, '2025-11-22 17:40:12', '2025-11-22 17:40:12');
INSERT INTO `question_category` VALUES (18, '中医耳鼻喉科学', '中医耳鼻喉科学相关题目，包括耳鼻喉常见病证等', 1, 1, '2025-11-22 17:45:33', '2025-11-22 17:45:33');
INSERT INTO `question_category` VALUES (19, '中西医结合', '中西医结合相关题目，包括结合诊疗方案等', 1, 1, '2025-11-22 17:50:28', '2025-11-22 17:50:28');
INSERT INTO `question_category` VALUES (20, '中医文献学', '中医文献学相关题目，包括经典著作、文献研究等', 1, 1, '2025-11-22 17:55:41', '2025-11-22 17:55:41');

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
INSERT INTO `question_info` VALUES (1, 1, '清热解毒', '发汗解表', '活血化瘀', '利水消肿', NULL, NULL, 'B', '麻黄具有发汗解表、平喘利水的功效，是治疗外感风寒的重要药物。');
INSERT INTO `question_info` VALUES (2, 2, '金银花', '连翘', '附子', '干姜', NULL, NULL, 'AB', '金银花和连翘都是常用的清热解毒药物，附子和干姜属于温里药。');
INSERT INTO `question_info` VALUES (3, 3, '正确', '错误', NULL, NULL, NULL, NULL, 'A', '人参具有大补元气、复脉固脱、益气摄血的功效，是补气要药。');
INSERT INTO `question_info` VALUES (4, 4, '风寒感冒', '寒凝血滞诸痛证', '痰饮蓄水证', '肺热咳喘', NULL, NULL, 'D', '桂枝主要用于治疗风寒感冒、寒凝血滞诸痛证、痰饮蓄水证等，不适用于肺热咳喘。');
INSERT INTO `question_info` VALUES (5, 5, '清热燥湿', '补气养血', '温中散寒', '活血化瘀', NULL, NULL, 'A', '黄连具有清热燥湿、泻火解毒的功效，是治疗湿热病的重要药物。');
INSERT INTO `question_info` VALUES (6, 6, '人参', '白术', '茯苓', '甘草', NULL, NULL, 'ABCD', '四君子汤由人参、白术、茯苓、甘草四味药物组成，是补气健脾的基础方。');
INSERT INTO `question_info` VALUES (7, 7, '正确', '错误', NULL, NULL, NULL, NULL, 'B', '中医强调人与自然的统一性，认为人体的生理活动和病理变化与自然界的变化密切相关。');
INSERT INTO `question_info` VALUES (8, 8, '薄荷', '菊花', '紫苏', '桑叶', NULL, NULL, 'C', '紫苏性味辛温，具有解表散寒的功效；薄荷、菊花、桑叶均为辛凉解表药。');
INSERT INTO `question_info` VALUES (9, 9, '正确', '错误', NULL, NULL, NULL, NULL, 'A', '柴胡具有和解少阳、疏肝解郁的功效，是治疗少阳证的要药。');
INSERT INTO `question_info` VALUES (10, 10, '金银花', '连翘', '荆芥', '淡豆豉', NULL, NULL, 'ABCD', '银翘散由金银花、连翘、荆芥、淡豆豉等药物组成，是治疗风热感冒的代表方。');
INSERT INTO `question_info` VALUES (11, 11, '正确', '错误', NULL, NULL, NULL, NULL, 'A', '阴虚是指机体阴液不足，濡润滋养功能减退，出现虚热内扰的证候。');
INSERT INTO `question_info` VALUES (12, 12, '肾阴虚证', '肝肾阴虚证', '脾胃虚寒证', '肺肾阴虚证', NULL, NULL, 'C', '六味地黄丸主要用于治疗肾阴虚证，不适用于脾胃虚寒证。');
INSERT INTO `question_info` VALUES (13, 13, '八纲辨证', '六经辨证', '卫气营血辨证', '三焦辨证', NULL, NULL, 'B', '六经辨证是《伤寒论》中的辨证方法，八纲辨证是中医基本辨证方法，六经辨证、卫气营血辨证、三焦辨证都是具体的辨证方法。');
INSERT INTO `question_info` VALUES (14, 14, '足三里', '血海', '太冲', '合谷', NULL, NULL, 'C', '太冲穴属于足厥阴肝经，足三里、血海属于足太阴脾经，合谷属于手阳明大肠经。');
INSERT INTO `question_info` VALUES (15, 15, '心', '肝', '脾', '肺', NULL, NULL, 'B', '五行中肝对应木，心对应火，脾对应土，肺对应金，肾对应水。');
INSERT INTO `question_info` VALUES (16, 16, '当归', '川芎', '红花', '丹参', NULL, NULL, 'A', '当归具有补血活血、调经止痛的功效，是妇科调经的要药。');
INSERT INTO `question_info` VALUES (17, 17, '望诊', '闻诊', '问诊', '切诊', NULL, NULL, 'ABCD', '中医诊断的基本方法包括望、闻、问、切四种，合称四诊。');
INSERT INTO `question_info` VALUES (18, 18, '九味羌活汤', '藿香正气散', '独活寄生汤', '羌活胜湿汤', NULL, NULL, 'D', '羌活胜湿汤适用于治疗外感风寒湿邪，具有祛风散寒、除湿止痛的功效。');
INSERT INTO `question_info` VALUES (19, 19, '未病先防', '既病防变', '瘥后防复', '病后调理', NULL, NULL, 'ABC', '中医\"治未病\"主要体现在未病先防、既病防变、瘥后防复三个方面。');
INSERT INTO `question_info` VALUES (20, 20, '喜', '怒', '思', '恐', NULL, NULL, 'D', '中医七情包括喜、怒、忧、思、悲、恐、惊，不包括恐（应改为惊）。');
INSERT INTO `question_info` VALUES (21, 21, '君药', '臣药', '佐药', '使药', NULL, NULL, 'D', '甘草在方剂中常起调和诸药的作用，属于使药。');
INSERT INTO `question_info` VALUES (22, 22, '火', '土', '金', '水', NULL, NULL, 'A', '五行相生关系：木生火，火生土，土生金，金生水，水生木。');
INSERT INTO `question_info` VALUES (23, 23, '风邪', '寒邪', '暑邪', '湿邪', NULL, NULL, 'ABCD', '中医六淫包括风、寒、暑、湿、燥、火六种致病因素。');
INSERT INTO `question_info` VALUES (24, 24, '推动作用', '温煦作用', '防御作用', '固摄作用', NULL, NULL, 'ABCD', '气的主要功能包括推动、温煦、防御、固摄、气化等多种生理功能。');
INSERT INTO `question_info` VALUES (25, 25, '酸枣仁', '柏子仁', '远志', '合欢皮', NULL, NULL, 'A', '酸枣仁是常用的安神药，具有养心补肝、宁心安神的功效。');
INSERT INTO `question_info` VALUES (26, 26, '运行气血', '联络脏腑', '沟通内外', '传导病邪', NULL, NULL, 'ABC', '经络系统的主要作用是运行气血、联络脏腑、沟通内外，传导病邪是其病理作用。');
INSERT INTO `question_info` VALUES (27, 27, '四君子汤', '补中益气汤', '参苓白术散', '当归补血汤', NULL, NULL, 'A', '四君子汤是治疗脾胃气虚的基础方，其他方剂虽能补气，但都有其特定的适应证。');
INSERT INTO `question_info` VALUES (28, 28, '表里', '寒热', '虚实', '阴阳', NULL, NULL, 'ABCD', '中医八纲辨证包括表里、寒热、虚实、阴阳四个方面。');
INSERT INTO `question_info` VALUES (29, 29, '浮脉', '沉脉', '迟脉', '数脉', NULL, NULL, 'C', '迟脉是脉率缓慢的脉象，数脉是脉率快速的脉象，浮脉和沉脉是脉位深浅的脉象。');
INSERT INTO `question_info` VALUES (30, 30, '肾精充足', '骨骼强壮', '牙齿坚固', '毛发润泽', NULL, NULL, 'A', '肾主骨生髓理论说明肾精充足则骨骼强壮，牙齿坚固，毛发润泽。');
INSERT INTO `question_info` VALUES (31, 31, '蒲公英', '紫花地丁', '板蓝根', '黄芩', NULL, NULL, 'ABCD', '这些都是常用的清热解毒药，具有清热解毒、消肿止痛的功效。');
INSERT INTO `question_info` VALUES (32, 32, '气能生血', '血能载气', '气能摄血', '气为血之帅', NULL, NULL, 'ABCD', '气血关系密切，气能生血、血能载气、气能摄血，气为血之帅，血为气之母。');
INSERT INTO `question_info` VALUES (33, 33, '百会', '人中', '神门', '足三里', NULL, NULL, 'A', '百会穴属于督脉，人中、神门属于手少阴心经，足三里属于足阳明胃经。');
INSERT INTO `question_info` VALUES (34, 34, '胆', '胃', '小肠', '大肠', NULL, NULL, 'ABCD', '中医六腑包括胆、胃、小肠、大肠、膀胱、三焦。');
INSERT INTO `question_info` VALUES (35, 35, '车前子', '茯苓', '泽泻', '木通', NULL, NULL, 'A', '车前子具有利尿通淋、渗湿止泻、清肝明目、祛痰止咳的功效。');
INSERT INTO `question_info` VALUES (36, 36, '顺应自然', '动静结合', '形神共养', '辨证施养', NULL, NULL, 'ABCD', '中医养生的基本原则包括顺应自然、动静结合、形神共养、辨证施养。');
INSERT INTO `question_info` VALUES (37, 37, '逍遥散', '四逆散', '柴胡疏肝散', '痛泻要方', NULL, NULL, 'A', '逍遥散适用于治疗肝郁脾虚血虚证，具有疏肝健脾、养血调经的功效。');
INSERT INTO `question_info` VALUES (38, 38, '情志失调', '饮食不节', '劳逸失度', '外感六淫', NULL, NULL, 'ABC', '内伤病因主要指情志失调、饮食不节、劳逸失度等，外感六淫属于外感病因。');
INSERT INTO `question_info` VALUES (39, 39, '汗法', '吐法', '下法', '和法', NULL, NULL, 'ABCD', '中医治法包括汗、吐、下、和、温、清、补、消等八法。');
INSERT INTO `question_info` VALUES (40, 40, '心气充沛', '血液充盈', '脉道通利', '心神安宁', NULL, NULL, 'ABC', '心主血脉说明心气充沛、血液充盈、脉道通利是血液正常运行的基本条件。');
INSERT INTO `question_info` VALUES (41, 41, '天麻', '钩藤', '羚羊角', '全蝎', NULL, NULL, 'A', '天麻具有熄风止痉、平肝潜阳、祛风通络的功效，是治疗肝风内动的重要药物。');
INSERT INTO `question_info` VALUES (42, 42, '收集病情资料', '分析病情机制', '确定证候类型', '制定治疗方案', NULL, NULL, 'ABCD', '辨证论治的基本步骤包括收集病情资料、分析病情机制、确定证候类型、制定治疗方案。');
INSERT INTO `question_info` VALUES (43, 43, '人参', '黄芪', '白术', '山药', NULL, NULL, 'ABCD', '这些药物都具有补气作用，人参大补元气，黄芪补气升阳，白术补气健脾，山药益气养阴。');
INSERT INTO `question_info` VALUES (44, 44, '土', '金', '水', '火', NULL, NULL, 'A', '五行相克关系：木克土，土克水，水克火，火克金，金克木。');
INSERT INTO `question_info` VALUES (45, 45, '血府逐瘀汤', '桃红四物汤', '复元活血汤', '失笑散', NULL, NULL, 'A', '血府逐瘀汤是治疗血瘀证的代表方，具有活血化瘀、行气止痛的功效。');
INSERT INTO `question_info` VALUES (46, 46, '体形匀称', '面色润泽', '毛发润泽', '精力充沛', NULL, NULL, 'ABCD', '平和体质的特征包括体形匀称、面色润泽、毛发润泽、精力充沛、睡眠良好等。');
INSERT INTO `question_info` VALUES (47, 47, '陈皮', '青皮', '枳实', '厚朴', NULL, NULL, 'ABCD', '这些药物都具有理气作用，陈皮理气健脾，青皮疏肝理气，枳实破气消积，厚朴燥湿消痰。');
INSERT INTO `question_info` VALUES (48, 48, '养肝明目', '舒畅情志', '适当运动', '清淡饮食', NULL, NULL, 'ABCD', '春季养生应注意养肝明目、舒畅情志、适当运动、清淡饮食等。');
INSERT INTO `question_info` VALUES (49, 49, '曲池', '手三里', '温溜', '偏历', NULL, NULL, 'A', '曲池穴属于手阳明大肠经，是治疗热病、肘臂挛痛的要穴。');
INSERT INTO `question_info` VALUES (50, 50, '君药起主导作用', '臣药辅助君药', '佐药制约君药毒性', '使药引经和调和', NULL, NULL, 'ABCD', '君臣佐使是方剂配伍的基本原则，君药起主导作用，臣药辅助君药，佐药制约君药毒性或增强疗效，使药引经和调和诸药。');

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
INSERT INTO `question_tag_relations` VALUES (1, 1, 4, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (2, 1, 5, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (3, 1, 6, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (4, 1, 11, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (5, 2, 4, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (6, 2, 5, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (7, 2, 12, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (8, 3, 4, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (9, 3, 6, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (10, 3, 25, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (11, 4, 2, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (12, 4, 5, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (13, 4, 7, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (14, 4, 11, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (15, 5, 1, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (16, 5, 5, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (17, 5, 6, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (18, 5, 12, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (19, 6, 4, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (20, 6, 6, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (21, 6, 8, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (22, 6, 25, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (23, 7, 1, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (24, 7, 4, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (25, 8, 4, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (26, 8, 5, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (27, 8, 11, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (28, 9, 3, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (29, 9, 7, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (30, 10, 2, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (31, 10, 8, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (32, 10, 9, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (33, 11, 1, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (34, 11, 4, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (35, 12, 2, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (36, 12, 5, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (37, 12, 7, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (38, 13, 2, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (39, 13, 7, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (40, 13, 8, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (41, 14, 3, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (42, 14, 4, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (43, 15, 1, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (44, 15, 6, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (45, 15, 20, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (46, 16, 3, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (47, 16, 5, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (48, 16, 7, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (49, 17, 1, '2025-12-16 20:46:05');
INSERT INTO `question_tag_relations` VALUES (50, 17, 4, '2025-12-16 20:46:05');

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
INSERT INTO `question_tags` VALUES (1, '重点', '#ff4d4f', '重要知识点，需要重点掌握', 25, 9999, '2025-12-16 20:46:05');
INSERT INTO `question_tags` VALUES (2, '难点', '#fa8c16', '较难理解的知识点', 18, 9999, '2025-12-16 20:46:05');
INSERT INTO `question_tags` VALUES (3, '易错', '#fadb14', '容易出错的知识点', 22, 9999, '2025-12-16 20:46:05');
INSERT INTO `question_tags` VALUES (4, '基础', '#52c41a', '基础知识点', 30, 9999, '2025-12-16 20:46:05');
INSERT INTO `question_tags` VALUES (5, '药性', '#1890ff', '与药物性质相关', 15, 9999, '2025-12-16 20:46:05');
INSERT INTO `question_tags` VALUES (6, '功效', '#722ed1', '与药物功效相关', 20, 9999, '2025-12-16 20:46:05');
INSERT INTO `question_tags` VALUES (7, '主治', '#13c2c2', '与主治病症相关', 18, 9999, '2025-12-16 20:46:05');
INSERT INTO `question_tags` VALUES (8, '配伍', '#eb2f96', '与药物配伍相关', 12, 9999, '2025-12-16 20:46:05');
INSERT INTO `question_tags` VALUES (9, '用量', '#fa541c', '与药物用量相关', 8, 9999, '2025-12-16 20:46:05');
INSERT INTO `question_tags` VALUES (10, '禁忌', '#a0d911', '与使用禁忌相关', 10, 9999, '2025-12-16 20:46:05');
INSERT INTO `question_tags` VALUES (11, '解表', '#1890ff', '解表类药物相关', 6, 9999, '2025-12-16 20:46:05');
INSERT INTO `question_tags` VALUES (12, '清热', '#52c41a', '清热类药物相关', 8, 9999, '2025-12-16 20:46:05');
INSERT INTO `question_tags` VALUES (13, '泻下', '#fa8c16', '泻下类药物相关', 4, 9999, '2025-12-16 20:46:05');
INSERT INTO `question_tags` VALUES (14, '祛风湿', '#722ed1', '祛风湿类药物相关', 5, 9999, '2025-12-16 20:46:05');
INSERT INTO `question_tags` VALUES (15, '化湿', '#13c2c2', '化湿类药物相关', 4, 9999, '2025-12-16 20:46:05');
INSERT INTO `question_tags` VALUES (16, '温里', '#ff4d4f', '温里类药物相关', 5, 9999, '2025-12-16 20:46:05');
INSERT INTO `question_tags` VALUES (17, '理气', '#fadb14', '理气类药物相关', 6, 9999, '2025-12-16 20:46:05');
INSERT INTO `question_tags` VALUES (18, '消食', '#a0d911', '消食类药物相关', 3, 9999, '2025-12-16 20:46:05');
INSERT INTO `question_tags` VALUES (19, '止血', '#eb2f96', '止血类药物相关', 4, 9999, '2025-12-16 20:46:05');
INSERT INTO `question_tags` VALUES (20, '活血化瘀', '#fa541c', '活血化瘀类药物相关', 7, 9999, '2025-12-16 20:46:05');
INSERT INTO `question_tags` VALUES (21, '化痰止咳平喘', '#1890ff', '化痰止咳平喘类药物相关', 8, 9999, '2025-12-16 20:46:05');
INSERT INTO `question_tags` VALUES (22, '安神', '#52c41a', '安神类药物相关', 3, 9999, '2025-12-16 20:46:05');
INSERT INTO `question_tags` VALUES (23, '平肝熄风', '#722ed1', '平肝熄风类药物相关', 4, 9999, '2025-12-16 20:46:05');
INSERT INTO `question_tags` VALUES (24, '开窍', '#13c2c2', '开窍类药物相关', 2, 9999, '2025-12-16 20:46:05');
INSERT INTO `question_tags` VALUES (25, '补虚', '#ff4d4f', '补虚类药物相关', 10, 9999, '2025-12-16 20:46:05');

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
INSERT INTO `score` VALUES (1, 1, 1, 85.00, 1, '2025-12-21 10:45:00', '2025-12-21 10:45:00');
INSERT INTO `score` VALUES (2, 2, 1, 92.00, 1, '2025-12-21 10:40:00', '2025-12-21 10:40:00');
INSERT INTO `score` VALUES (3, 3, 1, 78.00, 1, '2025-12-21 11:00:00', '2025-12-21 11:00:00');
INSERT INTO `score` VALUES (4, 4, 1, 88.00, 1, '2025-12-21 10:50:00', '2025-12-21 10:50:00');
INSERT INTO `score` VALUES (5, 5, 2, 95.00, 1, '2025-12-22 15:20:00', '2025-12-22 15:20:00');
INSERT INTO `score` VALUES (6, 1, 3, 72.00, 1, '2025-12-23 12:00:00', '2025-12-23 12:00:00');
INSERT INTO `score` VALUES (7, 2, 4, 65.00, 1, '2025-11-25 10:30:00', '2025-11-25 10:30:00');
INSERT INTO `score` VALUES (8, 3, 5, 83.00, 1, '2025-11-26 15:45:00', '2025-11-26 15:45:00');
INSERT INTO `score` VALUES (9, 4, 6, 91.00, 1, '2025-12-24 11:15:00', '2025-12-24 11:15:00');
INSERT INTO `score` VALUES (10, 5, 7, 77.00, 1, '2025-12-25 16:45:00', '2025-12-25 16:45:00');
INSERT INTO `score` VALUES (11, 1, 8, 89.00, 1, '2025-11-20 10:50:00', '2025-11-20 10:50:00');
INSERT INTO `score` VALUES (12, 2, 9, 94.00, 1, '2025-12-26 20:15:00', '2025-12-26 20:15:00');
INSERT INTO `score` VALUES (13, 3, 10, 68.00, 1, '2025-12-27 16:30:00', '2025-12-27 16:30:00');
INSERT INTO `score` VALUES (14, 4, 11, 85.00, 1, '2025-12-28 10:40:00', '2025-12-28 10:40:00');
INSERT INTO `score` VALUES (15, 5, 12, 73.00, 1, '2025-12-29 16:20:00', '2025-12-29 16:20:00');
INSERT INTO `score` VALUES (16, 1, 13, 82.00, 1, '2025-12-30 11:40:00', '2025-12-30 11:40:00');
INSERT INTO `score` VALUES (17, 2, 14, 88.00, 1, '2025-12-31 15:30:00', '2025-12-31 15:30:00');
INSERT INTO `score` VALUES (18, 3, 15, 79.00, 1, '2026-01-05 11:00:00', '2026-01-05 11:00:00');
INSERT INTO `score` VALUES (19, 4, 16, 86.00, 1, '2026-01-06 16:30:00', '2026-01-06 16:30:00');
INSERT INTO `score` VALUES (20, 5, 17, 92.00, 1, '2026-01-07 10:30:00', '2026-01-07 10:30:00');
INSERT INTO `score` VALUES (21, 1, 18, 75.00, 1, '2026-01-08 17:00:00', '2026-01-08 17:00:00');
INSERT INTO `score` VALUES (22, 2, 19, 81.00, 1, '2026-01-09 11:45:00', '2026-01-09 11:45:00');
INSERT INTO `score` VALUES (23, 3, 20, 90.00, 1, '2026-01-10 16:45:00', '2026-01-10 16:45:00');
INSERT INTO `score` VALUES (24, 4, 8, 87.50, 1, '2025-11-20 10:50:00', '2025-11-20 10:50:00');
INSERT INTO `score` VALUES (25, 5, 9, 96.00, 1, '2025-12-26 20:30:00', '2025-12-26 20:30:00');
INSERT INTO `score` VALUES (26, 1, 11, 69.50, 1, '2025-12-28 11:00:00', '2025-12-28 11:00:00');
INSERT INTO `score` VALUES (27, 2, 12, 74.00, 1, '2025-12-29 16:00:00', '2025-12-29 16:00:00');
INSERT INTO `score` VALUES (28, 3, 13, 91.50, 1, '2025-12-30 12:00:00', '2025-12-30 12:00:00');
INSERT INTO `score` VALUES (29, 4, 14, 84.00, 1, '2025-12-31 16:00:00', '2025-12-31 16:00:00');
INSERT INTO `score` VALUES (30, 5, 15, 93.00, 1, '2026-01-05 11:30:00', '2026-01-05 11:30:00');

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
INSERT INTO `study_statistics` VALUES (1, 1, '2025-12-01', NULL, 120, 35, 28, 7, '2025-12-01 23:59:59', '2025-12-01 23:59:59');
INSERT INTO `study_statistics` VALUES (2, 1, '2025-12-01', 1, 45, 15, 12, 3, '2025-12-01 23:59:59', '2025-12-01 23:59:59');
INSERT INTO `study_statistics` VALUES (3, 1, '2025-12-02', NULL, 90, 28, 22, 6, '2025-12-02 23:59:59', '2025-12-02 23:59:59');
INSERT INTO `study_statistics` VALUES (4, 1, '2025-12-02', 2, 30, 10, 8, 2, '2025-12-02 23:59:59', '2025-12-02 23:59:59');
INSERT INTO `study_statistics` VALUES (5, 1, '2025-12-03', NULL, 150, 42, 35, 7, '2025-12-03 23:59:59', '2025-12-03 23:59:59');
INSERT INTO `study_statistics` VALUES (6, 2, '2025-12-01', NULL, 100, 30, 25, 5, '2025-12-01 23:59:59', '2025-12-01 23:59:59');
INSERT INTO `study_statistics` VALUES (7, 2, '2025-12-01', 1, 40, 12, 10, 2, '2025-12-01 23:59:59', '2025-12-01 23:59:59');
INSERT INTO `study_statistics` VALUES (8, 2, '2025-12-02', NULL, 80, 25, 20, 5, '2025-12-02 23:59:59', '2025-12-02 23:59:59');
INSERT INTO `study_statistics` VALUES (9, 2, '2025-12-03', NULL, 120, 38, 30, 8, '2025-12-03 23:59:59', '2025-12-03 23:59:59');
INSERT INTO `study_statistics` VALUES (10, 3, '2025-12-01', NULL, 110, 32, 26, 6, '2025-12-01 23:59:59', '2025-12-01 23:59:59');
INSERT INTO `study_statistics` VALUES (11, 3, '2025-12-01', 2, 35, 10, 8, 2, '2025-12-01 23:59:59', '2025-12-01 23:59:59');
INSERT INTO `study_statistics` VALUES (12, 3, '2025-12-02', NULL, 95, 28, 23, 5, '2025-12-02 23:59:59', '2025-12-02 23:59:59');
INSERT INTO `study_statistics` VALUES (13, 4, '2025-12-01', NULL, 130, 40, 34, 6, '2025-12-01 23:59:59', '2025-12-01 23:59:59');
INSERT INTO `study_statistics` VALUES (14, 4, '2025-12-01', 3, 50, 15, 13, 2, '2025-12-01 23:59:59', '2025-12-01 23:59:59');
INSERT INTO `study_statistics` VALUES (15, 4, '2025-12-02', NULL, 85, 26, 21, 5, '2025-12-02 23:59:59', '2025-12-02 23:59:59');
INSERT INTO `study_statistics` VALUES (16, 5, '2025-12-01', NULL, 105, 33, 28, 5, '2025-12-01 23:59:59', '2025-12-01 23:59:59');
INSERT INTO `study_statistics` VALUES (17, 5, '2025-12-01', 4, 45, 13, 11, 2, '2025-12-01 23:59:59', '2025-12-01 23:59:59');
INSERT INTO `study_statistics` VALUES (18, 5, '2025-12-02', NULL, 90, 29, 24, 5, '2025-12-02 23:59:59', '2025-12-02 23:59:59');
INSERT INTO `study_statistics` VALUES (19, 1, '2025-12-04', NULL, 180, 55, 48, 7, '2025-12-04 23:59:59', '2025-12-04 23:59:59');
INSERT INTO `study_statistics` VALUES (20, 2, '2025-12-04', NULL, 140, 42, 36, 6, '2025-12-04 23:59:59', '2025-12-04 23:59:59');
INSERT INTO `study_statistics` VALUES (21, 3, '2025-12-04', NULL, 160, 48, 40, 8, '2025-12-04 23:59:59', '2025-12-04 23:59:59');
INSERT INTO `study_statistics` VALUES (22, 4, '2025-12-04', NULL, 125, 38, 32, 6, '2025-12-04 23:59:59', '2025-12-04 23:59:59');
INSERT INTO `study_statistics` VALUES (23, 5, '2025-12-04', NULL, 115, 35, 29, 6, '2025-12-04 23:59:59', '2025-12-04 23:59:59');
INSERT INTO `study_statistics` VALUES (24, 1, '2025-12-05', NULL, 95, 28, 23, 5, '2025-12-05 23:59:59', '2025-12-05 23:59:59');
INSERT INTO `study_statistics` VALUES (25, 2, '2025-12-05', NULL, 110, 33, 27, 6, '2025-12-05 23:59:59', '2025-12-05 23:59:59');
INSERT INTO `study_statistics` VALUES (26, 3, '2025-12-05', NULL, 85, 25, 20, 5, '2025-12-05 23:59:59', '2025-12-05 23:59:59');
INSERT INTO `study_statistics` VALUES (27, 4, '2025-12-05', NULL, 75, 22, 18, 4, '2025-12-05 23:59:59', '2025-12-05 23:59:59');
INSERT INTO `study_statistics` VALUES (28, 5, '2025-12-05', NULL, 100, 30, 25, 5, '2025-12-05 23:59:59', '2025-12-05 23:59:59');
INSERT INTO `study_statistics` VALUES (29, 1, '2025-12-06', NULL, 120, 36, 30, 6, '2025-12-06 23:59:59', '2025-12-06 23:59:59');
INSERT INTO `study_statistics` VALUES (30, 2, '2025-12-06', NULL, 95, 29, 24, 5, '2025-12-06 23:59:59', '2025-12-06 23:59:59');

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
INSERT INTO `system_configs` VALUES (13, 'exam_auto_submit', '1', 'boolean', '考试时间到自动提交', 1, '2025-12-16 20:46:04', '2025-12-16 20:46:04');
INSERT INTO `system_configs` VALUES (14, 'exam_reminder_time', '5', 'number', '考试结束前提醒时间（分钟）', 1, '2025-12-16 20:46:04', '2025-12-16 20:46:04');
INSERT INTO `system_configs` VALUES (15, 'wrong_question_review', '1', 'boolean', '允许查看错题解析', 1, '2025-12-16 20:46:04', '2025-12-16 20:46:04');
INSERT INTO `system_configs` VALUES (16, 'favorite_question_limit', '200', 'number', '收藏题目数量限制', 1, '2025-12-16 20:46:04', '2025-12-16 20:46:04');
INSERT INTO `system_configs` VALUES (17, 'discussion_audit', '0', 'boolean', '讨论发布需要审核', 0, '2025-12-16 20:46:04', '2025-12-16 20:46:04');
INSERT INTO `system_configs` VALUES (18, 'allow_anonymous_view', '1', 'boolean', '允许匿名用户浏览', 1, '2025-12-16 20:46:04', '2025-12-16 20:46:04');
INSERT INTO `system_configs` VALUES (19, 'session_timeout', '120', 'number', '会话超时时间（分钟）', 0, '2025-12-16 20:46:04', '2025-12-16 20:46:04');
INSERT INTO `system_configs` VALUES (20, 'maintenance_mode', '0', 'boolean', '网站维护模式', 0, '2025-12-16 20:46:04', '2025-12-16 20:46:04');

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
) ENGINE = InnoDB AUTO_INCREMENT = 101 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of user_answer
-- ----------------------------
INSERT INTO `user_answer` VALUES (1, 1, 1, 'B', 'B', 1, 5, 5, '2025-12-21 09:15:00', '2025-12-21 09:15:00');
INSERT INTO `user_answer` VALUES (2, 1, 2, 'AB', 'AB', 1, 5, 5, '2025-12-21 09:18:00', '2025-12-21 09:18:00');
INSERT INTO `user_answer` VALUES (3, 1, 3, 'A', 'A', 1, 5, 5, '2025-12-21 09:20:00', '2025-12-21 09:20:00');
INSERT INTO `user_answer` VALUES (4, 1, 4, 'D', 'D', 1, 5, 5, '2025-12-21 09:22:00', '2025-12-21 09:22:00');
INSERT INTO `user_answer` VALUES (5, 1, 5, 'A', 'A', 1, 5, 5, '2025-12-21 09:24:00', '2025-12-21 09:24:00');
INSERT INTO `user_answer` VALUES (6, 1, 6, 'ABCD', 'ABCD', 1, 5, 5, '2025-12-21 09:26:00', '2025-12-21 09:26:00');
INSERT INTO `user_answer` VALUES (7, 1, 7, 'B', 'B', 1, 5, 5, '2025-12-21 09:28:00', '2025-12-21 09:28:00');
INSERT INTO `user_answer` VALUES (8, 1, 8, 'C', 'B', 0, 5, 5, '2025-12-21 09:30:00', '2025-12-21 09:30:00');
INSERT INTO `user_answer` VALUES (9, 1, 9, 'A', 'A', 1, 5, 5, '2025-12-21 09:32:00', '2025-12-21 09:32:00');
INSERT INTO `user_answer` VALUES (10, 1, 10, 'ABC', 'ABCD', 0, 5, 5, '2025-12-21 09:34:00', '2025-12-21 09:34:00');
INSERT INTO `user_answer` VALUES (11, 1, 11, 'A', 'A', 1, 5, 5, '2025-12-21 09:36:00', '2025-12-21 09:36:00');
INSERT INTO `user_answer` VALUES (12, 1, 12, 'C', 'D', 0, 5, 5, '2025-12-21 09:38:00', '2025-12-21 09:38:00');
INSERT INTO `user_answer` VALUES (13, 1, 13, 'B', 'B', 0, 5, 5, '2025-12-21 09:40:00', '2025-12-21 09:40:00');
INSERT INTO `user_answer` VALUES (14, 1, 14, 'A', 'A', 0, 5, 5, '2025-12-21 09:42:00', '2025-12-21 09:42:00');
INSERT INTO `user_answer` VALUES (15, 1, 15, 'B', 'B', 1, 5, 5, '2025-12-21 09:44:00', '2025-12-21 09:44:00');
INSERT INTO `user_answer` VALUES (16, 1, 16, 'A', 'A', 1, 5, 5, '2025-12-21 09:46:00', '2025-12-21 09:46:00');
INSERT INTO `user_answer` VALUES (17, 1, 17, 'ABCD', 'ABCD', 1, 5, 5, '2025-12-21 09:48:00', '2025-12-21 09:48:00');
INSERT INTO `user_answer` VALUES (18, 1, 18, 'D', 'D', 0, 5, 5, '2025-12-21 09:50:00', '2025-12-21 09:50:00');
INSERT INTO `user_answer` VALUES (19, 1, 19, 'ABC', 'ABC', 1, 5, 5, '2025-12-21 09:52:00', '2025-12-21 09:52:00');
INSERT INTO `user_answer` VALUES (20, 1, 20, 'B', 'A', 0, 5, 5, '2025-12-21 09:54:00', '2025-12-21 09:54:00');
INSERT INTO `user_answer` VALUES (21, 2, 1, 'B', 'B', 1, 5, 5, '2025-12-21 09:10:00', '2025-12-21 09:10:00');
INSERT INTO `user_answer` VALUES (22, 2, 2, 'AB', 'AB', 1, 5, 5, '2025-12-21 09:12:00', '2025-12-21 09:12:00');
INSERT INTO `user_answer` VALUES (23, 2, 3, 'A', 'A', 1, 5, 5, '2025-12-21 09:14:00', '2025-12-21 09:14:00');
INSERT INTO `user_answer` VALUES (24, 2, 4, 'D', 'D', 1, 5, 5, '2025-12-21 09:16:00', '2025-12-21 09:16:00');
INSERT INTO `user_answer` VALUES (25, 2, 5, 'A', 'A', 1, 5, 5, '2025-12-21 09:18:00', '2025-12-21 09:18:00');
INSERT INTO `user_answer` VALUES (26, 2, 6, 'ABCD', 'ABCD', 1, 5, 5, '2025-12-21 09:20:00', '2025-12-21 09:20:00');
INSERT INTO `user_answer` VALUES (27, 2, 7, 'B', 'B', 1, 5, 5, '2025-12-21 09:22:00', '2025-12-21 09:22:00');
INSERT INTO `user_answer` VALUES (28, 2, 8, 'C', 'C', 1, 5, 5, '2025-12-21 09:24:00', '2025-12-21 09:24:00');
INSERT INTO `user_answer` VALUES (29, 2, 9, 'A', 'A', 1, 5, 5, '2025-12-21 09:26:00', '2025-12-21 09:26:00');
INSERT INTO `user_answer` VALUES (30, 2, 10, 'ABCD', 'ABCD', 1, 5, 5, '2025-12-21 09:28:00', '2025-12-21 09:28:00');
INSERT INTO `user_answer` VALUES (31, 2, 11, 'A', 'A', 1, 5, 5, '2025-12-21 09:30:00', '2025-12-21 09:30:00');
INSERT INTO `user_answer` VALUES (32, 2, 12, 'C', 'C', 1, 5, 5, '2025-12-21 09:32:00', '2025-12-21 09:32:00');
INSERT INTO `user_answer` VALUES (33, 2, 13, 'A', 'A', 1, 5, 5, '2025-12-21 09:34:00', '2025-12-21 09:34:00');
INSERT INTO `user_answer` VALUES (34, 2, 14, 'C', 'C', 1, 5, 5, '2025-12-21 09:36:00', '2025-12-21 09:36:00');
INSERT INTO `user_answer` VALUES (35, 2, 15, 'B', 'B', 1, 5, 5, '2025-12-21 09:38:00', '2025-12-21 09:38:00');
INSERT INTO `user_answer` VALUES (36, 2, 16, 'A', 'A', 1, 5, 5, '2025-12-21 09:40:00', '2025-12-21 09:40:00');
INSERT INTO `user_answer` VALUES (37, 2, 17, 'ABCD', 'ABCD', 1, 5, 5, '2025-12-21 09:42:00', '2025-12-21 09:42:00');
INSERT INTO `user_answer` VALUES (38, 2, 18, 'D', 'D', 1, 5, 5, '2025-12-21 09:44:00', '2025-12-21 09:44:00');
INSERT INTO `user_answer` VALUES (39, 2, 19, 'ABC', 'ABC', 1, 5, 5, '2025-12-21 09:46:00', '2025-12-21 09:46:00');
INSERT INTO `user_answer` VALUES (40, 2, 20, 'A', 'A', 1, 5, 5, '2025-12-21 09:48:00', '2025-12-21 09:48:00');
INSERT INTO `user_answer` VALUES (41, 3, 1, 'B', 'B', 1, 5, 5, '2025-12-21 09:15:00', '2025-12-21 09:15:00');
INSERT INTO `user_answer` VALUES (42, 3, 2, 'AB', 'AB', 1, 5, 5, '2025-12-21 09:17:00', '2025-12-21 09:17:00');
INSERT INTO `user_answer` VALUES (43, 3, 3, 'A', 'A', 1, 5, 5, '2025-12-21 09:19:00', '2025-12-21 09:19:00');
INSERT INTO `user_answer` VALUES (44, 3, 4, 'A', 'D', 0, 5, 5, '2025-12-21 09:21:00', '2025-12-21 09:21:00');
INSERT INTO `user_answer` VALUES (45, 3, 5, 'A', 'A', 1, 5, 5, '2025-12-21 09:23:00', '2025-12-21 09:23:00');
INSERT INTO `user_answer` VALUES (46, 3, 6, 'ABC', 'ABCD', 0, 5, 5, '2025-12-21 09:25:00', '2025-12-21 09:25:00');
INSERT INTO `user_answer` VALUES (47, 3, 7, 'A', 'B', 0, 5, 5, '2025-12-21 09:27:00', '2025-12-21 09:27:00');
INSERT INTO `user_answer` VALUES (48, 3, 8, 'C', 'C', 1, 5, 5, '2025-12-21 09:29:00', '2025-12-21 09:29:00');
INSERT INTO `user_answer` VALUES (49, 3, 9, 'A', 'A', 1, 5, 5, '2025-12-21 09:31:00', '2025-12-21 09:31:00');
INSERT INTO `user_answer` VALUES (50, 3, 10, 'ABC', 'ABCD', 0, 5, 5, '2025-12-21 09:33:00', '2025-12-21 09:33:00');
INSERT INTO `user_answer` VALUES (51, 3, 11, 'A', 'A', 1, 5, 5, '2025-12-21 09:35:00', '2025-12-21 09:35:00');
INSERT INTO `user_answer` VALUES (52, 3, 12, 'C', 'C', 1, 5, 5, '2025-12-21 09:37:00', '2025-12-21 09:37:00');
INSERT INTO `user_answer` VALUES (53, 3, 13, 'B', 'A', 0, 5, 5, '2025-12-21 09:39:00', '2025-12-21 09:39:00');
INSERT INTO `user_answer` VALUES (54, 3, 14, 'C', 'C', 1, 5, 5, '2025-12-21 09:41:00', '2025-12-21 09:41:00');
INSERT INTO `user_answer` VALUES (55, 3, 15, 'B', 'B', 1, 5, 5, '2025-12-21 09:43:00', '2025-12-21 09:43:00');
INSERT INTO `user_answer` VALUES (56, 3, 16, 'A', 'A', 1, 5, 5, '2025-12-21 09:45:00', '2025-12-21 09:45:00');
INSERT INTO `user_answer` VALUES (57, 3, 17, 'ABCD', 'ABCD', 1, 5, 5, '2025-12-21 09:47:00', '2025-12-21 09:47:00');
INSERT INTO `user_answer` VALUES (58, 3, 18, 'A', 'D', 0, 5, 5, '2025-12-21 09:49:00', '2025-12-21 09:49:00');
INSERT INTO `user_answer` VALUES (59, 3, 19, 'ABC', 'ABC', 1, 5, 5, '2025-12-21 09:51:00', '2025-12-21 09:51:00');
INSERT INTO `user_answer` VALUES (60, 3, 20, 'B', 'A', 0, 5, 5, '2025-12-21 09:53:00', '2025-12-21 09:53:00');
INSERT INTO `user_answer` VALUES (61, 4, 1, 'B', 'B', 1, 5, 5, '2025-12-21 09:20:00', '2025-12-21 09:20:00');
INSERT INTO `user_answer` VALUES (62, 4, 2, 'AB', 'AB', 1, 5, 5, '2025-12-21 09:22:00', '2025-12-21 09:22:00');
INSERT INTO `user_answer` VALUES (63, 4, 3, 'A', 'A', 1, 5, 5, '2025-12-21 09:24:00', '2025-12-21 09:24:00');
INSERT INTO `user_answer` VALUES (64, 4, 4, 'D', 'D', 1, 5, 5, '2025-12-21 09:26:00', '2025-12-21 09:26:00');
INSERT INTO `user_answer` VALUES (65, 4, 5, 'A', 'A', 1, 5, 5, '2025-12-21 09:28:00', '2025-12-21 09:28:00');
INSERT INTO `user_answer` VALUES (66, 4, 6, 'ABCD', 'ABCD', 1, 5, 5, '2025-12-21 09:30:00', '2025-12-21 09:30:00');
INSERT INTO `user_answer` VALUES (67, 4, 7, 'B', 'B', 1, 5, 5, '2025-12-21 09:32:00', '2025-12-21 09:32:00');
INSERT INTO `user_answer` VALUES (68, 4, 8, 'C', 'C', 1, 5, 5, '2025-12-21 09:34:00', '2025-12-21 09:34:00');
INSERT INTO `user_answer` VALUES (69, 4, 9, 'A', 'A', 1, 5, 5, '2025-12-21 09:36:00', '2025-12-21 09:36:00');
INSERT INTO `user_answer` VALUES (70, 4, 10, 'ABCD', 'ABCD', 1, 5, 5, '2025-12-21 09:38:00', '2025-12-21 09:38:00');
INSERT INTO `user_answer` VALUES (71, 4, 11, 'A', 'A', 1, 5, 5, '2025-12-21 09:40:00', '2025-12-21 09:40:00');
INSERT INTO `user_answer` VALUES (72, 4, 12, 'C', 'C', 1, 5, 5, '2025-12-21 09:42:00', '2025-12-21 09:42:00');
INSERT INTO `user_answer` VALUES (73, 4, 13, 'A', 'A', 1, 5, 5, '2025-12-21 09:44:00', '2025-12-21 09:44:00');
INSERT INTO `user_answer` VALUES (74, 4, 14, 'A', 'C', 0, 5, 5, '2025-12-21 09:46:00', '2025-12-21 09:46:00');
INSERT INTO `user_answer` VALUES (75, 4, 15, 'B', 'B', 1, 5, 5, '2025-12-21 09:48:00', '2025-12-21 09:48:00');
INSERT INTO `user_answer` VALUES (76, 4, 16, 'A', 'A', 1, 5, 5, '2025-12-21 09:50:00', '2025-12-21 09:50:00');
INSERT INTO `user_answer` VALUES (77, 4, 17, 'ABCD', 'ABCD', 1, 5, 5, '2025-12-21 09:52:00', '2025-12-21 09:52:00');
INSERT INTO `user_answer` VALUES (78, 4, 18, 'D', 'D', 1, 5, 5, '2025-12-21 09:54:00', '2025-12-21 09:54:00');
INSERT INTO `user_answer` VALUES (79, 4, 19, 'ABC', 'ABC', 1, 5, 5, '2025-12-21 09:56:00', '2025-12-21 09:56:00');
INSERT INTO `user_answer` VALUES (80, 4, 20, 'A', 'A', 1, 5, 5, '2025-12-21 09:58:00', '2025-12-21 09:58:00');
INSERT INTO `user_answer` VALUES (81, 5, 1, 'B', 'B', 1, 6, 6, '2025-12-22 14:05:00', '2025-12-22 14:05:00');
INSERT INTO `user_answer` VALUES (82, 5, 2, 'AB', 'AB', 1, 7, 7, '2025-12-22 14:10:00', '2025-12-22 14:10:00');
INSERT INTO `user_answer` VALUES (83, 5, 3, 'A', 'A', 1, 7, 7, '2025-12-22 14:15:00', '2025-12-22 14:15:00');
INSERT INTO `user_answer` VALUES (84, 5, 4, 'D', 'D', 1, 7, 7, '2025-12-22 14:20:00', '2025-12-22 14:20:00');
INSERT INTO `user_answer` VALUES (85, 5, 5, 'A', 'A', 1, 6, 6, '2025-12-22 14:25:00', '2025-12-22 14:25:00');
INSERT INTO `user_answer` VALUES (86, 5, 8, 'C', 'C', 1, 6, 6, '2025-12-22 14:30:00', '2025-12-22 14:30:00');
INSERT INTO `user_answer` VALUES (87, 5, 16, 'A', 'A', 1, 7, 7, '2025-12-22 14:35:00', '2025-12-22 14:35:00');
INSERT INTO `user_answer` VALUES (88, 5, 25, 'A', 'A', 1, 6, 6, '2025-12-22 14:40:00', '2025-12-22 14:40:00');
INSERT INTO `user_answer` VALUES (89, 5, 31, 'ABCD', 'ABCD', 1, 7, 7, '2025-12-22 14:45:00', '2025-12-22 14:45:00');
INSERT INTO `user_answer` VALUES (90, 5, 35, 'A', 'A', 1, 7, 7, '2025-12-22 14:50:00', '2025-12-22 14:50:00');
INSERT INTO `user_answer` VALUES (91, 5, 41, 'A', 'A', 1, 6, 6, '2025-12-22 14:55:00', '2025-12-22 14:55:00');
INSERT INTO `user_answer` VALUES (92, 5, 43, 'ABCD', 'ABCD', 1, 7, 7, '2025-12-22 15:00:00', '2025-12-22 15:00:00');
INSERT INTO `user_answer` VALUES (93, 5, 47, 'ABCD', 'ABCD', 1, 6, 6, '2025-12-22 15:05:00', '2025-12-22 15:05:00');
INSERT INTO `user_answer` VALUES (94, 5, 49, 'A', 'A', 1, 7, 7, '2025-12-22 15:10:00', '2025-12-22 15:10:00');
INSERT INTO `user_answer` VALUES (95, 5, 50, 'ABCD', 'ABCD', 1, 6, 6, '2025-12-22 15:15:00', '2025-12-22 15:15:00');
INSERT INTO `user_answer` VALUES (96, 24, 1, 'B', NULL, NULL, NULL, NULL, '2025-12-22 14:30:00', '2025-12-22 14:30:00');
INSERT INTO `user_answer` VALUES (97, 24, 2, 'AB', NULL, NULL, NULL, NULL, '2025-12-22 14:32:00', '2025-12-22 14:32:00');
INSERT INTO `user_answer` VALUES (98, 24, 3, 'A', NULL, NULL, NULL, NULL, '2025-12-22 14:34:00', '2025-12-22 14:34:00');
INSERT INTO `user_answer` VALUES (99, 25, 6, 'ABC', NULL, NULL, NULL, NULL, '2025-12-23 10:15:00', '2025-12-23 10:15:00');
INSERT INTO `user_answer` VALUES (100, 26, 7, 'B', NULL, NULL, NULL, NULL, '2025-11-25 09:20:00', '2025-11-25 09:20:00');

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
INSERT INTO `user_levels` VALUES (1, 1, '初学者', 0, 99, NULL, '刚开始学习中医药，基础知识薄弱', '2025-12-16 20:46:04');
INSERT INTO `user_levels` VALUES (2, 2, '入门者', 100, 299, NULL, '对中医药有初步了解，掌握基础概念', '2025-12-16 20:46:04');
INSERT INTO `user_levels` VALUES (3, 3, '学徒', 300, 699, NULL, '正在学习中医药知识，有一定基础', '2025-12-16 20:46:04');
INSERT INTO `user_levels` VALUES (4, 4, '熟练者', 700, 1499, NULL, '掌握了较多中医药知识，能独立思考', '2025-12-16 20:46:04');
INSERT INTO `user_levels` VALUES (5, 5, '精通者', 1500, 2999, NULL, '对中医药有深入了解，理论扎实', '2025-12-16 20:46:04');
INSERT INTO `user_levels` VALUES (6, 6, '专家', 3000, 5999, NULL, '中医药领域的专家，经验丰富', '2025-12-16 20:46:04');
INSERT INTO `user_levels` VALUES (7, 7, '大师', 6000, 9999, NULL, '中医药领域的大师，造诣深厚', '2025-12-16 20:46:04');
INSERT INTO `user_levels` VALUES (8, 8, '宗师', 10000, 0, NULL, '中医药领域的宗师，德高望重', '2025-12-16 20:46:04');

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
INSERT INTO `user_login_logs` VALUES (1, 1, '2025-12-21 08:00:00', '2025-12-21 17:30:00', '192.168.1.100', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36', 1, 1);
INSERT INTO `user_login_logs` VALUES (2, 2, '2025-12-21 08:30:00', '2025-12-21 18:00:00', '192.168.1.101', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36', 1, 1);
INSERT INTO `user_login_logs` VALUES (3, 3, '2025-12-21 09:00:00', '2025-12-21 17:45:00', '192.168.1.102', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36', 1, 1);
INSERT INTO `user_login_logs` VALUES (4, 4, '2025-12-21 09:20:00', '2025-12-21 16:30:00', '192.168.1.103', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36', 1, 1);
INSERT INTO `user_login_logs` VALUES (5, 5, '2025-12-21 10:00:00', '2025-12-21 17:00:00', '192.168.1.104', 'Mozilla/5.0 (iPhone; CPU iPhone OS 14_7_1 like Mac OS X) AppleWebKit/605.1.15', 1, 1);
INSERT INTO `user_login_logs` VALUES (6, 1, '2025-12-22 08:15:00', '2025-12-22 17:20:00', '192.168.1.100', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36', 1, 1);
INSERT INTO `user_login_logs` VALUES (7, 2, '2025-12-22 08:45:00', '2025-12-22 17:50:00', '192.168.1.101', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36', 1, 1);
INSERT INTO `user_login_logs` VALUES (8, 3, '2025-12-22 09:15:00', '2025-12-22 18:15:00', '192.168.1.102', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36', 1, 1);
INSERT INTO `user_login_logs` VALUES (9, 4, '2025-12-22 09:35:00', '2025-12-22 17:05:00', '192.168.1.103', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36', 1, 1);
INSERT INTO `user_login_logs` VALUES (10, 5, '2025-12-22 10:15:00', '2025-12-22 16:45:00', '192.168.1.104', 'Mozilla/5.0 (iPhone; CPU iPhone OS 14_7_1 like Mac OS X) AppleWebKit/605.1.15', 1, 1);
INSERT INTO `user_login_logs` VALUES (11, 1, '2025-12-23 08:00:00', '2025-12-23 17:00:00', '192.168.1.100', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36', 1, 1);
INSERT INTO `user_login_logs` VALUES (12, 2, '2025-12-23 08:30:00', '2025-12-23 17:30:00', '192.168.1.101', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36', 1, 1);
INSERT INTO `user_login_logs` VALUES (13, 3, '2025-12-23 09:00:00', '2025-12-23 18:00:00', '192.168.1.102', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36', 1, 1);
INSERT INTO `user_login_logs` VALUES (14, 4, '2025-12-23 09:30:00', '2025-12-23 16:45:00', '192.168.1.103', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36', 1, 1);
INSERT INTO `user_login_logs` VALUES (15, 5, '2025-12-23 10:00:00', '2025-12-23 17:15:00', '192.168.1.104', 'Mozilla/5.0 (iPhone; CPU iPhone OS 14_7_1 like Mac OS X) AppleWebKit/605.1.15', 1, 1);
INSERT INTO `user_login_logs` VALUES (16, 1, '2025-12-24 08:15:00', NULL, '192.168.1.100', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36', 1, 1);
INSERT INTO `user_login_logs` VALUES (17, 2, '2025-12-24 08:45:00', '2025-12-24 17:25:00', '192.168.1.101', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36', 1, 1);
INSERT INTO `user_login_logs` VALUES (18, 3, '2025-12-24 09:15:00', '2025-12-24 18:15:00', '192.168.1.102', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36', 1, 1);
INSERT INTO `user_login_logs` VALUES (19, 4, '2025-12-24 09:45:00', '2025-12-24 16:30:00', '192.168.1.103', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36', 1, 1);
INSERT INTO `user_login_logs` VALUES (20, 5, '2025-12-24 10:15:00', '2025-12-24 17:45:00', '192.168.1.104', 'Mozilla/5.0 (iPhone; CPU iPhone OS 14_7_1 like Mac OS X) AppleWebKit/605.1.15', 1, 1);
INSERT INTO `user_login_logs` VALUES (21, 1, '2025-12-25 08:00:00', '2025-12-25 16:45:00', '192.168.1.100', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36', 1, 1);
INSERT INTO `user_login_logs` VALUES (22, 2, '2025-12-25 08:30:00', '2025-12-25 17:15:00', '192.168.1.101', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36', 1, 1);
INSERT INTO `user_login_logs` VALUES (23, 3, '2025-12-25 09:00:00', '2025-12-25 18:00:00', '192.168.1.102', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36', 1, 1);
INSERT INTO `user_login_logs` VALUES (24, 4, '2025-12-25 09:30:00', '2025-12-25 17:00:00', '192.168.1.103', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36', 1, 1);
INSERT INTO `user_login_logs` VALUES (25, 5, '2025-12-25 10:00:00', '2025-12-25 17:30:00', '192.168.1.104', 'Mozilla/5.0 (iPhone; CPU iPhone OS 14_7_1 like Mac OS X) AppleWebKit/605.1.15', 1, 1);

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
INSERT INTO `user_points` VALUES (1, 1, 1, 5, '每日登录奖励', NULL, '2025-12-01 08:00:00');
INSERT INTO `user_points` VALUES (2, 1, 2, 1, '答题获得积分', 1, '2025-12-01 09:00:00');
INSERT INTO `user_points` VALUES (3, 1, 2, 1, '答题获得积分', 2, '2025-12-01 09:05:00');
INSERT INTO `user_points` VALUES (4, 1, 2, 1, '答题获得积分', 3, '2025-12-01 09:10:00');
INSERT INTO `user_points` VALUES (5, 1, 2, 1, '答题获得积分', 4, '2025-12-01 09:15:00');
INSERT INTO `user_points` VALUES (6, 1, 2, 1, '答题获得积分', 5, '2025-12-01 09:20:00');
INSERT INTO `user_points` VALUES (7, 1, 3, 10, '发布讨论', 1, '2025-12-01 14:00:00');
INSERT INTO `user_points` VALUES (8, 1, 4, 5, '回复讨论', 1, '2025-12-01 14:30:00');
INSERT INTO `user_points` VALUES (9, 1, 4, 5, '回复讨论', 2, '2025-12-01 15:00:00');
INSERT INTO `user_points` VALUES (10, 1, 5, 50, '最佳答案', 1, '2025-12-01 16:00:00');
INSERT INTO `user_points` VALUES (11, 2, 1, 5, '每日登录奖励', NULL, '2025-12-01 08:30:00');
INSERT INTO `user_points` VALUES (12, 2, 2, 1, '答题获得积分', 6, '2025-12-01 09:30:00');
INSERT INTO `user_points` VALUES (13, 2, 2, 1, '答题获得积分', 7, '2025-12-01 09:35:00');
INSERT INTO `user_points` VALUES (14, 2, 2, 1, '答题获得积分', 8, '2025-12-01 09:40:00');
INSERT INTO `user_points` VALUES (15, 2, 3, 10, '发布讨论', 2, '2025-12-01 15:00:00');
INSERT INTO `user_points` VALUES (16, 2, 4, 5, '回复讨论', 3, '2025-12-01 15:30:00');
INSERT INTO `user_points` VALUES (17, 2, 5, 50, '最佳答案', 2, '2025-12-01 17:00:00');
INSERT INTO `user_points` VALUES (18, 3, 1, 5, '每日登录奖励', NULL, '2025-12-01 09:00:00');
INSERT INTO `user_points` VALUES (19, 3, 2, 1, '答题获得积分', 9, '2025-12-01 10:00:00');
INSERT INTO `user_points` VALUES (20, 3, 2, 1, '答题获得积分', 10, '2025-12-01 10:05:00');
INSERT INTO `user_points` VALUES (21, 3, 3, 10, '发布讨论', 3, '2025-12-01 16:00:00');
INSERT INTO `user_points` VALUES (22, 3, 4, 5, '回复讨论', 4, '2025-12-01 16:30:00');
INSERT INTO `user_points` VALUES (23, 3, 4, 5, '回复讨论', 5, '2025-12-01 17:00:00');
INSERT INTO `user_points` VALUES (24, 3, 5, 50, '最佳答案', 3, '2025-12-01 18:00:00');
INSERT INTO `user_points` VALUES (25, 4, 1, 5, '每日登录奖励', NULL, '2025-12-01 09:30:00');
INSERT INTO `user_points` VALUES (26, 4, 2, 1, '答题获得积分', 11, '2025-12-01 10:30:00');
INSERT INTO `user_points` VALUES (27, 4, 2, 1, '答题获得积分', 12, '2025-12-01 10:35:00');
INSERT INTO `user_points` VALUES (28, 4, 3, 10, '发布讨论', 4, '2025-12-01 17:00:00');
INSERT INTO `user_points` VALUES (29, 4, 4, 5, '回复讨论', 6, '2025-12-01 17:30:00');
INSERT INTO `user_points` VALUES (30, 4, 5, 50, '最佳答案', 4, '2025-12-01 19:00:00');
INSERT INTO `user_points` VALUES (31, 5, 1, 5, '每日登录奖励', NULL, '2025-12-01 10:00:00');
INSERT INTO `user_points` VALUES (32, 5, 2, 1, '答题获得积分', 13, '2025-12-01 11:00:00');
INSERT INTO `user_points` VALUES (33, 5, 2, 1, '答题获得积分', 14, '2025-12-01 11:05:00');
INSERT INTO `user_points` VALUES (34, 5, 2, 1, '答题获得积分', 15, '2025-12-01 11:10:00');
INSERT INTO `user_points` VALUES (35, 5, 3, 10, '发布讨论', 5, '2025-12-01 18:00:00');
INSERT INTO `user_points` VALUES (36, 5, 4, 5, '回复讨论', 7, '2025-12-01 18:30:00');
INSERT INTO `user_points` VALUES (37, 5, 5, 50, '最佳答案', 5, '2025-12-01 20:00:00');
INSERT INTO `user_points` VALUES (38, 1, 1, 5, '每日登录奖励', NULL, '2025-12-02 08:00:00');
INSERT INTO `user_points` VALUES (39, 2, 1, 5, '每日登录奖励', NULL, '2025-12-02 08:30:00');
INSERT INTO `user_points` VALUES (40, 3, 1, 5, '每日登录奖励', NULL, '2025-12-02 09:00:00');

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
) ENGINE = InnoDB AUTO_INCREMENT = 31 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '错题本表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of wrong_questions
-- ----------------------------
INSERT INTO `wrong_questions` VALUES (1, 1, 4, '2025-12-21 09:42:00', '2025-12-21 09:42:00', 2, 1, 1, '桂枝的主治证容易记混，需要重点记忆', '2025-12-21 09:42:00', '2025-12-21 09:42:00');
INSERT INTO `wrong_questions` VALUES (2, 1, 13, '2025-12-21 09:40:00', '2025-12-21 09:40:00', 1, 0, 1, '六经辨证是基础辨证方法，需要掌握', '2025-12-21 09:40:00', '2025-12-21 09:40:00');
INSERT INTO `wrong_questions` VALUES (3, 1, 14, '2025-12-21 09:46:00', '2025-12-21 09:46:00', 1, 0, 1, '足太阴脾经的穴位需要重点记忆', '2025-12-21 09:46:00', '2025-12-21 09:46:00');
INSERT INTO `wrong_questions` VALUES (4, 1, 18, '2025-12-21 09:50:00', '2025-12-21 09:50:00', 1, 0, 1, '祛湿剂的适用证需要复习', '2025-12-21 09:50:00', '2025-12-21 09:50:00');
INSERT INTO `wrong_questions` VALUES (5, 1, 20, '2025-12-21 09:54:00', '2025-12-21 09:54:00', 1, 0, 1, '方剂配伍原则比较抽象，需要理解', '2025-12-21 09:54:00', '2025-12-21 09:54:00');
INSERT INTO `wrong_questions` VALUES (6, 2, 14, '2025-12-21 09:36:00', '2025-12-21 09:36:00', 1, 0, 1, '太冲穴的归经记错了', '2025-12-21 09:36:00', '2025-12-21 09:36:00');
INSERT INTO `wrong_questions` VALUES (7, 3, 4, '2025-12-21 09:21:00', '2025-12-21 09:21:00', 2, 1, 1, '桂枝的主治证容易混淆，需要反复练习', '2025-12-21 09:21:00', '2025-12-21 09:21:00');
INSERT INTO `wrong_questions` VALUES (8, 3, 6, '2025-12-21 09:25:00', '2025-12-21 09:25:00', 1, 0, 1, '四君子汤的组成容易漏选甘草', '2025-12-21 09:25:00', '2025-12-21 09:25:00');
INSERT INTO `wrong_questions` VALUES (9, 3, 7, '2025-12-21 09:27:00', '2025-12-21 09:27:00', 1, 0, 1, '天人相应理论理解不够深入', '2025-12-21 09:27:00', '2025-12-21 09:27:00');
INSERT INTO `wrong_questions` VALUES (10, 3, 10, '2025-12-21 09:33:00', '2025-12-21 09:33:00', 1, 0, 1, '银翘散的组成药物较多，容易漏选', '2025-12-21 09:33:00', '2025-12-21 09:33:00');
INSERT INTO `wrong_questions` VALUES (11, 3, 13, '2025-12-21 09:39:00', '2025-12-21 09:39:00', 1, 0, 1, '辨证方法的分类不够清晰', '2025-12-21 09:39:00', '2025-12-21 09:39:00');
INSERT INTO `wrong_questions` VALUES (12, 3, 18, '2025-12-21 09:49:00', '2025-12-21 09:49:00', 1, 0, 1, '祛湿剂的选择标准需要掌握', '2025-12-21 09:49:00', '2025-12-21 09:49:00');
INSERT INTO `wrong_questions` VALUES (13, 3, 20, '2025-12-21 09:53:00', '2025-12-21 09:53:00', 1, 0, 1, '七情的内容记忆不牢固', '2025-12-21 09:53:00', '2025-12-21 09:53:00');
INSERT INTO `wrong_questions` VALUES (14, 4, 14, '2025-12-21 09:46:00', '2025-12-21 09:46:00', 1, 0, 1, '足厥阴肝经的穴位需要复习', '2025-12-21 09:46:00', '2025-12-21 09:46:00');
INSERT INTO `wrong_questions` VALUES (15, 5, 1, '2025-12-22 14:05:00', '2025-12-22 14:05:00', 1, 0, 2, '麻黄的功效已经掌握', '2025-12-22 14:05:00', '2025-12-22 14:05:00');
INSERT INTO `wrong_questions` VALUES (16, 1, 6, '2025-11-15 10:00:00', '2025-12-21 09:25:00', 3, 2, 1, '四君子汤的组成药物容易混淆', '2025-11-15 10:00:00', '2025-12-21 09:25:00');
INSERT INTO `wrong_questions` VALUES (17, 2, 10, '2025-11-16 14:00:00', '2025-12-21 09:28:00', 2, 1, 1, '银翘散的组成需要重点记忆', '2025-11-16 14:00:00', '2025-12-21 09:28:00');
INSERT INTO `wrong_questions` VALUES (18, 3, 12, '2025-11-17 09:00:00', '2025-12-21 09:37:00', 1, 0, 2, '六味地黄丸的主治已经掌握', '2025-11-17 09:00:00', '2025-12-21 09:37:00');
INSERT INTO `wrong_questions` VALUES (19, 4, 16, '2025-11-18 16:00:00', '2025-12-21 09:50:00', 2, 1, 1, '当归的功效已经理解', '2025-11-18 16:00:00', '2025-12-21 09:50:00');
INSERT INTO `wrong_questions` VALUES (20, 5, 25, '2025-11-19 11:00:00', '2025-12-22 14:40:00', 1, 0, 2, '安神药的分类已经掌握', '2025-11-19 11:00:00', '2025-12-22 14:40:00');
INSERT INTO `wrong_questions` VALUES (21, 1, 30, '2025-11-20 10:00:00', '2025-11-20 10:00:00', 1, 0, 1, '肾主骨生髓的理论需要深入理解', '2025-11-20 10:00:00', '2025-11-20 10:00:00');
INSERT INTO `wrong_questions` VALUES (22, 2, 31, '2025-11-21 14:00:00', '2025-11-21 14:00:00', 2, 1, 1, '清热解毒药的种类已经掌握', '2025-11-21 14:00:00', '2025-11-21 14:00:00');
INSERT INTO `wrong_questions` VALUES (23, 3, 32, '2025-11-22 09:00:00', '2025-11-22 09:00:00', 1, 0, 1, '气血关系的理解需要加强', '2025-11-22 09:00:00', '2025-11-22 09:00:00');
INSERT INTO `wrong_questions` VALUES (24, 4, 33, '2025-11-23 16:00:00', '2025-11-23 16:00:00', 1, 0, 1, '督脉的穴位定位需要练习', '2025-11-23 16:00:00', '2025-11-23 16:00:00');
INSERT INTO `wrong_questions` VALUES (25, 5, 35, '2025-11-24 11:00:00', '2025-11-24 11:00:00', 1, 0, 1, '利尿通淋药的功效需要记忆', '2025-11-24 11:00:00', '2025-11-24 11:00:00');
INSERT INTO `wrong_questions` VALUES (26, 1, 40, '2025-11-25 10:00:00', '2025-11-25 10:00:00', 2, 1, 2, '心主血脉的理论已经理解', '2025-11-25 10:00:00', '2025-11-25 10:00:00');
INSERT INTO `wrong_questions` VALUES (27, 2, 41, '2025-11-26 14:00:00', '2025-11-26 14:00:00', 1, 0, 1, '平肝熄风药的应用需要学习', '2025-11-26 14:00:00', '2025-11-26 14:00:00');
INSERT INTO `wrong_questions` VALUES (28, 3, 43, '2025-11-27 09:00:00', '2025-11-27 09:00:00', 2, 1, 2, '补气药的分类已经掌握', '2025-11-27 09:00:00', '2025-11-27 09:00:00');
INSERT INTO `wrong_questions` VALUES (29, 4, 45, '2025-11-28 16:00:00', '2025-11-28 16:00:00', 1, 0, 1, '活血化瘀剂的选择需要练习', '2025-11-28 16:00:00', '2025-11-28 16:00:00');
INSERT INTO `wrong_questions` VALUES (30, 5, 50, '2025-11-29 11:00:00', '2025-11-29 11:00:00', 1, 0, 1, '方剂配伍原则需要深入学习', '2025-11-29 11:00:00', '2025-11-29 11:00:00');

SET FOREIGN_KEY_CHECKS = 1;
