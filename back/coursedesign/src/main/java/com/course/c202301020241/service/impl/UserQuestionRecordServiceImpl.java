package com.course.c202301020241.service.impl;

import com.course.c202301020241.mapper.UserQuestionRecordMapper;
import com.course.c202301020241.model.UserQuestionRecord;
import com.course.c202301020241.service.UserQuestionRecordService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
public class UserQuestionRecordServiceImpl implements UserQuestionRecordService {
    
    @Autowired
    private UserQuestionRecordMapper userQuestionRecordMapper;
    
    @Override
    public int addUserQuestionRecord(UserQuestionRecord record) {
        return userQuestionRecordMapper.addUserQuestionRecord(record);
    }
    
    @Override
    public int updateUserQuestionRecord(UserQuestionRecord record) {
        return userQuestionRecordMapper.updateUserQuestionRecord(record);
    }
    
    @Override
    public int deleteUserQuestionRecordById(Integer id) {
        return userQuestionRecordMapper.deleteUserQuestionRecordById(id);
    }
    
    @Override
    public UserQuestionRecord findUserQuestionRecordById(Integer id) {
        return userQuestionRecordMapper.findUserQuestionRecordById(id);
    }
    
    @Override
    public List<UserQuestionRecord> findUserQuestionRecordsByUserIdAndType(Integer userId, Integer recordType) {
        return userQuestionRecordMapper.findUserQuestionRecordsByUserIdAndType(userId, recordType);
    }
    
    @Override
    public List<UserQuestionRecord> findUserQuestionRecordsByUserId(Integer userId) {
        return userQuestionRecordMapper.findUserQuestionRecordsByUserId(userId);
    }
    
    @Override
    public UserQuestionRecord findUserQuestionRecordByUserAndQuestion(Integer userId, Integer questionId, Integer recordType) {
        return userQuestionRecordMapper.findUserQuestionRecordByUserAndQuestion(userId, questionId, recordType);
    }
}