package com.course.c202301020241.mapper;

import com.course.c202301020241.model.Score;
import com.course.c202301020241.model.User;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import java.util.List;
import java.util.Map;

@Mapper
public interface ScoreMapper {
    int addScore(Score score);

    int deleteScoreById(Integer id);

    int updateScore(Score score);

    Score findScoreById(Integer id);

    List<Score> findAllScores();

    List<User> findAllUserWithGrade();

    List<User> findUserWithGradeByPage(Map<String, Object> params);

    int countUserWithGrade(Map<String, Object> params);

    List<Score> findScoresByUserId(Integer userId);

    List<Score> findScoresByExamArrangementId(Integer examArrangementId);

    Score findScoreByUserIdAndExamArrangementId(@Param("userId") Integer userId, @Param("examArrangementId") Integer examArrangementId);

    User findUserScoresByUserId(Integer userId);
}