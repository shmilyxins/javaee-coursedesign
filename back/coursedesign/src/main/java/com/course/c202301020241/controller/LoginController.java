package com.course.c202301020241.controller;

import com.course.c202301020241.model.User;
import com.course.c202301020241.model.UserInfo;
import com.course.c202301020241.service.UserService;
import com.course.c202301020241.utils.Result;
import jakarta.servlet.http.HttpSession;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.CrossOrigin;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@CrossOrigin
@RestController
public class LoginController {
    @Autowired
    private UserService userService;
    
    public LoginController(UserService userService) {
        this.userService = userService;
    }
    
    @RequestMapping("loginCommit")
    public Result loginCommit(HttpSession session, String username, String password, Integer role){
        // 如果没有提供角色，默认为普通用户角色(1)
        if (role == null) {
            role = 1;
        }
        
        // 根据用户名、密码和角色登录
        User user = userService.login(username, password);
        if (user != null && user.getRole() == role) {
            session.setAttribute("user", user);
            // 返回用户信息，包括角色
            return Result.ok().put("user", user);
        }
        return Result.error("登录失败");
    }

    @RequestMapping("registerCommit")
    public Result registerCommit(String username, String password, String email, String phone, String realName,String avatar){
        User user = new User();
        user.setUsername(username);
        user.setPassword(password);
        user.setEmail(email);
        user.setPhone(phone);
        UserInfo userInfo = new UserInfo();
        userInfo.setRealName(realName);
        userInfo.setAvatar(avatar);
        user.setUserInfo(userInfo);
        boolean result = userService.register(user);
        if (result) {
            return Result.ok("注册成功");
        }
        return Result.error("注册失败");
    }
}