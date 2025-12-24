package com.course.c202301020241.model;

import lombok.Data;
import java.util.Date;

/**
 * 收藏题目实体类
 */
@Data
public class FavoriteQuestion {
    private Integer id;           // 收藏记录ID
    private Integer userId;       // 用户ID
    private Integer questionId;   // 题目ID
    private String category;      // 收藏分类
    private String note;          // 收藏备注
    private Date createTime;      // 收藏时间

    // 关联的题目信息
    private Question question;
}
