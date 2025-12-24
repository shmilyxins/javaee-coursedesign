package com.course.c202301020241.controller;

import com.course.c202301020241.model.ExamRecord;
import com.course.c202301020241.model.User;
import com.course.c202301020241.model.UserAnswer;
import com.course.c202301020241.model.Question;
import com.course.c202301020241.model.PaperQuestion;
import com.course.c202301020241.service.ExamRecordService;
import com.course.c202301020241.service.UserService;
import com.course.c202301020241.service.UserAnswerService;
import com.course.c202301020241.service.QuestionService;
import com.course.c202301020241.service.PaperQuestionService;
import com.course.c202301020241.utils.Result;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.util.Date;
import java.util.List;
import java.util.Map;
import java.util.HashMap;
import java.text.SimpleDateFormat;
import java.text.ParseException;

@CrossOrigin
@RestController
@RequestMapping("/examRecord")
public class ExamRecordController {

    @Autowired
    private ExamRecordService examRecordService;

    @Autowired
    private UserService userService;

    @Autowired
    private UserAnswerService userAnswerService;

    @Autowired
    private QuestionService questionService;

    @Autowired
    private PaperQuestionService paperQuestionService;

    // 日期格式化工具
    private SimpleDateFormat dateFormat = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss");

    // 将字符串转换为Date
    private Date parseDate(String dateStr) {
        if (dateStr == null || dateStr.trim().isEmpty()) {
            return null;
        }

        try {
            // 处理ISO格式的日期字符串
            if (dateStr.contains("T")) {
                // 移除T并替换为空格
                dateStr = dateStr.replace("T", " ");
                // 如果包含毫秒和小数点，移除它们
                if (dateStr.contains(".")) {
                    dateStr = dateStr.substring(0, dateStr.indexOf("."));
                }
                // 如果包含时区信息（如+00:00），移除它们
                if (dateStr.contains("+")) {
                    dateStr = dateStr.substring(0, dateStr.indexOf("+"));
                }
            }
            return dateFormat.parse(dateStr);
        } catch (ParseException e) {
            e.printStackTrace();
            return null;
        }
    }
    
    @RequestMapping("/addExamRecord")
    public Result addExamRecord(Integer userId, Integer paperId, String paperName, Integer examType,
                               Integer totalScore, Integer userScore, Integer questionCount, Integer correctCount,
                               String startTime, String endTime, Integer timeUsed, Integer status) {
        ExamRecord record = new ExamRecord();
        record.setUserId(userId);
        record.setPaperId(paperId);
        record.setPaperName(paperName);
        record.setExamType(examType);
        record.setTotalScore(totalScore);
        record.setUserScore(userScore);
        record.setQuestionCount(questionCount);
        record.setCorrectCount(correctCount);
        record.setStartTime(parseDate(startTime));
        record.setEndTime(parseDate(endTime));
        record.setTimeUsed(timeUsed);
        record.setStatus(status);

        int result = examRecordService.addExamRecord(record);
        if (result > 0) {
            return Result.ok("添加成功");
        }
        return Result.error("添加失败");
    }
    
    @RequestMapping("/updateExamRecord")
    public Result updateExamRecord(Integer id, Integer userId, Integer paperId, String paperName, Integer examType,
                                  Integer totalScore, Integer userScore, Integer questionCount, Integer correctCount,
                                  String startTime, String endTime, Integer timeUsed, Integer status) {
        ExamRecord record = examRecordService.findExamRecordById(id);
        if (record == null) {
            return Result.error("记录不存在");
        }

        record.setUserId(userId);
        record.setPaperId(paperId);
        record.setPaperName(paperName);
        record.setExamType(examType);
        record.setTotalScore(totalScore);
        record.setUserScore(userScore);
        record.setQuestionCount(questionCount);
        record.setCorrectCount(correctCount);
        record.setStartTime(parseDate(startTime));
        record.setEndTime(parseDate(endTime));
        record.setTimeUsed(timeUsed);
        record.setStatus(status);

        int result = examRecordService.updateExamRecord(record);
        if (result > 0) {
            return Result.ok("更新成功");
        }
        return Result.error("更新失败");
    }
    
    @RequestMapping("/deleteExamRecordById")
    public Result deleteExamRecordById(Integer id) {
        int result = examRecordService.deleteExamRecordById(id);
        if (result > 0) {
            return Result.ok("删除成功");
        }
        return Result.error("删除失败");
    }
    
    @RequestMapping("/findExamRecordById")
    public Result findExamRecordById(Integer id) {
        ExamRecord record = examRecordService.findExamRecordById(id);
        if (record == null) {
            return Result.error("考试记录不存在");
        }

        // 获取用户信息
        User user = userService.findUserById(record.getUserId());
        record.setUser(user);

        // 获取试卷的题目分值映射
        Map<Integer, Integer> questionScoreMap = new HashMap<>();
        if (record.getPaperId() != null) {
            List<PaperQuestion> paperQuestions = paperQuestionService.findPaperQuestionsByPaperId(record.getPaperId());
            if (paperQuestions != null) {
                for (PaperQuestion pq : paperQuestions) {
                    questionScoreMap.put(pq.getQuestionId(), pq.getScore());
                }
            }
        }

        // 获取用户答案列表
        List<UserAnswer> userAnswers = userAnswerService.findUserAnswersByExamRecordId(id);

        // 为每个用户答案添加题目信息
        if (userAnswers != null && !userAnswers.isEmpty()) {
            for (UserAnswer userAnswer : userAnswers) {
                Question question = questionService.findQuestionById(userAnswer.getQuestionId());
                if (question != null) {
                    // 设置正确答案
                    userAnswer.setCorrectAnswer(question.getAnswer());

                    // 从 PaperQuestion 获取题目分值
                    Integer questionScore = questionScoreMap.get(userAnswer.getQuestionId());
                    userAnswer.setQuestionScore(questionScore != null ? questionScore : 0);

                    // 判断答案是否正确
                    String correctAnswer = question.getAnswer();
                    String userAnswerStr = userAnswer.getUserAnswer();

                    boolean isCorrectBool = false;
                    if (correctAnswer != null && userAnswerStr != null) {
                        Integer questionType = question.getType();
                        if (questionType != null) {
                            switch (questionType) {
                                case 1: // 单选题
                                case 3: // 判断题
                                    isCorrectBool = correctAnswer.trim().equals(userAnswerStr.trim());
                                    break;
                                case 2: // 多选题
                                    isCorrectBool = compareMultiChoiceAnswers(correctAnswer, userAnswerStr);
                                    break;
                                default:
                                    isCorrectBool = correctAnswer.trim().equals(userAnswerStr.trim());
                                    break;
                            }
                        }
                    }
                    userAnswer.setIsCorrect(isCorrectBool ? 1 : 0);

                    // 计算得分
                    if (isCorrectBool && questionScore != null) {
                        userAnswer.setScore(questionScore);
                    } else {
                        userAnswer.setScore(0);
                    }
                }
            }
        }

        record.setUserAnswers(userAnswers);

        return Result.ok().put("data", record);
    }

    /**
     * 比较多选题答案
     */
    private boolean compareMultiChoiceAnswers(String correctAnswer, String userAnswer) {
        if (correctAnswer == null || userAnswer == null) {
            return false;
        }

        String cleanCorrectAnswer = correctAnswer.trim().toUpperCase();
        String cleanUserAnswer = userAnswer.trim().toUpperCase();

        java.util.Set<String> correctSet = parseAnswerOptions(cleanCorrectAnswer);
        java.util.Set<String> userSet = parseAnswerOptions(cleanUserAnswer);

        return correctSet.equals(userSet);
    }

    /**
     * 解析多选题答案选项
     */
    private java.util.Set<String> parseAnswerOptions(String answer) {
        java.util.Set<String> options = new java.util.HashSet<>();

        if (answer == null || answer.trim().isEmpty()) {
            return options;
        }

        String cleanAnswer = answer.trim().toUpperCase();

        if (cleanAnswer.contains(",")) {
            String[] parts = cleanAnswer.split(",");
            for (String part : parts) {
                String trimmedPart = part.trim();
                if (!trimmedPart.isEmpty() && isValidOption(trimmedPart)) {
                    options.add(trimmedPart);
                }
            }
        } else if (cleanAnswer.contains("、")) {
            String[] parts = cleanAnswer.split("、");
            for (String part : parts) {
                String trimmedPart = part.trim();
                if (!trimmedPart.isEmpty() && isValidOption(trimmedPart)) {
                    options.add(trimmedPart);
                }
            }
        } else if (cleanAnswer.contains(" ")) {
            String[] parts = cleanAnswer.split(" ");
            for (String part : parts) {
                String trimmedPart = part.trim();
                if (!trimmedPart.isEmpty() && isValidOption(trimmedPart)) {
                    options.add(trimmedPart);
                }
            }
        } else {
            for (char c : cleanAnswer.toCharArray()) {
                if (c >= 'A' && c <= 'Z') {
                    options.add(String.valueOf(c));
                }
            }
        }

        return options;
    }

    /**
     * 验证是否为有效的选项格式
     */
    private boolean isValidOption(String option) {
        if (option == null || option.isEmpty()) {
            return false;
        }

        if (option.length() == 1) {
            char c = option.charAt(0);
            return c >= 'A' && c <= 'Z';
        }

        return false;
    }

    @RequestMapping("/findExamRecordsByUserId")
    public Result findExamRecordsByUserId(Integer userId, Integer pageSize, Integer pageNum) {
        // 如果没有传递分页参数，返回所有数据
        if (pageSize == null || pageNum == null) {
            List<ExamRecord> records = examRecordService.findExamRecordsByUserId(userId);
            return Result.ok().put("data", records);
        }

        // 计算起始位置
        int start = (pageNum - 1) * pageSize;
        List<ExamRecord> allRecords = examRecordService.findExamRecordsByUserId(userId);
        int total = allRecords.size();

        // 手动分页
        int end = Math.min(start + pageSize, total);
        List<ExamRecord> pageRecords = allRecords.subList(start, end);

        // 构建分页结果
        java.util.Map<String, Object> pageData = new java.util.HashMap<>();
        pageData.put("list", pageRecords);
        pageData.put("total", total);

        return Result.ok().put("data", pageData);
    }

    @RequestMapping("/findExamRecordsByUserIdAndType")
    public Result findExamRecordsByUserIdAndType(Integer userId, Integer examType) {
        List<ExamRecord> records = examRecordService.findExamRecordsByUserIdAndType(userId, examType);
        return Result.ok().put("data", records);
    }

    /**
     * 根据用户ID和考试安排ID查找考试记录
     */
    @RequestMapping("/findExamRecordsByUserIdAndExamId")
    public Result findExamRecordsByUserIdAndExamId(Integer userId, Integer examArrangementId) {
        List<ExamRecord> records = examRecordService.findExamRecordsByUserIdAndExamId(userId, examArrangementId);
        return Result.ok().put("data", records);
    }

    @RequestMapping("/findAllExamRecords")
    public Result findAllExamRecords() {
        List<ExamRecord> records = examRecordService.findAllExamRecords();
        return Result.ok().put("data", records);
    }
}