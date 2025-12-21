package com.course.c202301020241.service.impl;

import com.course.c202301020241.mapper.ExamRecordMapper;
import com.course.c202301020241.model.ExamRecord;
import com.course.c202301020241.service.ExamRecordService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
public class ExamRecordServiceImpl implements ExamRecordService {
    
    @Autowired
    private ExamRecordMapper examRecordMapper;
    
    @Override
    public int addExamRecord(ExamRecord record) {
        return examRecordMapper.addExamRecord(record);
    }
    
    @Override
    public int updateExamRecord(ExamRecord record) {
        return examRecordMapper.updateExamRecord(record);
    }
    
    @Override
    public int deleteExamRecordById(Integer id) {
        return examRecordMapper.deleteExamRecordById(id);
    }
    
    @Override
    public ExamRecord findExamRecordById(Integer id) {
        return examRecordMapper.findExamRecordById(id);
    }
    
    @Override
    public List<ExamRecord> findExamRecordsByUserId(Integer userId) {
        return examRecordMapper.findExamRecordsByUserId(userId);
    }
    
    @Override
    public List<ExamRecord> findExamRecordsByUserIdAndType(Integer userId, Integer examType) {
        return examRecordMapper.findExamRecordsByUserIdAndType(userId, examType);
    }
    
    @Override
    public List<ExamRecord> findAllExamRecords() {
        return examRecordMapper.findAllExamRecords();
    }

    @Override
    public List<ExamRecord> findExamRecordsByUserIdAndExamId(Integer userId, Integer examArrangementId) {
        return examRecordMapper.findExamRecordsByUserIdAndExamId(userId, examArrangementId);
    }
}