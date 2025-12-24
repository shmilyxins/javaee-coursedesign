package com.course.c202301020241.exception;

import com.course.c202301020241.config.NotificationWebSocketHandler;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;

import java.sql.SQLException;
import java.sql.SQLIntegrityConstraintViolationException;

/**
 * 全局异常处理器
 * 捕获系统异常并发送通知给管理员
 */
@RestControllerAdvice
public class GlobalExceptionHandler {

    private static final Logger logger = LoggerFactory.getLogger(GlobalExceptionHandler.class);

    @Autowired
    private NotificationWebSocketHandler notificationWebSocketHandler;

    /**
     * 处理SQL异常
     */
    @ExceptionHandler(SQLException.class)
    public void handleSQLException(SQLException e) {
        logger.error("数据库异常：", e);
        sendSystemNotification("数据库异常", "系统发生数据库错误：" + getErrorMessage(e));
    }

    /**
     * 处理SQL约束违反异常
     */
    @ExceptionHandler(SQLIntegrityConstraintViolationException.class)
    public void handleSQLIntegrityConstraintViolationException(SQLIntegrityConstraintViolationException e) {
        logger.error("数据完整性约束违反：", e);
        sendSystemNotification("数据完整性异常", "数据操作违反约束：" + getErrorMessage(e));
    }

    /**
     * 处理空指针异常
     */
    @ExceptionHandler(NullPointerException.class)
    public void handleNullPointerException(NullPointerException e) {
        logger.error("空指针异常：", e);
        sendSystemNotification("系统异常", "系统发生空指针异常，请联系管理员");
    }

    /**
     * 处理非法参数异常
     */
    @ExceptionHandler(IllegalArgumentException.class)
    public void handleIllegalArgumentException(IllegalArgumentException e) {
        logger.error("非法参数异常：", e);
        // 参数异常通常不需要通知管理员，只记录日志
    }

    /**
     * 处理运行时异常
     */
    @ExceptionHandler(RuntimeException.class)
    public void handleRuntimeException(RuntimeException e) {
        logger.error("运行时异常：", e);
        sendSystemNotification("系统运行异常", "系统发生运行时错误：" + getErrorMessage(e));
    }

    /**
     * 处理所有其他异常
     */
    @ExceptionHandler(Exception.class)
    public void handleException(Exception e) {
        logger.error("系统异常：", e);
        sendSystemNotification("系统异常", "系统发生未预期的错误：" + getErrorMessage(e));
    }

    /**
     * 发送系统异常通知给在线管理员（通过 WebSocket）
     * @param title 通知标题
     * @param content 通知内容
     */
    private void sendSystemNotification(String title, String content) {
        try {
            // 通过 WebSocket 发送通知给所有在线管理员
            notificationWebSocketHandler.sendSystemNotification("【系统异常】" + title, content);
            logger.info("已通过 WebSocket 发送系统异常通知给管理员：" + title);
        } catch (Exception e) {
            logger.error("发送系统异常通知失败：" + e.getMessage());
        }
    }

    /**
     * 获取异常错误信息
     * @param e 异常对象
     * @return 错误信息
     */
    private String getErrorMessage(Exception e) {
        String message = e.getMessage();
        if (message != null && message.length() > 100) {
            return message.substring(0, 100) + "...";
        }
        return message != null ? message : e.getClass().getSimpleName();
    }
}
