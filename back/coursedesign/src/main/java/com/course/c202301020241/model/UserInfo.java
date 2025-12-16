package com.course.c202301020241.model;

import lombok.Data;
import java.util.Date;

@Data
public class UserInfo {
    private Integer id;
    private Integer userId;
    private String realName;
    private Integer gender;             // 性别 0-未知 1-男 2-女
    private String avatar;              // 头像
}