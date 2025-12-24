package com.course.c202301020241.controller;

import com.course.c202301020241.model.QuestionCategory;
import com.course.c202301020241.service.OperationLogService;
import com.course.c202301020241.service.QuestionCategoryService;
import com.course.c202301020241.utils.JwtUtils;
import com.course.c202301020241.utils.Result;
import com.github.pagehelper.PageInfo;
import jakarta.servlet.http.HttpServletRequest;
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

    @Autowired
    private OperationLogService operationLogService;

    @Autowired
    private JwtUtils jwtUtils;

    /**
     * 从请求中提取JWT token
     */
    private String extractToken(HttpServletRequest request) {
        if (request == null) {
            return null;
        }
        String authHeader = request.getHeader("Authorization");
        if (authHeader != null && authHeader.startsWith("Bearer ")) {
            return authHeader.substring(7);
        }
        return null;
    }
    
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
    public Result addCategory(QuestionCategory category, HttpServletRequest request) {
        // 获取操作者信息
        String operatorUsername = "未知用户";
        Integer operatorUserId = null;
        try {
            String token = extractToken(request);
            if (token != null) {
                operatorUsername = jwtUtils.getUsernameFromToken(token);
                operatorUserId = jwtUtils.getUserIdFromToken(token);
            }
        } catch (Exception e) {
            System.err.println("获取操作者信息失败: " + e.getMessage());
        }

        int result = questionCategoryService.addCategory(category);
        if (result > 0) {
            operationLogService.logSuccess(operatorUserId, operatorUsername, "ADD", "分类", "添加分类", category.getId(), category.getName());
            return Result.ok("添加分类成功");
        } else {
            operationLogService.logFailure(operatorUserId, operatorUsername, "ADD", "分类", "添加分类失败");
            return Result.error("添加分类失败");
        }
    }

    // 更新分类
    @RequestMapping("/updateCategory")
    public Result updateCategory(QuestionCategory category, HttpServletRequest request) {
        // 获取操作者信息
        String operatorUsername = "未知用户";
        Integer operatorUserId = null;
        try {
            String token = extractToken(request);
            if (token != null) {
                operatorUsername = jwtUtils.getUsernameFromToken(token);
                operatorUserId = jwtUtils.getUserIdFromToken(token);
            }
        } catch (Exception e) {
            System.err.println("获取操作者信息失败: " + e.getMessage());
        }

        int result = questionCategoryService.updateCategory(category);
        if (result > 0) {
            operationLogService.logSuccess(operatorUserId, operatorUsername, "UPDATE", "分类", "更新分类", category.getId(), category.getName());
            return Result.ok("更新分类成功");
        } else {
            operationLogService.logFailure(operatorUserId, operatorUsername, "UPDATE", "分类", "更新分类失败");
            return Result.error("更新分类失败");
        }
    }

    // 删除分类
    @RequestMapping("/deleteCategory")
    public Result deleteCategory(Integer id, HttpServletRequest request) {
        // 获取操作者信息
        String operatorUsername = "未知用户";
        Integer operatorUserId = null;
        try {
            String token = extractToken(request);
            if (token != null) {
                operatorUsername = jwtUtils.getUsernameFromToken(token);
                operatorUserId = jwtUtils.getUserIdFromToken(token);
            }
        } catch (Exception e) {
            System.err.println("获取操作者信息失败: " + e.getMessage());
        }

        // 先获取分类信息用于日志
        QuestionCategory category = questionCategoryService.findCategoryById(id);

        int result = questionCategoryService.deleteCategoryById(id);
        if (result > 0) {
            operationLogService.logSuccess(operatorUserId, operatorUsername, "DELETE", "分类", "删除分类", id, category != null ? category.getName() : null);
            return Result.ok("删除分类成功");
        } else {
            operationLogService.logFailure(operatorUserId, operatorUsername, "DELETE", "分类", "删除分类失败，ID: " + id);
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