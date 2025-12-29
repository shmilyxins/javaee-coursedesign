package com.course.c202301020241.service.impl;

import com.course.c202301020241.mapper.UserMapper;
import com.course.c202301020241.model.User;
import com.course.c202301020241.model.UserInfo;
import com.course.c202301020241.service.UserService;
import com.course.c202301020241.utils.PasswordUtil;
import com.github.pagehelper.PageHelper;
import com.github.pagehelper.PageInfo;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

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
        // 使用BCrypt加密密码后再存储到数据库
        String encodedPassword = PasswordUtil.encode(user.getPassword());
        user.setPassword(encodedPassword);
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
        // 使用BCrypt验证密码
        if (user != null && PasswordUtil.matches(password, user.getPassword())) {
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
        // 使用BCrypt加密密码后再存储到数据库
        String encodedPassword = PasswordUtil.encode(user.getPassword());
        user.setPassword(encodedPassword);
        int result = userMapper.addUser(user);
        if (result > 0 && user.getUserInfo() != null && userMapper.addUserInfo(user.getUserInfo()) > 0)
            return result;
        return 0;
    }

    @Override
    public int updateUser(User user) {
        // 如果密码不为空且不是BCrypt哈希格式，说明需要更新密码
        // 空字符串或空白字符串不更新密码
        if (user.getPassword() != null &&
            !user.getPassword().trim().isEmpty() &&
            !PasswordUtil.isValidBCryptHash(user.getPassword())) {
            String encodedPassword = PasswordUtil.encode(user.getPassword());
            user.setPassword(encodedPassword);
        } else if (user.getPassword() != null && user.getPassword().trim().isEmpty()) {
            // 密码为空字符串，不更新密码字段
            user.setPassword(null);
        }
        int result = userMapper.updateUser(user);
        // 更新用户基本信息成功后，再尝试更新userInfo
        if (result > 0) {
            // 如果userInfo不为空，尝试更新userInfo
            if (user.getUserInfo() != null) {
                // userInfo更新失败不影响主操作的结果
                userMapper.updateUserInfo(user.getUserInfo());
            }
            return result;
        }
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

    @Override
    public Map<String, Object> getAdminsByPage(int pageNum, int pageSize) {
        PageHelper.startPage(pageNum, pageSize);
        List<User> adminList = userMapper.findUsersByRole(0); // 0 表示管理员
        PageInfo<User> pageInfo = new PageInfo<>(adminList);

        Map<String, Object> result = new HashMap<>();
        result.put("list", adminList);
        result.put("total", pageInfo.getTotal());
        return result;
    }

    @Override
    public int addAdmin(User user) {
        // 检查用户名是否已存在
        User existingUser = userMapper.findUserByName(user.getUsername());
        if (existingUser != null) {
            throw new RuntimeException("用户名已存在");
        }

        // 设置管理员角色
        user.setRole(0); // 0 表示管理员
        user.setStatus(1); // 默认启用

        // 使用BCrypt加密密码
        String encodedPassword = PasswordUtil.encode(user.getPassword());
        user.setPassword(encodedPassword);

        // 添加用户
        int result = userMapper.addUser(user);

        // 如果有用户信息，也添加进去
        if (result > 0 && user.getUserInfo() != null) {
            UserInfo userInfo = user.getUserInfo();
            userInfo.setUserId(user.getId());
            if (userInfo.getGender() == null) {
                userInfo.setGender(0);
            }
            userMapper.addUserInfo(userInfo);
        }

        return result;
    }

    @Override
    public int updateUserInfo(UserInfo userInfo) {
        // 先检查该用户的 user_info 记录是否已存在
        User user = userMapper.findUserWithCompleteInfo(userInfo.getUserId());
        if (user != null && user.getUserInfo() != null && user.getUserInfo().getId() != null) {
            // 记录已存在，执行 UPDATE
            return userMapper.updateUserInfo(userInfo);
        } else {
            // 记录不存在，执行 INSERT
            return userMapper.insertUserInfo(userInfo);
        }
    }

    @Override
    public int insertUserInfo(UserInfo userInfo) {
        return userMapper.insertUserInfo(userInfo);
    }
}