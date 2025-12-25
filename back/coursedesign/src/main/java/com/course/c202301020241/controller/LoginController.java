package com.course.c202301020241.controller;

import com.course.c202301020241.model.User;
import com.course.c202301020241.model.UserInfo;
import com.course.c202301020241.service.OperationLogService;
import com.course.c202301020241.service.UserService;
import com.course.c202301020241.utils.JwtUtils;
import com.course.c202301020241.utils.Result;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpSession;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.CrossOrigin;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.HashMap;
import java.util.Map;

/**
 * 登录认证控制器
 * 支持传统的Session认证和JWT令牌认证
 */
@CrossOrigin
@RestController
public class LoginController {

    @Autowired
    private UserService userService;

    @Autowired
    private JwtUtils jwtUtils;

    @Autowired
    private OperationLogService operationLogService;

    public LoginController(UserService userService) {
        this.userService = userService;
    }

    /**
     * 用户登录接口
     * 支持JWT令牌认证模式
     * @param session HTTP会话对象（向后兼容）
     * @param username 用户名
     * @param password 密码
     * @param role 用户角色（可选，默认为1-普通用户）
     * @return 登录结果，包含JWT令牌和用户信息
     */
    @RequestMapping("loginCommit")
    public Result loginCommit(HttpSession session, String username, String password, Integer role){
        // 如果没有提供角色，默认为普通用户角色(1)
        if (role == null) {
            role = 1;
        }

        // 根据用户名、密码和角色登录
        User user = userService.login(username, password);
        if (user != null && user.getRole() == role) {
            // 传统Session方式（向后兼容）
            session.setAttribute("user", user);

            // JWT令牌方式
            String token = jwtUtils.generateToken(username, user.getId(), user.getRole());

            // 记录登录日志
            operationLogService.logSuccess(user.getId(), user.getUsername(), "LOGIN", "用户", "用户登录", null, null);

            // 直接返回扁平化的数据结构，兼容前端期望的格式
            Result result = Result.ok("登录成功");
            result.put("user", user);
            result.put("token", token);
            result.put("tokenType", "Bearer");
            result.put("expiresIn", jwtUtils.getRemainingTime(token));

            return result;
        }

        // 记录登录失败日志
        operationLogService.logFailure(null, username, "LOGIN", "用户", "登录失败：用户名或密码错误");

        return Result.error("用户名或密码错误，或角色不匹配");
    }

    /**
     * 用户注册接口
     * @param username 用户名
     * @param password 密码
     * @param email 邮箱
     * @param phone 电话
     * @param realName 真实姓名
     * @param avatar 头像URL
     * @return 注册结果
     */
    @RequestMapping("registerCommit")
    public Result registerCommit(String username, String password, String email, String phone, String realName,String avatar){
        // 参数校验
        if (username == null || username.trim().isEmpty()) {
            return Result.error("用户名不能为空");
        }

        // 如果密码为空，自动使用"用户名+123456"作为初始密码
        if (password == null || password.trim().isEmpty()) {
            password = username.trim() + "123456";
        }

        User user = new User();
        user.setUsername(username.trim());
        user.setPassword(password);
        user.setEmail(email);
        user.setPhone(phone);
        user.setRole(1); // 默认为普通用户角色

        UserInfo userInfo = new UserInfo();
        userInfo.setRealName(realName);
        userInfo.setAvatar(avatar);
        user.setUserInfo(userInfo);

        boolean result = userService.register(user);
        if (result) {
            // 记录注册成功日志
            operationLogService.logSuccess(user.getId(), user.getUsername(), "REGISTER", "用户", "用户注册", null, null);
            return Result.ok("注册成功").put("generatedPassword", password);
        }
        // 记录注册失败日志
        operationLogService.logFailure(null, username, "REGISTER", "用户", "注册失败：用户名可能已存在");
        return Result.error("注册失败，用户名可能已存在");
    }

    /**
     * 刷新JWT令牌
     * @param token 旧的有效令牌
     * @return 新的JWT令牌
     */
    @RequestMapping("refreshToken")
    public Result refreshToken(String token) {
        if (token == null || token.trim().isEmpty()) {
            return Result.error("缺少token参数");
        }

        String newToken = jwtUtils.refreshToken(token);
        if (newToken != null) {
            Map<String, Object> responseData = new HashMap<>();
            responseData.put("token", newToken);
            responseData.put("tokenType", "Bearer");
            responseData.put("expiresIn", jwtUtils.getRemainingTime(newToken));

            return Result.ok("令牌刷新成功").put("data", responseData);
        }
        return Result.error("令牌刷新失败，请重新登录");
    }

    /**
     * 用户登出接口
     * @param request HTTP请求对象，用于获取JWT token
     * @return 登出结果
     */
    @RequestMapping("logout")
    public Result logout(HttpServletRequest request) {
        // 获取用户信息用于日志记录
        String username = "未知用户";
        Integer userId = null;
        try {
            String authHeader = request.getHeader("Authorization");
            if (authHeader != null && authHeader.startsWith("Bearer ")) {
                String token = authHeader.substring(7);
                username = jwtUtils.getUsernameFromToken(token);
                userId = jwtUtils.getUserIdFromToken(token);
            }
        } catch (Exception e) {
            System.err.println("获取用户信息失败: " + e.getMessage());
        }

        // 记录登出日志
        operationLogService.logSuccess(userId, username, "LOGOUT", "用户", "用户登出", null, null);

        return Result.ok("登出成功");
    }

    /**
     * 验证JWT令牌有效性
     * @param token JWT令牌
     * @return 验证结果
     */
    @RequestMapping("validateToken")
    public Result validateToken(String token) {
        if (token == null || token.trim().isEmpty()) {
            return Result.error("缺少token参数");
        }

        String validationError = jwtUtils.validateToken(token);
        if (validationError == null) {
            // 令牌有效，返回用户信息
            Map<String, Object> userInfo = new HashMap<>();
            userInfo.put("username", jwtUtils.getUsernameFromToken(token));
            userInfo.put("userId", jwtUtils.getUserIdFromToken(token));
            userInfo.put("userRole", jwtUtils.getRoleFromToken(token));
            userInfo.put("remainingTime", jwtUtils.getRemainingTime(token));
            userInfo.put("expiringSoon", jwtUtils.isTokenExpiringSoon(token));

            return Result.ok("令牌有效").put("data", userInfo);
        }
        return Result.error("令牌无效：" + validationError);
    }
}