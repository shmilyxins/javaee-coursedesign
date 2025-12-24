package com.course.c202301020241.service.impl;

import com.course.c202301020241.mapper.OperationLogMapper;
import com.course.c202301020241.model.OperationLog;
import com.course.c202301020241.service.OperationLogService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.web.context.request.RequestContextHolder;
import org.springframework.web.context.request.ServletRequestAttributes;

import jakarta.servlet.http.HttpServletRequest;
import java.util.Date;
import java.util.List;

/**
 * 操作日志服务实现类
 */
@Service
public class OperationLogServiceImpl implements OperationLogService {

    @Autowired
    private OperationLogMapper operationLogMapper;

    @Override
    public int addOperationLog(OperationLog log) {
        if (log.getCreateTime() == null) {
            log.setCreateTime(new Date());
        }
        return operationLogMapper.addOperationLog(log);
    }

    @Override
    public void log(Integer userId, String username, String operation, String module, String description, Integer targetId, String targetName, String ip) {
        OperationLog log = new OperationLog();
        log.setUserId(userId);
        log.setUsername(username);
        log.setOperation(operation);
        log.setModule(module);
        log.setDescription(description);
        log.setTargetId(targetId);
        log.setTargetName(targetName);
        log.setIp(ip);
        log.setStatus(1); // 默认成功
        log.setCreateTime(new Date());
        addOperationLog(log);
    }

    @Override
    public void logSuccess(Integer userId, String username, String operation, String module, String description, Integer targetId, String targetName) {
        log(userId, username, operation, module, description, targetId, targetName, getClientIp());
    }

    @Override
    public void logFailure(Integer userId, String username, String operation, String module, String description) {
        OperationLog log = new OperationLog();
        log.setUserId(userId);
        log.setUsername(username);
        log.setOperation(operation);
        log.setModule(module);
        log.setDescription(description);
        log.setIp(getClientIp());
        log.setStatus(0); // 失败
        log.setCreateTime(new Date());
        addOperationLog(log);
    }

    @Override
    public int deleteOperationLogById(Integer id) {
        return operationLogMapper.deleteOperationLogById(id);
    }

    @Override
    public int clearAllLogs() {
        return operationLogMapper.clearAllLogs();
    }

    @Override
    public List<OperationLog> findRecentLogs(Integer limit) {
        return operationLogMapper.findRecentLogs(limit);
    }

    @Override
    public List<OperationLog> findLogsByUserId(Integer userId) {
        return operationLogMapper.findLogsByUserId(userId);
    }

    @Override
    public int countTodayActiveUsers() {
        return operationLogMapper.countTodayActiveUsers();
    }

    @Override
    public List<OperationLog> findLogsByPage(Integer pageNum, Integer pageSize) {
        return operationLogMapper.findLogsByPage(pageNum, pageSize);
    }

    @Override
    public int countTotalLogs() {
        return operationLogMapper.countTotalLogs();
    }

    /**
     * 获取客户端IP地址
     */
    private String getClientIp() {
        try {
            ServletRequestAttributes attributes = (ServletRequestAttributes) RequestContextHolder.getRequestAttributes();
            if (attributes != null) {
                HttpServletRequest request = attributes.getRequest();
                String ip = request.getHeader("X-Forwarded-For");
                if (ip == null || ip.isEmpty() || "unknown".equalsIgnoreCase(ip)) {
                    ip = request.getHeader("Proxy-Client-IP");
                }
                if (ip == null || ip.isEmpty() || "unknown".equalsIgnoreCase(ip)) {
                    ip = request.getHeader("WL-Proxy-Client-IP");
                }
                if (ip == null || ip.isEmpty() || "unknown".equalsIgnoreCase(ip)) {
                    ip = request.getRemoteAddr();
                }
                // 处理多个IP的情况，取第一个
                if (ip != null && ip.contains(",")) {
                    ip = ip.split(",")[0].trim();
                }
                return ip;
            }
        } catch (Exception e) {
            // 忽略异常
        }
        return "unknown";
    }
}
