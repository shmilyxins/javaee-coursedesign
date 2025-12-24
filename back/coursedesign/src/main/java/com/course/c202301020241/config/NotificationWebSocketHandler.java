package com.course.c202301020241.config;

import com.fasterxml.jackson.databind.ObjectMapper;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Component;
import org.springframework.web.socket.CloseStatus;
import org.springframework.web.socket.TextMessage;
import org.springframework.web.socket.WebSocketSession;
import org.springframework.web.socket.handler.TextWebSocketHandler;

import java.io.IOException;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

/**
 * WebSocket notification handler
 * Manages WebSocket connections and message pushing
 */
@Component
public class NotificationWebSocketHandler extends TextWebSocketHandler {

    private static final Logger logger = LoggerFactory.getLogger(NotificationWebSocketHandler.class);

    // Store all user WebSocket sessions: userId -> WebSocketSession
    private final Map<Integer, WebSocketSession> userSessions = new ConcurrentHashMap<>();

    // Store admin WebSocket sessions (for system exception notifications)
    private final Map<Integer, WebSocketSession> adminSessions = new ConcurrentHashMap<>();

    private final ObjectMapper objectMapper = new ObjectMapper();

    /**
     * Called after connection is established
     */
    @Override
    public void afterConnectionEstablished(WebSocketSession session) throws Exception {
        logger.info("WebSocket connection established: sessionId={}", session.getId());

        // Get user info from session attributes
        Integer userId = (Integer) session.getAttributes().get("userId");
        String role = (String) session.getAttributes().get("role");

        if (userId != null && role != null) {
            if ("0".equals(role)) {
                // Admin
                adminSessions.put(userId, session);
                logger.info("Admin {} WebSocket connection established, current admin connections: {}", userId, adminSessions.size());
            } else {
                // Regular user
                userSessions.put(userId, session);
                logger.info("User {} WebSocket connection established, current user connections: {}", userId, userSessions.size());
            }

            // Send connection success message
            sendMessageToSession(session, createConnectedMessage());
        } else {
            logger.warn("WebSocket connection missing user info, closing connection");
            session.close();
        }
    }

    /**
     * Called after receiving message (handle messages sent from client)
     */
    @Override
    protected void handleTextMessage(WebSocketSession session, TextMessage message) throws Exception {
        String payload = message.getPayload();
        logger.info("Received message: {}", payload);

        // Handle client messages, like heartbeat detection
        if ("ping".equals(payload)) {
            sendMessageToSession(session, createPongMessage());
        }
    }

    /**
     * Called after connection is closed
     */
    @Override
    public void afterConnectionClosed(WebSocketSession session, CloseStatus status) throws Exception {
        logger.info("WebSocket connection closed: sessionId={}, status={}", session.getId(), status);

        // Remove session
        Integer userId = (Integer) session.getAttributes().get("userId");
        String role = (String) session.getAttributes().get("role");

        if (userId != null && role != null) {
            if ("0".equals(role)) {
                adminSessions.remove(userId);
                logger.info("Admin {} WebSocket connection closed", userId);
            } else {
                userSessions.remove(userId);
                logger.info("User {} WebSocket connection closed", userId);
            }
        }
    }

    /**
     * Called after transport error occurs
     */
    @Override
    public void handleTransportError(WebSocketSession session, Throwable exception) throws Exception {
        logger.error("WebSocket transport error: sessionId={}", session.getId(), exception);

        // Remove problematic session
        Integer userId = (Integer) session.getAttributes().get("userId");
        if (userId != null) {
            userSessions.remove(userId);
            adminSessions.remove(userId);
        }

        if (session.isOpen()) {
            session.close();
        }
    }

    /**
     * Send exam notification to all online regular users
     * @param title Notification title
     * @param content Notification content
     */
    public void sendExamNotification(String title, String content) {
        NotificationMessage message = new NotificationMessage("exam", title, content);
        int successCount = 0;

        for (Map.Entry<Integer, WebSocketSession> entry : userSessions.entrySet()) {
            if (sendMessageToSession(entry.getValue(), message)) {
                successCount++;
            }
        }

        logger.info("Sent exam notification to {} online users", successCount);
    }

    /**
     * Send system exception notification to all online admins
     * @param title Notification title
     * @param content Notification content
     */
    public void sendSystemNotification(String title, String content) {
        NotificationMessage message = new NotificationMessage("system", title, content);
        int successCount = 0;

        for (Map.Entry<Integer, WebSocketSession> entry : adminSessions.entrySet()) {
            if (sendMessageToSession(entry.getValue(), message)) {
                successCount++;
            }
        }

        logger.info("Sent system exception notification to {} online admins", successCount);
    }

    /**
     * Send message to specified session
     */
    private boolean sendMessageToSession(WebSocketSession session, Object message) {
        if (session == null || !session.isOpen()) {
            return false;
        }

        try {
            String jsonMessage = objectMapper.writeValueAsString(message);
            session.sendMessage(new TextMessage(jsonMessage));
            return true;
        } catch (IOException e) {
            logger.error("Failed to send WebSocket message: {}", e.getMessage());
            return false;
        }
    }

    /**
     * Create connection success message
     */
    private Map<String, Object> createConnectedMessage() {
        Map<String, Object> message = new ConcurrentHashMap<>();
        message.put("type", "connected");
        message.put("data", "Connected");
        message.put("timestamp", System.currentTimeMillis());
        return message;
    }

    /**
     * Create heartbeat response message
     */
    private Map<String, Object> createPongMessage() {
        Map<String, Object> message = new ConcurrentHashMap<>();
        message.put("type", "pong");
        message.put("timestamp", System.currentTimeMillis());
        return message;
    }

    /**
     * Get current connected user count
     */
    public int getConnectedUserCount() {
        return userSessions.size();
    }

    /**
     * Get current connected admin count
     */
    public int getConnectedAdminCount() {
        return adminSessions.size();
    }

    /**
     * Notification message class
     */
    public static class NotificationMessage {
        private String type;      // exam, system
        private String title;
        private String content;
        private long timestamp;

        public NotificationMessage(String type, String title, String content) {
            this.type = type;
            this.title = title;
            this.content = content;
            this.timestamp = System.currentTimeMillis();
        }

        public String getType() {
            return type;
        }

        public void setType(String type) {
            this.type = type;
        }

        public String getTitle() {
            return title;
        }

        public void setTitle(String title) {
            this.title = title;
        }

        public String getContent() {
            return content;
        }

        public void setContent(String content) {
            this.content = content;
        }

        public long getTimestamp() {
            return timestamp;
        }

        public void setTimestamp(long timestamp) {
            this.timestamp = timestamp;
        }
    }
}
