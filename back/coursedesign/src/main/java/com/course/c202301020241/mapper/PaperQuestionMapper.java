package com.course.c202301020241.mapper;

import com.course.c202301020241.model.PaperQuestion;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import java.util.List;
import java.util.Map;

@Mapper
public interface PaperQuestionMapper {
    int addPaperQuestion(PaperQuestion paperQuestion);
    int updatePaperQuestion(PaperQuestion paperQuestion);
    int deletePaperQuestionById(Integer id);
    int deletePaperQuestionByPaperId(Integer paperId);
    int deletePaperQuestionByPaperIdAndQuestionId(@Param("paperId") Integer paperId, @Param("questionId") Integer questionId);
    PaperQuestion findPaperQuestionById(Integer id);
    List<PaperQuestion> findPaperQuestionsByPaperId(Integer paperId);
    List<PaperQuestion> findPaperQuestionsByQuestionId(Integer questionId);
    List<PaperQuestion> findPaperQuestionsByPaperIdAndQuestionId(@Param("paperId") Integer paperId, @Param("questionId") Integer questionId);
}