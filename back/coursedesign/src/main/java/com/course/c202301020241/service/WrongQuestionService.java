package com.course.c202301020241.service;

import com.course.c202301020241.model.WrongQuestion;

import java.util.List;

public interface WrongQuestionService {

    /**
     * 根据用户ID获取错题列表
     */
    List<WrongQuestion> findWrongQuestionsByUserId(Integer userId);

    /**
     * 根据用户ID和题目ID获取错题记录
     */
    WrongQuestion findWrongQuestionByUserIdAndQuestionId(Integer userId, Integer questionId);

    /**
     * 添加错题记录
     */
    int addWrongQuestion(WrongQuestion wrongQuestion);

    /**
     * 更新错题记录
     */
    int updateWrongQuestion(WrongQuestion wrongQuestion);

    /**
     * 删除错题记录
     */
    int deleteWrongQuestion(Integer id);

    /**
     * 根据用户ID和学科查询错题
     */
    List<WrongQuestion> findWrongQuestionsByUserIdAndSubject(Integer userId, String subject);

    /**
     * 标记错题为已掌握
     */
    int markAsMastered(Integer id);

    /**
     * 批量删除错题记录
     */
    int deleteWrongQuestionsByUserIdAndQuestionIds(Integer userId, List<Integer> questionIds);

    /**
     * 增加错误次数
     */
    int incrementWrongCount(Integer userId, Integer questionId);

    /**
     * 增加改正次数
     */
    int incrementCorrectedCount(Integer userId, Integer questionId);

    /**
     * 添加学习笔记
     */
    int addNote(Integer id, String note);
}