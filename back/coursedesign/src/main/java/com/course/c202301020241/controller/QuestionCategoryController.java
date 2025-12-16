package com.course.c202301020241.controller;

import com.course.c202301020241.model.QuestionCategory;
import com.course.c202301020241.service.QuestionCategoryService;
import com.course.c202301020241.utils.Result;
import com.github.pagehelper.PageInfo;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.CrossOrigin;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@CrossOrigin
@RestController
@RequestMapping("/category")
public class QuestionCategoryController {
    
    @Autowired
    private QuestionCategoryService questionCategoryService;
    
    // 获取所有分类
    @RequestMapping("/getAllCategories")
    public Result getAllCategories() {
        List<QuestionCategory> categories = questionCategoryService.findAllCategories();
        return Result.ok().put("data", categories);
    }
    
    // 获取所有分类及其关联的题目
    @RequestMapping("/getAllCategoriesWithQuestions")
    public Result getAllCategoriesWithQuestions() {
        List<QuestionCategory> categories = questionCategoryService.findAllCategoriesWithQuestions();
        return Result.ok().put("data", categories);
    }
    
    // 分页获取分类
    @RequestMapping("/categoryListByPage")
    public Result categoryListByPage(int pageNum, int pageSize) {
        PageInfo<QuestionCategory> categoryList = questionCategoryService.getAllCategoryByPage(pageNum, pageSize);
        return Result.ok().put("data", categoryList);
    }
    
    // 根据ID获取分类
    @RequestMapping("/getCategoryById")
    public Result getCategoryById(Integer id) {
        QuestionCategory category = questionCategoryService.findCategoryById(id);
        if (category != null) {
            return Result.ok().put("data", category);
        } else {
            return Result.error("分类不存在");
        }
    }
    
    // 添加分类
    @RequestMapping("/addCategory")
    public Result addCategory(QuestionCategory category) {
        int result = questionCategoryService.addCategory(category);
        if (result > 0) {
            return Result.ok("添加分类成功");
        } else {
            return Result.error("添加分类失败");
        }
    }
    
    // 更新分类
    @RequestMapping("/updateCategory")
    public Result updateCategory(QuestionCategory category) {
        int result = questionCategoryService.updateCategory(category);
        if (result > 0) {
            return Result.ok("更新分类成功");
        } else {
            return Result.error("更新分类失败");
        }
    }
    
    // 删除分类
    @RequestMapping("/deleteCategory")
    public Result deleteCategory(Integer id) {
        int result = questionCategoryService.deleteCategoryById(id);
        if (result > 0) {
            return Result.ok("删除分类成功");
        } else {
            return Result.error("删除分类失败");
        }
    }
    
    // 搜索分类
    @RequestMapping("/searchCategory")
    public Result searchCategory(String keyword) {
        List<QuestionCategory> categories = questionCategoryService.searchCategoriesByKey(keyword);
        return Result.ok().put("data", categories);
    }
}