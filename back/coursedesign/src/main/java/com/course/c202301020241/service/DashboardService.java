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
}
