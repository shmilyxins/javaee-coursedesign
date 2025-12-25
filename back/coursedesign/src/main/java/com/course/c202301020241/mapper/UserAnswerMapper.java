package com.course.c202301020241.mapper;

import com.course.c202301020241.model.UserAnswer;
import org.apache.ibatis.annotations.Mapper;

import java.util.List;

@Mapper
public interface UserAnswerMapper {
    int addUserAnswer(UserAnswer userAnswer);
    int addUserAnswers(List<UserAnswer> userAnswers);
    int updateUserAnswer(UserAnswer userAnswer);
    int deleteUserAnswerById(Integer id);
    int deleteUserAnswersByExamRecordId(Integer examRecordId);
    UserAnswer findUserAnswerById(Integer id);
    List<UserAnswer> findUserAnswersByExamRecordId(Integer examRecordId);
    List<UserAnswer> findUserAnswersByQuestionId(Integer questionId);
    List<UserAnswer> findAllUserAnswers();
    List<UserAnswer> findUserAnswersByUserId(Integer userId);
    UserAnswer findUserAnswer(Integer examRecordId, Integer questionId);
}