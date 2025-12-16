package com.course.c202301020241.mapper;

import com.course.c202301020241.model.ExamArrangement;
import org.apache.ibatis.annotations.Mapper;

import java.util.List;

@Mapper
public interface ExamArrangementMapper {
    int addExamArrangement(ExamArrangement examArrangement);
    int updateExamArrangement(ExamArrangement examArrangement);
    int deleteExamArrangementById(Integer id);
    ExamArrangement findExamArrangementById(Integer id);
    ExamArrangement findExamArrangementWithPaperById(Integer id);
    List<ExamArrangement> findAllExamArrangements();
    List<ExamArrangement> findAllExamArrangementsWithPaper();
    List<ExamArrangement> findExamArrangementsByName(String name);
    List<ExamArrangement> findExamArrangementsByNameWithPaper(String name);
    
    // 分页查询相关方法
    List<ExamArrangement> findExamArrangementsByPage(int offset, int limit);
    List<ExamArrangement> findExamArrangementsByPageWithPaper(int offset, int limit);
    int countExamArrangements();
    List<ExamArrangement> searchExamArrangementsByPage(String name, int offset, int limit);
    List<ExamArrangement> searchExamArrangementsByPageWithPaper(String name, int offset, int limit);
    int countExamArrangementsByName(String name);
}