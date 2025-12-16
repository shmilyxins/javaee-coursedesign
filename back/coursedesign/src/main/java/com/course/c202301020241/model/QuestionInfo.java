package com.course.c202301020241.model;

import lombok.Data;

@Data
public class QuestionInfo {
    private Integer id;
    private Integer questionId;             // 题目ID
    private String optionA;                // 选项A
    private String optionB;                // 选项B
    private String optionC;                // 选项C
    private String optionD;                // 选项D
    private String optionE;                // 选项E
    private String optionF;                // 选项F
    private String answer;                 // 正确答案
    private String analysis;               // 答案解析
}
