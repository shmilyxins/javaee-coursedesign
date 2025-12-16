package com.course.c202301020241.service.impl;

import com.course.c202301020241.mapper.ScoreMapper;
import com.course.c202301020241.model.Score;
import com.course.c202301020241.model.User;
import com.course.c202301020241.service.ScoreService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import java.util.List;
import java.util.Map;

@Service
public class ScoreServiceImpl implements ScoreService {

    @Autowired
    private ScoreMapper scoreMapper;

    @Override
    public boolean addScore(Score score) {
        return scoreMapper.addScore(score) > 0;
    }

    @Override
    public boolean deleteScoreById(Integer id) {
        return scoreMapper.deleteScoreById(id) > 0;
    }

    @Override
    public boolean updateScore(Score score) {
        return scoreMapper.updateScore(score) > 0;
    }

    @Override
    public Score findScoreById(Integer id) {
        return scoreMapper.findScoreById(id);
    }

    @Override
    public List<Score> findAllScores() {
        return scoreMapper.findAllScores();
    }

    @Override
    public List<User> findAllUserWithGrade() {
        return scoreMapper.findAllUserWithGrade();
    }

    @Override
    public List<User> findUserWithGradeByPage(Map<String, Object> params) {
        return scoreMapper.findUserWithGradeByPage(params);
    }

    @Override
    public int countUserWithGrade(Map<String, Object> params) {
        return scoreMapper.countUserWithGrade(params);
    }

    @Override
    public List<Score> findScoresByUserId(Integer userId) {
        return scoreMapper.findScoresByUserId(userId);
    }

    @Override
    public List<Score> findScoresByExamArrangementId(Integer examArrangementId) {
        return scoreMapper.findScoresByExamArrangementId(examArrangementId);
    }

    @Override
    public Score findScoreByUserIdAndExamArrangementId(Integer userId, Integer examArrangementId) {
        return scoreMapper.findScoreByUserIdAndExamArrangementId(userId, examArrangementId);
    }

    @Override
    public User findUserScoresByUserId(Integer userId) {
        return scoreMapper.findUserScoresByUserId(userId);
    }
}