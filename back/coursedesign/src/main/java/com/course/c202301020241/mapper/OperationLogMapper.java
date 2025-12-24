package com.course.c202301020241.mapper;

import com.course.c202301020241.model.OperationLog;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import java.util.List;

/**
 * 操作日志Mapper接口
 */
@Mapper
public interface OperationLogMapper {

    /**
     * 添加操作日志
     */
    int addOperationLog(OperationLog log);

    /**
     * 根据ID删除日志
     */
    int deleteOperationLogById(@Param("id") Integer id);

    /**
     * 清空所有日志
     */
    int clearAllLogs();

    /**
     * 查询最近N条日志
     */
    List<OperationLog> findRecentLogs(@Param("limit") Integer limit);

    /**
     * 根据用户ID查询日志
     */
    List<OperationLog> findLogsByUserId(@Param("userId") Integer userId);

    /**
     * 根据模块查询日志
     */
    List<OperationLog> findLogsByModule(@Param("module") String module);

    /**
     * 根据操作类型查询日志
     */
    List<OperationLog> findLogsByOperation(@Param("operation") String operation);

    /**
     * 统计今日活跃用户数
     */
    int countTodayActiveUsers();

    /**
     * 分页查询日志
     */
    List<OperationLog> findLogsByPage(@Param("pageNum") Integer pageNum, @Param("pageSize") Integer pageSize);

    /**
     * 统计日志总数
     */
    int countTotalLogs();
}
