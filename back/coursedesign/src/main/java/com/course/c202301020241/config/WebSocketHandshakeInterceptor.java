package com.course.c202301020241.config;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.server.ServerHttpRequest;
import org.springframework.http.server.ServerHttpResponse;
import org.springframework.stereotype.Component;
import org.springframework.web.socket.WebSocketHandler;
import org.springframework.web.socket.server.HandshakeInterceptor;

import java.util.Map;

/**
 * WebSocket 握手拦截器
 * 在 WebSocket 连接建立前获取用户信息
 */
@Component
public class WebSocketHandshakeInterceptor implements HandshakeInterceptor {

    private static final Logger logger = LoggerFactory.getLogger(WebSocketHandshakeInterceptor.class);

    @Override
    public boolean beforeHandshake(ServerHttpRequest request, ServerHttpResponse response,
                                    WebSocketHandler wsHandler, Map<String, Object> attributes) throws Exception {
        // 从 URL 查询参数中获取 userId 和 role
        String uri = request.getURI().toString();
        logger.info("WebSocket 握手请求: {}", uri);

        // 解析查询参数
        String query = request.getURI().getQuery();
        if (query != null) {
            String[] params = query.split("&");
            for (String param : params) {
                String[] keyValue = param.split("=");
                if (keyValue.length == 2) {
                    String key = keyValue[0];
                    String value = keyValue[1];

                    if ("userId".equals(key)) {
                        try {
                            attributes.put("userId", Integer.parseInt(value));
                        } catch (NumberFormatException e) {
                            logger.error("无效的 userId: {}", value);
                        }
                    } else if ("role".equals(key)) {
                        attributes.put("role", value);
                    }
                }
            }
        }

        Integer userId = (Integer) attributes.get("userId");
        String role = (String) attributes.get("role");

        if (userId == null || role == null) {
            logger.warn("WebSocket 连接缺少必要参数: userId={}, role={}", userId, role);
            return false;
        }

        logger.info("WebSocket 握手成功: userId={}, role={}", userId, role);
        return true;
    }

    @Override
    public void afterHandshake(ServerHttpRequest request, ServerHttpResponse response,
                                WebSocketHandler wsHandler, Exception exception) {
        if (exception != null) {
            logger.error("WebSocket 握手后发生异常", exception);
        }
    }
}
