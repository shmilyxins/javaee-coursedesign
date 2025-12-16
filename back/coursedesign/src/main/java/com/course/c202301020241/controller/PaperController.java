package com.course.c202301020241.controller;

import com.course.c202301020241.model.Paper;
import com.course.c202301020241.model.PaperQuestion;
import com.course.c202301020241.model.PaperWithQuestions;
import com.course.c202301020241.service.PaperService;
import com.course.c202301020241.utils.Result;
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
    
    /**
     * 添加试卷
     */
    @RequestMapping("addPaper")
    public Result addPaper(Paper paper) {
        int result = paperService.addPaper(paper);
        if (result > 0) {
            return Result.ok("添加试卷成功");
        } else {
            return Result.error("添加试卷失败");
        }
    }
    
    /**
     * 更新试卷
     */
    @RequestMapping("updatePaper")
    public Result updatePaper(Paper paper) {
        int result = paperService.updatePaper(paper);
        if (result > 0) {
            return Result.ok("更新试卷成功");
        } else {
            return Result.error("更新试卷失败");
        }
    }
    
    /**
     * 删除试卷
     */
    @RequestMapping("deletePaper")
    public Result deletePaper(Integer id) {
        int result = paperService.deletePaperById(id);
        if (result > 0) {
            return Result.ok("删除试卷成功");
        } else {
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
}