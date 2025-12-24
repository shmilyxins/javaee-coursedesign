package com.course.c202301020241.service.impl;

import com.course.c202301020241.mapper.FavoriteQuestionMapper;
import com.course.c202301020241.model.FavoriteQuestion;
import com.course.c202301020241.service.FavoriteQuestionService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
public class FavoriteQuestionServiceImpl implements FavoriteQuestionService {

    @Autowired
    private FavoriteQuestionMapper favoriteQuestionMapper;

    @Override
    public int addFavoriteQuestion(FavoriteQuestion favoriteQuestion) {
        return favoriteQuestionMapper.addFavoriteQuestion(favoriteQuestion);
    }

    @Override
    public int deleteFavoriteQuestionById(Integer id) {
        return favoriteQuestionMapper.deleteFavoriteQuestionById(id);
    }

    @Override
    public int deleteFavoriteQuestionByUserAndQuestion(Integer userId, Integer questionId) {
        return favoriteQuestionMapper.deleteFavoriteQuestionByUserAndQuestion(userId, questionId);
    }

    @Override
    public int batchDeleteFavoriteQuestions(List<Integer> ids) {
        int count = 0;
        for (Integer id : ids) {
            count += favoriteQuestionMapper.deleteFavoriteQuestionById(id);
        }
        return count;
    }

    @Override
    public int updateFavoriteQuestion(FavoriteQuestion favoriteQuestion) {
        return favoriteQuestionMapper.updateFavoriteQuestion(favoriteQuestion);
    }

    @Override
    public FavoriteQuestion findFavoriteQuestionById(Integer id) {
        return favoriteQuestionMapper.findFavoriteQuestionById(id);
    }

    @Override
    public FavoriteQuestion findFavoriteQuestionByUserAndQuestion(Integer userId, Integer questionId) {
        return favoriteQuestionMapper.findFavoriteQuestionByUserAndQuestion(userId, questionId);
    }

    @Override
    public List<FavoriteQuestion> findFavoriteQuestionsByUserId(Integer userId) {
        return favoriteQuestionMapper.findFavoriteQuestionsByUserId(userId);
    }

    @Override
    public List<FavoriteQuestion> findFavoriteQuestionsByUserIdAndCategory(Integer userId, String category) {
        return favoriteQuestionMapper.findFavoriteQuestionsByUserIdAndCategory(userId, category);
    }

    @Override
    public List<FavoriteQuestion> findAllFavoriteQuestions() {
        return favoriteQuestionMapper.findAllFavoriteQuestions();
    }
}
