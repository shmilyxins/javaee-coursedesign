package com.course.c202301020241.service.impl;

import com.course.c202301020241.mapper.PaperMapper;
import com.course.c202301020241.mapper.PaperQuestionMapper;
import com.course.c202301020241.mapper.QuestionMapper;
import com.course.c202301020241.model.Paper;
import com.course.c202301020241.model.PaperQuestion;
import com.course.c202301020241.model.PaperWithQuestions;
import com.course.c202301020241.model.Question;
import com.course.c202301020241.model.QuestionConfig;
import com.course.c202301020241.service.PaperService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

@Service
public class PaperServiceImpl implements PaperService {
    
    @Autowired
    private PaperMapper paperMapper;
    
    @Autowired
    private PaperQuestionMapper paperQuestionMapper;
    
    @Autowired
    private QuestionMapper questionMapper;
    
    @Override
    public int addPaper(Paper paper) {
        return paperMapper.addPaper(paper);
    }
    
    @Override
    public int updatePaper(Paper paper) {
        return paperMapper.updatePaper(paper);
    }
    
    @Override
    public int deletePaperById(Integer id) {
        // 删除试卷时，同时删除试卷与题目的关联关系
        paperQuestionMapper.deletePaperQuestionByPaperId(id);
        return paperMapper.deletePaperById(id);
    }
    
    @Override
    public Paper findPaperById(Integer id) {
        return paperMapper.findPaperById(id);
    }
    
    @Override
    public PaperWithQuestions findPaperWithQuestionsById(Integer id) {
        return paperMapper.findPaperWithQuestionsById(id);
    }
    
    @Override
    public List<Paper> findAllPapers() {
        return paperMapper.findAllPapers();
    }
    
    @Override
    public List<Paper> findPapersByCreatorId(Integer creatorId) {
        return paperMapper.findPapersByCreatorId(creatorId);
    }
    
    @Override
    public List<Paper> searchPapersByName(String name) {
        return paperMapper.searchPapersByName(name);
    }
    
    @Override
    public List<Paper> findPapersByPage(int pageNum, int pageSize) {
        int offset = (pageNum - 1) * pageSize;
        return paperMapper.findPapersByPage(offset, pageSize);
    }
    
    @Override
    public int countPapers() {
        return paperMapper.countPapers();
    }
    
    @Override
    public List<Paper> searchPapersByPage(String name, int pageNum, int pageSize) {
        int offset = (pageNum - 1) * pageSize;
        return paperMapper.searchPapersByPage(name, offset, pageSize);
    }
    
    @Override
    public int countPapersByName(String name) {
        return paperMapper.countPapersByName(name);
    }
    
    @Override
    public boolean addQuestionToPaper(Integer paperId, Integer questionId, Integer score) {
        return addQuestionToPaper(paperId, questionId, score, 0);
    }
    
    @Override
    public boolean addQuestionToPaper(Integer paperId, Integer questionId, Integer score, Integer sort) {
        // 检查试卷和题目是否存在
        Paper paper = paperMapper.findPaperById(paperId);
        Question question = questionMapper.findQuestionById(questionId);
        
        if (paper == null || question == null) {
            return false;
        }
        
        // 检查是否已经关联
        List<PaperQuestion> existingRelations = paperQuestionMapper.findPaperQuestionsByPaperIdAndQuestionId(paperId, questionId);
        if (!existingRelations.isEmpty()) {
            return false; // 已经存在关联
        }
        
        // 创建关联
        PaperQuestion paperQuestion = new PaperQuestion();
        paperQuestion.setPaperId(paperId);
        paperQuestion.setQuestionId(questionId);
        paperQuestion.setScore(score != null ? score : 1); // 默认分数为1
        paperQuestion.setSort(sort != null ? sort : 0); // 默认排序为0
        
        int result = paperQuestionMapper.addPaperQuestion(paperQuestion);
        return result > 0;
    }
    
    @Override
    public boolean removeQuestionFromPaper(Integer paperId, Integer questionId) {
        // 删除试卷与题目的关联关系
        int result = paperQuestionMapper.deletePaperQuestionByPaperIdAndQuestionId(paperId, questionId);
        return result > 0;
    }
    
    @Override
    public boolean updateQuestionScoreInPaper(Integer paperId, Integer questionId, Integer score) {
        // 检查试卷和题目是否存在
        Paper paper = paperMapper.findPaperById(paperId);
        Question question = questionMapper.findQuestionById(questionId);
        
        if (paper == null || question == null) {
            return false;
        }
        
        // 查找现有的关联关系
        List<PaperQuestion> existingRelations = paperQuestionMapper.findPaperQuestionsByPaperIdAndQuestionId(paperId, questionId);
        if (existingRelations.isEmpty()) {
            return false; // 关联关系不存在
        }
        
        // 更新分数
        PaperQuestion paperQuestion = existingRelations.get(0);
        paperQuestion.setScore(score);
        
        int result = paperQuestionMapper.updatePaperQuestion(paperQuestion);
        return result > 0;
    }
    
    @Override
    public boolean updateQuestionSortInPaper(Integer paperId, Integer questionId, Integer sort) {
        // 检查试卷和题目是否存在
        Paper paper = paperMapper.findPaperById(paperId);
        Question question = questionMapper.findQuestionById(questionId);
        
        if (paper == null || question == null) {
            return false;
        }
        
        // 查找现有的关联关系
        List<PaperQuestion> existingRelations = paperQuestionMapper.findPaperQuestionsByPaperIdAndQuestionId(paperId, questionId);
        if (existingRelations.isEmpty()) {
            return false; // 关联关系不存在
        }
        
        // 更新排序
        PaperQuestion paperQuestion = existingRelations.get(0);
        paperQuestion.setSort(sort);
        
        int result = paperQuestionMapper.updatePaperQuestion(paperQuestion);
        return result > 0;
    }
    
    @Override
    public List<PaperQuestion> getQuestionsByPaperId(Integer paperId) {
        return paperQuestionMapper.findPaperQuestionsByPaperId(paperId);
    }
    
    @Override
    public List<Paper> getPapersByQuestionId(Integer questionId) {
        List<PaperQuestion> paperQuestions = paperQuestionMapper.findPaperQuestionsByQuestionId(questionId);
        List<Paper> papers = new ArrayList<>();
        
        for (PaperQuestion paperQuestion : paperQuestions) {
            Paper paper = paperMapper.findPaperById(paperQuestion.getPaperId());
            if (paper != null) {
                papers.add(paper);
            }
        }
        
        return papers;
    }
    
    @Override
    public boolean savePaperQuestions(Integer paperId, List<PaperQuestion> paperQuestions) {
        // 检查试卷是否存在
        Paper paper = paperMapper.findPaperById(paperId);
        if (paper == null) {
            return false;
        }
        
        // 先删除试卷中所有现有的题目关联
        paperQuestionMapper.deletePaperQuestionByPaperId(paperId);
        
        // 添加新的题目关联
        boolean success = true;
        for (PaperQuestion paperQuestion : paperQuestions) {
            // 确保paperId一致
            paperQuestion.setPaperId(paperId);
            int result = paperQuestionMapper.addPaperQuestion(paperQuestion);
            if (result <= 0) {
                success = false;
            }
        }
        
        return success;
    }

    @Override
    public int autoAssembly(Integer paperId, Integer difficulty, List<String> subjects, List<QuestionConfig> questionConfigs) {
        System.out.println("===== 自动组卷开始 =====");
        System.out.println("试卷ID: " + paperId);
        System.out.println("难度: " + (difficulty == 1 ? "简单" : difficulty == 2 ? "中等" : "困难"));
        System.out.println("学科范围: " + (subjects != null && !subjects.isEmpty() ? subjects : "所有学科"));
        System.out.println("题型配置: " + questionConfigs);

        // 检查试卷是否存在
        Paper paper = paperMapper.findPaperById(paperId);
        if (paper == null) {
            System.err.println("试卷不存在，ID: " + paperId);
            return 0;
        }

        // 清空试卷中已有的题目
        paperQuestionMapper.deletePaperQuestionByPaperId(paperId);

        int addedCount = 0;
        int sort = 1;
        List<String> warningMessages = new ArrayList<>();

        // 为每种题型配置选择题目
        for (QuestionConfig config : questionConfigs) {
            String typeName = config.getType() == 1 ? "单选题" : config.getType() == 2 ? "多选题" : "判断题";
            System.out.println("--- 处理题型: " + typeName + ", 需要数量: " + config.getCount() + " ---");

            if (config.getCount() == null || config.getCount() <= 0) {
                System.out.println("跳过数量为0的题型");
                continue;
            }

            // 搜索符合条件的题目（支持多学科）
            List<Question> availableQuestions = new ArrayList<>();

            // 如果没有选择学科或学科列表为空，则搜索所有学科
            if (subjects == null || subjects.isEmpty()) {
                System.out.println("学科为空，搜索所有学科");
                List<Question> allQuestions = questionMapper.searchQuestions(
                    null,           // keyword
                    config.getType(), // type
                    null,           // subject (null表示所有学科)
                    difficulty,     // difficulty
                    1               // status (enabled)
                );
                availableQuestions.addAll(allQuestions);
                System.out.println("所有学科搜索到 " + allQuestions.size() + " 道题目");
            } else {
                // 遍历每个选中的学科，搜索题目并合并结果
                for (String subject : subjects) {
                    System.out.println("搜索学科: " + subject);
                    List<Question> subjectQuestions = questionMapper.searchQuestions(
                        null,           // keyword
                        config.getType(), // type
                        subject,        // subject
                        difficulty,     // difficulty
                        1               // status (enabled)
                    );
                    System.out.println("学科 " + subject + " 搜索到 " + subjectQuestions.size() + " 道题目");

                    // 去重添加题目（按题目ID）
                    for (Question q : subjectQuestions) {
                        boolean exists = false;
                        for (Question existing : availableQuestions) {
                            if (existing.getId().equals(q.getId())) {
                                exists = true;
                                break;
                            }
                        }
                        if (!exists) {
                            availableQuestions.add(q);
                        }
                    }
                }
                System.out.println("去重后共有 " + availableQuestions.size() + " 道题目");
            }

            // 获取已选题目ID（避免重复添加）
            List<PaperQuestion> existingQuestions = paperQuestionMapper.findPaperQuestionsByPaperId(paperId);
            List<Integer> existingQuestionIds = new ArrayList<>();
            for (PaperQuestion pq : existingQuestions) {
                existingQuestionIds.add(pq.getQuestionId());
            }

            // 过滤掉已选题目
            List<Question> filteredQuestions = new ArrayList<>();
            for (Question q : availableQuestions) {
                if (!existingQuestionIds.contains(q.getId())) {
                    filteredQuestions.add(q);
                }
            }
            System.out.println("过滤已选题目后剩余 " + filteredQuestions.size() + " 道题目");

            // 随机打乱题目顺序
            Collections.shuffle(filteredQuestions);

            // 取出指定数量的题目
            int count = Math.min(config.getCount(), filteredQuestions.size());
            System.out.println("实际添加 " + count + " 道题目");

            // 如果题目不足，记录警告
            if (count < config.getCount()) {
                String warning = String.format("警告：%s题目不足，需要%d道，但只找到%d道",
                    typeName, config.getCount(), count);
                System.out.println(warning);
                warningMessages.add(warning);
            }

            for (int i = 0; i < count; i++) {
                Question question = filteredQuestions.get(i);
                PaperQuestion paperQuestion = new PaperQuestion();
                paperQuestion.setPaperId(paperId);
                paperQuestion.setQuestionId(question.getId());
                paperQuestion.setScore(config.getScore() != null ? config.getScore() : 1);
                paperQuestion.setSort(sort++);

                int result = paperQuestionMapper.addPaperQuestion(paperQuestion);
                if (result > 0) {
                    addedCount++;
                }
            }
        }

        System.out.println("===== 自动组卷结束，共添加 " + addedCount + " 道题目 =====");
        if (!warningMessages.isEmpty()) {
            System.out.println("===== 警告信息 =====");
            for (String warning : warningMessages) {
                System.out.println(warning);
            }
        }
        return addedCount;
    }
}