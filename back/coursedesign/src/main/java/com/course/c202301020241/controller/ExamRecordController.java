package com.course.c202301020241.controller;

import com.course.c202301020241.model.ExamRecord;
import com.course.c202301020241.service.ExamRecordService;
import com.course.c202301020241.utils.Result;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.util.Date;
import java.util.List;
import java.text.SimpleDateFormat;
import java.text.ParseException;

@CrossOrigin
@RestController
@RequestMapping("/examRecord")
public class ExamRecordController {
    
    @Autowired
    private ExamRecordService examRecordService;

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
        return Result.ok().put("data", record);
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