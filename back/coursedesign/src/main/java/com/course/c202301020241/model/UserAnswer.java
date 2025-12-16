package com.course.c202301020241.model;

import lombok.Data;
import java.util.Date;

/**
 * 用户答案实体类
 */
@Data
public class UserAnswer {
    private Integer id;                    // 答案ID
    private Integer examRecordId;          // 考试记录ID
    private Integer questionId;            // 题目ID
    private String userAnswer;             // 用户答案
    private String correctAnswer;          // 正确答案
    private Integer isCorrect;             // 是否正确 0-错误 1-正确
    private Integer score;                 // 本题得分
    private Integer questionScore;         // 题目分值
    private Date createTime;               // 创建时间
    private Date updateTime;               // 更新时间
    
    // 关联对象
    private Question question;             // 题目信息
    private ExamRecord examRecord;         // 考试记录
}