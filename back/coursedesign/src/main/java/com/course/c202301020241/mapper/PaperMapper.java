package com.course.c202301020241.mapper;

import com.course.c202301020241.model.Paper;
import com.course.c202301020241.model.PaperWithQuestions;
import org.apache.ibatis.annotations.Mapper;

import java.util.List;

@Mapper
public interface PaperMapper {
    int addPaper(Paper paper);
    int updatePaper(Paper paper);
    int deletePaperById(Integer id);
    Paper findPaperById(Integer id);
    List<Paper> findAllPapers();
    List<Paper> findPapersByCreatorId(Integer creatorId);
    List<Paper> searchPapersByName(String name);
    
    // 分页查询相关方法
    List<Paper> findPapersByPage(int offset, int limit);
    int countPapers();
    List<Paper> searchPapersByPage(String name, int offset, int limit);
    int countPapersByName(String name);
    
    // 查询试卷及其题目信息
    PaperWithQuestions findPaperWithQuestionsById(Integer id);
}