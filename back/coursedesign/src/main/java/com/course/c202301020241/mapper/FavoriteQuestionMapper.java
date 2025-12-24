package com.course.c202301020241.mapper;

import com.course.c202301020241.model.FavoriteQuestion;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import java.util.List;

@Mapper
public interface FavoriteQuestionMapper {

    // 添加收藏
    int addFavoriteQuestion(FavoriteQuestion favoriteQuestion);

    // 删除收藏
    int deleteFavoriteQuestionById(Integer id);

    // 根据用户ID和题目ID删除收藏
    int deleteFavoriteQuestionByUserAndQuestion(@Param("userId") Integer userId, @Param("questionId") Integer questionId);

    // 更新收藏
    int updateFavoriteQuestion(FavoriteQuestion favoriteQuestion);

    // 根据ID查询收藏
    FavoriteQuestion findFavoriteQuestionById(Integer id);

    // 根据用户ID和题目ID查询收藏
    FavoriteQuestion findFavoriteQuestionByUserAndQuestion(@Param("userId") Integer userId, @Param("questionId") Integer questionId);

    // 根据用户ID查询所有收藏
    List<FavoriteQuestion> findFavoriteQuestionsByUserId(Integer userId);

    // 根据用户ID和分类查询收藏
    List<FavoriteQuestion> findFavoriteQuestionsByUserIdAndCategory(@Param("userId") Integer userId, @Param("category") String category);

    // 查询所有收藏
    List<FavoriteQuestion> findAllFavoriteQuestions();
}
