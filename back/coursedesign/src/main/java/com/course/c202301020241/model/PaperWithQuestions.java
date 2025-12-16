package com.course.c202301020241.model;

import lombok.Data;
import java.util.Date;
import java.util.List;

/**
 * 试卷及其题目信息
 */
@Data
public class PaperWithQuestions {
    private Integer id;                    // 试卷ID
    private String name;                   // 试卷名称
    private String description;            // 试卷描述
    private Integer type;                  // 组卷类型 1-自动组卷 2-手动组卷
    private Integer totalTime;             // 考试时长(分钟)
    private Integer totalScore;            // 总分
    private Date createTime;               // 创建时间
    private Date updateTime;               // 更新时间
    private Integer creatorId;             // 创建者ID
    private Integer status;                // 状态 0-禁用 1-启用
    private List<QuestionWithScore> questionList; // 试卷题目列表
}