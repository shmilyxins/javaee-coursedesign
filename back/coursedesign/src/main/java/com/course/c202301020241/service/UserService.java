package com.course.c202301020241.service;

import com.course.c202301020241.model.User;
import com.course.c202301020241.model.UserInfo;
import com.github.pagehelper.PageInfo;

import java.util.List;
import java.util.Map;

public interface UserService {
    public boolean register(User user);
    public User login(String username,String password);
    public List<User> findAllUserWithInfo();
    public List<User> findAllUserWithExamRecords();
    public List<User> searchUserWithExamRecords(String keyword);
    public int deleteUserAndUserInfo(int id);
    public int addUser(User user);
    public int updateUser(User user);
    public User findUserById(int id);
    public List<User> searchUserByKey(String key);
    public PageInfo<User> getAllUserByPage(int pageNum , int pageSize);
    public User findUserWithCompleteInfo(int userId);
    public int batchUpdateUserStatus(List<Integer> idList, int status);
    public int updateUserStatus(Integer id, int status);

    // 管理员相关方法
    public Map<String, Object> getAdminsByPage(int pageNum, int pageSize);
    public int addAdmin(User user);
    public int updateUserInfo(UserInfo userInfo);
    public int insertUserInfo(UserInfo userInfo);
}