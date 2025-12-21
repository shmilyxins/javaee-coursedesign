package com.course.c202301020241.model;

import lombok.Data;

import java.util.Date;

/**
 * 错题本实体类
 */
@Data
public class WrongQuestion {
    private Integer id;                    // 错题记录ID
    private Integer userId;                // 用户ID
    private Integer questionId;            // 题目ID
    private Date firstWrongTime;          // 首次错误时间
    private Date lastWrongTime;           // 最近错误时间
    private Integer wrongCount;            // 错误次数
    private Integer correctedCount;        // 改正次数
    private Integer status;                // 状态：0-已移除，1-仍需练习，2-已掌握
    private String note;                   // 学习笔记
    private Date createTime;               // 创建时间
    private Date updateTime;               // 更新时间

    // 关联查询的题目信息
    private Question question;            // 题目详情
}