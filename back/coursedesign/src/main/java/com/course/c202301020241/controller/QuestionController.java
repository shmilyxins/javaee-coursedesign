package com.course.c202301020241.controller;

import com.course.c202301020241.model.Question;
import com.course.c202301020241.model.QuestionInfo;
import com.course.c202301020241.service.OperationLogService;
import com.course.c202301020241.service.QuestionService;
import com.course.c202301020241.utils.JwtUtils;
import com.course.c202301020241.utils.Result;
import com.github.pagehelper.PageInfo;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.CrossOrigin;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.ArrayList;
import java.util.List;

@CrossOrigin
@Controller
@RestController
public class QuestionController {

    @Autowired
    private QuestionService questionService;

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
    
    @RequestMapping("/allQuestionsList")
    public Result allQuestionsList() {
        List<Question> questions = questionService.findAllQuestions();
        return Result.ok().put("data", questions);
    }
    
    @RequestMapping("/questionListByPage")
    public Result questionListByPage(int pageNum, int pageSize) {
        PageInfo<Question> questionList = questionService.getAllQuestionByPage(pageNum, pageSize);
        return Result.ok().put("data", questionList);
    }
    
    @RequestMapping("/findQuestionById")
    public Result findQuestionById(int id) {
        Question question = questionService.findQuestionById(id);
        return Result.ok().put("data", question);
    }
    
    @RequestMapping("/findQuestionsByIds")
    public Result findQuestionsByIds(String ids) {
        // 解析ID列表
        String[] idArray = ids.split(",");
        List<Integer> idList = new ArrayList<>();
        for (String idStr : idArray) {
            idList.add(Integer.parseInt(idStr.trim()));
        }
        
        // 批量获取题目
        List<Question> questions = questionService.findQuestionsByIds(idList);
        return Result.ok().put("questions", questions);
    }
    
    @RequestMapping("/deleteQuestionById")
    public Result deleteQuestionById(int id, HttpServletRequest request) {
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

        Question question = questionService.findQuestionById(id);
        int result = questionService.deleteQuestionById(id);
        if (result > 0) {
            operationLogService.logSuccess(operatorUserId, operatorUsername, "DELETE", "题目", "删除题目", id, question != null ? question.getSubject() : null);
            return Result.ok("删除成功");
        }
        operationLogService.logFailure(operatorUserId, operatorUsername, "DELETE", "题目", "删除题目失败，ID: " + id);
        return Result.error("删除失败");
    }

    @RequestMapping("/addQuestion")
    public Result addQuestion(String content, Integer type, String subject, Integer difficulty,
                              String description, String optionA, String optionB, String optionC, String optionD,
                              String optionE, String optionF, String answer, String analysis , Integer creatorId,
                              HttpServletRequest request) {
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

        Question question = new Question();
        question.setContent(content);
        question.setType(type);
        question.setSubject(subject);
        question.setDifficulty(difficulty);
        question.setDescription(description);
        question.setCreatorId(creatorId);
        question.setStatus(1);

        QuestionInfo questionInfo = new QuestionInfo();
        questionInfo.setOptionA(optionA);
        questionInfo.setOptionB(optionB);
        questionInfo.setOptionC(optionC);
        questionInfo.setOptionD(optionD);
        questionInfo.setOptionE(optionE);
        questionInfo.setOptionF(optionF);
        questionInfo.setAnswer(answer);
        questionInfo.setAnalysis(analysis);

        question.setQuestionInfo(questionInfo);

        int result = questionService.addQuestion(question);
        if (result > 0) {
            operationLogService.logSuccess(operatorUserId, operatorUsername, "ADD", "题目", "添加题目", question.getId(), subject);
            return Result.ok("添加成功");
        }
        operationLogService.logFailure(operatorUserId, operatorUsername, "ADD", "题目", "添加题目失败");
        return Result.error("添加失败");
    }

    @RequestMapping("/updateQuestion")
    public Result updateQuestion(Integer id, String content, Integer type, String subject, Integer difficulty,
                                 String description, Integer status,
                                 String optionA, String optionB, String optionC, String optionD,
                                 String optionE, String optionF, String answer, String analysis,
                                 HttpServletRequest request) {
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

        Question question = questionService.findQuestionById(id);
        if (question == null) {
            return Result.error("题目不存在");
        }

        question.setContent(content);
        question.setType(type);
        question.setSubject(subject);
        question.setDifficulty(difficulty);
        question.setDescription(description);
        question.setStatus(status);

        QuestionInfo questionInfo = question.getQuestionInfo();
        if (questionInfo == null) {
            questionInfo = new QuestionInfo();
            questionInfo.setQuestionId(id);
        }
        questionInfo.setOptionA(optionA);
        questionInfo.setOptionB(optionB);
        questionInfo.setOptionC(optionC);
        questionInfo.setOptionD(optionD);
        questionInfo.setOptionE(optionE);
        questionInfo.setOptionF(optionF);
        questionInfo.setAnswer(answer);
        questionInfo.setAnalysis(analysis);

        question.setQuestionInfo(questionInfo);

        int result = questionService.updateQuestion(question);
        if (result > 0) {
            operationLogService.logSuccess(operatorUserId, operatorUsername, "UPDATE", "题目", "修改题目", id, subject);
            return Result.ok("修改成功");
        }
        operationLogService.logFailure(operatorUserId, operatorUsername, "UPDATE", "题目", "修改题目失败，ID: " + id);
        return Result.error("修改失败");
    }
    
    @RequestMapping("/searchQuestion")
    public Result searchQuestion(String keyword, Integer type, String subject, Integer difficulty, Integer status) {
        List<Question> questionList = questionService.searchQuestions(keyword, type, subject, difficulty, status);
        return Result.ok().put("data", questionList);
    }

    @RequestMapping("/updateQuestionStatus")
    public Result updateQuestionStatus(int id, int status) {
        try {
            Question question = questionService.findQuestionById(id);
            if (question == null) {
                return Result.error("题目不存在");
            }

            question.setStatus(status);
            int result = questionService.updateQuestion(question);

            if (result > 0) {
                return Result.ok("状态修改成功");
            } else {
                return Result.error("状态修改失败");
            }
        } catch (Exception e) {
            return Result.error("状态修改失败：" + e.getMessage());
        }
    }
}