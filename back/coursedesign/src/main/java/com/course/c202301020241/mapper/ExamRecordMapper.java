package com.course.c202301020241.mapper;

import com.course.c202301020241.model.ExamRecord;
import org.apache.ibatis.annotations.Mapper;

import java.util.List;

@Mapper
public interface ExamRecordMapper {
    int addExamRecord(ExamRecord record);
    int updateExamRecord(ExamRecord record);
    int deleteExamRecordById(Integer id);
    ExamRecord findExamRecordById(Integer id);
    List<ExamRecord> findExamRecordsByUserId(Integer userId);
    List<ExamRecord> findExamRecordsByUserIdAndType(Integer userId, Integer examType);
    List<ExamRecord> findAllExamRecords();
    List<ExamRecord> findExamRecordsByUserIdAndExamId(Integer userId, Integer examArrangementId);
}