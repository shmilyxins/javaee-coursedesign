package com.course.c202301020241.mapper;

import com.course.c202301020241.model.User;
import com.course.c202301020241.model.UserInfo;
import org.apache.ibatis.annotations.Mapper;

import java.util.List;

@Mapper
public interface UserMapper {
    public int addUser(User user);
    public int addUserInfo(UserInfo userInfo);
    public User findUserWithInfoByName(String name);
    public User findUserByNameAndRole(String name, int role);
    public User findUserByName(String name);
    public List<User> findUsersByRole(int role);
    public List<User> findAllUserWithInfo();
    public List<User> findAllUserWithExamRecords();
    // 新增查询所有用户及其成绩信息的方法
    public List<User> findAllUserWithGrade();
    public int deleteUserById(int id);
    public int deleteUserInfoById(int id);
    public int updateUser(User user);
    public int updateUserInfo(UserInfo userInfo);
    public int insertUserInfo(UserInfo userInfo);
    public User findUserById(int id);
    public List<User> searchUserByKey(String key);
    public User findUserWithCompleteInfo(int userId);
    public int batchUpdateUserStatus(List<Integer> idList, int status);
    public int updateUserStatus(Integer id, int status);
}