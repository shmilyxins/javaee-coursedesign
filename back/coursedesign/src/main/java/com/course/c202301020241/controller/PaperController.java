package com.course.c202301020241.controller;

import com.course.c202301020241.model.Paper;
import com.course.c202301020241.model.PaperQuestion;
import com.course.c202301020241.model.PaperWithQuestions;
import com.course.c202301020241.model.QuestionConfig;
import com.course.c202301020241.service.OperationLogService;
import com.course.c202301020241.service.PaperService;
import com.course.c202301020241.utils.JwtUtils;
import com.course.c202301020241.utils.Result;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.CrossOrigin;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@CrossOrigin
@RestController
@RequestMapping("paper")
public class PaperController {

    @Autowired
    private PaperService paperService;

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
     * 添加试卷
     */
    @RequestMapping("addPaper")
    public Result addPaper(Paper paper, HttpServletRequest request) {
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

        int result = paperService.addPaper(paper);
        if (result > 0) {
            operationLogService.logSuccess(operatorUserId, operatorUsername, "ADD", "试卷", "添加试卷", paper.getId(), paper.getName());
            return Result.ok("添加试卷成功");
        } else {
            operationLogService.logFailure(operatorUserId, operatorUsername, "ADD", "试卷", "添加试卷失败");
            return Result.error("添加试卷失败");
        }
    }

    /**
     * 更新试卷
     */
    @RequestMapping("updatePaper")
    public Result updatePaper(Paper paper, HttpServletRequest request) {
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

        int result = paperService.updatePaper(paper);
        if (result > 0) {
            operationLogService.logSuccess(operatorUserId, operatorUsername, "UPDATE", "试卷", "更新试卷", paper.getId(), paper.getName());
            return Result.ok("更新试卷成功");
        } else {
            operationLogService.logFailure(operatorUserId, operatorUsername, "UPDATE", "试卷", "更新试卷失败");
            return Result.error("更新试卷失败");
        }
    }

    /**
     * 删除试卷
     */
    @RequestMapping("deletePaper")
    public Result deletePaper(Integer id, HttpServletRequest request) {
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

        // 先获取试卷信息用于日志
        Paper paper = paperService.findPaperById(id);

        int result = paperService.deletePaperById(id);
        if (result > 0) {
            operationLogService.logSuccess(operatorUserId, operatorUsername, "DELETE", "试卷", "删除试卷", id, paper != null ? paper.getName() : null);
            return Result.ok("删除试卷成功");
        } else {
            operationLogService.logFailure(operatorUserId, operatorUsername, "DELETE", "试卷", "删除试卷失败，ID: " + id);
            return Result.error("删除试卷失败");
        }
    }
    
    /**
     * 根据ID获取试卷
     */
    @RequestMapping("getPaperById")
    public Result getPaperById(Integer id) {
        Paper paper = paperService.findPaperById(id);
        if (paper != null) {
            return Result.ok().put("paper", paper);
        } else {
            return Result.error("未找到试卷");
        }
    }
    
    /**
     * 根据ID获取试卷及其题目信息
     */
    @RequestMapping("getPaperWithQuestionsById")
    public Result getPaperWithQuestionsById(Integer id) {
        PaperWithQuestions paperWithQuestions = paperService.findPaperWithQuestionsById(id);
        if (paperWithQuestions != null) {
            return Result.ok().put("paperWithQuestions", paperWithQuestions);
        } else {
            return Result.error("未找到试卷");
        }
    }
    
    /**
     * 获取所有试卷
     */
    @RequestMapping("getAllPapers")
    public Result getAllPapers() {
        List<Paper> papers = paperService.findAllPapers();
        return Result.ok().put("papers", papers);
    }
    
    /**
     * 根据创建者ID获取试卷
     */
    @RequestMapping("getPapersByCreatorId")
    public Result getPapersByCreatorId(Integer creatorId) {
        List<Paper> papers = paperService.findPapersByCreatorId(creatorId);
        return Result.ok().put("papers", papers);
    }
    
    /**
     * 搜索试卷
     */
    @RequestMapping("searchPapers")
    public Result searchPapers(String name) {
        List<Paper> papers = paperService.searchPapersByName(name);
        return Result.ok().put("papers", papers);
    }
    
    /**
     * 分页获取试卷列表
     */
    @RequestMapping("getPapersByPage")
    public Result getPapersByPage(Integer pageNum, Integer pageSize) {
        if (pageNum == null || pageNum <= 0) {
            pageNum = 1;
        }
        if (pageSize == null || pageSize <= 0) {
            pageSize = 10;
        }
        
        List<Paper> papers = paperService.findPapersByPage(pageNum, pageSize);
        int total = paperService.countPapers();
        
        Map<String, Object> result = new HashMap<>();
        result.put("list", papers);
        result.put("total", total);
        result.put("pageNum", pageNum);
        result.put("pageSize", pageSize);
        
        return Result.ok().put("data", result);
    }
    
    /**
     * 分页搜索试卷
     */
    @RequestMapping("searchPapersByPage")
    public Result searchPapersByPage(String name, Integer pageNum, Integer pageSize) {
        if (pageNum == null || pageNum <= 0) {
            pageNum = 1;
        }
        if (pageSize == null || pageSize <= 0) {
            pageSize = 10;
        }
        
        List<Paper> papers = paperService.searchPapersByPage(name, pageNum, pageSize);
        int total = paperService.countPapersByName(name);
        
        Map<String, Object> result = new HashMap<>();
        result.put("list", papers);
        result.put("total", total);
        result.put("pageNum", pageNum);
        result.put("pageSize", pageSize);
        
        return Result.ok().put("data", result);
    }
    
    /**
     * 为试卷添加题目
     */
    @RequestMapping("addQuestionToPaper")
    public Result addQuestionToPaper(Integer paperId, Integer questionId, Integer score, Integer sort) {
        boolean result = paperService.addQuestionToPaper(paperId, questionId, score, sort);
        if (result) {
            return Result.ok("添加题目成功");
        } else {
            return Result.error("添加题目失败，可能试卷或题目不存在，或题目已存在");
        }
    }
    
    /**
     * 从试卷中移除题目
     */
    @RequestMapping("removeQuestionFromPaper")
    public Result removeQuestionFromPaper(Integer paperId, Integer questionId) {
        boolean result = paperService.removeQuestionFromPaper(paperId, questionId);
        if (result) {
            return Result.ok("移除题目成功");
        } else {
            return Result.error("移除题目失败");
        }
    }
    
    /**
     * 更新试卷中题目的分数
     */
    @RequestMapping("updateQuestionScoreInPaper")
    public Result updateQuestionScoreInPaper(Integer paperId, Integer questionId, Integer score) {
        boolean result = paperService.updateQuestionScoreInPaper(paperId, questionId, score);
        if (result) {
            return Result.ok("更新题目分数成功");
        } else {
            return Result.error("更新题目分数失败，可能试卷或题目不存在");
        }
    }
    
    /**
     * 更新试卷中题目的排序
     */
    @RequestMapping("updateQuestionSortInPaper")
    public Result updateQuestionSortInPaper(Integer paperId, Integer questionId, Integer sort) {
        boolean result = paperService.updateQuestionSortInPaper(paperId, questionId, sort);
        if (result) {
            return Result.ok("更新题目排序成功");
        } else {
            return Result.error("更新题目排序失败，可能试卷或题目不存在");
        }
    }
    
    /**
     * 获取试卷中的所有题目关联信息
     */
    @RequestMapping("getQuestionsByPaperId")
    public Result getQuestionsByPaperId(Integer paperId) {
        List<PaperQuestion> paperQuestions = paperService.getQuestionsByPaperId(paperId);
        return Result.ok().put("paperQuestions", paperQuestions);
    }
    
    /**
     * 获取包含指定题目的所有试卷
     */
    @RequestMapping("getPapersByQuestionId")
    public Result getPapersByQuestionId(Integer questionId) {
        List<Paper> papers = paperService.getPapersByQuestionId(questionId);
        return Result.ok().put("papers", papers);
    }
    
    /**
     * 保存试卷题目（批量更新）
     */
    @RequestMapping("savePaperQuestions")
    public Result savePaperQuestions(@RequestBody Map<String, Object> params) {
        Integer paperId = (Integer) params.get("paperId");
        List<Map<String, Object>> paperQuestionsData = (List<Map<String, Object>>) params.get("paperQuestions");
        
        // 转换数据格式
        List<PaperQuestion> paperQuestions = new ArrayList<>();
        for (Map<String, Object> data : paperQuestionsData) {
            PaperQuestion paperQuestion = new PaperQuestion();
            paperQuestion.setQuestionId((Integer) data.get("questionId"));
            paperQuestion.setScore((Integer) data.get("score"));
            paperQuestion.setSort((Integer) data.get("sort"));
            paperQuestions.add(paperQuestion);
        }
        
        boolean result = paperService.savePaperQuestions(paperId, paperQuestions);
        if (result) {
            return Result.ok("保存试卷题目成功");
        } else {
            return Result.error("保存试卷题目失败");
        }
    }

    /**
     * 自动组卷
     */
    @RequestMapping("autoAssembly")
    public Result autoAssembly(@RequestBody Map<String, Object> params) {
        Integer paperId = (Integer) params.get("paperId");
        Integer difficulty = (Integer) params.get("difficulty");
        List<Integer> subjectIds = (List<Integer>) params.get("subjectIds");
        List<Map<String, Object>> questionsData = (List<Map<String, Object>>) params.get("questions");

        // 转换学科ID到学科名称列表
        List<String> subjects = new ArrayList<>();
        if (subjectIds != null && !subjectIds.isEmpty()) {
            for (Integer subjectId : subjectIds) {
                if (subjectId != null) {
                    switch (subjectId) {
                        case 1:
                            subjects.add("中药学");
                            break;
                        case 2:
                            subjects.add("方剂学");
                            break;
                        case 3:
                            subjects.add("针灸学");
                            break;
                    }
                }
            }
        }

        // 转换题目配置数据
        List<QuestionConfig> questionConfigs = new ArrayList<>();
        for (Map<String, Object> data : questionsData) {
            QuestionConfig config = new QuestionConfig();
            config.setType((Integer) data.get("type"));
            config.setCount((Integer) data.get("count"));
            config.setScore((Integer) data.get("score"));
            questionConfigs.add(config);
        }

        int addedCount = paperService.autoAssembly(paperId, difficulty, subjects, questionConfigs);
        if (addedCount > 0) {
            return Result.ok("自动组卷成功").put("addedCount", addedCount);
        } else {
            return Result.error("自动组卷失败，可能是题库中没有符合条件的题目");
        }
    }
}