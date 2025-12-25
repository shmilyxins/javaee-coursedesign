package com.course.c202301020241.service.impl;

import com.course.c202301020241.mapper.UserAnswerMapper;
import com.course.c202301020241.model.UserAnswer;
import com.course.c202301020241.service.UserAnswerService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
public class UserAnswerServiceImpl implements UserAnswerService {
    
    @Autowired
    private UserAnswerMapper userAnswerMapper;
    
    @Override
    public int addUserAnswer(UserAnswer userAnswer) {
        return userAnswerMapper.addUserAnswer(userAnswer);
    }
    
    @Override
    public int addUserAnswers(List<UserAnswer> userAnswers) {
        return userAnswerMapper.addUserAnswers(userAnswers);
    }
    
    @Override
    public int updateUserAnswer(UserAnswer userAnswer) {
        return userAnswerMapper.updateUserAnswer(userAnswer);
    }
    
    @Override
    public int deleteUserAnswerById(Integer id) {
        return userAnswerMapper.deleteUserAnswerById(id);
    }
    
    @Override
    public int deleteUserAnswersByExamRecordId(Integer examRecordId) {
        return userAnswerMapper.deleteUserAnswersByExamRecordId(examRecordId);
    }
    
    @Override
    public UserAnswer findUserAnswerById(Integer id) {
        return userAnswerMapper.findUserAnswerById(id);
    }
    
    @Override
    public List<UserAnswer> findUserAnswersByExamRecordId(Integer examRecordId) {
        return userAnswerMapper.findUserAnswersByExamRecordId(examRecordId);
    }
    
    @Override
    public List<UserAnswer> findUserAnswersByQuestionId(Integer questionId) {
        return userAnswerMapper.findUserAnswersByQuestionId(questionId);
    }
    
    @Override
    public List<UserAnswer> findAllUserAnswers() {
        return userAnswerMapper.findAllUserAnswers();
    }

    @Override
    public List<UserAnswer> findUserAnswersByUserId(Integer userId) {
        return userAnswerMapper.findUserAnswersByUserId(userId);
    }

    @Override
    public UserAnswer findUserAnswer(Integer examRecordId, Integer questionId) {
        return userAnswerMapper.findUserAnswer(examRecordId, questionId);
    }
}