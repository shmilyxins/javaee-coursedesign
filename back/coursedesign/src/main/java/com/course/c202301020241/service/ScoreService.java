package com.course.c202301020241.service;

import com.course.c202301020241.model.Score;
import com.course.c202301020241.model.User;
import java.util.List;
import java.util.Map;

public interface ScoreService {
    boolean addScore(Score score);

    boolean deleteScoreById(Integer id);

    boolean updateScore(Score score);


    Score findScoreById(Integer id);

    List<Score> findAllScores();

    List<User> findAllUserWithGrade();

    List<User> findUserWithGradeByPage(Map<String, Object> params);


    int countUserWithGrade(Map<String, Object> params);


    List<Score> findScoresByUserId(Integer userId);

    List<Score> findScoresByExamArrangementId(Integer examArrangementId);

    Score findScoreByUserIdAndExamArrangementId(Integer userId, Integer examArrangementId);
    User findUserScoresByUserId(Integer userId);
}