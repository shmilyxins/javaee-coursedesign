package com.course.c202301020241.model;

import lombok.Data;
import java.util.Date;

/**
 * 用户题目记录实体类（用于错题本、收藏等）
 */
@Data
public class UserQuestionRecord {
    private Integer id;
    private Integer userId;         // 用户ID
    private Integer questionId;     // 题目ID
    private Integer recordType;     // 记录类型 1-错题 2-收藏
    private String userAnswer;      // 用户答案
    private Integer isCorrect;      // 是否答对 0-错误 1-正确
    private Date createTime;        // 创建时间
    private Date updateTime;        // 更新时间
    private Question question;      // 关联的题目信息
}