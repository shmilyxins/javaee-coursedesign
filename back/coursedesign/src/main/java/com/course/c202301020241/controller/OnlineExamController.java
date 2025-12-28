package com.course.c202301020241.controller;

import com.course.c202301020241.model.ExamArrangement;
import com.course.c202301020241.model.ExamRecord;
import com.course.c202301020241.model.Paper;
import com.course.c202301020241.model.PaperQuestion;
import com.course.c202301020241.model.Question;
import com.course.c202301020241.model.UserAnswer;
import com.course.c202301020241.model.WrongQuestion;
import com.course.c202301020241.service.*;
import com.course.c202301020241.utils.Result;
import com.course.c202301020241.utils.JwtUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.CrossOrigin;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.bind.annotation.RequestBody;
import java.util.Map;

import jakarta.servlet.http.HttpServletRequest;
import java.util.Date;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.ArrayList;

@CrossOrigin
@RestController
@RequestMapping("onlineExam")
public class OnlineExamController {

    @Autowired
    private ExamArrangementService examArrangementService;

    @Autowired
    private ExamRecordService examRecordService;

    @Autowired
    private PaperService paperService;

    @Autowired
    private PaperQuestionService paperQuestionService;

    @Autowired
    private QuestionService questionService;

    @Autowired
    private UserAnswerService userAnswerService;

    @Autowired
    private WrongQuestionService wrongQuestionService;

    @Autowired
    private ScoreService scoreService;

    @Autowired
    private JwtUtils jwtUtils;

    @Autowired
    private OperationLogService operationLogService;

    /**
     * 从请求中提取JWT token
     * @param request HTTP请求对象
     * @return JWT token字符串，如果不存在返回null
     */
    private String extractToken(HttpServletRequest request) {
        String authHeader = request.getHeader("Authorization");
        if (authHeader != null && authHeader.startsWith("Bearer ")) {
            return authHeader.substring(7); // 去掉 "Bearer " 前缀
        }
        return null;
    }

    /**
     * 检查现有考试记录
     */
    @RequestMapping("checkExistingExam")
    public Result checkExistingExam(Integer examArrangementId, HttpServletRequest request) {
        try {
            // 从JWT令牌中获取用户信息
            String token = extractToken(request);
            if (token == null || token.isEmpty()) {
                return Result.error("用户未登录");
            }

            String validationResult = jwtUtils.validateToken(token);
            if (validationResult != null) {
                return Result.error("登录已过期，请重新登录: " + validationResult);
            }

            Integer userId = jwtUtils.getUserIdFromToken(token);

            // 检查考试安排是否存在
            ExamArrangement examArrangement = examArrangementService.findExamArrangementWithPaperById(examArrangementId);
            if (examArrangement == null) {
                return Result.error("考试安排不存在");
            }

            // 检查是否已有未完成的考试记录
            List<ExamRecord> existingRecords = examRecordService.findExamRecordsByUserIdAndExamId(userId, examArrangementId);

            for (ExamRecord record : existingRecords) {
                // 检查是否为未完成状态
                if (record.getStatus() == null || record.getStatus() == 0) {
                    // 检查考试时间是否已过期
                    boolean isExpired = false;
                    if (record.getStartTime() != null && record.getTotalTime() != null) {
                        long elapsedMinutes = (new Date().getTime() - record.getStartTime().getTime()) / (1000 * 60);
                        if (elapsedMinutes > record.getTotalTime()) {
                            isExpired = true;
                            // 标记为已过期
                            record.setStatus(1);
                            record.setEndTime(new Date());
                            examRecordService.updateExamRecord(record);
                        }
                    }

                    if (!isExpired) {
                        Map<String, Object> result = new HashMap<>();
                        result.put("examRecordId", record.getId());
                        result.put("startTime", record.getStartTime());
                        result.put("totalTime", record.getTotalTime());

                        return Result.ok("发现未完成的考试记录").put("data", result);
                    }
                }
            }

            return Result.ok("没有未完成的考试记录").put("data", null);

        } catch (Exception e) {
            e.printStackTrace();
            return Result.error("检查考试记录失败：" + e.getMessage());
        }
    }

    /**
     * 开始考试
     */
    @RequestMapping("startExam")
    public Result startExam(@RequestBody Map<String, Object> requestData, HttpServletRequest request) {
        Integer examArrangementId = null;
        if (requestData != null && requestData.containsKey("examArrangementId")) {
            Object idObj = requestData.get("examArrangementId");
            if (idObj instanceof Integer) {
                examArrangementId = (Integer) idObj;
            } else if (idObj instanceof String) {
                examArrangementId = Integer.parseInt((String) idObj);
            }
        }
        try {
            // 从JWT令牌中获取用户信息
            String token = extractToken(request);
            if (token == null || token.isEmpty()) {
                return Result.error("用户未登录");
            }

            String validationResult = jwtUtils.validateToken(token);
            if (validationResult != null) {
                System.out.println("Token验证失败: " + validationResult);
                return Result.error("登录已过期，请重新登录: " + validationResult);
            }

            String username = jwtUtils.getUsernameFromToken(token);
            Integer userId = jwtUtils.getUserIdFromToken(token);

            // 检查考试安排是否存在
            System.out.println("开始查询考试安排，ID: " + examArrangementId);
            ExamArrangement examArrangement = examArrangementService.findExamArrangementWithPaperById(examArrangementId);
            System.out.println("查询结果: " + examArrangement);

            if (examArrangement == null) {
                return Result.error("考试安排不存在");
            }

            System.out.println("考试安排存在，试卷ID: " + examArrangement.getPaperId());

            // 获取试卷信息
            Paper paper = null;
            if (examArrangement.getPaperId() != null) {
                System.out.println("开始查询试卷，ID: " + examArrangement.getPaperId());
                paper = paperService.findPaperById(examArrangement.getPaperId());
                System.out.println("试卷查询结果: " + paper);

                if (paper == null) {
                    return Result.error("关联的试卷不存在");
                }
                examArrangement.setPaper(paper); // 设置试卷信息到考试安排对象中
            } else {
                System.out.println("考试安排没有关联试卷ID");
                return Result.error("考试安排没有关联试卷");
            }

            // 检查考试状态
            Integer status = examArrangement.getStatus();
            if (status == null) {
                return Result.error("考试状态无效，无法进入");
            }
            if (status == 2) {
                return Result.error("考试已结束，无法进入");
            }
            if (status == 0) {
                return Result.error("考试尚未开始，无法进入");
            }

            // 检查是否已经参加过该考试
            List<ExamRecord> existingRecords = examRecordService.findExamRecordsByUserIdAndExamId(userId, examArrangementId);
            for (ExamRecord record : existingRecords) {
                if (record.getStatus() != null && record.getStatus() == 1) {
                    return Result.error("您已完成该考试，不能重复参加");
                }
            }

            // 创建考试记录
            ExamRecord examRecord = new ExamRecord();
            examRecord.setUserId(userId);
            examRecord.setPaperId(examArrangement.getPaperId());
            examRecord.setPaperName(examArrangement.getPaper().getName());
            examRecord.setExamArrangementId(examArrangementId);
            examRecord.setExamType(1); // 正式考试
            examRecord.setStatus(0); // 进行中
            examRecord.setStartTime(new Date());

            // 计算实际考试时长：从开始时间到结束时间
            Integer actualExamDuration = examArrangement.getTotalTime(); // 默认使用安排中的时长

            System.out.println("=== 开始考试调试信息 ===");
            System.out.println("考试安排ID: " + examArrangementId);
            System.out.println("考试安排开始时间: " + examArrangement.getStartTime());
            System.out.println("考试安排结束时间: " + examArrangement.getEndTime());
            System.out.println("考试安排原始时长: " + examArrangement.getTotalTime() + " 分钟");

            if (examArrangement.getStartTime() != null && examArrangement.getEndTime() != null) {
                long startMillis = examArrangement.getStartTime().getTime();
                long endMillis = examArrangement.getEndTime().getTime();
                actualExamDuration = (int) ((endMillis - startMillis) / (60 * 1000)); // 转换为分钟
                System.out.println("✓ 计算实际考试时长: " + actualExamDuration + " 分钟 (基于考试安排的开始和结束时间)");

                // 验证时间合理性
                if (actualExamDuration <= 0) {
                    System.err.println("⚠ 警告：考试时长计算异常，可能开始时间晚于结束时间");
                    actualExamDuration = examArrangement.getTotalTime(); // 使用原始时长
                }
            } else {
                System.out.println("⚠ 考试安排缺少开始或结束时间，使用原始时长: " + actualExamDuration + " 分钟");
            }

            examRecord.setTotalTime(actualExamDuration);
            System.out.println("设置的考试记录时长: " + actualExamDuration + " 分钟");
            examRecord.setTotalScore(examArrangement.getPaper().getTotalScore());

            int recordResult = examRecordService.addExamRecord(examRecord);
            if (recordResult <= 0) {
                return Result.error("创建考试记录失败");
            }

            Map<String, Object> result = new HashMap<>();
            result.put("examRecordId", examRecord.getId());
            result.put("examArrangement", examArrangement);
            result.put("startTime", examRecord.getStartTime());

            return Result.ok("开始考试成功").put("data", result);

        } catch (Exception e) {
            e.printStackTrace();
            return Result.error("开始考试失败：" + e.getMessage());
        }
    }

    /**
     * 获取考试题目
     */
    @RequestMapping("getExamQuestions")
    public Result getExamQuestions(Integer examRecordId, HttpServletRequest request) {
        try {
            // 验证用户身份
            String token = extractToken(request);
            if (token == null || token.isEmpty() || jwtUtils.validateToken(token) != null) {
                return Result.error("用户未登录或登录已过期");
            }

            Integer userId = jwtUtils.getUserIdFromToken(token);

            // 获取考试记录
            ExamRecord examRecord = examRecordService.findExamRecordById(examRecordId);
            if (examRecord == null) {
                return Result.error("考试记录不存在");
            }

            // 验证考试记录归属
            if (!userId.equals(examRecord.getUserId())) {
                return Result.error("无权访问该考试记录");
            }

            // 检查考试状态
            if (examRecord.getStatus() != null && examRecord.getStatus() == 1) {
                return Result.error("考试已结束");
            }

            // 注释掉过于严格的状态检查，避免阻止正常考试过程中的答题
            /*
            if (examRecord.getExamArrangementId() != null) {
                ExamArrangement examArrangement = examArrangementService.findExamArrangementWithPaperById(examRecord.getExamArrangementId());
                if (examArrangement != null) {
                    Integer arrangementStatus = examArrangement.getStatus();
                    if (arrangementStatus != null && arrangementStatus != 1) {
                        if (arrangementStatus == 2) {
                            return Result.error("考试已结束，无法继续答题");
                        } else if (arrangementStatus == 0) {
                            return Result.error("考试尚未开始，无法继续答题");
                        }
                    }
                }
            }
            */

            // 检查考试时间是否超时 - 使用改进的时间计算逻辑
            boolean isTimeExpired = false;
            try {
                if (examRecord.getExamArrangementId() != null) {
                    // 优先使用考试安排的结束时间
                    ExamArrangement examArrangement = examArrangementService.findExamArrangementWithPaperById(examRecord.getExamArrangementId());
                    if (examArrangement != null && examArrangement.getEndTime() != null) {
                        long currentTime = new Date().getTime();
                        long endTime = examArrangement.getEndTime().getTime();
                        if (currentTime > endTime) {
                            isTimeExpired = true;
                        }
                    }
                }

                // 备用方案：基于考试记录的开始时间和时长
                if (!isTimeExpired && examRecord.getStartTime() != null && examRecord.getTotalTime() != null) {
                    long elapsedMinutes = (new Date().getTime() - examRecord.getStartTime().getTime()) / (1000 * 60);
                    if (elapsedMinutes > examRecord.getTotalTime()) {
                        isTimeExpired = true;
                    }
                }
            } catch (Exception e) {
                System.err.println("检查考试时间失败: " + e.getMessage());
                // 如果检查失败，不认为时间过期，允许继续考试
                isTimeExpired = false;
            }

            if (isTimeExpired) {
                // 自动标记考试为结束状态
                examRecord.setStatus(1);
                examRecord.setEndTime(new Date());
                examRecordService.updateExamRecord(examRecord);
                return Result.error("考试时间已到，考试已自动提交");
            }

            // 获取试卷题目
            Paper paper = paperService.findPaperById(examRecord.getPaperId());
            if (paper == null) {
                return Result.error("试卷不存在");
            }

            List<Question> questions = questionService.findQuestionsByPaperId(paper.getId());

            // 获取用户已保存的答案
            List<UserAnswer> userAnswers = userAnswerService.findUserAnswersByExamRecordId(examRecordId);

            Map<String, Object> result = new HashMap<>();
            result.put("examRecord", examRecord);
            result.put("paper", paper); // 返回试卷对象，用于显示试卷信息
            result.put("questions", questions);
            result.put("userAnswers", userAnswers);

            // 如果是正式考试（有考试安排），也返回考试安排信息
            if (examRecord.getExamArrangementId() != null) {
                ExamArrangement examArrangement = examArrangementService.findExamArrangementWithPaperById(examRecord.getExamArrangementId());
                if (examArrangement != null) {
                    result.put("examArrangement", examArrangement);
                }
            }

            // 计算剩余时间（基于考试安排的结束时间）
            try {
                double remainingMinutes = 0;
                boolean hasValidTime = false;
                Date currentTime = new Date();

                System.out.println("=== 时间计算调试信息 ===");
                System.out.println("考试记录ID: " + examRecord.getId());
                System.out.println("考试安排ID: " + examRecord.getExamArrangementId());
                System.out.println("考试记录开始时间: " + examRecord.getStartTime());
                System.out.println("考试记录时长: " + examRecord.getTotalTime() + " 分钟");
                System.out.println("当前时间: " + currentTime);

                // 优先使用考试安排的结束时间（这是正确的做法）
                if (examRecord.getExamArrangementId() != null) {
                    System.out.println("🔍 正在查找考试安排信息...");
                    // 使用带试卷信息的方法，确保完整的考试安排信息
                    ExamArrangement examArrangement = examArrangementService.findExamArrangementWithPaperById(examRecord.getExamArrangementId());
                    System.out.println("考试安排信息: " + (examArrangement != null ? "找到" : "未找到"));

                    if (examArrangement != null) {
                        System.out.println("📅 考试安排开始时间: " + examArrangement.getStartTime());
                        System.out.println("📅 考试安排结束时间: " + examArrangement.getEndTime());
                        System.out.println("⏱️ 考试安排原始时长: " + examArrangement.getTotalTime() + " 分钟");

                        // 额外验证：检查时间对象是否为null
                        System.out.println("🔍 时间对象验证:");
                        System.out.println("   startTime is null: " + (examArrangement.getStartTime() == null));
                        System.out.println("   endTime is null: " + (examArrangement.getEndTime() == null));
                        System.out.println("   startTime class: " + (examArrangement.getStartTime() != null ? examArrangement.getStartTime().getClass().getName() : "null"));
                        System.out.println("   endTime class: " + (examArrangement.getEndTime() != null ? examArrangement.getEndTime().getClass().getName() : "null"));

                        if (examArrangement.getEndTime() != null) {
                            long currentMillis = currentTime.getTime();
                            long endMillis = examArrangement.getEndTime().getTime();
                            long remainingMillis = endMillis - currentMillis;

                            // 计算考试总时长（开始时间到结束时间）
                            long totalExamDurationMillis = 0;
                            if (examArrangement.getStartTime() != null) {
                                long startMillis = examArrangement.getStartTime().getTime();
                                totalExamDurationMillis = endMillis - startMillis;
                            }

                            System.out.println("📊 时间差计算:");
                            System.out.println("   当前时间戳: " + currentMillis);
                            System.out.println("   结束时间戳: " + endMillis);
                            System.out.println("   剩余毫秒数: " + remainingMillis);
                            System.out.println("   剩余分钟数: " + (remainingMillis / (60 * 1000.0)));

                            // 额外调试：检查时区和时间格式
                            System.out.println("⏰ 时间详细分析:");
                            System.out.println("   当前时间: " + new Date(currentMillis).toString());
                            System.out.println("   结束时间: " + new Date(endMillis).toString());
                            System.out.println("   当前时间 to GMT: " + new Date(currentMillis).toGMTString());
                            System.out.println("   结束时间 to GMT: " + new Date(endMillis).toGMTString());

                            if (remainingMillis > 0) {
                                remainingMinutes = remainingMillis / (60 * 1000.0);
                                hasValidTime = true;
                                double totalDurationMinutes = totalExamDurationMillis / (60 * 1000.0);

                                System.out.println("✅ 考试总时长: " + totalDurationMinutes + " 分钟");
                                System.out.println("✅ 剩余时间: " + remainingMinutes + " 分钟");
                                System.out.println("✅ 时间计算: 当前时间(" + new Date(currentMillis) + ") 到 结束时间(" + new Date(endMillis) + ")");
                                System.out.println("🎯 使用方案: 基于考试安排结束时间的精确计算");
                            } else {
                                // 考试时间已过
                                remainingMinutes = 0;
                                hasValidTime = true;
                                System.out.println("❌ 考试时间已过，剩余时间: 0 分钟");
                                System.out.println("❌ 当前时间(" + new Date(currentMillis) + ") 已超过结束时间(" + new Date(endMillis) + ")");
                            }
                        } else {
                            System.err.println("❌ 关键问题: 考试安排没有设置结束时间！");
                            System.err.println("   请检查数据库中exam_arrangement表的endTime字段");
                        }
                    } else {
                        System.err.println("❌ 关键问题: 考试安排查找失败！");
                        System.err.println("   考试安排ID: " + examRecord.getExamArrangementId());
                        System.err.println("   请检查考试安排是否存在或数据库连接是否正常");
                    }
                } else {
                    System.err.println("❌ 关键问题: 考试记录没有关联考试安排！");
                    System.err.println("   考试记录ID: " + examRecord.getId());
                    System.err.println("   请检查exam_record表的exam_arrangement_id字段");
                }

                // 如果考试安排没有结束时间，基于考试开始时间和时长计算
                // 注意：这个方案是备用的，不推荐使用
                if (!hasValidTime && examRecord.getStartTime() != null && examRecord.getTotalTime() != null) {
                    System.out.println("🔄 🚨 使用备用方案：基于考试记录的开始时间和时长 🚨");
                    long currentMillis = currentTime.getTime();
                    long startMillis = examRecord.getStartTime().getTime();
                    long totalDurationMillis = examRecord.getTotalTime() * 60 * 1000; // 转换为毫秒
                    long endMillis = startMillis + totalDurationMillis;
                    long remainingMillis = endMillis - currentMillis;

                    System.out.println("📊 备用方案计算详情:");
                    System.out.println("   用户开始考试时间: " + new Date(startMillis));
                    System.out.println("   考试时长: " + examRecord.getTotalTime() + " 分钟");
                    System.out.println("   计算的结束时间: " + new Date(endMillis));
                    System.out.println("   剩余毫秒数: " + remainingMillis);

                    if (remainingMillis > 0) {
                        remainingMinutes = remainingMillis / (60 * 1000.0);
                        hasValidTime = true;
                        System.out.println("⚠️ 备用方案剩余时间: " + remainingMinutes + " 分钟");
                        System.err.println("🚨 重要提醒: 当前使用的是备用方案，时间计算可能不准确！");
                        System.err.println("🚨 解决方案: 请确保考试安排设置了正确的开始和结束时间");
                    } else {
                        remainingMinutes = 0;
                        hasValidTime = true;
                        System.out.println("❌ 备用方案：考试时间已过，剩余时间: 0 分钟");
                    }
                }

                // 最后的备用方案：设置默认值
                if (!hasValidTime) {
                    remainingMinutes = 120.0; // 默认2小时
                    System.err.println("🚨🚨🚨 使用最后的默认方案: " + remainingMinutes + " 分钟");
                    System.err.println("🚨 这表示所有时间计算都失败了，系统存在配置问题！");
                }

                System.out.println("最终剩余时间: " + remainingMinutes + " 分钟");
                result.put("remainingTime", remainingMinutes);

                // 计算并返回考试总时长（从考试开始时间到结束时间）
                double totalExamDuration = 0;

                // 对于模拟考试（examArrangementId为null）或没有考试安排的情况，直接使用考试记录的时长
                if (examRecord.getTotalTime() != null) {
                    totalExamDuration = examRecord.getTotalTime();
                    System.out.println("考试总时长（基于考试记录）: " + totalExamDuration + " 分钟");
                } else if (examRecord.getExamArrangementId() != null) {
                    // 正式考试：使用考试安排的开始和结束时间计算
                    ExamArrangement examArrangement = examArrangementService.findExamArrangementWithPaperById(examRecord.getExamArrangementId());
                    if (examArrangement != null && examArrangement.getStartTime() != null && examArrangement.getEndTime() != null) {
                        long startMillis = examArrangement.getStartTime().getTime();
                        long endMillis = examArrangement.getEndTime().getTime();
                        totalExamDuration = (endMillis - startMillis) / (60 * 1000.0);
                        System.out.println("考试总时长（基于考试安排）: " + totalExamDuration + " 分钟");
                    }
                }

                result.put("totalExamDuration", totalExamDuration);

            } catch (Exception e) {
                System.err.println("计算剩余时间时出错: " + e.getMessage());
                e.printStackTrace();
                // 如果计算失败，设置默认值
                result.put("remainingTime", 120.0); // 默认2小时
                result.put("totalExamDuration", 120.0); // 默认2小时
            }

            return Result.ok("获取考试题目成功").put("data", result);

        } catch (Exception e) {
            e.printStackTrace();
            return Result.error("获取考试题目失败：" + e.getMessage());
        }
    }

    /**
     * 保存考试答案
     */
    @RequestMapping("saveAnswer")
    public Result saveAnswer(Integer examRecordId, Integer questionId, String answer, HttpServletRequest request) {
        try {
            // 添加调试日志
            System.out.println("=== 保存答案调试信息 ===");
            System.out.println("examRecordId: " + examRecordId);
            System.out.println("questionId: " + questionId);
            System.out.println("answer: " + answer);
            // 验证用户身份
            String token = extractToken(request);
            if (token == null || token.isEmpty() || jwtUtils.validateToken(token) != null) {
                return Result.error("用户未登录或登录已过期");
            }

            Integer userId = jwtUtils.getUserIdFromToken(token);
            System.out.println("用户ID: " + userId);

            // 获取考试记录并验证
            System.out.println("开始查找考试记录，ID: " + examRecordId);
            ExamRecord examRecord = examRecordService.findExamRecordById(examRecordId);
            System.out.println("查找结果: " + examRecord);

            if (examRecord == null) {
                System.err.println("考试记录不存在，ID: " + examRecordId);
                return Result.error("考试记录不存在");
            }

            if (!userId.equals(examRecord.getUserId())) {
                return Result.error("无权访问该考试记录");
            }

            // 检查考试状态
            if (examRecord.getStatus() != null && examRecord.getStatus() == 1) {
                return Result.error("考试已结束，无法保存答案");
            }

            // 检查考试安排状态（仅在考试记录状态为0时检查）
            // 注释掉过于严格的状态检查，允许在考试进行中保存答案
            /*
            if (examRecord.getExamArrangementId() != null && examRecord.getStatus() == 0) {
                ExamArrangement examArrangement = examArrangementService.findExamArrangementWithPaperById(examRecord.getExamArrangementId());
                if (examArrangement != null) {
                    Integer arrangementStatus = examArrangement.getStatus();
                    if (arrangementStatus != null && arrangementStatus != 1) {
                        if (arrangementStatus == 2) {
                            return Result.error("考试已结束，无法保存答案");
                        } else if (arrangementStatus == 0) {
                            return Result.error("考试尚未开始，无法保存答案");
                        }
                    }
                }
            }
            */

            // 检查考试时间是否超时 - 使用改进的时间计算逻辑
            boolean isTimeExpired = false;
            try {
                if (examRecord.getExamArrangementId() != null) {
                    // 优先使用考试安排的结束时间
                    ExamArrangement examArrangement = examArrangementService.findExamArrangementWithPaperById(examRecord.getExamArrangementId());
                    if (examArrangement != null && examArrangement.getEndTime() != null) {
                        long currentTime = new Date().getTime();
                        long endTime = examArrangement.getEndTime().getTime();
                        if (currentTime > endTime) {
                            isTimeExpired = true;
                        }
                    }
                }

                // 备用方案：基于考试记录的开始时间和时长
                if (!isTimeExpired && examRecord.getStartTime() != null && examRecord.getTotalTime() != null) {
                    long elapsedMinutes = (new Date().getTime() - examRecord.getStartTime().getTime()) / (1000 * 60);
                    if (elapsedMinutes > examRecord.getTotalTime()) {
                        isTimeExpired = true;
                    }
                }
            } catch (Exception e) {
                System.err.println("检查考试时间失败: " + e.getMessage());
                // 如果检查失败，不认为时间过期，允许继续考试
                isTimeExpired = false;
            }

            if (isTimeExpired) {
                // 自动标记考试为结束状态
                examRecord.setStatus(1);
                examRecord.setEndTime(new Date());
                examRecordService.updateExamRecord(examRecord);
                return Result.error("考试时间已到，考试已自动提交");
            }

            // 查找是否已有答案记录
            UserAnswer existingAnswer = userAnswerService.findUserAnswer(examRecordId, questionId);

            // 获取试卷中的题目分数（从 paper_question 表）
            Integer paperId = examRecord.getPaperId();
            Integer questionScoreFromPaper = null;
            if (paperId != null) {
                List<PaperQuestion> paperQuestions = paperQuestionService.findPaperQuestionsByPaperId(paperId);
                if (paperQuestions != null) {
                    for (PaperQuestion pq : paperQuestions) {
                        if (questionId.equals(pq.getQuestionId())) {
                            questionScoreFromPaper = pq.getScore();
                            break;
                        }
                    }
                }
                System.out.println("从 paper_question 获取题目分数: paperId=" + paperId + ", questionId=" + questionId + ", score=" + questionScoreFromPaper);
            }
            // 如果找不到，使用默认值 10
            if (questionScoreFromPaper == null) {
                questionScoreFromPaper = 10;
                System.out.println("使用默认题目分数: " + questionScoreFromPaper);
            }

            if (existingAnswer != null) {
                // 更新已有答案
                System.out.println("更新已有答案，existingAnswer ID: " + existingAnswer.getId());
                existingAnswer.setUserAnswer(answer);
                existingAnswer.setUpdateTime(new Date());

                // 获取题目信息，更新正确答案、题目分值等
                Question question = questionService.findQuestionById(questionId);
                if (question != null) {
                    String correctAnswer = question.getAnswer();
                    existingAnswer.setCorrectAnswer(correctAnswer);
                    // 使用从 paper_question 获取的分数
                    existingAnswer.setQuestionScore(questionScoreFromPaper);

                    // 判断答案是否正确
                    if (answer != null && correctAnswer != null) {
                        boolean isCorrect = false;
                        Integer questionType = question.getType();

                        if (questionType != null) {
                            switch (questionType) {
                                case 1: // 单选题
                                case 3: // 判断题
                                    isCorrect = correctAnswer.trim().equals(answer.trim());
                                    break;
                                case 2: // 多选题
                                    isCorrect = compareMultiChoiceAnswers(correctAnswer, answer);
                                    break;
                                default:
                                    isCorrect = correctAnswer.trim().equals(answer.trim());
                                    break;
                            }
                        }

                        existingAnswer.setIsCorrect(isCorrect ? 1 : 0);

                        // 设置得分：使用从 paper_question 获取的分数
                        if (isCorrect) {
                            existingAnswer.setScore(questionScoreFromPaper);
                        } else {
                            existingAnswer.setScore(0);
                        }
                    } else {
                        existingAnswer.setIsCorrect(0);
                        existingAnswer.setScore(0);
                    }
                }

                int updateResult = userAnswerService.updateUserAnswer(existingAnswer);
                System.out.println("更新结果: " + updateResult);
            } else {
                // 创建新答案记录
                System.out.println("创建新答案记录");
                UserAnswer userAnswer = new UserAnswer();
                userAnswer.setExamRecordId(examRecordId);
                userAnswer.setQuestionId(questionId);
                userAnswer.setUserAnswer(answer);
                userAnswer.setCreateTime(new Date());
                userAnswer.setUpdateTime(new Date());

                // 获取题目信息，设置正确答案、题目分值等
                Question question = questionService.findQuestionById(questionId);
                if (question != null) {
                    String correctAnswer = question.getAnswer();
                    userAnswer.setCorrectAnswer(correctAnswer);
                    // 使用从 paper_question 获取的分数
                    userAnswer.setQuestionScore(questionScoreFromPaper);

                    // 判断答案是否正确
                    if (answer != null && correctAnswer != null) {
                        boolean isCorrect = false;
                        Integer questionType = question.getType();

                        if (questionType != null) {
                            switch (questionType) {
                                case 1: // 单选题
                                case 3: // 判断题
                                    isCorrect = correctAnswer.trim().equals(answer.trim());
                                    break;
                                case 2: // 多选题
                                    isCorrect = compareMultiChoiceAnswers(correctAnswer, answer);
                                    break;
                                default:
                                    isCorrect = correctAnswer.trim().equals(answer.trim());
                                    break;
                            }
                        }

                        userAnswer.setIsCorrect(isCorrect ? 1 : 0);

                        // 设置得分：使用从 paper_question 获取的分数
                        if (isCorrect) {
                            userAnswer.setScore(questionScoreFromPaper);
                        } else {
                            userAnswer.setScore(0);
                        }
                    } else {
                        userAnswer.setIsCorrect(0);
                        userAnswer.setScore(0);
                    }
                }

                int addResult = userAnswerService.addUserAnswer(userAnswer);
                System.out.println("添加结果: " + addResult);
            }

            return Result.ok("保存答案成功");

        } catch (Exception e) {
            e.printStackTrace();
            return Result.error("保存答案失败：" + e.getMessage());
        }
    }

    /**
     * 提交考试
     */
    @RequestMapping("submitExam")
    public Result submitExam(@RequestBody Map<String, Object> requestData, HttpServletRequest request) {
        Integer examRecordId = null;
        if (requestData != null && requestData.containsKey("examRecordId")) {
            Object idObj = requestData.get("examRecordId");
            if (idObj instanceof Integer) {
                examRecordId = (Integer) idObj;
            } else if (idObj instanceof String) {
                examRecordId = Integer.parseInt((String) idObj);
            }
        }

        if (examRecordId == null) {
            System.out.println("提交考试失败：考试记录ID不能为空");
            return Result.error("考试记录ID不能为空");
        }

        System.out.println("=== 开始提交考试 ===");
        System.out.println("考试记录ID: " + examRecordId);
        System.out.println("请求体数据: " + requestData);

        try {
            // 验证用户身份
            String token = extractToken(request);
            if (token == null || token.isEmpty() || jwtUtils.validateToken(token) != null) {
                return Result.error("用户未登录或登录已过期");
            }

            Integer userId = jwtUtils.getUserIdFromToken(token);
            System.out.println("用户ID: " + userId);

            // 获取考试记录并验证
            System.out.println("开始查找考试记录，ID: " + examRecordId);
            ExamRecord examRecord = examRecordService.findExamRecordById(examRecordId);
            System.out.println("查找结果: " + examRecord);

            if (examRecord == null) {
                System.err.println("考试记录不存在，ID: " + examRecordId);
                return Result.error("考试记录不存在");
            }

            if (!userId.equals(examRecord.getUserId())) {
                return Result.error("无权访问该考试记录");
            }

            // 检查考试状态
            if (examRecord.getStatus() != null && examRecord.getStatus() == 1) {
                return Result.error("考试已结束，无需重复提交");
            }

            // 获取试卷题目和标准答案
            List<Question> questions = questionService.findQuestionsByPaperId(examRecord.getPaperId());
            if (questions == null || questions.isEmpty()) {
                return Result.error("试卷题目不存在");
            }

            // 获取用户答案
            List<UserAnswer> userAnswers = userAnswerService.findUserAnswersByExamRecordId(examRecordId);

            // 计算得分
            int totalScore = calculateExamScore(questions, userAnswers, userId);

            // 计算实际用时和题目数量
            Date currentTime = new Date();
            int timeUsedSeconds = 0;
            int questionCount = questions.size();
            int correctCount = 0;

            if (examRecord.getStartTime() != null) {
                timeUsedSeconds = (int) ((currentTime.getTime() - examRecord.getStartTime().getTime()) / 1000);
            }

            // 计算正确题目数量
            for (Question question : questions) {
                Integer questionId = question.getId();
                String correctAnswer = question.getAnswer();

                // 查找用户对该题的答案
                UserAnswer userAnswer = userAnswers.stream()
                        .filter(answer -> questionId.equals(answer.getQuestionId()))
                        .findFirst()
                        .orElse(null);

                if (userAnswer != null && userAnswer.getUserAnswer() != null) {
                    String userAnswerStr = userAnswer.getUserAnswer().trim();

                    // 根据题目类型判断答案是否正确
                    boolean isCorrect = false;
                    Integer questionType = question.getType();

                    if (questionType != null) {
                        switch (questionType) {
                            case 1: // 单选题
                            case 3: // 判断题
                                isCorrect = correctAnswer.equals(userAnswerStr);
                                break;
                            case 2: // 多选题
                                isCorrect = compareMultiChoiceAnswers(correctAnswer, userAnswerStr);
                                break;
                            default:
                                isCorrect = correctAnswer.equals(userAnswerStr);
                                break;
                        }
                    }

                    if (isCorrect) {
                        correctCount++;
                    }
                }
            }

            System.out.println("=== 考试统计信息 ===");
            System.out.println("开始时间: " + examRecord.getStartTime());
            System.out.println("结束时间: " + currentTime);
            System.out.println("实际用时: " + timeUsedSeconds + "秒 (" + Math.round(timeUsedSeconds / 60.0) + "分钟)");
            System.out.println("题目总数: " + questionCount);
            System.out.println("正确题数: " + correctCount);
            System.out.println("错误题数: " + (questionCount - correctCount));
            System.out.println("正确率: " + (questionCount > 0 ? Math.round((double) correctCount / questionCount * 100) : 0) + "%");

            // 更新考试记录
            examRecord.setUserScore(totalScore);
            examRecord.setScore(totalScore); // 兼容字段
            examRecord.setStatus(1); // 已完成
            examRecord.setEndTime(currentTime);
            examRecord.setTimeUsed(timeUsedSeconds); // 实际用时(秒)
            examRecord.setQuestionCount(questionCount); // 题目总数
            examRecord.setCorrectCount(correctCount); // 正确题数

            System.out.println("更新考试记录 - 用时: " + timeUsedSeconds + "秒, 题目数: " + questionCount + ", 正确数: " + correctCount);
            examRecordService.updateExamRecord(examRecord);

            // 如果是模拟考试（examType == 2），将试卷状态从草稿转为正式
            if (examRecord.getExamType() != null && examRecord.getExamType() == 2) {
                Paper paper = paperService.findPaperById(examRecord.getPaperId());
                if (paper != null && paper.getStatus() != null && paper.getStatus() == 0) {
                    paper.setStatus(1); // 转为正式状态
                    paper.setUpdateTime(new Date());
                    int updateResult = paperService.updatePaper(paper);
                    if (updateResult > 0) {
                        System.out.println("模拟考试提交后，试卷状态已从草稿转为正式，试卷ID: " + paper.getId());
                    }
                }
            }

            // 保存成绩到 Score 表（包括正式考试和模拟考试）
            try {
                com.course.c202301020241.model.Score existingScore = null;

                // 对于正式考试，根据用户ID和考试安排ID查找已有成绩
                if (examRecord.getExamArrangementId() != null) {
                    existingScore = scoreService.findScoreByUserIdAndExamArrangementId(userId, examRecord.getExamArrangementId());
                } else {
                    // 对于模拟考试，根据用户ID和创建时间查找最近的成绩记录（避免重复添加）
                    List<com.course.c202301020241.model.Score> userScores = scoreService.findScoresByUserId(userId);
                    Date recentThreshold = new Date(System.currentTimeMillis() - 5 * 60 * 1000); // 5分钟内
                    for (com.course.c202301020241.model.Score s : userScores) {
                        if (s.getExamArrangementId() == null && s.getCreateTime() != null && s.getCreateTime().after(recentThreshold)) {
                            existingScore = s;
                            break;
                        }
                    }
                }

                if (existingScore == null) {
                    // 创建新成绩记录
                    com.course.c202301020241.model.Score score = new com.course.c202301020241.model.Score();
                    score.setUserId(userId);
                    score.setExamArrangementId(examRecord.getExamArrangementId()); // 模拟考试为null
                    score.setScore((double) totalScore);
                    score.setStatus(1); // 已发布
                    score.setCreateTime(new Date());
                    score.setUpdateTime(new Date());

                    boolean addResult = scoreService.addScore(score);
                    if (addResult) {
                        String examInfo = examRecord.getExamArrangementId() != null ?
                            "考试安排ID: " + examRecord.getExamArrangementId() : "模拟考试";
                        System.out.println("成绩保存成功 - 用户ID: " + userId + ", " + examInfo + ", 成绩: " + totalScore);
                    } else {
                        String examInfo = examRecord.getExamArrangementId() != null ?
                            "考试安排ID: " + examRecord.getExamArrangementId() : "模拟考试";
                        System.err.println("成绩保存失败 - 用户ID: " + userId + ", " + examInfo);
                    }
                } else {
                    // 更新已有成绩记录
                    existingScore.setScore((double) totalScore);
                    existingScore.setUpdateTime(new Date());

                    boolean updateResult = scoreService.updateScore(existingScore);
                    if (updateResult) {
                        String examInfo = examRecord.getExamArrangementId() != null ?
                            "考试安排ID: " + examRecord.getExamArrangementId() : "模拟考试";
                        System.out.println("成绩更新成功 - 用户ID: " + userId + ", " + examInfo + ", 成绩: " + totalScore);
                    } else {
                        String examInfo = examRecord.getExamArrangementId() != null ?
                            "考试安排ID: " + examRecord.getExamArrangementId() : "模拟考试";
                        System.err.println("成绩更新失败 - 用户ID: " + userId + ", " + examInfo);
                    }
                }
            } catch (Exception e) {
                System.err.println("保存成绩时出错: " + e.getMessage());
                e.printStackTrace();
                // 不影响考试提交，仅记录错误
            }

            Map<String, Object> result = new HashMap<>();
            result.put("examRecord", examRecord);
            result.put("totalScore", totalScore);
            result.put("passStatus", totalScore >= examRecord.getTotalScore() * 0.6 ? "通过" : "未通过");

            // 添加详细的统计信息
            Map<String, Object> statistics = new HashMap<>();
            statistics.put("timeUsed", timeUsedSeconds); // 用时(秒)
            statistics.put("timeUsedMinutes", Math.round(timeUsedSeconds / 60.0)); // 用时(分钟)
            statistics.put("questionCount", questionCount); // 题目总数
            statistics.put("correctCount", correctCount); // 正确题数
            statistics.put("wrongCount", questionCount - correctCount); // 错误题数
            statistics.put("accuracyPercentage", questionCount > 0 ?
                           Math.round((double) correctCount / questionCount * 100) : 0); // 正确率

            result.put("statistics", statistics);

            // 记录完成考试日志
            String username = jwtUtils.getUsernameFromToken(token);
            operationLogService.logSuccess(userId, username, "EXAM", "考试", "完成考试", examRecordId, examRecord.getPaperName());

            return Result.ok("考试提交成功").put("data", result);

        } catch (Exception e) {
            e.printStackTrace();
            return Result.error("考试提交失败：" + e.getMessage());
        }
    }

    /**
     * 计算考试得分
     */
    private int calculateExamScore(List<Question> questions, List<UserAnswer> userAnswers, Integer userId) {
        int totalScore = 0;
        int correctCount = 0;
        int answeredCount = 0;

        System.out.println("=== 开始计算考试分数 ===");
        System.out.println("题目总数: " + questions.size());
        System.out.println("用户答案数: " + userAnswers.size());

        for (Question question : questions) {
            Integer questionId = question.getId();
            String correctAnswer = question.getAnswer(); // 来自questionInfo表的answer字段
            Integer score = question.getScore();

            System.out.println("题目ID: " + questionId + ", 分值: " + score + ", 正确答案: " + correctAnswer);

            // 查找用户对该题的答案
            UserAnswer userAnswer = userAnswers.stream()
                    .filter(answer -> questionId.equals(answer.getQuestionId()))
                    .findFirst()
                    .orElse(null);

            if (userAnswer != null && userAnswer.getUserAnswer() != null) {
                String userAnswerStr = userAnswer.getUserAnswer().trim();
                answeredCount++;
                System.out.println("用户答案: " + userAnswerStr);

                // 根据题目类型判断答案是否正确
                boolean isCorrect = false;
                Integer questionType = question.getType();

                if (questionType != null) {
                    switch (questionType) {
                        case 1: // 单选题
                        case 3: // 判断题
                            isCorrect = correctAnswer.equals(userAnswerStr);
                            break;
                        case 2: // 多选题
                            // 多选题需要完全匹配（顺序可能不同）
                            isCorrect = compareMultiChoiceAnswers(correctAnswer, userAnswerStr);
                            break;
                        default:
                            isCorrect = correctAnswer.equals(userAnswerStr);
                            break;
                    }
                }

                System.out.println("答题结果: " + (isCorrect ? "正确" : "错误"));

                if (isCorrect) {
                    correctCount++;
                    if (score != null) {
                        totalScore += score;
                        System.out.println("获得分数: +" + score + ", 当前总分: " + totalScore);
                    } else {
                        System.out.println("警告: 题目分值为null!");
                    }
                } else {
                    // 答错题目，自动添加到错题本
                    addToWrongBook(userId, questionId);
                }
            } else {
                System.out.println("未答题");
            }
        }

        System.out.println("=== 评分统计 ===");
        System.out.println("答题总数: " + answeredCount);
        System.out.println("正确题数: " + correctCount);
        System.out.println("错误题数: " + (answeredCount - correctCount));
        System.out.println("最终总分: " + totalScore);
        System.out.println("==================");

        return totalScore;
    }

    /**
     * 比较多选题答案
     */
    private boolean compareMultiChoiceAnswers(String correctAnswer, String userAnswer) {
        if (correctAnswer == null || userAnswer == null) {
            System.out.println("多选题比较失败：答案为空");
            return false;
        }

        // 去除前后空格并转换为大写
        String cleanCorrectAnswer = correctAnswer.trim().toUpperCase();
        String cleanUserAnswer = userAnswer.trim().toUpperCase();

        System.out.println("=== 多选题答案比较 ===");
        System.out.println("标准答案: " + cleanCorrectAnswer);
        System.out.println("用户答案: " + cleanUserAnswer);

        // 使用改进的解析方法：同时处理逗号分隔和连续字符格式
        java.util.Set<String> correctSet = parseAnswerOptions(cleanCorrectAnswer);
        java.util.Set<String> userSet = parseAnswerOptions(cleanUserAnswer);

        boolean isCorrect = correctSet.equals(userSet);

        System.out.println("解析后标准答案Set: " + correctSet);
        System.out.println("解析后用户答案Set: " + userSet);
        System.out.println("比较结果: " + (isCorrect ? "正确" : "错误"));
        System.out.println("========================");

        return isCorrect;
    }

    /**
     * 解析多选题答案选项，支持多种格式：
     * - "A,B" 或 "A, B" (逗号分隔)
     * - "AB" (连续字符)
     * - "A B" (空格分隔)
     * - "A、B" (中文顿号分隔)
     */
    private java.util.Set<String> parseAnswerOptions(String answer) {
        java.util.Set<String> options = new java.util.HashSet<>();

        if (answer == null || answer.trim().isEmpty()) {
            return options;
        }

        String cleanAnswer = answer.trim().toUpperCase();

        // 首先尝试按逗号分割
        if (cleanAnswer.contains(",")) {
            String[] parts = cleanAnswer.split(",");
            for (String part : parts) {
                String trimmedPart = part.trim();
                if (!trimmedPart.isEmpty() && isValidOption(trimmedPart)) {
                    options.add(trimmedPart);
                }
            }
        }
        // 其次尝试按中文顿号分割
        else if (cleanAnswer.contains("、")) {
            String[] parts = cleanAnswer.split("、");
            for (String part : parts) {
                String trimmedPart = part.trim();
                if (!trimmedPart.isEmpty() && isValidOption(trimmedPart)) {
                    options.add(trimmedPart);
                }
            }
        }
        // 其次尝试按空格分割
        else if (cleanAnswer.contains(" ")) {
            String[] parts = cleanAnswer.split(" ");
            for (String part : parts) {
                String trimmedPart = part.trim();
                if (!trimmedPart.isEmpty() && isValidOption(trimmedPart)) {
                    options.add(trimmedPart);
                }
            }
        }
        // 最后尝试解析连续字符格式（如 "AB"）
        else {
            // 按单个字符解析，只保留字母A-Z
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

        // 如果是单字符，必须是A-Z
        if (option.length() == 1) {
            char c = option.charAt(0);
            return c >= 'A' && c <= 'Z';
        }

        // 多字符格式暂时不处理，只处理标准格式
        return false;
    }

    /**
     * 测试多选题评分逻辑
     */
    @RequestMapping("testMultiChoice")
    public Result testMultiChoice(@RequestBody Map<String, String> params) {
        String correctAnswer = params.get("correctAnswer");
        String userAnswer = params.get("userAnswer");

        if (correctAnswer == null || userAnswer == null) {
            return Result.error("缺少参数");
        }

        boolean isCorrect = compareMultiChoiceAnswers(correctAnswer, userAnswer);

        Map<String, Object> result = new HashMap<>();
        result.put("correctAnswer", correctAnswer);
        result.put("userAnswer", userAnswer);
        result.put("isCorrect", isCorrect);
        result.put("correctSet", parseAnswerOptions(correctAnswer.trim().toUpperCase()));
        result.put("userSet", parseAnswerOptions(userAnswer.trim().toUpperCase()));

        return Result.ok("测试完成").put("data", result);
    }

    /**
     * 获取考试状态和剩余时间
     */
    @RequestMapping("getExamStatus")
    public Result getExamStatus(Integer examRecordId, HttpServletRequest request) {
        try {
            // 验证用户身份
            String token = extractToken(request);
            if (token == null || token.isEmpty() || jwtUtils.validateToken(token) != null) {
                return Result.error("用户未登录或登录已过期");
            }

            Integer userId = jwtUtils.getUserIdFromToken(token);
            System.out.println("用户ID: " + userId);

            // 获取考试记录并验证
            System.out.println("开始查找考试记录，ID: " + examRecordId);
            ExamRecord examRecord = examRecordService.findExamRecordById(examRecordId);
            System.out.println("查找结果: " + examRecord);

            if (examRecord == null) {
                System.err.println("考试记录不存在，ID: " + examRecordId);
                return Result.error("考试记录不存在");
            }

            if (!userId.equals(examRecord.getUserId())) {
                return Result.error("无权访问该考试记录");
            }

            Map<String, Object> result = new HashMap<>();
            result.put("status", examRecord.getStatus());
            result.put("startTime", examRecord.getStartTime());
            result.put("totalTime", examRecord.getTotalTime());

            // 计算剩余时间
            if (examRecord.getStartTime() != null && examRecord.getTotalTime() != null &&
                (examRecord.getStatus() == null || examRecord.getStatus() == 0)) {
                long elapsedMinutes = (new Date().getTime() - examRecord.getStartTime().getTime()) / (1000 * 60);
                long remainingMinutes = examRecord.getTotalTime() - elapsedMinutes;
                result.put("remainingTime", Math.max(0, remainingMinutes));
                result.put("isOvertime", remainingMinutes <= 0);
            }

            return Result.ok("获取考试状态成功").put("data", result);

        } catch (Exception e) {
            e.printStackTrace();
            return Result.error("获取考试状态失败：" + e.getMessage());
        }
    }

    /**
     * 批量保存考试进度（用于自动保存）
     */
    @RequestMapping("saveExamProgress")
    public Result saveExamProgress(@RequestBody Map<String, Object> requestData, HttpServletRequest request) {
        try {
            // 验证用户身份
            String token = extractToken(request);
            if (token == null || token.isEmpty() || jwtUtils.validateToken(token) != null) {
                return Result.error("用户未登录或登录已过期");
            }

            Integer userId = jwtUtils.getUserIdFromToken(token);

            // 解析请求数据
            Integer examRecordId = null;
            @SuppressWarnings("unchecked")
            java.util.Map<String, String> answers = new java.util.HashMap<>();

            if (requestData != null) {
                Object examRecordIdObj = requestData.get("examRecordId");
                if (examRecordIdObj instanceof Integer) {
                    examRecordId = (Integer) examRecordIdObj;
                } else if (examRecordIdObj instanceof String) {
                    examRecordId = Integer.parseInt((String) examRecordIdObj);
                }

                Object answersObj = requestData.get("answers");
                if (answersObj instanceof Map) {
                    @SuppressWarnings("unchecked")
                    Map<String, Object> answersMap = (Map<String, Object>) answersObj;
                    for (Map.Entry<String, Object> entry : answersMap.entrySet()) {
                        if (entry.getValue() != null) {
                            answers.put(entry.getKey(), entry.getValue().toString());
                        }
                    }
                }
            }

            if (examRecordId == null) {
                return Result.error("考试记录ID不能为空");
            }

            // 获取考试记录并验证
            ExamRecord examRecord = examRecordService.findExamRecordById(examRecordId);
            if (examRecord == null) {
                return Result.error("考试记录不存在");
            }

            if (!userId.equals(examRecord.getUserId())) {
                return Result.error("无权访问该考试记录");
            }

            // 检查考试状态
            if (examRecord.getStatus() != null && examRecord.getStatus() == 1) {
                return Result.error("考试已结束，无法保存进度");
            }

            // 检查考试时间是否超时 - 使用改进的时间计算逻辑
            boolean isTimeExpired = false;
            try {
                if (examRecord.getExamArrangementId() != null) {
                    // 优先使用考试安排的结束时间
                    ExamArrangement examArrangement = examArrangementService.findExamArrangementWithPaperById(examRecord.getExamArrangementId());
                    if (examArrangement != null && examArrangement.getEndTime() != null) {
                        long currentTime = new Date().getTime();
                        long endTime = examArrangement.getEndTime().getTime();
                        if (currentTime > endTime) {
                            isTimeExpired = true;
                        }
                    }
                }

                // 备用方案：基于考试记录的开始时间和时长
                if (!isTimeExpired && examRecord.getStartTime() != null && examRecord.getTotalTime() != null) {
                    long elapsedMinutes = (new Date().getTime() - examRecord.getStartTime().getTime()) / (1000 * 60);
                    if (elapsedMinutes > examRecord.getTotalTime()) {
                        isTimeExpired = true;
                    }
                }
            } catch (Exception e) {
                System.err.println("检查考试时间失败: " + e.getMessage());
                // 如果检查失败，不认为时间过期，允许继续考试
                isTimeExpired = false;
            }

            if (isTimeExpired) {
                // 自动标记考试为结束状态
                examRecord.setStatus(1);
                examRecord.setEndTime(new Date());
                examRecordService.updateExamRecord(examRecord);
                return Result.error("考试时间已到，考试已自动提交");
            }

            // 批量保存答案
            int savedCount = 0;
            int updatedCount = 0;

            // 获取试卷ID，用于从 paper_question 表获取题目分数
            Integer paperId = examRecord.getPaperId();

            // 预先获取试卷的所有题目分数（提高性能）
            Map<Integer, Integer> paperQuestionScores = new HashMap<>();
            if (paperId != null) {
                List<PaperQuestion> paperQuestions = paperQuestionService.findPaperQuestionsByPaperId(paperId);
                if (paperQuestions != null) {
                    for (PaperQuestion pq : paperQuestions) {
                        paperQuestionScores.put(pq.getQuestionId(), pq.getScore());
                    }
                }
            }

            for (Map.Entry<String, String> entry : answers.entrySet()) {
                try {
                    Integer questionId = Integer.parseInt(entry.getKey());
                    String answer = entry.getValue();

                    if (answer == null || answer.trim().isEmpty()) {
                        continue; // 跳过空答案
                    }

                    // 查找是否已有答案记录
                    UserAnswer existingAnswer = userAnswerService.findUserAnswer(examRecordId, questionId);

                    // 获取试卷中的题目分数（从预加载的 Map 中获取）
                    Integer questionScoreFromPaper = paperQuestionScores.get(questionId);
                    if (questionScoreFromPaper == null) {
                        questionScoreFromPaper = 10;  // 默认值
                    }

                    // 获取题目信息
                    Question question = questionService.findQuestionById(questionId);
                    String correctAnswer = question != null ? question.getAnswer() : null;

                    if (existingAnswer != null) {
                        // 更新已有答案
                        existingAnswer.setUserAnswer(answer);
                        existingAnswer.setUpdateTime(new Date());

                        if (question != null) {
                            existingAnswer.setCorrectAnswer(correctAnswer);
                            // 使用从 paper_question 获取的分数
                            existingAnswer.setQuestionScore(questionScoreFromPaper);

                            // 判断答案是否正确
                            boolean isCorrect = false;
                            if (answer != null && correctAnswer != null && question.getType() != null) {
                                switch (question.getType()) {
                                    case 1: // 单选题
                                    case 3: // 判断题
                                        isCorrect = correctAnswer.trim().equals(answer.trim());
                                        break;
                                    case 2: // 多选题
                                        isCorrect = compareMultiChoiceAnswers(correctAnswer, answer);
                                        break;
                                    default:
                                        isCorrect = correctAnswer.trim().equals(answer.trim());
                                        break;
                                }
                            }

                            existingAnswer.setIsCorrect(isCorrect ? 1 : 0);
                            // 使用从 paper_question 获取的分数
                            existingAnswer.setScore(isCorrect ? questionScoreFromPaper : 0);
                        }

                        int updateResult = userAnswerService.updateUserAnswer(existingAnswer);
                        if (updateResult > 0) {
                            updatedCount++;
                        }
                    } else {
                        // 创建新答案记录
                        UserAnswer userAnswer = new UserAnswer();
                        userAnswer.setExamRecordId(examRecordId);
                        userAnswer.setQuestionId(questionId);
                        userAnswer.setUserAnswer(answer);
                        userAnswer.setCreateTime(new Date());
                        userAnswer.setUpdateTime(new Date());

                        if (question != null) {
                            userAnswer.setCorrectAnswer(correctAnswer);
                            // 使用从 paper_question 获取的分数
                            userAnswer.setQuestionScore(questionScoreFromPaper);

                            // 判断答案是否正确
                            boolean isCorrect = false;
                            if (answer != null && correctAnswer != null && question.getType() != null) {
                                switch (question.getType()) {
                                    case 1: // 单选题
                                    case 3: // 判断题
                                        isCorrect = correctAnswer.trim().equals(answer.trim());
                                        break;
                                    case 2: // 多选题
                                        isCorrect = compareMultiChoiceAnswers(correctAnswer, answer);
                                        break;
                                    default:
                                        isCorrect = correctAnswer.trim().equals(answer.trim());
                                        break;
                                }
                            }

                            userAnswer.setIsCorrect(isCorrect ? 1 : 0);
                            // 使用从 paper_question 获取的分数
                            userAnswer.setScore(isCorrect ? questionScoreFromPaper : 0);
                        }

                        int addResult = userAnswerService.addUserAnswer(userAnswer);
                        if (addResult > 0) {
                            savedCount++;
                        }
                    }
                } catch (NumberFormatException e) {
                    System.err.println("无效的题目ID: " + entry.getKey());
                    // 继续处理其他答案
                }
            }

            Map<String, Object> result = new HashMap<>();
            result.put("savedCount", savedCount);
            result.put("updatedCount", updatedCount);
            result.put("totalCount", savedCount + updatedCount);
            result.put("timestamp", new Date());

            return Result.ok("考试进度保存成功").put("data", result);

        } catch (Exception e) {
            e.printStackTrace();
            return Result.error("保存考试进度失败：" + e.getMessage());
        }
    }

    /**
     * 获取考试详细结果
     */
    @RequestMapping("getExamResultDetail")
    public Result getExamResultDetail(Integer examRecordId, HttpServletRequest request) {
        try {
            // 验证用户身份
            String token = extractToken(request);
            if (token == null || token.isEmpty() || jwtUtils.validateToken(token) != null) {
                return Result.error("用户未登录或登录已过期");
            }

            Integer userId = jwtUtils.getUserIdFromToken(token);
            System.out.println("用户ID: " + userId);

            // 获取考试记录并验证
            System.out.println("开始查找考试记录，ID: " + examRecordId);
            ExamRecord examRecord = examRecordService.findExamRecordById(examRecordId);
            System.out.println("查找结果: " + examRecord);

            if (examRecord == null) {
                System.err.println("考试记录不存在，ID: " + examRecordId);
                return Result.error("考试记录不存在");
            }

            if (!userId.equals(examRecord.getUserId())) {
                return Result.error("无权访问该考试记录");
            }

            // 检查考试是否已完成
            if (examRecord.getStatus() == null || examRecord.getStatus() != 1) {
                return Result.error("考试尚未结束，无法查看结果");
            }

            // 获取试卷题目和用户答案
            List<Question> questions = questionService.findQuestionsByPaperId(examRecord.getPaperId());
            List<UserAnswer> userAnswers = userAnswerService.findUserAnswersByExamRecordId(examRecordId);

            // 构建详细结果数据
            List<Map<String, Object>> questionResults = new ArrayList<>();

            for (Question question : questions) {
                Map<String, Object> questionResult = new HashMap<>();

                // 基本信息
                questionResult.put("id", question.getId());
                questionResult.put("type", question.getType());
                questionResult.put("content", question.getContent());
                questionResult.put("options", question.getOptions());
                questionResult.put("score", question.getScore());
                // 解析字段，如果questionInfo存在则使用analysis字段，否则为空
                String explanation = "";
                if (question.getQuestionInfo() != null && question.getQuestionInfo().getAnalysis() != null) {
                    explanation = question.getQuestionInfo().getAnalysis();
                }
                questionResult.put("explanation", explanation);

                // 正确答案
                questionResult.put("correctAnswer", question.getAnswer());

                // 用户答案
                String userAnswer = "";
                for (UserAnswer ua : userAnswers) {
                    if (question.getId().equals(ua.getQuestionId())) {
                        userAnswer = ua.getUserAnswer() != null ? ua.getUserAnswer() : "";
                        break;
                    }
                }
                questionResult.put("userAnswer", userAnswer);

                // 判断是否正确
                boolean isCorrect = false;
                Integer questionType = question.getType();
                String correctAnswer = question.getAnswer();

                if (correctAnswer != null && userAnswer != null) {
                    switch (questionType) {
                        case 1: // 单选题
                        case 3: // 判断题
                            isCorrect = correctAnswer.equals(userAnswer);
                            break;
                        case 2: // 多选题
                            isCorrect = compareMultiChoiceAnswers(correctAnswer, userAnswer);
                            break;
                        default:
                            isCorrect = correctAnswer.equals(userAnswer);
                            break;
                    }
                }
                questionResult.put("isCorrect", isCorrect);

                // 实际得分
                int actualScore = (isCorrect && question.getScore() != null) ? question.getScore() : 0;
                questionResult.put("actualScore", actualScore);

                questionResults.add(questionResult);
            }

            // 构建返回数据
            Map<String, Object> result = new HashMap<>();
            result.put("examRecord", examRecord);
            result.put("totalScore", examRecord.getUserScore());
            result.put("passStatus", examRecord.getUserScore() >= examRecord.getTotalScore() * 0.6 ? "通过" : "未通过");
            result.put("questions", questionResults);

            // 如果是正式考试（有考试安排），也返回考试安排信息
            if (examRecord.getExamArrangementId() != null) {
                ExamArrangement examArrangement = examArrangementService.findExamArrangementWithPaperById(examRecord.getExamArrangementId());
                if (examArrangement != null) {
                    result.put("examArrangement", examArrangement);
                }
            }

            // 统计信息
            int correctCount = 0;
            int totalScore = 0;
            for (Map<String, Object> qr : questionResults) {
                if ((Boolean) qr.get("isCorrect")) {
                    correctCount++;
                }
                Integer score = (Integer) qr.get("score");
                if (score != null) {
                    totalScore += score;
                }
            }

            result.put("correctCount", correctCount);
            result.put("wrongCount", questionResults.size() - correctCount);
            result.put("accuracyPercentage", questionResults.size() > 0 ?
                       Math.round((double) correctCount / questionResults.size() * 100) : 0);

            return Result.ok("获取考试结果成功").put("data", result);

        } catch (Exception e) {
            e.printStackTrace();
            return Result.error("获取考试结果失败：" + e.getMessage());
        }
    }

    /**
     * 获取考试恢复信息
     */
    @RequestMapping("getExamResumeInfo")
    public Result getExamResumeInfo(Integer examRecordId, HttpServletRequest request) {
        try {
            // 验证用户身份
            String token = extractToken(request);
            if (token == null || token.isEmpty() || jwtUtils.validateToken(token) != null) {
                return Result.error("用户未登录或登录已过期");
            }

            Integer userId = jwtUtils.getUserIdFromToken(token);
            System.out.println("用户ID: " + userId);

            // 获取考试记录并验证
            System.out.println("开始查找考试记录，ID: " + examRecordId);
            ExamRecord examRecord = examRecordService.findExamRecordById(examRecordId);
            System.out.println("查找结果: " + examRecord);

            if (examRecord == null) {
                System.err.println("考试记录不存在，ID: " + examRecordId);
                return Result.error("考试记录不存在");
            }

            if (!userId.equals(examRecord.getUserId())) {
                return Result.error("无权访问该考试记录");
            }

            // 检查考试状态
            if (examRecord.getStatus() != null && examRecord.getStatus() == 1) {
                return Result.error("考试已结束，无法恢复");
            }

            // 获取已保存的答案
            List<UserAnswer> userAnswers = userAnswerService.findUserAnswersByExamRecordId(examRecordId);

            // 获取试卷题目总数 - 通过查询数据库获取实际的题目数量
            int totalQuestions = 0;
            try {
                List<Question> paperQuestions = questionService.findQuestionsByPaperId(examRecord.getPaperId());
                if (paperQuestions != null) {
                    totalQuestions = paperQuestions.size();
                }
            } catch (Exception e) {
                System.err.println("获取试卷题目数量失败: " + e.getMessage());
                totalQuestions = 0;
            }

            // 计算答题进度
            int answeredCount = userAnswers.size();
            int unansweredCount = totalQuestions - answeredCount;
            double progressPercentage = totalQuestions > 0 ? (double) answeredCount / totalQuestions * 100 : 0;

            // 计算剩余时间 - 统一的时间计算逻辑
            double remainingTime = 0;
            boolean hasValidTime = false;
            boolean isTimeExpired = false;
            Date currentTime = new Date();

            System.out.println("=== 恢复考试时间计算调试信息 ===");
            System.out.println("考试记录ID: " + examRecord.getId());
            System.out.println("考试安排ID: " + examRecord.getExamArrangementId());
            System.out.println("当前时间: " + currentTime);

            try {
                // 优先使用考试安排的结束时间
                if (examRecord.getExamArrangementId() != null) {
                    // 使用带试卷信息的方法，确保完整的考试安排信息
                    ExamArrangement examArrangement = examArrangementService.findExamArrangementWithPaperById(examRecord.getExamArrangementId());
                    System.out.println("考试安排信息: " + (examArrangement != null ? "找到" : "未找到"));

                    if (examArrangement != null && examArrangement.getEndTime() != null) {
                        long currentMillis = currentTime.getTime();
                        long endMillis = examArrangement.getEndTime().getTime();
                        long remainingMillis = endMillis - currentMillis;

                        // 计算考试总时长（开始时间到结束时间）
                        long totalExamDurationMillis = 0;
                        if (examArrangement.getStartTime() != null) {
                            long startMillis = examArrangement.getStartTime().getTime();
                            totalExamDurationMillis = endMillis - startMillis;
                        }

                        hasValidTime = true;
                        isTimeExpired = (currentMillis > endMillis);

                        if (remainingMillis > 0) {
                            remainingTime = remainingMillis / (60 * 1000.0);
                            double totalDurationMinutes = totalExamDurationMillis / (60 * 1000.0);
                            System.out.println("✓ 考试总时长: " + totalDurationMinutes + " 分钟");
                            System.out.println("✓ 剩余时间: " + remainingTime + " 分钟");
                            System.out.println("✓ 时间计算: 当前时间(" + new Date(currentMillis) + ") 到 结束时间(" + new Date(endMillis) + ")");
                        } else {
                            remainingTime = 0;
                            System.out.println("✗ 考试时间已过，剩余时间: 0 分钟");
                            System.out.println("✗ 当前时间(" + new Date(currentMillis) + ") 已超过结束时间(" + new Date(endMillis) + ")");
                        }
                    } else {
                        System.out.println("⚠ 考试安排没有设置结束时间");
                    }
                }

                // 备用方案：基于考试记录的开始时间和时长
                if (!hasValidTime && examRecord.getStartTime() != null && examRecord.getTotalTime() != null) {
                    long currentMillis = currentTime.getTime();
                    long startMillis = examRecord.getStartTime().getTime();
                    long totalDurationMillis = examRecord.getTotalTime() * 60 * 1000;
                    long endMillis = startMillis + totalDurationMillis;
                    long remainingMillis = endMillis - currentMillis;

                    hasValidTime = true;
                    isTimeExpired = (currentMillis > endMillis);

                    if (remainingMillis > 0) {
                        remainingTime = remainingMillis / (60 * 1000.0);
                        System.out.println("✓ 基于考试时长计算剩余时间: " + remainingTime + " 分钟");
                    } else {
                        remainingTime = 0;
                        System.out.println("✗ 基于考试时长计算，考试时间已过，剩余时间: 0 分钟");
                    }
                }

                // 最后备用方案
                if (!hasValidTime) {
                    remainingTime = 120.0; // 默认2小时
                    System.out.println("⚠ 没有有效时间信息，使用默认值: " + remainingTime + " 分钟");
                }

                System.out.println("最终剩余时间: " + remainingTime + " 分钟");

            } catch (Exception e) {
                System.err.println("计算剩余时间失败: " + e.getMessage());
                e.printStackTrace();
                remainingTime = 120.0; // 默认值
                hasValidTime = false;
                isTimeExpired = false;
            }

            Map<String, Object> result = new HashMap<>();
            result.put("examRecord", examRecord);
            // 注意：不再返回paper对象，因为计算逻辑已经改变
            result.put("totalQuestions", totalQuestions);
            result.put("answeredCount", answeredCount);
            result.put("unansweredCount", unansweredCount);
            result.put("progressPercentage", Math.round(progressPercentage * 100.0) / 100.0);
            result.put("remainingTime", remainingTime);
            result.put("lastSaveTime", userAnswers.stream()
                    .map(ua -> ua.getUpdateTime() != null ? ua.getUpdateTime() : ua.getCreateTime())
                    .max(Date::compareTo)
                    .orElse(examRecord.getStartTime()));

            // 检查是否可以继续考试 - 只有在有有效时间信息且时间确实过期时才不允许恢复
            boolean canResume = examRecord.getStatus() == null || examRecord.getStatus() == 0;
            String reason = "";

            if (canResume && hasValidTime && isTimeExpired) {
                canResume = false;
                reason = "考试时间已到，无法继续考试";
                System.out.println("✗ 考试无法恢复: " + reason);
            } else if (canResume) {
                reason = "可以继续考试";
                System.out.println("✓ 考试可以恢复: " + reason);
            }

            result.put("canResume", canResume);
            result.put("reason", reason);

            return Result.ok("获取考试恢复信息成功").put("data", result);

        } catch (Exception e) {
            e.printStackTrace();
            return Result.error("获取考试恢复信息失败：" + e.getMessage());
        }
    }

    /**
     * 开始模拟考试
     * 用户从PracticeExam页面配置后直接开始考试，无需考试安排
     */
    @RequestMapping("startPracticeExam")
    public Result startPracticeExam(@RequestBody Map<String, Object> requestData, HttpServletRequest request) {
        try {
            // 从JWT令牌中获取用户信息
            String token = extractToken(request);
            if (token == null || token.isEmpty()) {
                return Result.error("用户未登录");
            }

            String validationResult = jwtUtils.validateToken(token);
            if (validationResult != null) {
                return Result.error("登录已过期，请重新登录: " + validationResult);
            }

            String username = jwtUtils.getUsernameFromToken(token);
            Integer userId = jwtUtils.getUserIdFromToken(token);

            // 解析请求参数
            String paperName = (String) requestData.get("paperName");
            Integer totalTime = (Integer) requestData.get("totalTime");
            Integer totalScore = (Integer) requestData.get("totalScore");
            Integer difficulty = (Integer) requestData.get("difficulty");
            @SuppressWarnings("unchecked")
            List<String> subjects = (List<String>) requestData.get("subjects");
            @SuppressWarnings("unchecked")
            List<Map<String, Object>> questionsData = (List<Map<String, Object>>) requestData.get("questions");

            // 验证必要参数
            if (paperName == null || paperName.trim().isEmpty()) {
                paperName = "模拟考试";
            }
            if (totalTime == null || totalTime <= 0) {
                totalTime = 60; // 默认60分钟
            }
            if (totalScore == null || totalScore <= 0) {
                totalScore = 100; // 默认100分
            }
            if (difficulty == null) {
                difficulty = 2; // 默认中等难度
            }
            if (subjects == null || subjects.isEmpty()) {
                return Result.error("请至少选择一个学科");
            }
            if (questionsData == null || questionsData.isEmpty()) {
                return Result.error("请配置题目类型和数量");
            }

            System.out.println("=== 开始模拟考试 ===");
            System.out.println("用户ID: " + userId);
            System.out.println("试卷名称: " + paperName);
            System.out.println("考试时长: " + totalTime + " 分钟");
            System.out.println("考试总分: " + totalScore + " 分");
            System.out.println("难度: " + difficulty);
            System.out.println("学科: " + subjects);
            System.out.println("题型配置: " + questionsData);

            // 1. 创建试卷（草稿状态，只有提交后才转为正式）
            com.course.c202301020241.model.Paper paper = new com.course.c202301020241.model.Paper();
            paper.setName(paperName);
            paper.setDescription("模拟考试自动组卷"); // 模拟考试描述
            paper.setType(1); // 1-自动组卷
            paper.setTotalTime(totalTime); // 考试时长
            paper.setTotalScore(totalScore);
            paper.setCreatorId(userId);
            paper.setStatus(0); // 0-草稿状态，中途退出可删除，提交后转为正式
            paper.setCreateTime(new Date());

            int paperResult = paperService.addPaper(paper);
            if (paperResult <= 0) {
                return Result.error("创建试卷失败");
            }

            Integer paperId = paper.getId();
            System.out.println("试卷创建成功，ID: " + paperId);

            // 2. 转换题目配置数据
            List<com.course.c202301020241.model.QuestionConfig> questionConfigs = new ArrayList<>();
            for (Map<String, Object> data : questionsData) {
                com.course.c202301020241.model.QuestionConfig config = new com.course.c202301020241.model.QuestionConfig();
                config.setType((Integer) data.get("type"));
                config.setCount((Integer) data.get("count"));
                config.setScore((Integer) data.get("score"));
                questionConfigs.add(config);
            }

            // 3. 自动组卷
            int addedCount = paperService.autoAssembly(paperId, difficulty, subjects, questionConfigs);
            System.out.println("自动组卷完成，添加题目数: " + addedCount);

            if (addedCount == 0) {
                return Result.error("自动组卷失败，题库中没有符合条件的题目，请尝试降低难度或减少题目数量");
            }

            // 4. 创建考试记录（模拟考试类型）
            ExamRecord examRecord = new ExamRecord();
            examRecord.setUserId(userId);
            examRecord.setPaperId(paperId);
            examRecord.setPaperName(paperName);
            examRecord.setExamType(2); // 2-模拟考试
            examRecord.setExamArrangementId(null); // 模拟考试没有考试安排
            examRecord.setStatus(0); // 进行中
            examRecord.setStartTime(new Date());
            examRecord.setTotalTime(totalTime);
            examRecord.setTotalScore(totalScore);

            int recordResult = examRecordService.addExamRecord(examRecord);
            if (recordResult <= 0) {
                return Result.error("创建考试记录失败");
            }

            Integer examRecordId = examRecord.getId();
            System.out.println("考试记录创建成功，ID: " + examRecordId);

            // 记录操作日志
            operationLogService.logSuccess(userId, username, "PRACTICE_EXAM", "模拟考试", "开始模拟考试", examRecordId, paperName);

            // 5. 返回结果
            Map<String, Object> result = new HashMap<>();
            result.put("examRecordId", examRecordId);
            result.put("paperId", paperId);
            result.put("paperName", paperName);
            result.put("totalTime", totalTime);
            result.put("totalScore", totalScore);
            result.put("addedQuestionCount", addedCount);

            return Result.ok("模拟考试创建成功").put("data", result);

        } catch (Exception e) {
            e.printStackTrace();
            return Result.error("开始模拟考试失败：" + e.getMessage());
        }
    }

    /**
     * 删除模拟考试草稿数据（中途退出时调用）
     * 删除草稿状态的试卷和考试记录
     */
    @RequestMapping("deletePracticeExamDraft")
    public Result deletePracticeExamDraft(@RequestBody Map<String, Object> requestData, HttpServletRequest request) {
        try {
            // 从JWT令牌中获取用户信息
            String token = extractToken(request);
            if (token == null || token.isEmpty()) {
                return Result.error("用户未登录");
            }

            String validationResult = jwtUtils.validateToken(token);
            if (validationResult != null) {
                return Result.error("登录已过期，请重新登录: " + validationResult);
            }

            Integer userId = jwtUtils.getUserIdFromToken(token);

            // 解析参数
            Integer examRecordId = null;
            Integer paperId = null;

            if (requestData != null) {
                Object examRecordIdObj = requestData.get("examRecordId");
                if (examRecordIdObj instanceof Integer) {
                    examRecordId = (Integer) examRecordIdObj;
                } else if (examRecordIdObj instanceof String) {
                    examRecordId = Integer.parseInt((String) examRecordIdObj);
                }

                Object paperIdObj = requestData.get("paperId");
                if (paperIdObj instanceof Integer) {
                    paperId = (Integer) paperIdObj;
                } else if (paperIdObj instanceof String) {
                    paperId = Integer.parseInt((String) paperIdObj);
                }
            }

            System.out.println("=== 删除模拟考试草稿 ===");
            System.out.println("用户ID: " + userId);
            System.out.println("考试记录ID: " + examRecordId);
            System.out.println("试卷ID: " + paperId);

            // 1. 删除考试记录
            if (examRecordId != null) {
                // 验证考试记录归属
                ExamRecord examRecord = examRecordService.findExamRecordById(examRecordId);
                if (examRecord != null) {
                    if (!userId.equals(examRecord.getUserId())) {
                        return Result.error("无权删除该考试记录");
                    }

                    // 只能删除草稿状态（未完成）的模拟考试记录
                    if (examRecord.getExamType() != null && examRecord.getExamType() == 2) {
                        if (examRecord.getStatus() == null || examRecord.getStatus() == 0) {
                            // 删除用户答案
                            userAnswerService.deleteUserAnswersByExamRecordId(examRecordId);

                            // 删除考试记录
                            examRecordService.deleteExamRecordById(examRecordId);
                            System.out.println("已删除草稿考试记录，ID: " + examRecordId);
                        } else {
                            System.out.println("考试记录已完成，不删除");
                        }
                    }
                }
            }

            // 2. 删除草稿状态的试卷
            if (paperId != null) {
                Paper paper = paperService.findPaperById(paperId);
                if (paper != null) {
                    // 验证试卷归属
                    if (!userId.equals(paper.getCreatorId())) {
                        return Result.error("无权删除该试卷");
                    }

                    // 只能删除草稿状态的试卷
                    if (paper.getStatus() != null && paper.getStatus() == 0) {
                        // 删除试卷关联的题目
                        questionService.deleteQuestionsByPaperId(paperId);

                        // 删除试卷
                        paperService.deletePaperById(paperId);
                        System.out.println("已删除草稿试卷，ID: " + paperId);
                    } else {
                        System.out.println("试卷状态不是草稿，不删除");
                    }
                }
            }

            // 3. 记录操作日志
            operationLogService.logSuccess(userId, "", "PRACTICE_EXAM", "模拟考试", "删除草稿", examRecordId, "中途退出");

            return Result.ok("草稿数据已删除");

        } catch (Exception e) {
            e.printStackTrace();
            return Result.error("删除草稿失败：" + e.getMessage());
        }
    }

    /**
     * 添加错题到错题本
     */
    private void addToWrongBook(Integer userId, Integer questionId) {
        try {
            System.out.println("=== 添加错题到错题本 ===");
            System.out.println("用户ID: " + userId + ", 题目ID: " + questionId);

            // 检查是否已经存在该错题记录
            WrongQuestion existingWrongQuestion = wrongQuestionService.findWrongQuestionByUserIdAndQuestionId(userId, questionId);

            if (existingWrongQuestion != null) {
                // 如果已存在，增加错误次数
                wrongQuestionService.incrementWrongCount(userId, questionId);
                System.out.println("错题记录已存在，增加错误次数");
            } else {
                // 如果不存在，创建新的错题记录
                WrongQuestion wrongQuestion = new WrongQuestion();
                wrongQuestion.setUserId(userId);
                wrongQuestion.setQuestionId(questionId);
                wrongQuestion.setNote("考试中答错，已自动加入错题本");

                int result = wrongQuestionService.addWrongQuestion(wrongQuestion);
                if (result > 0) {
                    System.out.println("成功添加错题到错题本");
                } else {
                    System.out.println("添加错题到错题本失败");
                }
            }
        } catch (Exception e) {
            System.err.println("添加错题到错题本失败: " + e.getMessage());
            e.printStackTrace();
        }
    }
}