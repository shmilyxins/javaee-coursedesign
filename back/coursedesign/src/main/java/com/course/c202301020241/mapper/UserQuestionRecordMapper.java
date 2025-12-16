package com.course.c202301020241.mapper;

import com.course.c202301020241.model.UserQuestionRecord;
import org.apache.ibatis.annotations.Mapper;

import java.util.List;

@Mapper
public interface UserQuestionRecordMapper {
    int addUserQuestionRecord(UserQuestionRecord record);
    int updateUserQuestionRecord(UserQuestionRecord record);
    int deleteUserQuestionRecordById(Integer id);
    UserQuestionRecord findUserQuestionRecordById(Integer id);
    List<UserQuestionRecord> findUserQuestionRecordsByUserIdAndType(Integer userId, Integer recordType);
    List<UserQuestionRecord> findUserQuestionRecordsByUserId(Integer userId);
    UserQuestionRecord findUserQuestionRecordByUserAndQuestion(Integer userId, Integer questionId, Integer recordType);
}