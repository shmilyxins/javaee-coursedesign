package com.course.c202301020241.service;

import com.course.c202301020241.model.UserQuestionRecord;
import java.util.List;

public interface UserQuestionRecordService {
    int addUserQuestionRecord(UserQuestionRecord record);
    int updateUserQuestionRecord(UserQuestionRecord record);
    int deleteUserQuestionRecordById(Integer id);
    UserQuestionRecord findUserQuestionRecordById(Integer id);
    List<UserQuestionRecord> findUserQuestionRecordsByUserIdAndType(Integer userId, Integer recordType);
    List<UserQuestionRecord> findUserQuestionRecordsByUserId(Integer userId);
    UserQuestionRecord findUserQuestionRecordByUserAndQuestion(Integer userId, Integer questionId, Integer recordType);
}