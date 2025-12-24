package com.course.c202301020241.controller;

import com.course.c202301020241.service.DashboardService;
import com.course.c202301020241.utils.Result;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.CrossOrigin;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.Map;

/**
 * 仪表板控制器
 */
@CrossOrigin
@RestController
@RequestMapping("/dashboard")
public class DashboardController {

    @Autowired
    private DashboardService dashboardService;

    /**
     * 获取系统统计数据
     * 包含：用户总数、题目总数、考试场次、今日活跃用户
     */
    @RequestMapping("/getSystemStatistics")
    public Result getSystemStatistics() {
        try {
            Map<String, Object> statistics = dashboardService.getSystemStatistics();
            return Result.ok("获取系统统计成功").put("data", statistics);
        } catch (Exception e) {
            e.printStackTrace();
            return Result.error("获取系统统计失败：" + e.getMessage());
        }
    }

    /**
     * 获取用户增长趋势数据
     * 返回最近6个月的用户增长情况
     */
    @RequestMapping("/getUserGrowthTrend")
    public Result getUserGrowthTrend() {
        try {
            Map<String, Object> trend = dashboardService.getUserGrowthTrend();
            return Result.ok("获取用户增长趋势成功").put("data", trend);
        } catch (Exception e) {
            e.printStackTrace();
            return Result.error("获取用户增长趋势失败：" + e.getMessage());
        }
    }

    /**
     * 获取题目学科分布数据
     */
    @RequestMapping("/getSubjectDistribution")
    public Result getSubjectDistribution() {
        try {
            Map<String, Object> distribution = dashboardService.getSubjectDistribution();
            return Result.ok("获取学科分布成功").put("data", distribution);
        } catch (Exception e) {
            e.printStackTrace();
            return Result.error("获取学科分布失败：" + e.getMessage());
        }
    }

    /**
     * 获取考试场次趋势数据
     * 返回最近7天的考试场次情况
     */
    @RequestMapping("/getExamTrend")
    public Result getExamTrend() {
        try {
            Map<String, Object> trend = dashboardService.getExamTrend();
            return Result.ok("获取考试趋势成功").put("data", trend);
        } catch (Exception e) {
            e.printStackTrace();
            return Result.error("获取考试趋势失败：" + e.getMessage());
        }
    }

    /**
     * 获取最新动态数据
     */
    @RequestMapping("/getRecentActivities")
    public Result getRecentActivities() {
        try {
            Map<String, Object> activities = dashboardService.getRecentActivities();
            return Result.ok("获取最新动态成功").put("data", activities);
        } catch (Exception e) {
            e.printStackTrace();
            return Result.error("获取最新动态失败：" + e.getMessage());
        }
    }

    /**
     * 获取仪表板所有数据（一次性获取）
     */
    @RequestMapping("/getAllData")
    public Result getAllData() {
        try {
            Map<String, Object> result = new java.util.HashMap<>();

            // 获取各项统计数据
            result.put("statistics", dashboardService.getSystemStatistics());
            result.put("userGrowth", dashboardService.getUserGrowthTrend());
            result.put("subjectDistribution", dashboardService.getSubjectDistribution());
            result.put("examTrend", dashboardService.getExamTrend());
            result.put("recentActivities", dashboardService.getRecentActivities());

            return Result.ok("获取仪表板数据成功").put("data", result);
        } catch (Exception e) {
            e.printStackTrace();
            return Result.error("获取仪表板数据失败：" + e.getMessage());
        }
    }
}
