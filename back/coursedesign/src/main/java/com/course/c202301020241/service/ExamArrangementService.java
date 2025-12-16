package com.course.c202301020241.service;

import com.course.c202301020241.model.ExamArrangement;

import java.util.List;

public interface ExamArrangementService {
    int addExamArrangement(ExamArrangement examArrangement);
    int updateExamArrangement(ExamArrangement examArrangement);
    int deleteExamArrangementById(Integer id);
    ExamArrangement findExamArrangementById(Integer id);
    ExamArrangement findExamArrangementWithPaperById(Integer id);
    List<ExamArrangement> findAllExamArrangements();
    List<ExamArrangement> findAllExamArrangementsWithPaper();
    List<ExamArrangement> findExamArrangementsByName(String name);

    // 分页查询相关方法
    List<ExamArrangement> findExamArrangementsByPage(int pageNum, int pageSize);
    List<ExamArrangement> findExamArrangementsByPageWithPaper(int pageNum, int pageSize);
    int countExamArrangements();
    List<ExamArrangement> searchExamArrangementsByPage(String name, int pageNum, int pageSize);
    List<ExamArrangement> searchExamArrangementsByPageWithPaper(String name, int pageNum, int pageSize);
    int countExamArrangementsByName(String name);
}