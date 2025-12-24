package com.course.c202301020241.controller;

import com.course.c202301020241.model.Score;
import com.course.c202301020241.model.User;
import com.course.c202301020241.service.OperationLogService;
import com.course.c202301020241.service.ScoreService;
import com.course.c202301020241.utils.JwtUtils;
import com.course.c202301020241.utils.Result;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.CrossOrigin;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.Date;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@CrossOrigin
@RestController
@RequestMapping("score")
public class ScoreController {

    @Autowired
    private ScoreService scoreService;

    @Autowired
    private OperationLogService operationLogService;

    @Autowired
    private JwtUtils jwtUtils;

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
     * 添加成绩
     */
    @RequestMapping("addScore")
    public Result addScore(Integer userId, Integer examArrangementId, Double score, Integer status, HttpServletRequest request) {
        // 获取操作者信息
        String operatorUsername = "未知用户";
        Integer operatorUserId = null;
        try {
            String token = extractToken(request);
            if (token != null) {
                operatorUsername = jwtUtils.getUsernameFromToken(token);
                operatorUserId = jwtUtils.getUserIdFromToken(token);
            }
        } catch (Exception e) {
            System.err.println("获取操作者信息失败: " + e.getMessage());
        }

        Score scoreObj = new Score();
        scoreObj.setUserId(userId);
        scoreObj.setScore(score);
        scoreObj.setStatus(status);

        // 只有在考试安排ID不为null时才设置
        if (examArrangementId != null) {
            scoreObj.setExamArrangementId(examArrangementId);
        }

        // 设置创建时间和更新时间
        Date now = new Date();
        scoreObj.setCreateTime(now);
        scoreObj.setUpdateTime(now);

        boolean result = scoreService.addScore(scoreObj);
        if (result) {
            operationLogService.logSuccess(operatorUserId, operatorUsername, "ADD", "成绩", "添加成绩", scoreObj.getId(), "用户ID: " + userId);
            return Result.ok("成绩添加成功");
        } else {
            operationLogService.logFailure(operatorUserId, operatorUsername, "ADD", "成绩", "添加成绩失败");
            return Result.error("成绩添加失败");
        }
    }

    /**
     * 删除成绩
     */
    @RequestMapping("deleteScore")
    public Result deleteScore(Integer id, HttpServletRequest request) {
        // 获取操作者信息
        String operatorUsername = "未知用户";
        Integer operatorUserId = null;
        try {
            String token = extractToken(request);
            if (token != null) {
                operatorUsername = jwtUtils.getUsernameFromToken(token);
                operatorUserId = jwtUtils.getUserIdFromToken(token);
            }
        } catch (Exception e) {
            System.err.println("获取操作者信息失败: " + e.getMessage());
        }

        boolean result = scoreService.deleteScoreById(id);
        if (result) {
            operationLogService.logSuccess(operatorUserId, operatorUsername, "DELETE", "成绩", "删除成绩", id, null);
            return Result.ok("成绩删除成功");
        } else {
            operationLogService.logFailure(operatorUserId, operatorUsername, "DELETE", "成绩", "删除成绩失败，ID: " + id);
            return Result.error("成绩删除失败");
        }
    }

    /**
     * 更新成绩
     */
    @RequestMapping("updateScore")
    public Result updateScore(Integer id, Integer userId, Integer examArrangementId, Double score, Integer status, HttpServletRequest request) {
        // 获取操作者信息
        String operatorUsername = "未知用户";
        Integer operatorUserId = null;
        try {
            String token = extractToken(request);
            if (token != null) {
                operatorUsername = jwtUtils.getUsernameFromToken(token);
                operatorUserId = jwtUtils.getUserIdFromToken(token);
            }
        } catch (Exception e) {
            System.err.println("获取操作者信息失败: " + e.getMessage());
        }

        Score scoreObj = new Score();
        scoreObj.setId(id);
        scoreObj.setUserId(userId);
        scoreObj.setScore(score);
        scoreObj.setStatus(status);

        // 只有在考试安排ID不为null时才设置
        if (examArrangementId != null) {
            scoreObj.setExamArrangementId(examArrangementId);
        }

        // 设置更新时间
        scoreObj.setUpdateTime(new Date());

        boolean result = scoreService.updateScore(scoreObj);
        if (result) {
            operationLogService.logSuccess(operatorUserId, operatorUsername, "UPDATE", "成绩", "更新成绩", id, "用户ID: " + userId);
            return Result.ok("成绩更新成功");
        } else {
            operationLogService.logFailure(operatorUserId, operatorUsername, "UPDATE", "成绩", "更新成绩失败，ID: " + id);
            return Result.error("成绩更新失败");
        }
    }

    /**
     * 根据ID查询成绩
     */
    @RequestMapping("getScoreById")
    public Result getScoreById(Integer id) {
        Score score = scoreService.findScoreById(id);
        if (score != null) {
            return Result.ok(score);
        } else {
            return Result.error("未找到该成绩");
        }
    }

    /**
     * 查询所有成绩
     */
    @RequestMapping("getAllScores")
    public Result getAllScores() {
        List<Score> scores = scoreService.findAllScores();
        return Result.ok(scores);
    }

    /**
     * 查询所有用户及其成绩信息
     */
    @RequestMapping("getAllUserWithGrade")
    public Result getAllUserWithGrade() {
        List<User> users = scoreService.findAllUserWithGrade();
        return Result.ok(users);
    }

    /**
     * 分页查询所有用户及其成绩信息
     */
    @RequestMapping("getUserWithGradeByPage")
    public Result getUserWithGradeByPage(Integer pageNum, Integer pageSize,
                                         String username, String realName, String examName) {
        if (pageNum == null || pageNum <= 0) {
            pageNum = 1;
        }
        if (pageSize == null || pageSize <= 0) {
            pageSize = 10;
        }

        Map<String, Object> params = new HashMap<>();
        params.put("offset", (pageNum - 1) * pageSize);
        params.put("limit", pageSize);
        params.put("username", username);
        params.put("realName", realName);
        params.put("examName", examName);

        List<User> users = scoreService.findUserWithGradeByPage(params);
        int total = scoreService.countUserWithGrade(params);

        Map<String, Object> result = new HashMap<>();
        result.put("list", users);
        result.put("total", total);
        result.put("pageNum", pageNum);
        result.put("pageSize", pageSize);

        return Result.ok(result);
    }

    /**
     * 根据用户ID查询成绩
     */
    @RequestMapping("getScoresByUserId")
    public Result getScoresByUserId(Integer userId) {
        List<Score> scores = scoreService.findScoresByUserId(userId);
        return Result.ok(scores);
    }

    /**
     * 根据考试安排ID查询成绩
     */
    @RequestMapping("getScoresByExamArrangementId")
    public Result getScoresByExamArrangementId(Integer examArrangementId) {
        List<Score> scores = scoreService.findScoresByExamArrangementId(examArrangementId);
        return Result.ok(scores);
    }

    /**
     * 根据用户ID和考试安排ID查询成绩
     */
    @RequestMapping("getScoreByUserIdAndExamArrangementId")
    public Result getScoreByUserIdAndExamArrangementId(Integer userId, Integer examArrangementId) {
        Score score = scoreService.findScoreByUserIdAndExamArrangementId(userId, examArrangementId);
        if (score != null) {
            return Result.ok(score);
        } else {
            return Result.error("未找到该成绩");
        }
    }

    /**
     * 根据用户ID查询用户及其所有成绩信息
     */
    @RequestMapping("getUserScoresByUserId")
    public Result getUserScoresByUserId(Integer userId) {
        User user = scoreService.findUserScoresByUserId(userId);
        if (user != null) {
            return Result.ok(user);
        } else {
            return Result.error("未找到该用户");
        }
    }
}