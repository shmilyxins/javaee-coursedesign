package com.course.c202301020241.service.impl;

import com.course.c202301020241.model.ExamRecord;
import com.course.c202301020241.model.OperationLog;
import com.course.c202301020241.model.PaperQuestion;
import com.course.c202301020241.model.Question;
import com.course.c202301020241.model.User;
import com.course.c202301020241.model.UserAnswer;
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

    @Autowired
    private WrongQuestionService wrongQuestionService;

    @Autowired
    private FavoriteQuestionService favoriteQuestionService;

    @Autowired
    private com.course.c202301020241.service.UserAnswerService userAnswerService;

    @Autowired
    private PaperQuestionService paperQuestionService;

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

        // 获取所有考试记录，但只统计正式考试（exam_type = 1）的数量
        List<ExamRecord> allExamRecords = examRecordService.findAllExamRecords();
        int examCount = 0;
        if (allExamRecords != null) {
            examCount = (int) allExamRecords.stream()
                    .filter(r -> r.getExamType() != null && r.getExamType() == 1)
                    .count();
        }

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
                activity.put("action", log.getOperation() != null ? log.getOperation() : "-");
                activity.put("module", log.getModule() != null ? log.getModule() : "未知");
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

    /**
     * 获取成绩分布数据（按考试安排名称分组）
     */
    @Override
    public Map<String, Object> getScoreDistribution() {
        Map<String, Object> result = new HashMap<>();

        List<String> examNames = new ArrayList<>();
        List<Integer> failCount = new ArrayList<>();    // 不及格 (<60)
        List<Integer> passCount = new ArrayList<>();    // 及格 (60-70)
        List<Integer> mediumCount = new ArrayList<>();  // 中等 (70-80)
        List<Integer> goodCount = new ArrayList<>();    // 良好 (80-90)
        List<Integer> excellentCount = new ArrayList<>(); // 优秀 (90-100)

        // 获取所有已完成的考试记录
        List<ExamRecord> allExamRecords = examRecordService.findAllExamRecords();

        if (allExamRecords != null) {
            // 筛选已完成的考试记录（status=1）且有成绩的记录
            List<ExamRecord> completedRecords = allExamRecords.stream()
                    .filter(r -> r.getStatus() != null && r.getStatus() == 1)
                    .filter(r -> r.getUserScore() != null || r.getScore() != null)
                    .collect(Collectors.toList());

            // 按考试安排ID分组，然后获取考试安排名称
            Map<Integer, List<ExamRecord>> groupedByExamId = completedRecords.stream()
                    .filter(r -> r.getExamArrangementId() != null)
                    .collect(Collectors.groupingBy(
                            ExamRecord::getExamArrangementId,
                            LinkedHashMap::new,
                            Collectors.toList()
                    ));

            // 获取所有考试安排信息并建立ID到名称的映射
            Map<Integer, String> examArrangementNames = new HashMap<>();
            for (Integer examId : groupedByExamId.keySet()) {
                try {
                    var examArrangement = examArrangementService.findExamArrangementById(examId);
                    if (examArrangement != null && examArrangement.getName() != null) {
                        examArrangementNames.put(examId, examArrangement.getName());
                    } else {
                        examArrangementNames.put(examId, "未知考试");
                    }
                } catch (Exception e) {
                    examArrangementNames.put(examId, "未知考试");
                }
            }

            // 统计每个考试的成绩分布
            for (Map.Entry<Integer, List<ExamRecord>> entry : groupedByExamId.entrySet()) {
                Integer examId = entry.getKey();
                List<ExamRecord> records = entry.getValue();
                String examName = examArrangementNames.getOrDefault(examId, "未知考试");

                examNames.add(examName);

                int fail = 0, pass = 0, medium = 0, good = 0, excellent = 0;

                for (ExamRecord record : records) {
                    Integer score = record.getUserScore() != null ? record.getUserScore() : record.getScore();
                    if (score != null) {
                        if (score < 60) {
                            fail++;
                        } else if (score < 70) {
                            pass++;
                        } else if (score < 80) {
                            medium++;
                        } else if (score < 90) {
                            good++;
                        } else {
                            excellent++;
                        }
                    }
                }

                failCount.add(fail);
                passCount.add(pass);
                mediumCount.add(medium);
                goodCount.add(good);
                excellentCount.add(excellent);
            }
        }

        result.put("examNames", examNames);
        result.put("failCount", failCount);
        result.put("passCount", passCount);
        result.put("mediumCount", mediumCount);
        result.put("goodCount", goodCount);
        result.put("excellentCount", excellentCount);

        return result;
    }

    /**
     * 获取用户个人统计数据
     */
    @Override
    public Map<String, Object> getUserStatistics(Integer userId) {
        Map<String, Object> result = new HashMap<>();

        // 获取考试次数（已完成的考试）
        List<ExamRecord> userExamRecords = examRecordService.findExamRecordsByUserId(userId);
        int examCount = 0;
        int practiceCount = 0;
        if (userExamRecords != null) {
            examCount = (int) userExamRecords.stream()
                    .filter(r -> r.getStatus() != null && r.getStatus() == 1)
                    .filter(r -> r.getExamType() == null || r.getExamType() == 1)
                    .count();
            practiceCount = (int) userExamRecords.stream()
                    .filter(r -> r.getStatus() != null && r.getStatus() == 1)
                    .filter(r -> r.getExamType() != null && r.getExamType() == 2)
                    .count();
        }

        // 获取错题数量
        int wrongQuestionCount = 0;
        try {
            var wrongQuestions = wrongQuestionService.findWrongQuestionsByUserId(userId);
            wrongQuestionCount = wrongQuestions != null ? wrongQuestions.size() : 0;
        } catch (Exception e) {
            // 错题服务可能不可用
        }

        // 获取收藏数量
        int favoriteCount = 0;
        try {
            var favoriteQuestions = favoriteQuestionService.findFavoriteQuestionsByUserId(userId);
            favoriteCount = favoriteQuestions != null ? favoriteQuestions.size() : 0;
        } catch (Exception e) {
            // 收藏服务可能不可用
        }

        result.put("examCount", examCount);
        result.put("practiceCount", practiceCount);
        result.put("wrongQuestionCount", wrongQuestionCount);
        result.put("favoriteCount", favoriteCount);

        return result;
    }

    /**
     * 获取用户成绩统计（用于成绩统计图）
     */
    @Override
    public Map<String, Object> getUserScoreStatistics(Integer userId) {
        Map<String, Object> result = new HashMap<>();

        List<ExamRecord> userExamRecords = examRecordService.findExamRecordsByUserId(userId);

        List<String> examNames = new ArrayList<>();
        List<Integer> scores = new ArrayList<>();
        List<Integer> examTypes = new ArrayList<>();

        if (userExamRecords != null) {
            // 只获取已完成的考试，按时间排序，取最近10次
            List<ExamRecord> completedRecords = userExamRecords.stream()
                    .filter(r -> r.getStatus() != null && r.getStatus() == 1)
                    .sorted((r1, r2) -> {
                        Date time1 = r1.getEndTime() != null ? r1.getEndTime() : r1.getCreateTime();
                        Date time2 = r2.getEndTime() != null ? r2.getEndTime() : r2.getCreateTime();
                        return time2.compareTo(time1);
                    })
                    .limit(10)  // 改为最近10次
                    .collect(Collectors.toList());

            for (ExamRecord record : completedRecords) {
                String examName = "";
                Integer examType = record.getExamType() != null ? record.getExamType() : 1;

                // 根据考试类型获取不同的名称
                if (examType == 1) {
                    // 正式考试：获取考试安排的名称
                    if (record.getExamArrangementId() != null) {
                        try {
                            var examArrangement = examArrangementService.findExamArrangementById(record.getExamArrangementId());
                            if (examArrangement != null && examArrangement.getName() != null) {
                                examName = examArrangement.getName();
                            } else {
                                examName = "正式考试";
                            }
                        } catch (Exception e) {
                            examName = "正式考试";
                        }
                    } else {
                        examName = "正式考试";
                    }
                } else {
                    // 模拟考试：使用试卷名称
                    examName = record.getPaperName();
                    if (examName == null || examName.isEmpty()) {
                        examName = "模拟考试";
                    }
                }

                Integer score = record.getUserScore() != null ? record.getUserScore() : record.getScore();

                examNames.add(examName);
                scores.add(score != null ? score : 0);
                examTypes.add(examType);
            }
        }

        result.put("examNames", examNames);
        result.put("scores", scores);
        result.put("examTypes", examTypes);

        return result;
    }

    /**
     * 获取用户学习时长统计
     */
    @Override
    public Map<String, Object> getUserStudyTime(Integer userId) {
        Map<String, Object> result = new HashMap<>();

        List<String> dates = new ArrayList<>();
        List<Double> studyHours = new ArrayList<>();

        // 定义星期几的显示名称（按从今天往前推7天的顺序）
        String[] weekDayNames = {"周一", "周二", "周三", "周四", "周五", "周六", "周日"};

        // 获取最近7天的数据
        LocalDate now = LocalDate.now();
        // 获取今天是星期几（1=周一，7=周日）
        int todayDayOfWeek = now.getDayOfWeek().getValue();

        System.out.println("===== 开始计算用户学习时长 =====");
        System.out.println("用户ID: " + userId);

        for (int i = 6; i >= 0; i--) {
            LocalDate date = now.minusDays(i);
            // 计算该日期是星期几
            int dayOfWeek = date.getDayOfWeek().getValue();
            // 使用预定义的星期几名称
            dates.add(weekDayNames[dayOfWeek - 1]);

            // 计算当天的学习时长（从考试记录中统计）
            LocalDateTime dayStart = date.atStartOfDay();
            LocalDateTime dayEnd = date.atTime(23, 59, 59);

            Date startDate = Date.from(dayStart.atZone(ZoneId.systemDefault()).toInstant());
            Date endDate = Date.from(dayEnd.atZone(ZoneId.systemDefault()).toInstant());

            System.out.println("日期: " + date + " (" + weekDayNames[dayOfWeek - 1] + ")");
            System.out.println("  查询范围: " + startDate + " 到 " + endDate);

            List<ExamRecord> userExamRecords = examRecordService.findExamRecordsByUserId(userId);
            System.out.println("  用户考试记录总数: " + (userExamRecords != null ? userExamRecords.size() : 0));

            double totalHours = 0;
            if (userExamRecords != null) {
                List<ExamRecord> validRecords = new ArrayList<>();
                for (ExamRecord r : userExamRecords) {
                    System.out.println("  检查记录 ID=" + r.getId() +
                                     ", startTime=" + r.getStartTime() +
                                     ", endTime=" + r.getEndTime());

                    if (r.getStartTime() != null && r.getEndTime() != null) {
                        if (!r.getStartTime().before(startDate) && !r.getStartTime().after(endDate)) {
                            validRecords.add(r);
                            long seconds = (r.getEndTime().getTime() - r.getStartTime().getTime()) / 1000;
                            double hours = seconds / 3600.0;
                            totalHours += hours;
                            System.out.println("    有效记录! 时长: " + hours + " 小时");
                        }
                    }
                }
            }

            double roundedHours = Math.round(totalHours * 100.0) / 100.0;  // 保留2位小数
            studyHours.add(roundedHours);
            System.out.println("  当天总时长: " + roundedHours + " 小时");
        }

        result.put("dates", dates);
        result.put("studyHours", studyHours);

        System.out.println("===== 学习时长计算完成 =====");
        System.out.println("返回数据: dates=" + dates + ", studyHours=" + studyHours);

        return result;
    }

    /**
     * 获取用户错题统计（按学科）- 基于题目难度权重计算掌握度
     */
    @Override
    public Map<String, Object> getUserWrongQuestions(Integer userId) {
        Map<String, Object> result = new HashMap<>();

        List<String> subjects = new ArrayList<>();
        List<Integer> counts = new ArrayList<>();  // 错题数量（保留兼容性）
        List<Integer> masteryLevels = new ArrayList<>();  // 掌握度（0-100）

        try {
            // 获取用户的所有考试记录
            List<ExamRecord> examRecords = examRecordService.findExamRecordsByUserId(userId);
            System.out.println("DEBUG getUserWrongQuestions: userId=" + userId + ", examRecords数量=" + (examRecords != null ? examRecords.size() : "null"));

            if (examRecords != null && !examRecords.isEmpty()) {
                // 按学科分组，计算掌握度
                Map<String, SubjectStats> subjectStatsMap = new HashMap<>();

                // 遍历每个考试记录，获取答题数据
                for (ExamRecord examRecord : examRecords) {
                    if (examRecord.getId() == null) continue;

                    // 获取试卷ID，用于后续从 paper_question 表获取题目分数
                    Integer paperId = examRecord.getPaperId();

                    // 预先获取该试卷的所有题目分数（提高性能）
                    Map<Integer, Integer> paperQuestionScores = new HashMap<>();
                    if (paperId != null) {
                        List<PaperQuestion> paperQuestions = paperQuestionService.findPaperQuestionsByPaperId(paperId);
                        if (paperQuestions != null) {
                            for (PaperQuestion pq : paperQuestions) {
                                paperQuestionScores.put(pq.getQuestionId(), pq.getScore());
                            }
                        }
                    }

                    var userAnswers = userAnswerService.findUserAnswersByExamRecordId(examRecord.getId());
                    System.out.println("DEBUG: examRecordId=" + examRecord.getId() + ", userAnswers数量=" + (userAnswers != null ? userAnswers.size() : "null"));

                    if (userAnswers != null && !userAnswers.isEmpty()) {
                        for (var userAnswer : userAnswers) {
                            System.out.println("DEBUG: userAnswer id=" + userAnswer.getId() +
                                ", question=" + (userAnswer.getQuestion() != null ? userAnswer.getQuestion().getId() : "null") +
                                ", subject=" + (userAnswer.getQuestion() != null && userAnswer.getQuestion().getSubject() != null ? userAnswer.getQuestion().getSubject() : "null") +
                                ", score=" + userAnswer.getScore() +
                                ", questionScore=" + userAnswer.getQuestionScore());

                            if (userAnswer.getQuestion() == null || userAnswer.getQuestion().getSubject() == null) {
                                continue;
                            }

                            String subject = userAnswer.getQuestion().getSubject();

                            // 获取题目分数：优先从 user_answer.question_score 获取
                            // 如果为 null，从 paper_question 表获取
                            int questionScore;
                            if (userAnswer.getQuestionScore() != null) {
                                questionScore = userAnswer.getQuestionScore();
                            } else {
                                // 从预加载的 Map 中获取题目分数
                                Integer scoreFromPaper = paperQuestionScores.get(userAnswer.getQuestionId());
                                questionScore = scoreFromPaper != null ? scoreFromPaper : 10;  // 默认值 10
                                System.out.println("DEBUG: 从 paper_question 获取分数: questionId=" + userAnswer.getQuestionId() + ", score=" + scoreFromPaper);
                            }

                            // 获取用户得分：使用 is_correct 字段计算（旧的 score 字段可能不准确）
                            // 如果答对了(is_correct=1)，得分=题目分数；否则得分=0
                            int userScore;
                            Integer isCorrect = userAnswer.getIsCorrect();
                            // 首先尝试使用 score 字段，但如果 score=0 且 is_correct=1，则重新计算
                            if (userAnswer.getScore() != null && userAnswer.getScore() > 0) {
                                userScore = userAnswer.getScore();
                            } else if (isCorrect != null && isCorrect == 1) {
                                // 答对了，但 score 字段是 0，使用题目分数
                                userScore = questionScore;
                            } else {
                                userScore = 0;
                            }

                            // 获取题目难度（1-5级），默认为3级（中等）
                            int difficulty = userAnswer.getQuestion().getDifficulty() != null ?
                                    userAnswer.getQuestion().getDifficulty() : 3;

                            // 计算难度权重：难度越高，权重越大
                            // 难度1: 0.5, 难度2: 0.7, 难度3: 1.0, 难度4: 1.3, 难度5: 1.6
                            double difficultyWeight = getDifficultyWeight(difficulty);

                            // 初始化学科统计
                            subjectStatsMap.putIfAbsent(subject, new SubjectStats());
                            SubjectStats stats = subjectStatsMap.get(subject);

                            // 使用难度加权计算
                            stats.weightedTotalScore += questionScore * difficultyWeight;
                            stats.weightedEarnedScore += userScore * difficultyWeight;
                            stats.totalScore += questionScore;  // 保留原始分值用于其他计算
                            stats.earnedScore += userScore;
                            stats.totalCount++;

                            // 如果答错（得分小于题目分值），计入错题数
                            if (userScore < questionScore) {
                                stats.wrongCount++;
                            }
                        }
                    }
                }

                // 转换为列表格式，并按掌握度排序，只取前10门
                subjectStatsMap.entrySet().stream()
                        .sorted(Map.Entry.<String, SubjectStats>comparingByValue(
                                (s1, s2) -> {
                                    double mastery1 = s1.weightedTotalScore > 0 ?
                                        (s1.weightedEarnedScore * 100.0 / s1.weightedTotalScore) : 0;
                                    double mastery2 = s2.weightedTotalScore > 0 ?
                                        (s2.weightedEarnedScore * 100.0 / s2.weightedTotalScore) : 0;
                                    return Double.compare(mastery2, mastery1);  // 降序
                                }
                        ))
                        .limit(10)  // 只取前10门学科
                        .forEach(entry -> {
                            subjects.add(entry.getKey());
                            counts.add(entry.getValue().wrongCount);

                            // 计算难度加权后的掌握度：加权得分 / 加权总分 × 100%
                            double mastery = entry.getValue().weightedTotalScore > 0 ?
                                    (entry.getValue().weightedEarnedScore * 100.0 / entry.getValue().weightedTotalScore) : 0;
                                    masteryLevels.add((int) Math.round(mastery));
                                });
            }
        } catch (Exception e) {
            e.printStackTrace();
            // 出错时返回空数据
        }

        result.put("subjects", subjects);
        result.put("counts", counts);
        result.put("masteryLevels", masteryLevels);  // 难度加权后的掌握度数据

        return result;
    }

    /**
     * 根据难度等级获取权重系数
     * 难度越高，答对题目对掌握度的贡献越大
     * @param difficulty 难度等级 1-5
     * @return 权重系数
     */
    private double getDifficultyWeight(int difficulty) {
        if (difficulty < 1) difficulty = 1;
        if (difficulty > 5) difficulty = 5;

        return switch (difficulty) {
            case 1 -> 0.5;  // 非常简单 - 权重较低
            case 2 -> 0.7;  // 简单
            case 3 -> 1.0;  // 中等 - 基准权重
            case 4 -> 1.3;  // 困难
            case 5 -> 1.6;  // 非常困难 - 权重最高
            default -> 1.0;
        };
    }

    /**
     * 学科统计数据内部类
     */
    private static class SubjectStats {
        int totalCount = 0;              // 做题总数
        int wrongCount = 0;              // 错题数
        int totalScore = 0;              // 题目总分（原始）
        int earnedScore = 0;             // 实际得分（原始）
        double weightedTotalScore = 0;   // 难度加权后的总分
        double weightedEarnedScore = 0;  // 难度加权后的实际得分
    }

    /**
     * 获取用户最近考试记录
     */
    @Override
    public Map<String, Object> getUserRecentExams(Integer userId) {
        Map<String, Object> result = new HashMap<>();

        List<Map<String, Object>> examList = new ArrayList<>();

        List<ExamRecord> userExamRecords = examRecordService.findExamRecordsByUserId(userId);

        if (userExamRecords != null) {
            // 只获取已完成的考试，按时间倒序，取最近5次
            List<ExamRecord> recentRecords = userExamRecords.stream()
                    .filter(r -> r.getStatus() != null && r.getStatus() == 1)
                    .sorted((r1, r2) -> {
                        Date time1 = r1.getEndTime() != null ? r1.getEndTime() : r1.getCreateTime();
                        Date time2 = r2.getEndTime() != null ? r2.getEndTime() : r2.getCreateTime();
                        return time2.compareTo(time1);
                    })
                    .limit(5)
                    .collect(Collectors.toList());

            for (ExamRecord record : recentRecords) {
                Map<String, Object> examInfo = new HashMap<>();
                examInfo.put("id", record.getId());
                examInfo.put("examType", record.getExamType() != null ? record.getExamType() : 1);

                // 根据考试类型设置考试名称
                Integer examType = record.getExamType() != null ? record.getExamType() : 1;
                String displayName;
                if (examType == 1) {
                    // 正式考试：显示考试安排名称
                    if (record.getExamArrangementId() != null) {
                        var arrangement = examArrangementService.findExamArrangementById(record.getExamArrangementId());
                        displayName = (arrangement != null && arrangement.getName() != null) ? arrangement.getName() : "正式考试";
                    } else {
                        displayName = record.getPaperName() != null ? record.getPaperName() : "正式考试";
                    }
                } else {
                    // 模拟考试：显示"模拟考试"
                    displayName = "模拟考试";
                }
                examInfo.put("examName", displayName);
                examInfo.put("score", record.getUserScore() != null ? record.getUserScore() : record.getScore());
                examInfo.put("totalScore", record.getTotalScore() != null ? record.getTotalScore() : 100);

                // 如果correctCount或questionCount为null，从user_answer表中计算
                Integer correctCount = record.getCorrectCount();
                Integer questionCount = record.getQuestionCount();

                if (correctCount == null || questionCount == null) {
                    try {
                        // 获取该考试记录的答题数据
                        var userAnswers = userAnswerService.findUserAnswersByExamRecordId(record.getId());
                        if (userAnswers != null && !userAnswers.isEmpty()) {
                            questionCount = userAnswers.size();

                            // 计算正确题目数
                            int correct = 0;
                            for (var userAnswer : userAnswers) {
                                // 使用 is_correct 字段判断（Integer类型：1-正确，0-错误）
                                Integer isCorrect = userAnswer.getIsCorrect();
                                if (isCorrect != null && isCorrect == 1) {
                                    correct++;
                                } else if (isCorrect == null) {
                                    // 如果is_correct为空，使用score判断
                                    int qScore = userAnswer.getQuestionScore() != null ? userAnswer.getQuestionScore() :
                                            (userAnswer.getQuestion() != null && userAnswer.getQuestion().getScore() != null ?
                                                    userAnswer.getQuestion().getScore() : 10);
                                    int uScore = userAnswer.getScore() != null ? userAnswer.getScore() : 0;
                                    if (uScore >= qScore) {
                                        correct++;
                                    }
                                }
                            }
                            correctCount = correct;
                        } else {
                            // 没有答题记录，设为0
                            questionCount = 0;
                            correctCount = 0;
                        }
                    } catch (Exception e) {
                        e.printStackTrace();
                        // 出错时使用默认值
                        if (questionCount == null) questionCount = 0;
                        if (correctCount == null) correctCount = 0;
                    }
                }

                examInfo.put("correctCount", correctCount != null ? correctCount : 0);
                examInfo.put("questionCount", questionCount != null ? questionCount : 0);
                examInfo.put("createTime", record.getCreateTime() != null ? record.getCreateTime() : record.getEndTime());
                examList.add(examInfo);
            }
        }

        result.put("exams", examList);

        return result;
    }

    /**
     * 获取用户已做题目的数量统计
     * @param userId 用户ID
     * @return 包含已做题目总数等数据的Map
     */
    @Override
    public Map<String, Object> getUserQuestionsAnswered(Integer userId) {
        Map<String, Object> result = new HashMap<>();

        try {
            // 先获取用户的所有考试记录ID
            List<ExamRecord> userExamRecords = examRecordService.findExamRecordsByUserId(userId);
            Set<Integer> examRecordIds = new HashSet<>();
            if (userExamRecords != null) {
                for (ExamRecord record : userExamRecords) {
                    if (record.getId() != null) {
                        examRecordIds.add(record.getId());
                    }
                }
            }

            // 统计已做题目总数（去重，按题目ID）
            int totalQuestions = 0;
            int correctQuestions = 0;
            int wrongQuestions = 0;

            if (!examRecordIds.isEmpty()) {
                // 遍历每个考试记录，获取答题数据
                for (Integer examRecordId : examRecordIds) {
                    var userAnswers = userAnswerService.findUserAnswersByExamRecordId(examRecordId);

                    if (userAnswers != null && !userAnswers.isEmpty()) {
                        Set<Integer> questionIds = new HashSet<>();
                        Set<Integer> correctQuestionIds = new HashSet<>();
                        Set<Integer> wrongQuestionIds = new HashSet<>();

                        for (var userAnswer : userAnswers) {
                            if (userAnswer.getQuestionId() != null) {
                                questionIds.add(userAnswer.getQuestionId());

                                // 判断是否答对（使用 is_correct 字段或得分判断）
                                Integer isCorrect = userAnswer.getIsCorrect();

                                // 优先使用 is_correct 字段（Integer类型：0-错误，1-正确）
                                if (isCorrect != null && isCorrect == 1) {
                                    correctQuestionIds.add(userAnswer.getQuestionId());
                                } else if (isCorrect != null && isCorrect == 0) {
                                    wrongQuestionIds.add(userAnswer.getQuestionId());
                                } else {
                                    // 如果 is_correct 为空，使用 score 判断
                                    int questionScore = userAnswer.getQuestionScore() != null ? userAnswer.getQuestionScore() :
                                            (userAnswer.getQuestion() != null && userAnswer.getQuestion().getScore() != null ?
                                                    userAnswer.getQuestion().getScore() : 10);
                                    int userScore = userAnswer.getScore() != null ? userAnswer.getScore() : 0;

                                    if (userScore >= questionScore) {
                                        correctQuestionIds.add(userAnswer.getQuestionId());
                                    } else {
                                        wrongQuestionIds.add(userAnswer.getQuestionId());
                                    }
                                }
                            }
                        }

                        totalQuestions += questionIds.size();
                        correctQuestions += correctQuestionIds.size();
                        wrongQuestions += wrongQuestionIds.size();
                    }
                }
            }

            result.put("totalQuestions", totalQuestions);
            result.put("correctQuestions", correctQuestions);
            result.put("wrongQuestions", wrongQuestions);
            result.put("accuracyRate", totalQuestions > 0 ? (correctQuestions * 100.0 / totalQuestions) : 0);

        } catch (Exception e) {
            e.printStackTrace();
            // 出错时返回默认数据
            result.put("totalQuestions", 0);
            result.put("correctQuestions", 0);
            result.put("wrongQuestions", 0);
            result.put("accuracyRate", 0);
        }

        return result;
    }

    /**
     * 获取用户每日活跃数据（用于热力图）
     * @param userId 用户ID
     * @return 包含日期和活跃度数据的Map
     */
    @Override
    public Map<String, Object> getUserDailyActivity(Integer userId) {
        Map<String, Object> result = new HashMap<>();

        try {
            // 获取最近90天的日期范围
            LocalDate endDate = LocalDate.now();
            LocalDate startDate = endDate.minusDays(89); // 最近90天

            // 获取用户的所有考试记录
            List<ExamRecord> userExamRecords = examRecordService.findExamRecordsByUserId(userId);

            // 按日期统计活跃数据
            Map<String, DailyActivityData> activityMap = new HashMap<>();

            // 初始化所有日期为0
            for (LocalDate date = startDate; !date.isAfter(endDate); date = date.plusDays(1)) {
                String dateStr = date.toString(); // yyyy-MM-dd
                activityMap.put(dateStr, new DailyActivityData());
            }

            // 统计每天的考试和答题数据
            if (userExamRecords != null) {
                for (ExamRecord record : userExamRecords) {
                    Date createTime = record.getCreateTime();
                    if (createTime != null) {
                        LocalDate localDate = createTime.toInstant()
                                .atZone(ZoneId.systemDefault())
                                .toLocalDate();

                        // 只统计最近90天的数据
                        if (!localDate.isBefore(startDate) && !localDate.isAfter(endDate)) {
                            String dateStr = localDate.toString();
                            DailyActivityData data = activityMap.get(dateStr);
                            if (data != null) {
                                data.examCount++;
                                // 计算题目数量（如果有 question_count 字段）
                                if (record.getQuestionCount() != null) {
                                    data.questionCount += record.getQuestionCount();
                                }
                                // 计算学习时长（分钟）
                                if (record.getTimeUsed() != null) {
                                    data.studyTime += record.getTimeUsed();
                                }
                            }
                        }
                    }
                }
            }

            // 转换为列表格式
            List<String> dates = new ArrayList<>();
            List<Integer> examCounts = new ArrayList<>();
            List<Integer> questionCounts = new ArrayList<>();
            List<Integer> studyTimes = new ArrayList<>();

            for (LocalDate date = startDate; !date.isAfter(endDate); date = date.plusDays(1)) {
                String dateStr = date.toString();
                DailyActivityData data = activityMap.get(dateStr);
                dates.add(dateStr);
                examCounts.add(data.examCount);
                questionCounts.add(data.questionCount);
                studyTimes.add(data.studyTime);
            }

            result.put("dates", dates);
            result.put("examCounts", examCounts);
            result.put("questionCounts", questionCounts);
            result.put("studyTimes", studyTimes);

        } catch (Exception e) {
            e.printStackTrace();
            // 出错时返回空数据
            result.put("dates", new ArrayList<>());
            result.put("examCounts", new ArrayList<>());
            result.put("questionCounts", new ArrayList<>());
            result.put("studyTimes", new ArrayList<>());
        }

        return result;
    }

    /**
     * 每日活跃数据内部类
     */
    private static class DailyActivityData {
        int examCount = 0;      // 当天考试次数
        int questionCount = 0;  // 当天做题数量
        int studyTime = 0;      // 当天学习时长（分钟）
    }

    /**
     * 获取用户题型正确率统计
     * @param userId 用户ID
     * @return 包含各题型正确率的Map
     */
    @Override
    public Map<String, Object> getUserQuestionTypeAccuracy(Integer userId) {
        Map<String, Object> result = new HashMap<>();

        List<String> questionTypes = new ArrayList<>();
        List<Integer> accuracyRates = new ArrayList<>();

        try {
            // 获取用户的所有考试记录
            List<ExamRecord> examRecords = examRecordService.findExamRecordsByUserId(userId);

            if (examRecords != null && !examRecords.isEmpty()) {
                // 按题型分组统计
                Map<Integer, QuestionTypeStats> typeStatsMap = new HashMap<>();

                // 遍历每个考试记录，获取答题数据
                for (ExamRecord examRecord : examRecords) {
                    if (examRecord.getId() == null) continue;

                    var userAnswers = userAnswerService.findUserAnswersByExamRecordId(examRecord.getId());

                    if (userAnswers != null && !userAnswers.isEmpty()) {
                        for (var userAnswer : userAnswers) {
                            if (userAnswer.getQuestion() == null || userAnswer.getQuestion().getType() == null) {
                                continue;
                            }

                            Integer questionType = userAnswer.getQuestion().getType();
                            // 题型: 1-单选题, 2-多选题, 3-判断题

                            typeStatsMap.putIfAbsent(questionType, new QuestionTypeStats());
                            QuestionTypeStats stats = typeStatsMap.get(questionType);
                            stats.totalCount++;

                            // 判断是否答对
                            Integer isCorrect = userAnswer.getIsCorrect();
                            if (isCorrect != null && isCorrect == 1) {
                                stats.correctCount++;
                            } else if (isCorrect == null) {
                                // 如果 is_correct 为空，使用 score 判断
                                int questionScore = userAnswer.getQuestionScore() != null ? userAnswer.getQuestionScore() :
                                        (userAnswer.getQuestion() != null && userAnswer.getQuestion().getScore() != null ?
                                                userAnswer.getQuestion().getScore() : 10);
                                int userScore = userAnswer.getScore() != null ? userAnswer.getScore() : 0;
                                if (userScore >= questionScore) {
                                    stats.correctCount++;
                                }
                            }
                        }
                    }
                }

                // 按题型顺序添加数据（1-单选, 2-多选, 3-判断）
                String[] typeNames = {"单选题", "多选题", "判断题"};
                for (int type = 1; type <= 3; type++) {
                    QuestionTypeStats stats = typeStatsMap.get(type);
                    if (stats != null && stats.totalCount > 0) {
                        questionTypes.add(typeNames[type - 1]);
                        double accuracy = (stats.correctCount * 100.0 / stats.totalCount);
                        accuracyRates.add((int) Math.round(accuracy));
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
            // 出错时返回空数据
        }

        result.put("questionTypes", questionTypes);
        result.put("accuracyRates", accuracyRates);

        return result;
    }

    /**
     * 题型统计数据内部类
     */
    private static class QuestionTypeStats {
        int totalCount = 0;    // 该题型总题数
        int correctCount = 0;  // 该题型答对题数
    }

    /**
     * 修复用户答题数据（临时接口，用于修复旧数据）
     * 为没有 is_correct、score 等字段的答题记录重新计算并填充
     */
    @Override
    public int fixUserAnswerData(Integer userId) {
        int fixedCount = 0;

        try {
            // 先获取用户的所有考试记录ID
            List<ExamRecord> examRecords = examRecordService.findExamRecordsByUserId(userId);

            if (examRecords == null || examRecords.isEmpty()) {
                System.out.println("用户 " + userId + " 没有考试记录");
                return 0;
            }

            System.out.println("用户 " + userId + " 有 " + examRecords.size() + " 条考试记录");

            // 遍历每个考试记录，获取答题数据
            for (ExamRecord examRecord : examRecords) {
                Integer examRecordId = examRecord.getId();

                // 获取该考试记录的所有答题记录
                List<UserAnswer> userAnswers = userAnswerService.findUserAnswersByExamRecordId(examRecordId);

                if (userAnswers == null || userAnswers.isEmpty()) {
                    continue;
                }

                System.out.println("考试记录 " + examRecordId + " 有 " + userAnswers.size() + " 条答题记录");

                // 修复每条答题记录
                for (var userAnswer : userAnswers) {
                    // 检查是否需要修复（is_correct 或 score 为 null）
                    if (userAnswer.getIsCorrect() == null || userAnswer.getScore() == null) {
                        // 获取题目信息
                        Integer questionId = userAnswer.getQuestionId();
                        Question question = questionService.findQuestionById(questionId);

                        if (question != null) {
                            String correctAnswer = question.getAnswer();
                            String userAnswerStr = userAnswer.getUserAnswer();
                            Integer questionScore = question.getScore() != null ? question.getScore() : 10;

                            // 判断答案是否正确
                            boolean isCorrect = false;
                            if (userAnswerStr != null && correctAnswer != null && question.getType() != null) {
                                switch (question.getType()) {
                                    case 1: // 单选题
                                    case 3: // 判断题
                                        isCorrect = correctAnswer.trim().equals(userAnswerStr.trim());
                                        break;
                                    case 2: // 多选题
                                        isCorrect = compareMultiChoiceAnswers(correctAnswer, userAnswerStr);
                                        break;
                                    default:
                                        isCorrect = correctAnswer.trim().equals(userAnswerStr.trim());
                                        break;
                                }
                            }

                            // 更新答题记录
                            userAnswer.setIsCorrect(isCorrect ? 1 : 0);
                            userAnswer.setScore(isCorrect ? questionScore : 0);
                            userAnswer.setQuestionScore(questionScore);
                            userAnswer.setCorrectAnswer(correctAnswer);

                            userAnswerService.updateUserAnswer(userAnswer);
                            fixedCount++;

                            System.out.println("修复答题记录 ID=" + userAnswer.getId() +
                                             ", 题目ID=" + questionId +
                                             ", 正确=" + isCorrect);
                        }
                    }
                }
            }

            System.out.println("共修复 " + fixedCount + " 条答题记录");

        } catch (Exception e) {
            e.printStackTrace();
        }

        return fixedCount;
    }

    /**
     * 比较多选题答案
     */
    private boolean compareMultiChoiceAnswers(String correctAnswer, String userAnswer) {
        if (correctAnswer == null || userAnswer == null) {
            return false;
        }

        // 将答案按字符排序后比较
        String sortedCorrect = correctAnswer.chars()
                .sorted()
                .collect(StringBuilder::new, StringBuilder::appendCodePoint, StringBuilder::append)
                .toString();
        String sortedUser = userAnswer.chars()
                .sorted()
                .collect(StringBuilder::new, StringBuilder::appendCodePoint, StringBuilder::append)
                .toString();

        return sortedCorrect.equals(sortedUser);
    }
}
