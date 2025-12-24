package com.course.c202301020241.service.impl;

import com.course.c202301020241.model.ExamRecord;
import com.course.c202301020241.model.OperationLog;
import com.course.c202301020241.model.Question;
import com.course.c202301020241.model.User;
import com.course.c202301020241.service.*;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.ZoneId;
import java.time.format.DateTimeFormatter;
import java.util.*;
import java.util.stream.Collectors;

/**
 * 仪表板服务实现类
 */
@Service
public class DashboardServiceImpl implements DashboardService {

    @Autowired
    private UserService userService;

    @Autowired
    private QuestionService questionService;

    @Autowired
    private ExamRecordService examRecordService;

    @Autowired
    private ExamArrangementService examArrangementService;

    @Autowired
    private OperationLogService operationLogService;

    /**
     * 获取系统统计数据
     */
    @Override
    public Map<String, Object> getSystemStatistics() {
        Map<String, Object> result = new HashMap<>();

        // 获取所有用户
        List<User> allUsers = userService.findAllUserWithInfo();
        int userCount = allUsers != null ? allUsers.size() : 0;

        // 获取所有题目
        List<Question> allQuestions = questionService.findAllQuestions();
        int questionCount = allQuestions != null ? allQuestions.size() : 0;

        // 获取所有考试记录（作为考试场次）
        List<ExamRecord> allExamRecords = examRecordService.findAllExamRecords();
        int examCount = allExamRecords != null ? allExamRecords.size() : 0;

        // 从操作日志表获取今日活跃用户数
        int activeUsers = operationLogService.countTodayActiveUsers();

        result.put("userCount", userCount);
        result.put("questionCount", questionCount);
        result.put("examCount", examCount);
        result.put("activeUsers", activeUsers);

        return result;
    }

    /**
     * 获取用户增长趋势数据（最近6个月）
     */
    @Override
    public Map<String, Object> getUserGrowthTrend() {
        Map<String, Object> result = new HashMap<>();

        List<User> allUsers = userService.findAllUserWithInfo();
        List<String> months = new ArrayList<>();
        List<Integer> userCounts = new ArrayList<>();

        // 获取最近6个月的数据
        LocalDate now = LocalDate.now();
        DateTimeFormatter formatter = DateTimeFormatter.ofPattern("yyyy-MM");

        for (int i = 5; i >= 0; i--) {
            LocalDate monthDate = now.minusMonths(i);
            String monthStr = monthDate.format(formatter);
            months.add(monthStr);

            // 计算该月份及之前的用户总数
            LocalDate monthEnd = monthDate.plusMonths(1).minusDays(1);
            Date monthEndDate = Date.from(monthEnd.atTime(23, 59, 59).atZone(ZoneId.systemDefault()).toInstant());

            final Date endDate = monthEndDate;
            long count = 0;
            if (allUsers != null) {
                count = allUsers.stream()
                        .filter(u -> u.getCreateTime() != null && !u.getCreateTime().after(endDate))
                        .count();
            }
            userCounts.add((int) count);
        }

        result.put("months", months);
        result.put("userCounts", userCounts);

        return result;
    }

    /**
     * 获取题目学科分布数据
     */
    @Override
    public Map<String, Object> getSubjectDistribution() {
        Map<String, Object> result = new HashMap<>();

        List<Question> allQuestions = questionService.findAllQuestions();

        // 按学科分组统计
        Map<String, Long> subjectCountMap = new HashMap<>();
        if (allQuestions != null) {
            subjectCountMap = allQuestions.stream()
                    .filter(q -> q.getSubject() != null && !q.getSubject().isEmpty())
                    .collect(Collectors.groupingBy(Question::getSubject, Collectors.counting()));
        }

        // 转换为前端需要的格式
        List<String> subjects = new ArrayList<>();
        List<Integer> counts = new ArrayList<>();

        // 按题目数量降序排序
        subjectCountMap.entrySet().stream()
                .sorted(Map.Entry.<String, Long>comparingByValue().reversed())
                .forEach(entry -> {
                    subjects.add(entry.getKey());
                    counts.add(entry.getValue().intValue());
                });

        result.put("subjects", subjects);
        result.put("counts", counts);

        return result;
    }

    /**
     * 获取考试场次趋势数据（最近7天）
     */
    @Override
    public Map<String, Object> getExamTrend() {
        Map<String, Object> result = new HashMap<>();

        List<ExamRecord> allExamRecords = examRecordService.findAllExamRecords();
        List<String> dates = new ArrayList<>();
        List<Integer> examCounts = new ArrayList<>();

        // 获取最近7天的数据
        LocalDate now = LocalDate.now();
        DateTimeFormatter formatter = DateTimeFormatter.ofPattern("MM-dd");

        for (int i = 6; i >= 0; i--) {
            LocalDate date = now.minusDays(i);
            String dateStr = date.format(formatter);
            dates.add(dateStr);

            // 计算当天的考试场次
            LocalDateTime dayStart = date.atStartOfDay();
            LocalDateTime dayEnd = date.atTime(23, 59, 59);

            Date startDate = Date.from(dayStart.atZone(ZoneId.systemDefault()).toInstant());
            Date endDate = Date.from(dayEnd.atZone(ZoneId.systemDefault()).toInstant());

            final Date start = startDate;
            final Date end = endDate;
            long count = 0;
            if (allExamRecords != null) {
                count = allExamRecords.stream()
                        .filter(r -> r.getEndTime() != null &&
                                !r.getEndTime().before(start) &&
                                !r.getEndTime().after(end))
                        .count();
            }
            examCounts.add((int) count);
        }

        result.put("dates", dates);
        result.put("examCounts", examCounts);

        return result;
    }

    /**
     * 获取最新动态数据
     */
    @Override
    public Map<String, Object> getRecentActivities() {
        Map<String, Object> result = new HashMap<>();

        // 从操作日志表获取最近5条记录
        List<OperationLog> logs = operationLogService.findRecentLogs(5);

        // 转换为前端需要的格式
        List<Map<String, Object>> activities = new ArrayList<>();
        if (logs != null) {
            for (OperationLog log : logs) {
                Map<String, Object> activity = new HashMap<>();
                activity.put("time", log.getCreateTime());
                activity.put("user", log.getUsername() != null ? log.getUsername() : "用户" + log.getUserId());
                activity.put("action", getOperationDisplayName(log.getOperation()));
                activity.put("target", log.getTargetName() != null ? log.getTargetName() : log.getModule());
                activity.put("description", log.getDescription() != null ? log.getDescription() : "");
                activity.put("ip", log.getIp() != null ? log.getIp() : "-");
                activities.add(activity);
            }
        }

        result.put("activities", activities);

        return result;
    }

    /**
     * 获取操作类型的显示名称
     */
    private String getOperationDisplayName(String operation) {
        if (operation == null) {
            return "操作";
        }
        switch (operation) {
            case "LOGIN": return "登录";
            case "REGISTER": return "注册";
            case "ADD": return "添加";
            case "UPDATE": return "修改";
            case "DELETE": return "删除";
            case "EXPORT": return "导出";
            case "IMPORT": return "导入";
            case "EXAM": return "完成考试";
            case "SUBMIT": return "提交";
            default: return operation;
        }
    }
}
