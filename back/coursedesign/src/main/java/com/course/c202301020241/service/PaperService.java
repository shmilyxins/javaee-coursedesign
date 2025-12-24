package com.course.c202301020241.service;

import com.course.c202301020241.model.Paper;
import com.course.c202301020241.model.PaperQuestion;
import com.course.c202301020241.model.PaperWithQuestions;
import com.course.c202301020241.model.Question;
import com.course.c202301020241.model.QuestionConfig;

import java.util.List;

public interface PaperService {
    int addPaper(Paper paper);
    int updatePaper(Paper paper);
    int deletePaperById(Integer id);
    Paper findPaperById(Integer id);
    PaperWithQuestions findPaperWithQuestionsById(Integer id);
    List<Paper> findAllPapers();
    List<Paper> findPapersByCreatorId(Integer creatorId);
    List<Paper> searchPapersByName(String name);

    // 分页查询相关方法
    List<Paper> findPapersByPage(int pageNum, int pageSize);
    int countPapers();
    List<Paper> searchPapersByPage(String name, int pageNum, int pageSize);
    int countPapersByName(String name);

    // 试卷与题目的多对多关系操作
    boolean addQuestionToPaper(Integer paperId, Integer questionId, Integer score);
    boolean addQuestionToPaper(Integer paperId, Integer questionId, Integer score, Integer sort);
    boolean removeQuestionFromPaper(Integer paperId, Integer questionId);
    boolean updateQuestionScoreInPaper(Integer paperId, Integer questionId, Integer score);
    boolean updateQuestionSortInPaper(Integer paperId, Integer questionId, Integer sort);
    List<PaperQuestion> getQuestionsByPaperId(Integer paperId);
    List<Paper> getPapersByQuestionId(Integer questionId);

    // 保存试卷题目（批量更新）
    boolean savePaperQuestions(Integer paperId, List<PaperQuestion> paperQuestions);

    // 自动组卷
    int autoAssembly(Integer paperId, Integer difficulty, List<String> subjects, List<QuestionConfig> questionConfigs);
}