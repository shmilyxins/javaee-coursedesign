package com.course.c202301020241.mapper;

import com.course.c202301020241.model.Question;
import com.course.c202301020241.model.QuestionInfo;
import org.apache.ibatis.annotations.Mapper;

import java.util.List;

@Mapper
public interface QuestionMapper {
    List<Question> findAllQuestions();
    Question findQuestionById(Integer id);
    List<Question> findQuestionsBySubject(String subject);
    List<Question> findQuestionsByIds(List<Integer> ids);
    int addQuestion(Question question);
    int addQuestionInfo(QuestionInfo questionInfo);
    int updateQuestion(Question question);
    int updateQuestionInfo(QuestionInfo questionInfo);
    int deleteQuestionById(Integer id);
    int deleteQuestionInfoById(Integer id);
    List<Question> findQuestionsByPaperId(Integer paperId);
}