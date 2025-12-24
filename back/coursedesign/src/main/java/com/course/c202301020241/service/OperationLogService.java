package com.course.c202301020241.service;

import com.course.c202301020241.model.OperationLog;

import java.util.List;

/**
 * 操作日志服务接口
 */
public interface OperationLogService {

    /**
     * 添加操作日志
     */
    int addOperationLog(OperationLog log);

    /**
     * 记录操作日志（便捷方法）
     */
    void log(Integer userId, String username, String operation, String module, String description, Integer targetId, String targetName, String ip);

    /**
     * 记录成功操作
     */
    void logSuccess(Integer userId, String username, String operation, String module, String description, Integer targetId, String targetName);

    /**
     * 记录失败操作
     */
    void logFailure(Integer userId, String username, String operation, String module, String description);

    /**
     * 根据ID删除日志
     */
    int deleteOperationLogById(Integer id);

    /**
     * 清空所有日志
     */
    int clearAllLogs();

    /**
     * 查询最近N条日志
     */
    List<OperationLog> findRecentLogs(Integer limit);

    /**
     * 根据用户ID查询日志
     */
    List<OperationLog> findLogsByUserId(Integer userId);

    /**
     * 统计今日活跃用户数
     */
    int countTodayActiveUsers();

    /**
     * 分页查询日志
     */
    List<OperationLog> findLogsByPage(Integer pageNum, Integer pageSize);

    /**
     * 统计日志总数
     */
    int countTotalLogs();
}
