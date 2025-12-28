package com.course.c202301020241.service;

import java.util.Map;

/**
 * 仪表板服务接口
 */
public interface DashboardService {

    /**
     * 获取系统统计数据
     * @return 包含用户总数、题目总数、考试场次、今日活跃用户等数据的Map
     */
    Map<String, Object> getSystemStatistics();

    /**
     * 获取用户增长趋势数据
     * @return 包含月份和用户数量的列表
     */
    Map<String, Object> getUserGrowthTrend();

    /**
     * 获取题目学科分布数据
     * @return 包含各学科题目数量的Map
     */
    Map<String, Object> getSubjectDistribution();

    /**
     * 获取考试场次趋势数据
     * @return 包含日期和考试场次的Map
     */
    Map<String, Object> getExamTrend();

    /**
     * 获取最新动态数据
     * @return 最近操作记录列表
     */
    Map<String, Object> getRecentActivities();

    /**
     * 获取成绩分布数据
     * @return 每个考试名称的成绩分布数据
     */
    Map<String, Object> getScoreDistribution();

    /**
     * 获取用户个人统计数据
     * @param userId 用户ID
     * @return 包含考试次数、练习次数、错题数量、收藏数量的Map
     */
    Map<String, Object> getUserStatistics(Integer userId);

    /**
     * 获取用户成绩统计（用于成绩统计图）
     * @param userId 用户ID
     * @return 包含考试名称、分数、考试类型的Map
     */
    Map<String, Object> getUserScoreStatistics(Integer userId);

    /**
     * 获取用户学习时长统计
     * @param userId 用户ID
     * @return 包含每日学习时长的Map
     */
    Map<String, Object> getUserStudyTime(Integer userId);

    /**
     * 获取用户错题统计（按学科）
     * @param userId 用户ID
     * @return 包含各学科错题数量的Map
     */
    Map<String, Object> getUserWrongQuestions(Integer userId);

    /**
     * 获取用户最近考试记录
     * @param userId 用户ID
     * @return 包含最近考试记录的Map
     */
    Map<String, Object> getUserRecentExams(Integer userId);

    /**
     * 获取用户已做题目的数量统计
     * @param userId 用户ID
     * @return 包含已做题目总数等数据的Map
     */
    Map<String, Object> getUserQuestionsAnswered(Integer userId);

    /**
     * 获取用户每日活跃数据（用于热力图）
     * @param userId 用户ID
     * @return 包含日期和活跃度数据的Map
     */
    Map<String, Object> getUserDailyActivity(Integer userId);

    /**
     * 获取用户题型正确率统计
     * @param userId 用户ID
     * @return 包含各题型正确率的Map
     */
    Map<String, Object> getUserQuestionTypeAccuracy(Integer userId);

    /**
     * 修复用户答题数据（临时接口，用于修复旧数据）
     * @param userId 用户ID
     * @return 修复的记录数
     */
    int fixUserAnswerData(Integer userId);
}
