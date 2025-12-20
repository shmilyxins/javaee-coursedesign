package com.course.c202301020241.utils;

import com.fasterxml.jackson.databind.ObjectMapper;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;
import org.springframework.web.servlet.HandlerInterceptor;

import java.io.IOException;
import java.io.PrintWriter;
import java.util.HashMap;
import java.util.Map;

/**
 * JWT拦截器：自动验证请求中的token
 * 实现身份认证、权限控制和用户信息注入功能
 */
@Component
public class JwtInterceptor implements HandlerInterceptor {

    @Autowired
    private JwtUtils jwtUtils;

    @Autowired
    private ObjectMapper objectMapper;

    @Override
    public boolean preHandle(HttpServletRequest request, HttpServletResponse response, Object handler) throws Exception {
        // 放行 OPTIONS 预检请求（CORS跨域预检）
        if ("OPTIONS".equalsIgnoreCase(request.getMethod())) {
            return true;
        }

        // 从请求中获取token
        String token = getTokenFromRequest(request);

        // 检查token是否存在
        if (token == null || token.trim().isEmpty()) {
            handleAuthFailure(response, 401, "缺少认证token，请先登录");
            return false;
        }

        // 验证token有效性
        String validationError = jwtUtils.validateToken(token);
        if (validationError != null) {
            handleAuthFailure(response, 401, validationError);
            return false;
        }

        // 提取用户信息并注入到请求属性中
        String username = jwtUtils.getUsernameFromToken(token);
        Integer userId = jwtUtils.getUserIdFromToken(token);
        Integer userRole = jwtUtils.getRoleFromToken(token);

        if (username == null) {
            handleAuthFailure(response, 401, "token中用户信息无效");
            return false;
        }

        // 将用户信息注入到request中，供后续Controller使用
        request.setAttribute("username", username);
        request.setAttribute("userId", userId);
        request.setAttribute("userRole", userRole);

        // 检查token是否即将过期，如果是，可以在响应头中提示前端
        if (jwtUtils.isTokenExpiringSoon(token)) {
            response.setHeader("X-Token-Refresh-Needed", "true");
        }

        return true; // 允许请求继续处理
    }

    /**
     * 从请求中提取JWT token
     * @param request HTTP请求对象
     * @return JWT token字符串，未找到返回null
     */
    private String getTokenFromRequest(HttpServletRequest request) {
        // 优先从Authorization header获取token
        String token = request.getHeader("Authorization");
        if (token == null) token = request.getHeader("authorization");
        if (token == null) token = request.getHeader("Authorizaion"); // 容错常见拼写错误
        if (token == null) token = request.getHeader("token");

        // 如果header中没有，尝试从请求参数中获取（适用于某些特殊情况）
        if (token == null || token.trim().isEmpty()) {
            token = request.getParameter("token");
        }

        // 处理Bearer前缀（标准格式：Bearer <token>）
        if (token != null && token.startsWith("Bearer ")) {
            token = token.substring(7).trim();
        }

        return token;
    }

    /**
     * 统一处理认证失败的情况
     * @param response HTTP响应对象
     * @param code 错误码
     * @param message 错误信息
     * @throws IOException IO异常
     */
    private void handleAuthFailure(HttpServletResponse response, int code, String message) throws IOException {
        response.setContentType("application/json;charset=UTF-8");
        response.setStatus(code);

        // 构建统一的错误响应格式
        Map<String, Object> errorResponse = new HashMap<>();
        errorResponse.put("code", code);
        errorResponse.put("message", message);
        errorResponse.put("success", false);
        errorResponse.put("timestamp", System.currentTimeMillis());

        // 将错误信息写入响应
        PrintWriter out = response.getWriter();
        out.write(objectMapper.writeValueAsString(errorResponse));
        out.flush();
        out.close();
    }
}
