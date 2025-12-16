package com.course.c202301020241.model;

import lombok.Data;

import java.util.Date;
import java.util.List;

@Data
public class User {
    private Integer id;
    private String username;
    private String password;
    private String email;
    private String phone;
    private Integer role;               // 用户角色 0-管理员 1-普通用户
    private Integer status;
    private Date createTime;
    private Date updateTime;
    private UserInfo userInfo;
    private List<ExamRecord> recordList;
    private List<Score> scoreList;      // 成绩列表
    private List<ExamArrangement> examArrangementList;
}