package com.course.c202301020241.mapper;

import com.course.c202301020241.model.QuestionCategory;
import org.apache.ibatis.annotations.Mapper;

import java.util.List;

@Mapper
public interface QuestionCategoryMapper {
    List<QuestionCategory> findAllCategories();
    List<QuestionCategory> findAllCategoriesWithQuestions();
    QuestionCategory findCategoryById(Integer id);
    List<QuestionCategory> findCategoriesByName(String name);
    int addCategory(QuestionCategory category);
    int updateCategory(QuestionCategory category);
    int deleteCategoryById(Integer id);
    List<QuestionCategory> searchCategoriesByKey(String key);
}