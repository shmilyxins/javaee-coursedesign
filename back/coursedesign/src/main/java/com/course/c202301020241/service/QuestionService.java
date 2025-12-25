package com.course.c202301020241.service;

import com.course.c202301020241.model.Question;
import com.course.c202301020241.model.User;
import com.github.pagehelper.PageInfo;

import java.util.List;

public interface QuestionService {

    List<Question> findAllQuestions();

    Question findQuestionById(Integer id);

    List<Question> findQuestionsBySubject(String subject);

    List<Question> findQuestionsByIds(List<Integer> ids);

    int addQuestion(Question question);

    int updateQuestion(Question question);

    int deleteQuestionById(Integer id);

    int deleteQuestionsByPaperId(Integer paperId);

    public PageInfo<Question> getAllQuestionByPage(int pageNum , int pageSize);

    List<Question> findQuestionsByPaperId(Integer paperId);

    /**
     * 多条件搜索题目
     * @param keyword 关键词（题目内容）
     * @param type 题目类型
     * @param subject 学科
     * @param difficulty 难度
     * @param status 状态
     * @return 符合条件的题目列表
     */
    List<Question> searchQuestions(String keyword, Integer type, String subject, Integer difficulty, Integer status);

    /**
     * 根据学科和题目类型随机获取题目
     * @param subjects 学科列表
     * @param type 题目类型（1-单选题，2-多选题，3-判断题）
     * @param count 需要获取的数量
     * @return 随机获取的题目列表
     */
    List<Question> getRandomQuestionsBySubjectsAndType(List<String> subjects, Integer type, Integer count);
}