package com.course.c202301020241.model;

import lombok.Data;
import java.util.Date;

/**
 * 试卷题目信息实体类（用于表示试卷中的题目及其分数等信息）
 */
@Data
public class PaperQuestionInfo {
    private Integer id;                    // 题目ID
    private String content;                // 题干内容
    private Integer type;                  // 题目类型 1-单选 2-多选 3-判断
    private String subject;                // 所属学科分类（如中药学、方剂学）
    private Integer difficulty;            // 难度系数 1-5级
    private String description;            // 题目描述信息（来源、知识点等）
    private Date createTime;               // 创建时间
    private Date updateTime;               // 更新时间
    private Integer creatorId;             // 创建者ID
    private Integer status;                // 状态 0-禁用 1-启用
    private QuestionInfo questionInfo;     // 题目详细信息
    private Integer score;                 // 题目分数（在试卷中的分数）
    private Integer sort;                  // 排序
}