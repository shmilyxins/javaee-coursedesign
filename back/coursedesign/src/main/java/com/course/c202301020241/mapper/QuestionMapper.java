package com.course.c202301020241.mapper;

import com.course.c202301020241.model.Question;
import com.course.c202301020241.model.QuestionInfo;
import org.apache.ibatis.annotations.Mapper;

import java.util.List;

@Mapper
public interface QuestionMapper {
    List<Question> findAllQuestions();
    Question findQuestionById(Integer id);
    List<Question> findQuestionsBySubject(String subject);
    List<Question> findQuestionsByIds(List<Integer> ids);
    int addQuestion(Question question);
    int addQuestionInfo(QuestionInfo questionInfo);
    int updateQuestion(Question question);
    int updateQuestionInfo(QuestionInfo questionInfo);
    int deleteQuestionById(Integer id);
    int deleteQuestionInfoById(Integer id);
    List<Question> findQuestionsByPaperId(Integer paperId);

    /**
     * 多条件搜索题目
     * @param keyword 关键词（题目内容）
     * @param type 题目类型
     * @param subject 学科
     * @param difficulty 难度
     * @param status 状态
     * @return 符合条件的题目列表
     */
    List<Question> searchQuestions(String keyword, Integer type, String subject, Integer difficulty, Integer status);

    /**
     * 根据学科和题目类型查找题目
     * @param subject 学科
     * @param type 题目类型（1-单选题，2-多选题，3-判断题）
     * @return 符合条件的题目列表
     */
    List<Question> findQuestionsBySubjectAndType(String subject, Integer type);

    /**
     * 根据学科查找指定数量的随机题目
     * @param subject 学科
     * @param count 题目数量
     * @return 符合条件的题目列表
     */
    List<Question> findQuestionsBySubjectWithLimit(String subject, int count);

    /**
     * 根据学科和题目类型查找指定数量的随机题目
     * @param subject 学科
     * @param type 题目类型（1-单选题，2-多选题，3-判断题）
     * @param count 题目数量
     * @return 符合条件的题目列表
     */
    List<Question> findQuestionsBySubjectAndTypeWithLimit(String subject, Integer type, int count);
}