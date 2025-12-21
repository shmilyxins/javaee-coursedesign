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
    public PageInfo<Question> getAllQuestionByPage(int pageNum , int pageSize);
    List<Question> findQuestionsByPaperId(Integer paperId);
}