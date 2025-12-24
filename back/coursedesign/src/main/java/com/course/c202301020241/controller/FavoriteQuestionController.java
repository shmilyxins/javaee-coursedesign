package com.course.c202301020241.controller;

import com.course.c202301020241.model.FavoriteQuestion;
import com.course.c202301020241.service.FavoriteQuestionService;
import com.course.c202301020241.utils.Result;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

@CrossOrigin
@RestController
@RequestMapping("/favoriteQuestion")
public class FavoriteQuestionController {

    @Autowired
    private FavoriteQuestionService favoriteQuestionService;

    /**
     * 添加收藏
     */
    @RequestMapping("/addFavoriteQuestion")
    public Result addFavoriteQuestion(Integer userId, Integer questionId, String category, String note) {
        FavoriteQuestion favoriteQuestion = new FavoriteQuestion();
        favoriteQuestion.setUserId(userId);
        favoriteQuestion.setQuestionId(questionId);
        favoriteQuestion.setCategory(category);
        favoriteQuestion.setNote(note);

        int result = favoriteQuestionService.addFavoriteQuestion(favoriteQuestion);
        if (result > 0) {
            return Result.ok("添加收藏成功");
        }
        return Result.error("添加收藏失败");
    }

    /**
     * 取消收藏（根据ID）
     */
    @RequestMapping("/deleteFavoriteQuestionById")
    public Result deleteFavoriteQuestionById(Integer id) {
        int result = favoriteQuestionService.deleteFavoriteQuestionById(id);
        if (result > 0) {
            return Result.ok("取消收藏成功");
        }
        return Result.error("取消收藏失败");
    }

    /**
     * 取消收藏（根据用户ID和题目ID）
     */
    @RequestMapping("/cancelFavorite")
    public Result cancelFavorite(Integer userId, Integer questionId) {
        FavoriteQuestion existing = favoriteQuestionService.findFavoriteQuestionByUserAndQuestion(userId, questionId);
        if (existing != null) {
            int result = favoriteQuestionService.deleteFavoriteQuestionByUserAndQuestion(userId, questionId);
            if (result > 0) {
                return Result.ok("取消收藏成功");
            }
        }
        return Result.error("取消收藏失败");
    }

    /**
     * 批量删除收藏
     */
    @RequestMapping("/batchDeleteFavoriteQuestions")
    public Result batchDeleteFavoriteQuestions(@RequestBody List<Integer> ids) {
        int result = favoriteQuestionService.batchDeleteFavoriteQuestions(ids);
        if (result > 0) {
            return Result.ok("成功删除" + result + "条收藏记录");
        }
        return Result.error("删除失败");
    }

    /**
     * 更新收藏
     */
    @RequestMapping("/updateFavoriteQuestion")
    public Result updateFavoriteQuestion(Integer id, String category, String note) {
        FavoriteQuestion favoriteQuestion = favoriteQuestionService.findFavoriteQuestionById(id);
        if (favoriteQuestion == null) {
            return Result.error("收藏记录不存在");
        }

        favoriteQuestion.setCategory(category);
        favoriteQuestion.setNote(note);

        int result = favoriteQuestionService.updateFavoriteQuestion(favoriteQuestion);
        if (result > 0) {
            return Result.ok("更新成功");
        }
        return Result.error("更新失败");
    }

    /**
     * 根据ID查询收藏
     */
    @RequestMapping("/findFavoriteQuestionById")
    public Result findFavoriteQuestionById(Integer id) {
        FavoriteQuestion favoriteQuestion = favoriteQuestionService.findFavoriteQuestionById(id);
        return Result.ok().put("data", favoriteQuestion);
    }

    /**
     * 查询用户是否收藏了某题目
     */
    @RequestMapping("/checkFavorited")
    public Result checkFavorited(Integer userId, Integer questionId) {
        FavoriteQuestion favoriteQuestion = favoriteQuestionService.findFavoriteQuestionByUserAndQuestion(userId, questionId);
        Map<String, Object> result = new HashMap<>();
        result.put("favorited", favoriteQuestion != null);
        if (favoriteQuestion != null) {
            result.put("favoriteQuestion", favoriteQuestion);
        }
        return Result.ok().put("data", result);
    }

    /**
     * 获取用户收藏列表（带分页和详细信息）
     */
    @RequestMapping("/getFavoriteQuestionsByUserId")
    public Result getFavoriteQuestionsByUserId(Integer userId, Integer pageNum, Integer pageSize) {
        if (userId == null) {
            return Result.error("用户ID不能为空");
        }

        try {
            List<FavoriteQuestion> records = favoriteQuestionService.findFavoriteQuestionsByUserId(userId);

            // 手动分页
            int total = records.size();
            if (pageNum == null || pageNum <= 0) {
                pageNum = 1;
            }
            if (pageSize == null || pageSize <= 0) {
                pageSize = 10;
            }

            int start = (pageNum - 1) * pageSize;
            int end = Math.min(start + pageSize, total);
            List<FavoriteQuestion> pageList = start < total ?
                    records.subList(start, end) :
                    java.util.Collections.emptyList();

            Map<String, Object> data = new HashMap<>();
            data.put("list", pageList);
            data.put("total", total);
            data.put("pageNum", pageNum);
            data.put("pageSize", pageSize);

            return Result.ok("获取收藏列表成功").put("data", data);
        } catch (Exception e) {
            e.printStackTrace();
            return Result.error("获取收藏列表失败");
        }
    }

    /**
     * 获取用户收藏统计信息
     */
    @RequestMapping("/getFavoriteStatistics")
    public Result getFavoriteStatistics(Integer userId) {
        if (userId == null) {
            return Result.error("用户ID不能为空");
        }

        try {
            List<FavoriteQuestion> favoriteRecords = favoriteQuestionService.findFavoriteQuestionsByUserId(userId);

            int totalFavorites = favoriteRecords.size();
            Map<String, Integer> subjectDistribution = new HashMap<>();
            Map<String, Integer> categoryDistribution = new HashMap<>();

            for (FavoriteQuestion record : favoriteRecords) {
                if (record.getQuestion() != null) {
                    // 学科分布
                    if (record.getQuestion().getSubject() != null) {
                        String subject = record.getQuestion().getSubject();
                        subjectDistribution.put(subject, subjectDistribution.getOrDefault(subject, 0) + 1);
                    }

                    // 分类分布
                    if (record.getCategory() != null) {
                        String category = record.getCategory();
                        categoryDistribution.put(category, categoryDistribution.getOrDefault(category, 0) + 1);
                    }
                }
            }

            Map<String, Object> statistics = new HashMap<>();
            statistics.put("totalFavorites", totalFavorites);
            statistics.put("subjectDistribution", subjectDistribution);
            statistics.put("categoryDistribution", categoryDistribution);

            return Result.ok("获取统计信息成功").put("data", statistics);
        } catch (Exception e) {
            e.printStackTrace();
            return Result.error("获取统计信息失败");
        }
    }

    /**
     * 根据分类获取用户收藏列表
     */
    @RequestMapping("/getFavoriteQuestionsByCategory")
    public Result getFavoriteQuestionsByCategory(Integer userId, String category) {
        if (userId == null) {
            return Result.error("用户ID不能为空");
        }

        try {
            List<FavoriteQuestion> records = favoriteQuestionService.findFavoriteQuestionsByUserIdAndCategory(userId, category);
            return Result.ok("获取收藏列表成功").put("data", records);
        } catch (Exception e) {
            e.printStackTrace();
            return Result.error("获取收藏列表失败");
        }
    }
}
