package com.course.c202301020241.service.impl;

import com.course.c202301020241.mapper.UserMapper;
import com.course.c202301020241.model.User;
import com.course.c202301020241.model.UserInfo;
import com.course.c202301020241.service.UserService;
import com.github.pagehelper.PageHelper;
import com.github.pagehelper.PageInfo;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

//Service注解 Spring容器创建对象的实例
@Service
public class UserServiceImpl implements UserService {
    @Autowired
    private UserMapper userMapper;

    @Transactional
    @Override
    public boolean register(User user) {
        user.setStatus(1);
        user.setRole(1); // 默认普通用户角色
        int result = userMapper.addUser(user);
        UserInfo userInfo = user.getUserInfo();
        if (userInfo != null) {
            userInfo.setUserId(user.getId());
            userInfo.setGender(0); // 默认性别未知
            if (result > 0)
                return userMapper.addUserInfo(userInfo) > 0;
        }
        return false;
    }

    @Override
    public User login(String username, String password) {
        // 使用新的方法获取包含用户详细信息的用户对象
        User user = userMapper.findUserWithInfoByName(username);
        if (user != null && user.getPassword().equals(password)) {
            return user;
        }
        return null;
    }

    @Transactional//事务管理，保证方法中的数据源操作全部成功或者失败
    @Override
    public List<User> findAllUserWithInfo() {
        return userMapper.findAllUserWithInfo();
    }
    
    @Override
    public List<User> findAllUserWithExamRecords() {
        return userMapper.findAllUserWithExamRecords();
    }
    
    @Override
    public List<User> searchUserWithExamRecords(String keyword) {
        // 优化搜索方法，直接在数据库层面进行搜索而不是在内存中过滤
        if (keyword == null || keyword.trim().isEmpty()) {
            return userMapper.findAllUserWithExamRecords();
        }
        
        // 可以创建一个新的Mapper方法来直接搜索，这里先使用简单的过滤
        return userMapper.findAllUserWithExamRecords().stream()
                .filter(user -> 
                    (user.getUsername() != null && user.getUsername().contains(keyword)) ||
                    (user.getUserInfo() != null && user.getUserInfo().getRealName() != null && user.getUserInfo().getRealName().contains(keyword)) ||
                    (user.getRecordList() != null && user.getRecordList().stream()
                        .anyMatch(record -> record.getPaperName() != null && record.getPaperName().contains(keyword)))
                )
                .toList();
    }

    @Override
    public int deleteUserAndUserInfo(int id) {
        int result = userMapper.deleteUserById(id);
        if (result > 0 && userMapper.deleteUserInfoById(id) > 0)
            return result;
        return 0;
    }

    @Override
    public int addUser(User user) {
        user.setRole(1); // 默认普通用户角色
        int result = userMapper.addUser(user);
        if (result > 0 && user.getUserInfo() != null && userMapper.addUserInfo(user.getUserInfo()) > 0)
            return result;
        return 0;
    }

    @Override
    public int updateUser(User user) {
        int result = userMapper.updateUser(user);
        if (result > 0 && user.getUserInfo() != null && userMapper.updateUserInfo(user.getUserInfo()) > 0)
            return result;
        return 0;
    }

    @Override
    public User findUserById(int id) {
        return userMapper.findUserById(id);
    }
    
    @Override
    public List<User> searchUserByKey(String key) {
        return userMapper.searchUserByKey(key);
    }

    @Override
    public PageInfo<User> getAllUserByPage(int pageNum, int pageSize) {
        PageHelper.startPage(pageNum,pageSize);
        List<User> userList = userMapper.findAllUserWithInfo();
        return new PageInfo<>(userList);
    }

    @Override
    public User findUserWithCompleteInfo(int userId) {
        return userMapper.findUserWithCompleteInfo(userId);
    }

    @Override
    public int batchUpdateUserStatus(List<Integer> idList, int status) {
        return userMapper.batchUpdateUserStatus(idList, status);
    }

    @Override
    public int updateUserStatus(Integer id, int status) {
        return userMapper.updateUserStatus(id, status);
    }
}