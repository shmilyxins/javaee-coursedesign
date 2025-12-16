package com.course.c202301020241.model;

import lombok.Data;
import java.util.Date;
import java.util.List;

/**
 * 题目分类实体类（如中药学、方剂学等）
 */
@Data
public class QuestionCategory {
    private Integer id;                    // 分类ID
    private String name;                   // 分类名称
    private String description;            // 分类描述
    private Integer creatorId;             // 创建者ID
    private Date createTime;               // 创建时间
    private Date updateTime;               // 更新时间
    private Integer status;                // 状态 0-禁用 1-启用
    private List<Question> questionList;     // 该分类下的题目列表           
}