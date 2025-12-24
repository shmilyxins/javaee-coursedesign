package com.course.c202301020241.service;

import com.course.c202301020241.model.FavoriteQuestion;

import java.util.List;

public interface FavoriteQuestionService {

    // 添加收藏
    int addFavoriteQuestion(FavoriteQuestion favoriteQuestion);

    // 删除收藏
    int deleteFavoriteQuestionById(Integer id);

    // 根据用户ID和题目ID删除收藏
    int deleteFavoriteQuestionByUserAndQuestion(Integer userId, Integer questionId);

    // 批量删除收藏
    int batchDeleteFavoriteQuestions(List<Integer> ids);

    // 更新收藏
    int updateFavoriteQuestion(FavoriteQuestion favoriteQuestion);

    // 根据ID查询收藏
    FavoriteQuestion findFavoriteQuestionById(Integer id);

    // 根据用户ID和题目ID查询收藏
    FavoriteQuestion findFavoriteQuestionByUserAndQuestion(Integer userId, Integer questionId);

    // 根据用户ID查询所有收藏
    List<FavoriteQuestion> findFavoriteQuestionsByUserId(Integer userId);

    // 根据用户ID和分类查询收藏
    List<FavoriteQuestion> findFavoriteQuestionsByUserIdAndCategory(Integer userId, String category);

    // 查询所有收藏
    List<FavoriteQuestion> findAllFavoriteQuestions();
}
