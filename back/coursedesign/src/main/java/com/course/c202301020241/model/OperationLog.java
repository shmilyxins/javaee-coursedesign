package com.course.c202301020241.model;

import lombok.Data;
import java.util.Date;

/**
 * 操作日志实体类
 */
@Data
public class OperationLog {
    private Integer id;                  // 日志ID
    private Integer userId;              // 操作用户ID
    private String username;             // 操作用户名
    private String operation;            // 操作类型：LOGIN/REGISTER/ADD/UPDATE/DELETE/EXPORT/IMPORT等
    private String module;               // 模块名称：用户/题目/试卷/考试/成绩等
    private String description;          // 操作描述
    private Integer targetId;            // 操作对象ID
    private String targetName;           // 操作对象名称
    private String ip;                   // IP地址
    private Integer status;              // 操作状态：0-失败 1-成功
    private Date createTime;             // 操作时间
}
