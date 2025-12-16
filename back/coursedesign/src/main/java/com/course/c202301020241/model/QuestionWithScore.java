package com.course.c202301020241.model;

import lombok.Data;

/**
 * 带分数的题目信息
 */
@Data
public class QuestionWithScore {
    private Integer id;                    // 题目ID
    private String content;                // 题干内容
    private Integer type;                  // 题目类型 1-单选 2-多选 3-判断
    private String subject;                // 所属学科分类（如中药学、方剂学）
    private Integer difficulty;            // 难度系数 1-5级
    private String description;            // 题目描述信息（来源、知识点等）
    private Integer score;                 // 题目在试卷中的分数
    private Integer sort;                  // 题目在试卷中的排序
    private QuestionInfo questionInfo;     // 题目详细信息
}