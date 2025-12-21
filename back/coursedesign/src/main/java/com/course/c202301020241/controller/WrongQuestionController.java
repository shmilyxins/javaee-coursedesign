package com.course.c202301020241.controller;

import com.course.c202301020241.model.WrongQuestion;
import com.course.c202301020241.service.WrongQuestionService;
import com.course.c202301020241.utils.Result;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.CrossOrigin;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

@CrossOrigin
@RestController
@RequestMapping("/wrongQuestion")
public class WrongQuestionController {

    @Autowired
    private WrongQuestionService wrongQuestionService;

    /**
     * 获取用户的错题列表
     */
    @RequestMapping("getWrongQuestionsByUserId")
    public Result getWrongQuestionsByUserId(Integer userId, Integer pageNum, Integer pageSize) {
        if (userId == null) {
            return Result.error("用户ID不能为空");
        }

        try {
            List<WrongQuestion> wrongQuestions = wrongQuestionService.findWrongQuestionsByUserId(userId);

            // 手动分页
            int total = wrongQuestions.size();
            if (pageNum == null || pageNum <= 0) {
                pageNum = 1;
            }
            if (pageSize == null || pageSize <= 0) {
                pageSize = 10;
            }

            int start = (pageNum - 1) * pageSize;
            int end = Math.min(start + pageSize, total);
            List<WrongQuestion> pageList = start < total ?
                    wrongQuestions.subList(start, end) :
                    java.util.Collections.emptyList();

            Map<String, Object> data = new HashMap<>();
            data.put("list", pageList);
            data.put("total", total);
            data.put("pageNum", pageNum);
            data.put("pageSize", pageSize);

            return Result.ok("获取错题列表成功").put("data", data);
        } catch (Exception e) {
            e.printStackTrace();
            return Result.error("获取错题列表失败");
        }
    }

    /**
     * 根据学科筛选错题
     */
    @RequestMapping("getWrongQuestionsBySubject")
    public Result getWrongQuestionsBySubject(Integer userId, String subject, Integer pageNum, Integer pageSize) {
        if (userId == null || subject == null) {
            return Result.error("用户ID和学科不能为空");
        }

        try {
            List<WrongQuestion> wrongQuestions = wrongQuestionService.findWrongQuestionsByUserIdAndSubject(userId, subject);

            // 手动分页
            int total = wrongQuestions.size();
            if (pageNum == null || pageNum <= 0) {
                pageNum = 1;
            }
            if (pageSize == null || pageSize <= 0) {
                pageSize = 10;
            }

            int start = (pageNum - 1) * pageSize;
            int end = Math.min(start + pageSize, total);
            List<WrongQuestion> pageList = start < total ?
                    wrongQuestions.subList(start, end) :
                    java.util.Collections.emptyList();

            Map<String, Object> data = new HashMap<>();
            data.put("list", pageList);
            data.put("total", total);
            data.put("pageNum", pageNum);
            data.put("pageSize", pageSize);

            return Result.ok("获取错题列表成功").put("data", data);
        } catch (Exception e) {
            e.printStackTrace();
            return Result.error("获取错题列表失败");
        }
    }

    /**
     * 添加错题记录（答错时自动调用）
     */
    @RequestMapping("addWrongQuestion")
    public Result addWrongQuestion(Integer userId, Integer questionId, String note) {
        try {
            WrongQuestion wrongQuestion = new WrongQuestion();
            wrongQuestion.setUserId(userId);
            wrongQuestion.setQuestionId(questionId);
            wrongQuestion.setNote(note);

            int result = wrongQuestionService.addWrongQuestion(wrongQuestion);
            if (result > 0) {
                return Result.ok("添加错题记录成功");
            } else {
                return Result.error("添加错题记录失败");
            }
        } catch (Exception e) {
            e.printStackTrace();
            return Result.error("添加错题记录失败");
        }
    }

    /**
     * 删除错题记录
     */
    @RequestMapping("deleteWrongQuestion")
    public Result deleteWrongQuestion(Integer id) {
        try {
            int result = wrongQuestionService.deleteWrongQuestion(id);
            if (result > 0) {
                return Result.ok("删除错题记录成功");
            } else {
                return Result.error("删除错题记录失败");
            }
        } catch (Exception e) {
            e.printStackTrace();
            return Result.error("删除错题记录失败");
        }
    }

    /**
     * 标记错题为已掌握
     */
    @RequestMapping("markAsMastered")
    public Result markAsMastered(Integer id) {
        try {
            int result = wrongQuestionService.markAsMastered(id);
            if (result > 0) {
                return Result.ok("标记为已掌握成功");
            } else {
                return Result.error("标记为已掌握失败");
            }
        } catch (Exception e) {
            e.printStackTrace();
            return Result.error("标记为已掌握失败");
        }
    }

    /**
     * 批量删除错题记录
     */
    @RequestMapping("batchDeleteWrongQuestions")
    public Result batchDeleteWrongQuestions(Integer userId, String questionIds) {
        try {
            String[] idArray = questionIds.split(",");
            java.util.List<Integer> ids = new java.util.ArrayList<>();
            for (String idStr : idArray) {
                ids.add(Integer.parseInt(idStr.trim()));
            }

            int result = wrongQuestionService.deleteWrongQuestionsByUserIdAndQuestionIds(userId, ids);
            if (result > 0) {
                return Result.ok("批量删除错题记录成功");
            } else {
                return Result.error("批量删除错题记录失败");
            }
        } catch (Exception e) {
            e.printStackTrace();
            return Result.error("批量删除错题记录失败");
        }
    }

    /**
     * 添加学习笔记
     */
    @RequestMapping("addNote")
    public Result addNote(Integer id, String note) {
        try {
            int result = wrongQuestionService.addNote(id, note);
            if (result > 0) {
                return Result.ok("添加学习笔记成功");
            } else {
                return Result.error("添加学习笔记失败");
            }
        } catch (Exception e) {
            e.printStackTrace();
            return Result.error("添加学习笔记失败");
        }
    }

    /**
     * 增加错误次数
     */
    @RequestMapping("incrementWrongCount")
    public Result incrementWrongCount(Integer userId, Integer questionId) {
        try {
            int result = wrongQuestionService.incrementWrongCount(userId, questionId);
            if (result > 0) {
                return Result.ok("更新错误次数成功");
            } else {
                return Result.error("更新错误次数失败");
            }
        } catch (Exception e) {
            e.printStackTrace();
            return Result.error("更新错误次数失败");
        }
    }

    /**
     * 增加改正次数
     */
    @RequestMapping("incrementCorrectedCount")
    public Result incrementCorrectedCount(Integer userId, Integer questionId) {
        try {
            int result = wrongQuestionService.incrementCorrectedCount(userId, questionId);
            if (result > 0) {
                return Result.ok("更新改正次数成功");
            } else {
                return Result.error("更新改正次数失败");
            }
        } catch (Exception e) {
            e.printStackTrace();
            return Result.error("更新改正次数失败");
        }
    }

    /**
     * 获取错题统计信息
     */
    @RequestMapping("getWrongQuestionStatistics")
    public Result getWrongQuestionStatistics(Integer userId) {
        try {
            List<WrongQuestion> allWrongQuestions = wrongQuestionService.findWrongQuestionsByUserId(userId);

            int totalWrong = allWrongQuestions.size();
            int stillNeedPractice = 0;
            int mastered = 0;

            java.util.Map<String, Integer> subjectCount = new java.util.HashMap<>();
            java.util.Map<Integer, Integer> difficultyCount = new java.util.HashMap<>();

            for (WrongQuestion wq : allWrongQuestions) {
                // 状态统计
                if (wq.getStatus() != null) {
                    if (wq.getStatus() == 1) {
                        stillNeedPractice++;
                    } else if (wq.getStatus() == 2) {
                        mastered++;
                    }
                }

                // 学科统计
                if (wq.getQuestion() != null && wq.getQuestion().getSubject() != null) {
                    String subject = wq.getQuestion().getSubject();
                    subjectCount.put(subject, subjectCount.getOrDefault(subject, 0) + 1);
                }

                // 难度统计
                if (wq.getQuestion() != null && wq.getQuestion().getDifficulty() != null) {
                    Integer difficulty = wq.getQuestion().getDifficulty();
                    difficultyCount.put(difficulty, difficultyCount.getOrDefault(difficulty, 0) + 1);
                }
            }

            java.util.Map<String, Object> statistics = new java.util.HashMap<>();
            statistics.put("totalWrong", totalWrong);
            statistics.put("stillNeedPractice", stillNeedPractice);
            statistics.put("mastered", mastered);
            statistics.put("subjectDistribution", subjectCount);
            statistics.put("difficultyDistribution", difficultyCount);

            return Result.ok("获取错题统计成功").put("data", statistics);
        } catch (Exception e) {
            e.printStackTrace();
            return Result.error("获取错题统计失败");
        }
    }
}