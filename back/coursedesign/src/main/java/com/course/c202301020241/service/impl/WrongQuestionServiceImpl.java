package com.course.c202301020241.service.impl;

import com.course.c202301020241.mapper.WrongQuestionMapper;
import com.course.c202301020241.model.WrongQuestion;
import com.course.c202301020241.service.WrongQuestionService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.Date;
import java.util.List;

@Service
public class WrongQuestionServiceImpl implements WrongQuestionService {

    @Autowired
    private WrongQuestionMapper wrongQuestionMapper;

    @Override
    public List<WrongQuestion> findWrongQuestionsByUserId(Integer userId) {
        return wrongQuestionMapper.findWrongQuestionsByUserId(userId);
    }

    @Override
    public WrongQuestion findWrongQuestionByUserIdAndQuestionId(Integer userId, Integer questionId) {
        return wrongQuestionMapper.findWrongQuestionByUserIdAndQuestionId(userId, questionId);
    }

    @Override
    public int addWrongQuestion(WrongQuestion wrongQuestion) {
        // 设置默认值
        if (wrongQuestion.getWrongCount() == null) {
            wrongQuestion.setWrongCount(1);
        }
        if (wrongQuestion.getCorrectedCount() == null) {
            wrongQuestion.setCorrectedCount(0);
        }
        if (wrongQuestion.getStatus() == null) {
            wrongQuestion.setStatus(1); // 仍需练习
        }
        Date now = new Date();
        if (wrongQuestion.getFirstWrongTime() == null) {
            wrongQuestion.setFirstWrongTime(now);
        }
        wrongQuestion.setLastWrongTime(now);

        return wrongQuestionMapper.addWrongQuestion(wrongQuestion);
    }

    @Override
    public int updateWrongQuestion(WrongQuestion wrongQuestion) {
        wrongQuestion.setUpdateTime(new Date());
        return wrongQuestionMapper.updateWrongQuestion(wrongQuestion);
    }

    @Override
    public int deleteWrongQuestion(Integer id) {
        return wrongQuestionMapper.deleteWrongQuestion(id);
    }

    @Override
    public List<WrongQuestion> findWrongQuestionsByUserIdAndSubject(Integer userId, String subject) {
        return wrongQuestionMapper.findWrongQuestionsByUserIdAndSubject(userId, subject);
    }

    @Override
    public int markAsMastered(Integer id) {
        return wrongQuestionMapper.markAsMastered(id);
    }

    @Override
    public int deleteWrongQuestionsByUserIdAndQuestionIds(Integer userId, List<Integer> questionIds) {
        return wrongQuestionMapper.deleteWrongQuestionsByUserIdAndQuestionIds(userId, questionIds);
    }

    @Override
    public int incrementWrongCount(Integer userId, Integer questionId) {
        WrongQuestion wrongQuestion = findWrongQuestionByUserIdAndQuestionId(userId, questionId);
        if (wrongQuestion != null) {
            wrongQuestion.setWrongCount(wrongQuestion.getWrongCount() + 1);
            wrongQuestion.setLastWrongTime(new Date());
            return updateWrongQuestion(wrongQuestion);
        } else {
            // 如果不存在记录，创建新的
            WrongQuestion newWrongQuestion = new WrongQuestion();
            newWrongQuestion.setUserId(userId);
            newWrongQuestion.setQuestionId(questionId);
            return addWrongQuestion(newWrongQuestion);
        }
    }

    @Override
    public int incrementCorrectedCount(Integer userId, Integer questionId) {
        WrongQuestion wrongQuestion = findWrongQuestionByUserIdAndQuestionId(userId, questionId);
        if (wrongQuestion != null) {
            wrongQuestion.setCorrectedCount(wrongQuestion.getCorrectedCount() + 1);
            wrongQuestion.setUpdateTime(new Date());
            return updateWrongQuestion(wrongQuestion);
        }
        return 0;
    }

    @Override
    public int addNote(Integer id, String note) {
        WrongQuestion wrongQuestion = new WrongQuestion();
        wrongQuestion.setId(id);
        wrongQuestion.setNote(note);
        return updateWrongQuestion(wrongQuestion);
    }
}