package com.course.c202301020241.service.impl;

import com.course.c202301020241.mapper.QuestionCategoryMapper;
import com.course.c202301020241.model.QuestionCategory;
import com.course.c202301020241.service.QuestionCategoryService;
import com.github.pagehelper.PageHelper;
import com.github.pagehelper.PageInfo;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
public class QuestionCategoryServiceImpl implements QuestionCategoryService {
    
    @Autowired
    private QuestionCategoryMapper questionCategoryMapper;
    
    @Override
    public List<QuestionCategory> findAllCategories() {
        return questionCategoryMapper.findAllCategories();
    }
    
    @Override
    public List<QuestionCategory> findAllCategoriesWithQuestions() {
        return questionCategoryMapper.findAllCategoriesWithQuestions();
    }
    
    @Override
    public QuestionCategory findCategoryById(Integer id) {
        return questionCategoryMapper.findCategoryById(id);
    }
    
    @Override
    public List<QuestionCategory> findCategoriesByName(String name) {
        return questionCategoryMapper.findCategoriesByName(name);
    }
    
    @Transactional
    @Override
    public int addCategory(QuestionCategory category) {
        category.setStatus(1); // 默认启用状态
        return questionCategoryMapper.addCategory(category);
    }
    
    @Transactional
    @Override
    public int updateCategory(QuestionCategory category) {
        return questionCategoryMapper.updateCategory(category);
    }
    
    @Override
    public int deleteCategoryById(Integer id) {
        return questionCategoryMapper.deleteCategoryById(id);
    }
    
    @Override
    public List<QuestionCategory> searchCategoriesByKey(String key) {
        return questionCategoryMapper.searchCategoriesByKey(key);
    }
    
    @Override
    public PageInfo<QuestionCategory> getAllCategoryByPage(int pageNum, int pageSize) {
        PageHelper.startPage(pageNum, pageSize);
        List<QuestionCategory> categoryList = questionCategoryMapper.findAllCategories();
        return new PageInfo<>(categoryList);
    }
}