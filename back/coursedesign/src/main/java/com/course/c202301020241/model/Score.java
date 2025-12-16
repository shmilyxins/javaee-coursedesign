package com.course.c202301020241.model;

import lombok.Data;
import java.util.Date;

/**
 * 成绩实体类
 */
@Data
public class Score {
    private Integer id;                 // 成绩ID
    private Integer userId;             // 用户ID
    private Integer examArrangementId;  // 考试安排ID
    private Double score;               // 成绩分数
    private Integer status;             // 状态 0-未发布 1-已发布
    private Date createTime;            // 创建时间
    private Date updateTime;            // 更新时间
    private User user;                  // 用户信息
    private ExamArrangement examArrangement; // 考试安排信息
}