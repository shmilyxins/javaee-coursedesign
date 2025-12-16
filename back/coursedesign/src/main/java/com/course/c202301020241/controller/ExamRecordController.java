package com.course.c202301020241.controller;

import com.course.c202301020241.model.ExamRecord;
import com.course.c202301020241.service.ExamRecordService;
import com.course.c202301020241.utils.Result;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.util.Date;
import java.util.List;

@CrossOrigin
@RestController
@RequestMapping("/examRecord")
public class ExamRecordController {
    
    @Autowired
    private ExamRecordService examRecordService;
    
    @RequestMapping("/addExamRecord")
    public Result addExamRecord(Integer userId, Integer paperId, String paperName, Integer examType, 
                               Integer totalScore, Integer userScore, Integer questionCount, Integer correctCount,
                               Date startTime, Date endTime, Integer timeUsed, Integer status) {
        ExamRecord record = new ExamRecord();
        record.setUserId(userId);
        record.setPaperId(paperId);
        record.setPaperName(paperName);
        record.setExamType(examType);
        record.setTotalScore(totalScore);
        record.setUserScore(userScore);
        record.setQuestionCount(questionCount);
        record.setCorrectCount(correctCount);
        record.setStartTime(startTime);
        record.setEndTime(endTime);
        record.setTimeUsed(timeUsed);
        record.setStatus(status);
        
        int result = examRecordService.addExamRecord(record);
        if (result > 0) {
            return Result.ok("添加成功");
        }
        return Result.error("添加失败");
    }
    
    // 支持POST请求的添加考试记录接口
    @PostMapping("/addExamRecord")
    public Result addExamRecordPost(@RequestBody ExamRecord record) {
        int result = examRecordService.addExamRecord(record);
        if (result > 0) {
            return Result.ok("添加成功");
        }
        return Result.error("添加失败");
    }
    
    @RequestMapping("/updateExamRecord")
    public Result updateExamRecord(Integer id, Integer userId, Integer paperId, String paperName, Integer examType, 
                                  Integer totalScore, Integer userScore, Integer questionCount, Integer correctCount,
                                  Date startTime, Date endTime, Integer timeUsed, Integer status) {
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
        record.setStartTime(startTime);
        record.setEndTime(endTime);
        record.setTimeUsed(timeUsed);
        record.setStatus(status);
        
        int result = examRecordService.updateExamRecord(record);
        if (result > 0) {
            return Result.ok("更新成功");
        }
        return Result.error("更新失败");
    }
    
    // 支持POST请求的更新考试记录接口
    @PostMapping("/updateExamRecord")
    public Result updateExamRecordPost(@RequestBody ExamRecord record) {
        ExamRecord existingRecord = examRecordService.findExamRecordById(record.getId());
        if (existingRecord == null) {
            return Result.error("记录不存在");
        }
        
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
    
    // 支持POST请求的删除考试记录接口
    @PostMapping("/deleteExamRecord")
    public Result deleteExamRecordPost(@RequestBody ExamRecord record) {
        int result = examRecordService.deleteExamRecordById(record.getId());
        if (result > 0) {
            return Result.ok("删除成功");
        }
        return Result.error("删除失败");
    }
    
    @RequestMapping("/findExamRecordById")
    public Result findExamRecordById(Integer id) {
        ExamRecord record = examRecordService.findExamRecordById(id);
        return Result.ok().put("data", record);
    }
    
    @RequestMapping("/findExamRecordsByUserId")
    public Result findExamRecordsByUserId(Integer userId) {
        List<ExamRecord> records = examRecordService.findExamRecordsByUserId(userId);
        return Result.ok().put("data", records);
    }
    
    @RequestMapping("/findExamRecordsByUserIdAndType")
    public Result findExamRecordsByUserIdAndType(Integer userId, Integer examType) {
        List<ExamRecord> records = examRecordService.findExamRecordsByUserIdAndType(userId, examType);
        return Result.ok().put("data", records);
    }
    
    @RequestMapping("/findAllExamRecords")
    public Result findAllExamRecords() {
        List<ExamRecord> records = examRecordService.findAllExamRecords();
        return Result.ok().put("data", records);
    }
}