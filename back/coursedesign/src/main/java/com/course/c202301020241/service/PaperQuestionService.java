package com.course.c202301020241.service;

import com.course.c202301020241.model.PaperQuestion;
import java.util.List;

public interface PaperQuestionService {
    int addPaperQuestion(PaperQuestion paperQuestion);
    int updatePaperQuestion(PaperQuestion paperQuestion);
    int deletePaperQuestionById(Integer id);
    PaperQuestion findPaperQuestionById(Integer id);
    List<PaperQuestion> findPaperQuestionsByPaperId(Integer paperId);
    List<PaperQuestion> findPaperQuestionsByQuestionId(Integer questionId);
}