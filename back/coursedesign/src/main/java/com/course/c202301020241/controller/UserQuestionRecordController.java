package com.course.c202301020241.controller;

import com.course.c202301020241.model.UserQuestionRecord;
import com.course.c202301020241.service.UserQuestionRecordService;
import com.course.c202301020241.utils.Result;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.CrossOrigin;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@CrossOrigin
@RestController
@RequestMapping("/userQuestionRecord")
public class UserQuestionRecordController {
    
    @Autowired
    private UserQuestionRecordService userQuestionRecordService;
    
    @RequestMapping("/addUserQuestionRecord")
    public Result addUserQuestionRecord(Integer userId, Integer questionId, Integer recordType, 
                                       String userAnswer, Integer isCorrect) {
        UserQuestionRecord record = new UserQuestionRecord();
        record.setUserId(userId);
        record.setQuestionId(questionId);
        record.setRecordType(recordType);
        record.setUserAnswer(userAnswer);
        record.setIsCorrect(isCorrect);
        
        int result = userQuestionRecordService.addUserQuestionRecord(record);
        if (result > 0) {
            return Result.ok("添加成功");
        }
        return Result.error("添加失败");
    }
    
    @RequestMapping("/updateUserQuestionRecord")
    public Result updateUserQuestionRecord(Integer id, Integer userId, Integer questionId, Integer recordType, 
                                          String userAnswer, Integer isCorrect) {
        UserQuestionRecord record = userQuestionRecordService.findUserQuestionRecordById(id);
        if (record == null) {
            return Result.error("记录不存在");
        }
        
        record.setUserId(userId);
        record.setQuestionId(questionId);
        record.setRecordType(recordType);
        record.setUserAnswer(userAnswer);
        record.setIsCorrect(isCorrect);
        
        int result = userQuestionRecordService.updateUserQuestionRecord(record);
        if (result > 0) {
            return Result.ok("更新成功");
        }
        return Result.error("更新失败");
    }
    
    @RequestMapping("/deleteUserQuestionRecordById")
    public Result deleteUserQuestionRecordById(Integer id) {
        int result = userQuestionRecordService.deleteUserQuestionRecordById(id);
        if (result > 0) {
            return Result.ok("删除成功");
        }
        return Result.error("删除失败");
    }
    
    @RequestMapping("/findUserQuestionRecordById")
    public Result findUserQuestionRecordById(Integer id) {
        UserQuestionRecord record = userQuestionRecordService.findUserQuestionRecordById(id);
        return Result.ok().put("data", record);
    }
    
    @RequestMapping("/findUserQuestionRecordsByUserIdAndType")
    public Result findUserQuestionRecordsByUserIdAndType(Integer userId, Integer recordType) {
        List<UserQuestionRecord> records = userQuestionRecordService.findUserQuestionRecordsByUserIdAndType(userId, recordType);
        return Result.ok().put("data", records);
    }
    
    @RequestMapping("/findUserQuestionRecordsByUserId")
    public Result findUserQuestionRecordsByUserId(Integer userId) {
        List<UserQuestionRecord> records = userQuestionRecordService.findUserQuestionRecordsByUserId(userId);
        return Result.ok().put("data", records);
    }
    
    @RequestMapping("/findUserQuestionRecordByUserAndQuestion")
    public Result findUserQuestionRecordByUserAndQuestion(Integer userId, Integer questionId, Integer recordType) {
        UserQuestionRecord record = userQuestionRecordService.findUserQuestionRecordByUserAndQuestion(userId, questionId, recordType);
        return Result.ok().put("data", record);
    }
}