package com.course.c202301020241.service;

import com.course.c202301020241.model.QuestionCategory;
import com.github.pagehelper.PageInfo;

import java.util.List;

public interface QuestionCategoryService {
    List<QuestionCategory> findAllCategories();
    List<QuestionCategory> findAllCategoriesWithQuestions();
    QuestionCategory findCategoryById(Integer id);
    List<QuestionCategory> findCategoriesByName(String name);
    int addCategory(QuestionCategory category);
    int updateCategory(QuestionCategory category);
    int deleteCategoryById(Integer id);
    List<QuestionCategory> searchCategoriesByKey(String key);
    PageInfo<QuestionCategory> getAllCategoryByPage(int pageNum, int pageSize);
}