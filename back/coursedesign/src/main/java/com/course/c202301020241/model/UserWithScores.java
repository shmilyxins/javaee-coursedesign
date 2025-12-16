package com.course.c202301020241.model;

import lombok.Data;
import java.util.Date;
import java.util.List;

/**
 * 用户及其成绩信息
 */
@Data
public class UserWithScores {
    private Integer id;                    // 用户ID
    private String username;               // 用户名
    private String email;                  // 邮箱
    private String phone;                  // 电话
    private Integer role;                  // 用户角色 0-管理员 1-普通用户
    private Integer status;                // 状态
    private Date createTime;               // 创建时间
    private Date updateTime;               // 更新时间
    private UserInfo userInfo;             // 用户信息
    private List<Score> scoreList;         // 成绩列表
}