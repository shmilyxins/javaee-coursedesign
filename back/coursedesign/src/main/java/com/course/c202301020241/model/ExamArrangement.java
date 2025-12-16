package com.course.c202301020241.model;

import lombok.Data;
import java.util.Date;

/**
 * 考试安排实体类
 */
@Data
public class ExamArrangement {
    private Integer id;                    // 考试ID
    private String name;                   // 考试名称
    private Integer paperId;               // 试卷ID
    private Integer status;                // 考试状态 0-未开始 1-进行中 2-已结束
    private String examPlace;              // 考试地点
    private Date startTime;                // 开始时间
    private Date endTime;                  // 结束时间
    private Integer totalTime;             // 考试时长(分钟)
    private Integer creatorId;             // 创建者ID
    private Date createTime;               // 创建时间
    private Date updateTime;               // 更新时间
    private Paper paper;                   // 试卷信息
}