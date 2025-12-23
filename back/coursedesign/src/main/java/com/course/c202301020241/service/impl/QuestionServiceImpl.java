package com.course.c202301020241.service.impl;

import com.course.c202301020241.mapper.QuestionMapper;
import com.course.c202301020241.model.Question;
import com.course.c202301020241.model.QuestionInfo;
import com.course.c202301020241.model.User;
import com.course.c202301020241.model.UserInfo;
import com.course.c202301020241.service.QuestionService;
import com.github.pagehelper.PageHelper;
import com.github.pagehelper.PageInfo;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
public class QuestionServiceImpl implements QuestionService {
    
    @Autowired
    private QuestionMapper questionMapper;
    
    @Override
    public List<Question> findAllQuestions() {
        return questionMapper.findAllQuestions();
    }
    
    @Override
    public Question findQuestionById(Integer id) {
        return questionMapper.findQuestionById(id);
    }
    
    @Override
    public List<Question> findQuestionsBySubject(String subject) {
        return questionMapper.findQuestionsBySubject(subject);
    }
    
    @Override
    public List<Question> findQuestionsByIds(List<Integer> ids) {
        return questionMapper.findQuestionsByIds(ids);
    }
    
    @Transactional
    @Override
    public int addQuestion(Question question) {
        question.setStatus(1);
        int result = questionMapper.addQuestion(question);
        QuestionInfo questionInfo = question.getQuestionInfo();
        questionInfo.setQuestionId(question.getId());
        if (result > 0) {
            return questionMapper.addQuestionInfo(questionInfo);
        }
        return 0;
    }
    
    @Transactional
    @Override
    public int updateQuestion(Question question) {
        int result = questionMapper.updateQuestion(question);
        if (result > 0 && question.getQuestionInfo() != null) {
            return questionMapper.updateQuestionInfo(question.getQuestionInfo());
        }
        return 0;
    }
    
    @Override
    public int deleteQuestionById(Integer id) {
        int result = questionMapper.deleteQuestionById(id);
        if (result > 0) {
            questionMapper.deleteQuestionInfoById(id);
        }
        return result;
    }

    @Override
    public PageInfo<Question> getAllQuestionByPage(int pageNum, int pageSize) {
        PageHelper.startPage(pageNum, pageSize);
        List<Question> questionList = questionMapper.findAllQuestions();
        return PageInfo.of(questionList);
    }

    @Override
    public List<Question> findQuestionsByPaperId(Integer paperId) {
        return questionMapper.findQuestionsByPaperId(paperId);
    }

    @Override
    public List<Question> searchQuestions(String keyword, Integer type, String subject, Integer difficulty, Integer status) {
        return questionMapper.searchQuestions(keyword, type, subject, difficulty, status);
    }
}