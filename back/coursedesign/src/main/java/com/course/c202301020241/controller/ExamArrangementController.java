package com.course.c202301020241.controller;

import com.course.c202301020241.model.ExamArrangement;
import com.course.c202301020241.service.ExamArrangementService;
import com.course.c202301020241.utils.Result;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.CrossOrigin;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.text.ParseException;
import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@CrossOrigin
@RestController
@RequestMapping("examArrangement")
public class ExamArrangementController {
    
    @Autowired
    private ExamArrangementService examArrangementService;
    
    /**
     * 添加考试安排
     */
    @RequestMapping("addExamArrangement")
    public Result addExamArrangement(Integer id, String name, Integer paperId, Integer status, 
                                   String examPlace, String startTime, String endTime, 
                                   Integer creatorId) {
        ExamArrangement examArrangement = new ExamArrangement();
        examArrangement.setName(name);
        examArrangement.setPaperId(paperId);
        examArrangement.setStatus(status);
        examArrangement.setExamPlace(examPlace);
        // 手动解析日期字符串
        Date startDate = null;
        Date endDate = null;
        if (startTime != null && !startTime.isEmpty()) {
            startDate = parseDate(startTime);
            examArrangement.setStartTime(startDate);
        }
        if (endTime != null && !endTime.isEmpty()) {
            endDate = parseDate(endTime);
            examArrangement.setEndTime(endDate);
        }
        // 计算考试时长
        if (startDate != null && endDate != null && startDate.before(endDate)) {
            long diffMs = endDate.getTime() - startDate.getTime();
            int diffMins = (int) (diffMs / (1000 * 60));
            examArrangement.setTotalTime(diffMins > 0 ? diffMins : 1);
        } else {
            examArrangement.setTotalTime(120); // 默认2小时
        }
        examArrangement.setCreatorId(creatorId);
        
        // 设置创建时间和更新时间
        examArrangement.setCreateTime(new Date());
        examArrangement.setUpdateTime(new Date());
        
        int result = examArrangementService.addExamArrangement(examArrangement);
        if (result > 0) {
            return Result.ok("添加考试安排成功");
        } else {
            return Result.error("添加考试安排失败");
        }
    }
    
    /**
     * 更新考试安排
     */
    @RequestMapping("updateExamArrangement")
    public Result updateExamArrangement(Integer id, String name, Integer paperId, Integer status, 
                                      String examPlace, String startTime, String endTime, 
                                      Integer creatorId) {
        ExamArrangement examArrangement = new ExamArrangement();
        examArrangement.setId(id);
        examArrangement.setName(name);
        examArrangement.setPaperId(paperId);
        examArrangement.setStatus(status);
        examArrangement.setExamPlace(examPlace);
        // 手动解析日期字符串
        Date startDate = null;
        Date endDate = null;
        if (startTime != null && !startTime.isEmpty()) {
            startDate = parseDate(startTime);
            examArrangement.setStartTime(startDate);
        }
        if (endTime != null && !endTime.isEmpty()) {
            endDate = parseDate(endTime);
            examArrangement.setEndTime(endDate);
        }
        // 计算考试时长
        if (startDate != null && endDate != null && startDate.before(endDate)) {
            long diffMs = endDate.getTime() - startDate.getTime();
            int diffMins = (int) (diffMs / (1000 * 60));
            examArrangement.setTotalTime(diffMins > 0 ? diffMins : 1);
        } else {
            examArrangement.setTotalTime(120); // 默认2小时
        }
        examArrangement.setCreatorId(creatorId);
        
        // 设置更新时间
        examArrangement.setUpdateTime(new Date());
        
        int result = examArrangementService.updateExamArrangement(examArrangement);
        if (result > 0) {
            return Result.ok("更新考试安排成功");
        } else {
            return Result.error("更新考试安排失败");
        }
    }
    
    /**
     * 解析日期字符串
     */
    private Date parseDate(String dateStr) {
        if (dateStr == null || dateStr.isEmpty()) {
            return null;
        }
        
        try {
            // 支持多种日期格式
            SimpleDateFormat sdf1 = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss");
            SimpleDateFormat sdf2 = new SimpleDateFormat("yyyy-MM-dd'T'HH:mm:ss");
            SimpleDateFormat sdf3 = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss.SSSZ");
            
            // 先尝试标准格式
            try {
                return sdf1.parse(dateStr);
            } catch (ParseException e1) {
                try {
                    return sdf2.parse(dateStr);
                } catch (ParseException e2) {
                    try {
                        // 移除时区信息
                        String cleanDateStr = dateStr.replaceAll("\\.\\d{3}\\+\\d{2}:\\d{2}$", "");
                        return sdf1.parse(cleanDateStr);
                    } catch (ParseException e3) {
                        return sdf3.parse(dateStr);
                    }
                }
            }
        } catch (Exception e) {
            // 如果解析失败，返回null
            return null;
        }
    }
    
    /**
     * 删除考试安排
     */
    @RequestMapping("deleteExamArrangement")
    public Result deleteExamArrangement(Integer id) {
        int result = examArrangementService.deleteExamArrangementById(id);
        if (result > 0) {
            return Result.ok("删除考试安排成功");
        } else {
            return Result.error("删除考试安排失败");
        }
    }
    
    /**
     * 根据ID获取考试安排
     */
    @RequestMapping("getExamArrangementById")
    public Result getExamArrangementById(Integer id) {
        ExamArrangement examArrangement = examArrangementService.findExamArrangementById(id);
        if (examArrangement != null) {
            return Result.ok().put("examArrangement", examArrangement);
        } else {
            return Result.error("未找到考试安排");
        }
    }
    
    /**
     * 根据ID获取考试安排及其试卷信息
     */
    @RequestMapping("getExamArrangementWithPaperById")
    public Result getExamArrangementWithPaperById(Integer id) {
        ExamArrangement examArrangement = examArrangementService.findExamArrangementWithPaperById(id);
        if (examArrangement != null) {
            return Result.ok().put("examArrangement", examArrangement);
        } else {
            return Result.error("未找到考试安排");
        }
    }
    
    /**
     * 获取所有考试安排
     */
    @RequestMapping("getAllExamArrangements")
    public Result getAllExamArrangements() {
        List<ExamArrangement> examArrangements = examArrangementService.findAllExamArrangements();
        return Result.ok().put("examArrangements", examArrangements);
    }
    
    /**
     * 搜索考试安排
     */
    @RequestMapping("searchExamArrangements")
    public Result searchExamArrangements(String name) {
        List<ExamArrangement> examArrangements = examArrangementService.findExamArrangementsByName(name);
        return Result.ok().put("examArrangements", examArrangements);
    }
    
    /**
     * 分页获取考试安排列表
     */
    @RequestMapping("getExamArrangementsByPage")
    public Result getExamArrangementsByPage(Integer pageNum, Integer pageSize) {
        if (pageNum == null || pageNum <= 0) {
            pageNum = 1;
        }
        if (pageSize == null || pageSize <= 0) {
            pageSize = 10;
        }
        
        // 修改这里，使用带Paper信息的查询方法
        List<ExamArrangement> examArrangements = examArrangementService.findExamArrangementsByPageWithPaper(pageNum, pageSize);
        int total = examArrangementService.countExamArrangements();
        
        Map<String, Object> result = new HashMap<>();
        result.put("list", examArrangements);
        result.put("total", total);
        result.put("pageNum", pageNum);
        result.put("pageSize", pageSize);
        
        return Result.ok().put("data", result);
    }
    
    /**
     * 分页搜索考试安排
     */
    @RequestMapping("searchExamArrangementsByPage")
    public Result searchExamArrangementsByPage(String name, Integer pageNum, Integer pageSize) {
        if (pageNum == null || pageNum <= 0) {
            pageNum = 1;
        }
        if (pageSize == null || pageSize <= 0) {
            pageSize = 10;
        }

        // 修改这里，使用带Paper信息的查询方法
        List<ExamArrangement> examArrangements = examArrangementService.searchExamArrangementsByPageWithPaper(name, pageNum, pageSize);
        int total = examArrangementService.countExamArrangementsByName(name);

        Map<String, Object> result = new HashMap<>();
        result.put("list", examArrangements);
        result.put("total", total);
        result.put("pageNum", pageNum);
        result.put("pageSize", pageSize);

        return Result.ok().put("data", result);
    }

    /**
     * 获取可用考试列表（用户端）
     * 只返回未开始和进行中的考试
     */
    @RequestMapping("getAvailableExams")
    public Result getAvailableExams(Integer pageNum, Integer pageSize) {
        if (pageNum == null || pageNum <= 0) {
            pageNum = 1;
        }
        if (pageSize == null || pageSize <= 0) {
            pageSize = 10;
        }

        // 获取所有考试（带试卷信息）
        List<ExamArrangement> allExams = examArrangementService.findAllExamArrangementsWithPaper();

        // 过滤出未开始和进行中的考试
        List<ExamArrangement> availableExams = allExams.stream()
                .filter(exam -> exam.getStatus() != null && (exam.getStatus() == 0 || exam.getStatus() == 1))
                .collect(java.util.stream.Collectors.toList());

        // 手动分页
        int total = availableExams.size();
        int startIndex = (pageNum - 1) * pageSize;
        int endIndex = Math.min(startIndex + pageSize, total);

        List<ExamArrangement> pageList = startIndex < total ?
                availableExams.subList(startIndex, endIndex) :
                java.util.Collections.emptyList();

        Map<String, Object> result = new HashMap<>();
        result.put("list", pageList);
        result.put("total", total);
        result.put("pageNum", pageNum);
        result.put("pageSize", pageSize);

        return Result.ok().put("data", result);
    }
}