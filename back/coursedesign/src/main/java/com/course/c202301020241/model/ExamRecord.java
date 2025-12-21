package com.course.c202301020241.model;

import lombok.Data;
import java.util.Date;
import java.util.List;

/**
 * 考试记录实体类
 */
@Data
public class ExamRecord {
    private Integer id;                    // 记录ID
    private Integer userId;                // 用户ID
    private Integer paperId;               // 试卷ID
    private String paperName;              // 试卷名称
    private Integer examType;              // 考试类型 1-正式考试 2-模拟考试
    private Integer totalScore;            // 总分
    private Integer score;                 // 用户得分（统一用score字段）
    private Integer userScore;             // 用户得分（兼容字段）
    private Integer examArrangementId;     // 考试安排ID
    private Integer totalTime;             // 考试总时长（分钟）
    private Integer questionCount;         // 题目总数
    private Integer correctCount;          // 正确题目数
    private Date startTime;                // 开始时间
    private Date endTime;                  // 结束时间
    private Integer timeUsed;              // 用时(秒)
    private Integer status;                // 状态 0-未完成 1-已完成 2-已批改
    private Date createTime;               // 创建时间
    private Date updateTime;               // 更新时间
    
    // 用户答案列表
    private List<UserAnswer> userAnswers;  // 用户答案列表
    
    // 关联对象
    private User user;                     // 用户信息
    private Paper paper;                   // 试卷信息
}