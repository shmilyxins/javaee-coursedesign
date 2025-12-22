package com.course.c202301020241.controller;

import com.course.c202301020241.model.User;
import com.course.c202301020241.model.UserInfo;
import com.course.c202301020241.service.UserService;
import com.course.c202301020241.utils.Result;
import com.github.pagehelper.PageInfo;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.CrossOrigin;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

import java.io.File;
import java.util.List;
import java.util.UUID;
import java.util.HashMap;
import java.util.Map;

@CrossOrigin
@RestController
@RequestMapping("/")
public class UserController {
    @Autowired
    private UserService userService;

    @RequestMapping("/userInfoList")
    public Result userInfoList(){
        List<User> userList = userService.findAllUserWithInfo();
        return Result.ok().put("data", userList);
    }
    
    @RequestMapping("/getAllUserWithExamRecords")
    public Result getAllUserWithExamRecords(Integer pageSize, Integer pageNum){
        // 如果没有传递分页参数，返回所有数据
        if (pageSize == null || pageNum == null) {
            List<User> userList = userService.findAllUserWithExamRecords();
            return Result.ok().put("users", userList);
        }

        // 获取所有用户数据
        List<User> allUsers = userService.findAllUserWithExamRecords();
        int total = allUsers.size();

        // 计算起始位置
        int start = (pageNum - 1) * pageSize;
        int end = Math.min(start + pageSize, total);

        // 手动分页
        List<User> pageUsers = allUsers.subList(start, end);

        // 构建分页结果
        Map<String, Object> pageData = new HashMap<>();
        pageData.put("list", pageUsers);
        pageData.put("total", total);

        return Result.ok().put("users", pageData);
    }
    
    @RequestMapping("/searchUserWithExamRecords")
    public Result searchUserWithExamRecords(String keyword){
        List<User> userList = userService.searchUserWithExamRecords(keyword);
        return Result.ok().put("users", userList);
    }

    @RequestMapping("/userListByPage")
    public Result personListByPage(int pageNum, int pageSize){
        PageInfo<User> personList = userService.getAllUserByPage(pageNum, pageSize);

        return Result.ok().put("data", personList);
    }

    @RequestMapping("/deleteUserById")
    public Result deleteUserById(int id){
        int result = userService.deleteUserAndUserInfo(id);
        if (result > 0) {
            return Result.ok("删除成功");
        }
        return Result.error("删除失败");
    }

    @RequestMapping("/updateUser")
    public Result updateUser(int id, String username, String password, String email, String phone, String realName,String avatar,int gender){
        User user = userService.findUserById(id);
        user.setUsername(username);
        user.setPassword(password);
        user.setEmail(email);
        user.setPhone(phone);
        UserInfo userInfo = new UserInfo();
        userInfo.setUserId(id);
        userInfo.setRealName(realName);
        userInfo.setAvatar(avatar);
        userInfo.setGender(gender);
        user.setUserInfo(userInfo);
        int result = userService.updateUser(user);
        if (result > 0) {
            return Result.ok("修改成功");
        }
        return Result.error("修改失败");
    }

    @RequestMapping("/uploadCommit")
    public Result uploadCommit(MultipartFile file){
        File file1 = new File("d:/upload/");
        if (!file1.exists()) {
            file1.mkdirs();
        }
        String fileName = UUID.randomUUID().toString() + file.getOriginalFilename();
        try {
            file.transferTo(new File(file1, fileName));
            return Result.ok("上传成功").put("data", fileName);
        } catch (Exception e) {
            e.printStackTrace();
            return Result.error("上传失败");
        }
    }
    
    @RequestMapping("/findUserById")
    public Result findUserById(int id){
        User user = userService.findUserById(id);
        return Result.ok().put("data", user);
    }
    
    @RequestMapping("/searchUser")
    public Result searchUser(String keyword){
        List<User> userList = userService.searchUserByKey(keyword);
        return Result.ok().put("data", userList);
    }

    /**
     * 获取用户详细信息，包含完整的userInfo关联数据
     */
    @RequestMapping("/getUserDetail")
    public Result getUserDetail(Integer userId){
        try {
            User user = userService.findUserWithCompleteInfo(userId);
            if (user != null) {
                return Result.ok("获取用户详情成功").put("data", user);
            } else {
                return Result.error("用户不存在");
            }
        } catch (Exception e) {
            e.printStackTrace();
            return Result.error("获取用户详情失败");
        }
    }
}