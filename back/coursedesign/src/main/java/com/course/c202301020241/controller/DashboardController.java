package com.course.c202301020241.controller;

import com.course.c202301020241.service.DashboardService;
import com.course.c202301020241.utils.Result;
import jakarta.servlet.http.HttpServletRequest;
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
     * 从请求中提取JWT token
     */
    private String extractToken(HttpServletRequest request) {
        if (request == null) {
            return null;
        }
        String authHeader = request.getHeader("Authorization");
        if (authHeader != null && authHeader.startsWith("Bearer ")) {
            return authHeader.substring(7);
        }
        return null;
    }

    /**
     * 获取用户个人统计数据
     * 包含：考试次数、练习次数、错题数量、收藏数量
     */
    @RequestMapping("/getUserStatistics")
    public Result getUserStatistics(Integer userId) {
        try {
            if (userId == null) {
                return Result.error("用户ID不能为空");
            }
            Map<String, Object> statistics = dashboardService.getUserStatistics(userId);
            return Result.ok("获取用户统计成功").put("data", statistics);
        } catch (Exception e) {
            e.printStackTrace();
            return Result.error("获取用户统计失败：" + e.getMessage());
        }
    }

    /**
     * 获取用户成绩统计（用于成绩统计图）
     * 包含：考试名称、分数、考试类型
     */
    @RequestMapping("/getUserScoreStatistics")
    public Result getUserScoreStatistics(Integer userId) {
        try {
            if (userId == null) {
                return Result.error("用户ID不能为空");
            }
            Map<String, Object> statistics = dashboardService.getUserScoreStatistics(userId);
            return Result.ok("获取用户成绩统计成功").put("data", statistics);
        } catch (Exception e) {
            e.printStackTrace();
            return Result.error("获取用户成绩统计失败：" + e.getMessage());
        }
    }

    /**
     * 获取用户学习时长统计
     */
    @RequestMapping("/getUserStudyTime")
    public Result getUserStudyTime(Integer userId) {
        try {
            if (userId == null) {
                return Result.error("用户ID不能为空");
            }
            Map<String, Object> studyTime = dashboardService.getUserStudyTime(userId);
            return Result.ok("获取学习时长统计成功").put("data", studyTime);
        } catch (Exception e) {
            e.printStackTrace();
            return Result.error("获取学习时长统计失败：" + e.getMessage());
        }
    }

    /**
     * 获取用户错题统计（按学科）
     */
    @RequestMapping("/getUserWrongQuestions")
    public Result getUserWrongQuestions(Integer userId) {
        try {
            if (userId == null) {
                return Result.error("用户ID不能为空");
            }
            Map<String, Object> wrongQuestions = dashboardService.getUserWrongQuestions(userId);
            return Result.ok("获取用户错题统计成功").put("data", wrongQuestions);
        } catch (Exception e) {
            e.printStackTrace();
            return Result.error("获取用户错题统计失败：" + e.getMessage());
        }
    }

    /**
     * 获取用户最近考试记录
     */
    @RequestMapping("/getUserRecentExams")
    public Result getUserRecentExams(Integer userId) {
        try {
            if (userId == null) {
                return Result.error("用户ID不能为空");
            }
            Map<String, Object> recentExams = dashboardService.getUserRecentExams(userId);
            return Result.ok("获取用户最近考试成功").put("data", recentExams);
        } catch (Exception e) {
            e.printStackTrace();
            return Result.error("获取用户最近考试失败：" + e.getMessage());
        }
    }

    /**
     * 获取用户已做题目的数量统计
     * 包含：已做题目总数、答对题目数、答错题目数、正确率
     */
    @RequestMapping("/getUserQuestionsAnswered")
    public Result getUserQuestionsAnswered(Integer userId) {
        try {
            if (userId == null) {
                return Result.error("用户ID不能为空");
            }
            Map<String, Object> questionsAnswered = dashboardService.getUserQuestionsAnswered(userId);
            return Result.ok("获取用户做题统计成功").put("data", questionsAnswered);
        } catch (Exception e) {
            e.printStackTrace();
            return Result.error("获取用户做题统计失败：" + e.getMessage());
        }
    }

    /**
     * 获取用户每日活跃数据（用于热力图）
     * 包含：最近90天每天的考试次数、做题数量、学习时长
     */
    @RequestMapping("/getUserDailyActivity")
    public Result getUserDailyActivity(Integer userId) {
        try {
            if (userId == null) {
                return Result.error("用户ID不能为空");
            }
            Map<String, Object> dailyActivity = dashboardService.getUserDailyActivity(userId);
            return Result.ok("获取用户每日活跃数据成功").put("data", dailyActivity);
        } catch (Exception e) {
            e.printStackTrace();
            return Result.error("获取用户每日活跃数据失败：" + e.getMessage());
        }
    }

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
     * 获取成绩分布数据
     */
    @RequestMapping("/getScoreDistribution")
    public Result getScoreDistribution() {
        try {
            Map<String, Object> distribution = dashboardService.getScoreDistribution();
            return Result.ok("获取成绩分布成功").put("data", distribution);
        } catch (Exception e) {
            e.printStackTrace();
            return Result.error("获取成绩分布失败：" + e.getMessage());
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
            result.put("scoreDistribution", dashboardService.getScoreDistribution());

            return Result.ok("获取仪表板数据成功").put("data", result);
        } catch (Exception e) {
            e.printStackTrace();
            return Result.error("获取仪表板数据失败：" + e.getMessage());
        }
    }

    /**
     * 获取用户题型正确率统计
     */
    @RequestMapping("/getUserQuestionTypeAccuracy")
    public Result getUserQuestionTypeAccuracy(Integer userId) {
        try {
            if (userId == null) {
                return Result.error("用户ID不能为空");
            }
            Map<String, Object> accuracy = dashboardService.getUserQuestionTypeAccuracy(userId);
            return Result.ok("获取题型正确率成功").put("data", accuracy);
        } catch (Exception e) {
            e.printStackTrace();
            return Result.error("获取题型正确率失败：" + e.getMessage());
        }
    }

    /**
     * 修复用户答题数据（临时接口，用于修复旧数据）
     */
    @RequestMapping("/fixUserAnswers")
    public Result fixUserAnswers(Integer userId) {
        try {
            if (userId == null) {
                return Result.error("用户ID不能为空");
            }
            int fixedCount = dashboardService.fixUserAnswerData(userId);
            return Result.ok("修复成功，共修复" + fixedCount + "条记录").put("fixedCount", fixedCount);
        } catch (Exception e) {
            e.printStackTrace();
            return Result.error("修复失败：" + e.getMessage());
        }
    }
}
