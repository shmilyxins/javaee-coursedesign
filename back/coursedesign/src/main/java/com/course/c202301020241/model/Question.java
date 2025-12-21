package com.course.c202301020241.model;

import java.util.Date;
import lombok.Data;

/**
 * 题目实体类
 */
@Data
public class Question {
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
    private Integer score;                 // 题目分值
    private QuestionInfo questionInfo;     // 题目详细信息
    private String answer;                 // 答案
    private String options;                // 选项
    private Boolean isMarked;              // 是否标记（前端使用）
}