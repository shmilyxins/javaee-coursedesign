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

import java.util.ArrayList;
import java.util.Collections;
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
    public int deleteQuestionsByPaperId(Integer paperId) {
        // 先获取该试卷的所有题目
        List<Question> questions = questionMapper.findQuestionsByPaperId(paperId);
        int count = 0;

        // 逐个删除题目和题目详情
        for (Question question : questions) {
            int result = questionMapper.deleteQuestionById(question.getId());
            if (result > 0) {
                questionMapper.deleteQuestionInfoById(question.getId());
                count++;
            }
        }

        return count;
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

    @Override
    public List<Question> getRandomQuestionsBySubjectsAndType(List<String> subjects, Integer type, Integer count) {
        // 从所有指定学科中获取符合题目类型的所有题目
        List<Question> allQuestions = new ArrayList<>();

        // 使用LinkedHashMap去重（按题目ID去重，保持插入顺序）
        java.util.Map<Integer, Question> questionMap = new java.util.LinkedHashMap<>();

        for (String subject : subjects) {
            List<Question> questions = questionMapper.findQuestionsBySubjectAndType(subject, type);
            // 去重添加题目（按题目ID）
            for (Question q : questions) {
                if (!questionMap.containsKey(q.getId())) {
                    questionMap.put(q.getId(), q);
                }
            }
        }

        // 转换为列表
        allQuestions = new ArrayList<>(questionMap.values());

        // 如果题目数量不足，返回所有可用题目
        if (allQuestions.size() <= count) {
            return allQuestions;
        }

        // 随机打乱并返回指定数量的题目
        Collections.shuffle(allQuestions);
        return allQuestions.subList(0, count);
    }
}