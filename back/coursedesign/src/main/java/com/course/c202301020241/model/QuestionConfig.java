package com.course.c202301020241.model;

import lombok.Data;

/**
 * 题目配置类 - 用于自动组卷
 */
@Data
public class QuestionConfig {
    private Integer type;   // 题目类型 1-单选 2-多选 3-判断
    private Integer count;  // 题目数量
    private Integer score;  // 每题分数
}
