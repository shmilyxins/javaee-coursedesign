package com.course.c202301020241.controller;

import com.course.c202301020241.model.OperationLog;
import com.course.c202301020241.service.OperationLogService;
import com.course.c202301020241.utils.Result;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.CrossOrigin;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

/**
 * 操作日志控制器
 */
@CrossOrigin
@RestController
@RequestMapping("/operationLog")
public class OperationLogController {

    @Autowired
    private OperationLogService operationLogService;

    /**
     * 获取最近N条日志
     */
    @RequestMapping("/getRecentLogs")
    public Result getRecentLogs(Integer limit) {
        try {
            if (limit == null || limit <= 0) {
                limit = 10;
            }
            List<OperationLog> logs = operationLogService.findRecentLogs(limit);
            return Result.ok("获取日志成功").put("data", logs);
        } catch (Exception e) {
            e.printStackTrace();
            return Result.error("获取日志失败：" + e.getMessage());
        }
    }

    /**
     * 根据用户ID查询日志
     */
    @RequestMapping("/getLogsByUserId")
    public Result getLogsByUserId(Integer userId) {
        try {
            List<OperationLog> logs = operationLogService.findLogsByUserId(userId);
            return Result.ok("获取日志成功").put("data", logs);
        } catch (Exception e) {
            e.printStackTrace();
            return Result.error("获取日志失败：" + e.getMessage());
        }
    }

    /**
     * 统计今日活跃用户数
     */
    @RequestMapping("/countTodayActiveUsers")
    public Result countTodayActiveUsers() {
        try {
            int count = operationLogService.countTodayActiveUsers();
            return Result.ok("获取活跃用户数成功").put("data", count);
        } catch (Exception e) {
            e.printStackTrace();
            return Result.error("获取活跃用户数失败：" + e.getMessage());
        }
    }

    /**
     * 清空所有日志
     */
    @RequestMapping("/clearAllLogs")
    public Result clearAllLogs() {
        try {
            int result = operationLogService.clearAllLogs();
            return Result.ok("清空日志成功，共删除" + result + "条记录");
        } catch (Exception e) {
            e.printStackTrace();
            return Result.error("清空日志失败：" + e.getMessage());
        }
    }

    /**
     * 根据ID删除日志
     */
    @RequestMapping("/deleteLogById")
    public Result deleteLogById(Integer id) {
        try {
            int result = operationLogService.deleteOperationLogById(id);
            if (result > 0) {
                return Result.ok("删除成功");
            }
            return Result.error("删除失败");
        } catch (Exception e) {
            e.printStackTrace();
            return Result.error("删除失败：" + e.getMessage());
        }
    }

    /**
     * 分页查询日志
     */
    @RequestMapping("/getLogsByPage")
    public Result getLogsByPage(Integer pageNum, Integer pageSize) {
        try {
            if (pageNum == null || pageNum <= 0) {
                pageNum = 0;
            }
            if (pageSize == null || pageSize <= 0) {
                pageSize = 10;
            }
            List<OperationLog> logs = operationLogService.findLogsByPage(pageNum, pageSize);
            int total = operationLogService.countTotalLogs();
            return Result.ok("获取日志成功")
                    .put("data", logs)
                    .put("total", total);
        } catch (Exception e) {
            e.printStackTrace();
            return Result.error("获取日志失败：" + e.getMessage());
        }
    }
}
