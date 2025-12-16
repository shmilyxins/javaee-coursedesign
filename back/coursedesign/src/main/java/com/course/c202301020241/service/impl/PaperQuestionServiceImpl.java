package com.course.c202301020241.service.impl;

import com.course.c202301020241.mapper.PaperQuestionMapper;
import com.course.c202301020241.model.PaperQuestion;
import com.course.c202301020241.service.PaperQuestionService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
public class PaperQuestionServiceImpl implements PaperQuestionService {
    
    @Autowired
    private PaperQuestionMapper paperQuestionMapper;
    
    @Override
    public int addPaperQuestion(PaperQuestion paperQuestion) {
        return paperQuestionMapper.addPaperQuestion(paperQuestion);
    }
    
    @Override
    public int updatePaperQuestion(PaperQuestion paperQuestion) {
        return paperQuestionMapper.updatePaperQuestion(paperQuestion);
    }
    
    @Override
    public int deletePaperQuestionById(Integer id) {
        return paperQuestionMapper.deletePaperQuestionById(id);
    }
    
    @Override
    public PaperQuestion findPaperQuestionById(Integer id) {
        return paperQuestionMapper.findPaperQuestionById(id);
    }
    
    @Override
    public List<PaperQuestion> findPaperQuestionsByPaperId(Integer paperId) {
        return paperQuestionMapper.findPaperQuestionsByPaperId(paperId);
    }
    
    @Override
    public List<PaperQuestion> findPaperQuestionsByQuestionId(Integer questionId) {
        return paperQuestionMapper.findPaperQuestionsByQuestionId(questionId);
    }
}