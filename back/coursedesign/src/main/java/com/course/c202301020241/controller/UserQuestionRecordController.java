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

    /**
     * 获取用户收藏题目列表（带分页和详细信息）
     */
    @RequestMapping("/getUserQuestionRecordsByUserIdAndType")
    public Result getUserQuestionRecordsByUserIdAndType(Integer userId, Integer recordType, Integer pageNum, Integer pageSize) {
        if (userId == null) {
            return Result.error("用户ID不能为空");
        }

        try {
            List<UserQuestionRecord> records = userQuestionRecordService.findUserQuestionRecordsByUserIdAndType(userId, recordType);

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
            List<UserQuestionRecord> pageList = start < total ?
                    records.subList(start, end) :
                    java.util.Collections.emptyList();

            java.util.Map<String, Object> data = new java.util.HashMap<>();
            data.put("list", pageList);
            data.put("total", total);
            data.put("pageNum", pageNum);
            data.put("pageSize", pageSize);

            return Result.ok("获取收藏题目列表成功").put("data", data);
        } catch (Exception e) {
            e.printStackTrace();
            return Result.error("获取收藏题目列表失败");
        }
    }

    /**
     * 获取用户收藏统计信息
     */
    @RequestMapping("/getUserFavoriteStatistics")
    public Result getUserFavoriteStatistics(Integer userId) {
        if (userId == null) {
            return Result.error("用户ID不能为空");
        }

        try {
            List<UserQuestionRecord> favoriteRecords = userQuestionRecordService.findUserQuestionRecordsByUserIdAndType(userId, 2); // recordType=2 表示收藏

            int totalFavorites = favoriteRecords.size();
            java.util.Map<String, Integer> subjectDistribution = new java.util.HashMap<>();

            for (UserQuestionRecord record : favoriteRecords) {
                if (record.getQuestion() != null && record.getQuestion().getSubject() != null) {
                    String subject = record.getQuestion().getSubject();
                    subjectDistribution.put(subject, subjectDistribution.getOrDefault(subject, 0) + 1);
                }
            }

            java.util.Map<String, Object> statistics = new java.util.HashMap<>();
            statistics.put("totalFavorites", totalFavorites);
            statistics.put("subjectDistribution", subjectDistribution);

            return Result.ok("获取统计信息成功").put("data", statistics);
        } catch (Exception e) {
            e.printStackTrace();
            return Result.error("获取统计信息失败");
        }
    }

    /**
     * 批量删除用户收藏记录
     */
    @RequestMapping("/batchDeleteUserQuestionRecords")
    public Result batchDeleteUserQuestionRecords(String ids) {
        try {
            if (ids == null || ids.trim().isEmpty()) {
                return Result.error("请选择要删除的记录");
            }

            String[] idArray = ids.split(",");
            int successCount = 0;

            for (String idStr : idArray) {
                try {
                    Integer id = Integer.parseInt(idStr.trim());
                    int result = userQuestionRecordService.deleteUserQuestionRecordById(id);
                    if (result > 0) {
                        successCount++;
                    }
                } catch (NumberFormatException e) {
                    // 忽略无效的ID格式
                }
            }

            if (successCount > 0) {
                return Result.ok("成功删除" + successCount + "条收藏记录");
            } else {
                return Result.error("删除失败，没有有效的记录被删除");
            }
        } catch (Exception e) {
            e.printStackTrace();
            return Result.error("批量删除失败");
        }
    }
}