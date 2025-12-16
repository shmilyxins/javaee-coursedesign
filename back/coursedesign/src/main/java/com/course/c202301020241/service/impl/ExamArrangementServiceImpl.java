package com.course.c202301020241.service.impl;

import com.course.c202301020241.mapper.ExamArrangementMapper;
import com.course.c202301020241.model.ExamArrangement;
import com.course.c202301020241.service.ExamArrangementService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
public class ExamArrangementServiceImpl implements ExamArrangementService {
    
    @Autowired
    private ExamArrangementMapper examArrangementMapper;
    
    @Override
    public int addExamArrangement(ExamArrangement examArrangement) {
        return examArrangementMapper.addExamArrangement(examArrangement);
    }
    
    @Override
    public int updateExamArrangement(ExamArrangement examArrangement) {
        return examArrangementMapper.updateExamArrangement(examArrangement);
    }
    
    @Override
    public int deleteExamArrangementById(Integer id) {
        return examArrangementMapper.deleteExamArrangementById(id);
    }
    
    @Override
    public ExamArrangement findExamArrangementById(Integer id) {
        return examArrangementMapper.findExamArrangementById(id);
    }
    
    @Override
    public ExamArrangement findExamArrangementWithPaperById(Integer id) {
        return examArrangementMapper.findExamArrangementWithPaperById(id);
    }
    
    @Override
    public List<ExamArrangement> findAllExamArrangements() {
        return examArrangementMapper.findAllExamArrangements();
    }

    @Override
    public List<ExamArrangement> findAllExamArrangementsWithPaper() {
        return examArrangementMapper.findAllExamArrangementsWithPaper();
    }

    @Override
    public List<ExamArrangement> findExamArrangementsByName(String name) {
        return examArrangementMapper.findExamArrangementsByName(name);
    }
    
    @Override
    public List<ExamArrangement> findExamArrangementsByPage(int pageNum, int pageSize) {
        int offset = (pageNum - 1) * pageSize;
        return examArrangementMapper.findExamArrangementsByPage(offset, pageSize);
    }
    
    @Override
    public List<ExamArrangement> findExamArrangementsByPageWithPaper(int pageNum, int pageSize) {
        int offset = (pageNum - 1) * pageSize;
        return examArrangementMapper.findExamArrangementsByPageWithPaper(offset, pageSize);
    }
    
    @Override
    public int countExamArrangements() {
        return examArrangementMapper.countExamArrangements();
    }
    
    @Override
    public List<ExamArrangement> searchExamArrangementsByPage(String name, int pageNum, int pageSize) {
        int offset = (pageNum - 1) * pageSize;
        return examArrangementMapper.searchExamArrangementsByPage(name, offset, pageSize);
    }
    
    @Override
    public List<ExamArrangement> searchExamArrangementsByPageWithPaper(String name, int pageNum, int pageSize) {
        int offset = (pageNum - 1) * pageSize;
        return examArrangementMapper.searchExamArrangementsByPageWithPaper(name, offset, pageSize);
    }
    
    @Override
    public int countExamArrangementsByName(String name) {
        return examArrangementMapper.countExamArrangementsByName(name);
    }
}