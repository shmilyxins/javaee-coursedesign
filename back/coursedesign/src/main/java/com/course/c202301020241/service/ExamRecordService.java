package com.course.c202301020241.service;

import com.course.c202301020241.model.ExamRecord;
import java.util.List;

public interface ExamRecordService {
    int addExamRecord(ExamRecord record);
    int updateExamRecord(ExamRecord record);
    int deleteExamRecordById(Integer id);
    ExamRecord findExamRecordById(Integer id);
    List<ExamRecord> findExamRecordsByUserId(Integer userId);
    List<ExamRecord> findExamRecordsByUserIdAndType(Integer userId, Integer examType);
    List<ExamRecord> findAllExamRecords();
    List<ExamRecord> findExamRecordsByUserIdAndExamId(Integer userId, Integer examArrangementId);
}