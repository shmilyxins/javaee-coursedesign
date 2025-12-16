package com.course.c202301020241.model;

import lombok.Data;

/**
 * 试卷题目关联实体类
 */
@Data
public class PaperQuestion {
    private Integer id;
    private Integer paperId;        // 试卷ID
    private Integer questionId;     // 题目ID
    private Integer score;          // 题目分数
    private Integer sort;           // 排序
}