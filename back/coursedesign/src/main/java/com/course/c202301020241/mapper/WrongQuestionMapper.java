package com.course.c202301020241.mapper;

import com.course.c202301020241.model.WrongQuestion;
import org.apache.ibatis.annotations.Mapper;

import java.util.List;

@Mapper
public interface WrongQuestionMapper {

    /**
     * 根据用户ID查询错题列表（包含题目信息）
     */
    List<WrongQuestion> findWrongQuestionsByUserId(Integer userId);

    /**
     * 根据用户ID和题目ID查询错题记录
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
     * 根据用户ID和状态查询错题数量
     */
    int countWrongQuestionsByUserIdAndStatus(Integer userId, Integer status);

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
}