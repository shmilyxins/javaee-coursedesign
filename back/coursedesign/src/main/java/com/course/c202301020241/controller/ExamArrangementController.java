package com.course.c202301020241.controller;

import com.course.c202301020241.model.ExamArrangement;
import com.course.c202301020241.model.ExamRecord;
import com.course.c202301020241.config.NotificationWebSocketHandler;
import com.course.c202301020241.service.ExamArrangementService;
import com.course.c202301020241.service.ExamRecordService;
import com.course.c202301020241.service.OperationLogService;
import com.course.c202301020241.utils.JwtUtils;
import com.course.c202301020241.utils.Result;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.CrossOrigin;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.text.ParseException;
import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@CrossOrigin
@RestController
@RequestMapping("examArrangement")
public class ExamArrangementController {

    @Autowired
    private ExamArrangementService examArrangementService;

    @Autowired
    private ExamRecordService examRecordService;

    @Autowired
    private NotificationWebSocketHandler notificationWebSocketHandler;

    @Autowired
    private OperationLogService operationLogService;

    @Autowired
    private JwtUtils jwtUtils;

    /**
     * 从请求中提取JWT token
     */
    private String extractToken(HttpServletRequest request) {
        if (request == null) {
            return null;
        }
        String authHeader = request.getHeader("Authorization");
        if (authHeader != null && authHeader.startsWith("Bearer ")) {
            return authHeader.substring(7);
        }
        return null;
    }
    
    /**
     * 添加考试安排
     */
    @RequestMapping("addExamArrangement")
    public Result addExamArrangement(Integer id, String name, Integer paperId, Integer status,
                                   String examPlace, String startTime, String endTime,
                                   Integer creatorId, HttpServletRequest request) {
        // 获取操作者信息
        String operatorUsername = "未知用户";
        Integer operatorUserId = null;
        try {
            String token = extractToken(request);
            if (token != null) {
                operatorUsername = jwtUtils.getUsernameFromToken(token);
                operatorUserId = jwtUtils.getUserIdFromToken(token);
            }
        } catch (Exception e) {
            System.err.println("获取操作者信息失败: " + e.getMessage());
        }

        ExamArrangement examArrangement = new ExamArrangement();
        examArrangement.setName(name);
        examArrangement.setPaperId(paperId);
        examArrangement.setStatus(status);
        examArrangement.setExamPlace(examPlace);
        // 手动解析日期字符串
        Date startDate = null;
        Date endDate = null;
        if (startTime != null && !startTime.isEmpty()) {
            startDate = parseDate(startTime);
            examArrangement.setStartTime(startDate);
        }
        if (endTime != null && !endTime.isEmpty()) {
            endDate = parseDate(endTime);
            examArrangement.setEndTime(endDate);
        }
        // 计算考试时长
        if (startDate != null && endDate != null && startDate.before(endDate)) {
            long diffMs = endDate.getTime() - startDate.getTime();
            int diffMins = (int) (diffMs / (1000 * 60));
            examArrangement.setTotalTime(diffMins > 0 ? diffMins : 1);
        } else {
            examArrangement.setTotalTime(120); // 默认2小时
        }
        examArrangement.setCreatorId(creatorId);

        // 设置创建时间和更新时间
        examArrangement.setCreateTime(new Date());
        examArrangement.setUpdateTime(new Date());

        int result = examArrangementService.addExamArrangement(examArrangement);
        if (result > 0) {
            operationLogService.logSuccess(operatorUserId, operatorUsername, "ADD", "考试安排", "添加考试安排", examArrangement.getId(), name);
            // 发送新考试通知给所有普通用户
            sendExamNotificationToAllUsers(examArrangement, "新考试通知");
            return Result.ok("添加考试安排成功");
        } else {
            operationLogService.logFailure(operatorUserId, operatorUsername, "ADD", "考试安排", "添加考试安排失败");
            return Result.error("添加考试安排失败");
        }
    }
    
    /**
     * 更新考试安排
     */
    @RequestMapping("updateExamArrangement")
    public Result updateExamArrangement(Integer id, String name, Integer paperId, Integer status,
                                      String examPlace, String startTime, String endTime,
                                      Integer creatorId, HttpServletRequest request) {
        // 获取操作者信息
        String operatorUsername = "未知用户";
        Integer operatorUserId = null;
        try {
            String token = extractToken(request);
            if (token != null) {
                operatorUsername = jwtUtils.getUsernameFromToken(token);
                operatorUserId = jwtUtils.getUserIdFromToken(token);
            }
        } catch (Exception e) {
            System.err.println("获取操作者信息失败: " + e.getMessage());
        }

        // 获取原考试安排信息，用于比较是否有变化
        ExamArrangement originalExam = examArrangementService.findExamArrangementById(id);

        ExamArrangement examArrangement = new ExamArrangement();
        examArrangement.setId(id);
        examArrangement.setName(name);
        examArrangement.setPaperId(paperId);
        examArrangement.setStatus(status);
        examArrangement.setExamPlace(examPlace);
        // 手动解析日期字符串
        Date startDate = null;
        Date endDate = null;
        if (startTime != null && !startTime.isEmpty()) {
            startDate = parseDate(startTime);
            examArrangement.setStartTime(startDate);
        }
        if (endTime != null && !endTime.isEmpty()) {
            endDate = parseDate(endTime);
            examArrangement.setEndTime(endDate);
        }
        // 计算考试时长
        if (startDate != null && endDate != null && startDate.before(endDate)) {
            long diffMs = endDate.getTime() - startDate.getTime();
            int diffMins = (int) (diffMs / (1000 * 60));
            examArrangement.setTotalTime(diffMins > 0 ? diffMins : 1);
        } else {
            examArrangement.setTotalTime(120); // 默认2小时
        }
        examArrangement.setCreatorId(creatorId);

        // 设置更新时间
        examArrangement.setUpdateTime(new Date());

        int result = examArrangementService.updateExamArrangement(examArrangement);
        if (result > 0) {
            operationLogService.logSuccess(operatorUserId, operatorUsername, "UPDATE", "考试安排", "更新考试安排", id, name);
            // 检查是否需要发送通知（时间或地点有变化）
            if (originalExam != null) {
                boolean timeChanged = hasTimeChanged(originalExam, examArrangement);
                boolean placeChanged = hasPlaceChanged(originalExam, examArrangement);

                if (timeChanged || placeChanged) {
                    sendExamUpdateNotification(examArrangement, timeChanged, placeChanged);
                }
            }
            return Result.ok("更新考试安排成功");
        } else {
            operationLogService.logFailure(operatorUserId, operatorUsername, "UPDATE", "考试安排", "更新考试安排失败，ID: " + id);
            return Result.error("更新考试安排失败");
        }
    }

    /**
     * 检查考试时间是否发生变化
     */
    private boolean hasTimeChanged(ExamArrangement original, ExamArrangement updated) {
        Date originalStart = original.getStartTime();
        Date updatedStart = updated.getStartTime();

        if (originalStart == null && updatedStart == null) {
            return false;
        }
        if (originalStart == null || updatedStart == null) {
            return true;
        }
        return !originalStart.equals(updatedStart);
    }

    /**
     * 检查考试地点是否发生变化
     */
    private boolean hasPlaceChanged(ExamArrangement original, ExamArrangement updated) {
        String originalPlace = original.getExamPlace();
        String updatedPlace = updated.getExamPlace();

        if (originalPlace == null && updatedPlace == null) {
            return false;
        }
        if (originalPlace == null || updatedPlace == null) {
            return true;
        }
        return !originalPlace.equals(updatedPlace);
    }

    /**
     * 发送考试安排变更通知给所有在线普通用户
     */
    private void sendExamUpdateNotification(ExamArrangement exam, boolean timeChanged, boolean placeChanged) {
        try {
            SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm");
            String startTimeStr = exam.getStartTime() != null ? sdf.format(exam.getStartTime()) : "待定";

            StringBuilder title = new StringBuilder();
            title.append("考试变更通知：").append(exam.getName());

            StringBuilder content = new StringBuilder();
            if (timeChanged) {
                content.append("考试时间已更新为：").append(startTimeStr);
            }
            if (placeChanged) {
                if (timeChanged) {
                    content.append("；");
                }
                content.append("考试地点已更新为：").append(exam.getExamPlace() != null ? exam.getExamPlace() : "待定");
            }
            content.append("。请及时查看最新安排。");

            // 通过 WebSocket 发送通知给所有在线普通用户
            notificationWebSocketHandler.sendExamNotification(title.toString(), content.toString());

            System.out.println("已通过 WebSocket 发送考试变更通知给所有在线用户：" + exam.getName());
        } catch (Exception e) {
            System.err.println("发送考试变更通知失败：" + e.getMessage());
            e.printStackTrace();
        }
    }
    
    /**
     * 解析日期字符串
     */
    private Date parseDate(String dateStr) {
        if (dateStr == null || dateStr.isEmpty()) {
            return null;
        }
        
        try {
            // 支持多种日期格式
            SimpleDateFormat sdf1 = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss");
            SimpleDateFormat sdf2 = new SimpleDateFormat("yyyy-MM-dd'T'HH:mm:ss");
            SimpleDateFormat sdf3 = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss.SSSZ");
            
            // 先尝试标准格式
            try {
                return sdf1.parse(dateStr);
            } catch (ParseException e1) {
                try {
                    return sdf2.parse(dateStr);
                } catch (ParseException e2) {
                    try {
                        // 移除时区信息
                        String cleanDateStr = dateStr.replaceAll("\\.\\d{3}\\+\\d{2}:\\d{2}$", "");
                        return sdf1.parse(cleanDateStr);
                    } catch (ParseException e3) {
                        return sdf3.parse(dateStr);
                    }
                }
            }
        } catch (Exception e) {
            // 如果解析失败，返回null
            return null;
        }
    }
    
    /**
     * 删除考试安排
     */
    @RequestMapping("deleteExamArrangement")
    public Result deleteExamArrangement(Integer id, HttpServletRequest request) {
        // 获取操作者信息
        String operatorUsername = "未知用户";
        Integer operatorUserId = null;
        try {
            String token = extractToken(request);
            if (token != null) {
                operatorUsername = jwtUtils.getUsernameFromToken(token);
                operatorUserId = jwtUtils.getUserIdFromToken(token);
            }
        } catch (Exception e) {
            System.err.println("获取操作者信息失败: " + e.getMessage());
        }

        // 先获取考试安排信息用于日志
        ExamArrangement exam = examArrangementService.findExamArrangementById(id);

        int result = examArrangementService.deleteExamArrangementById(id);
        if (result > 0) {
            operationLogService.logSuccess(operatorUserId, operatorUsername, "DELETE", "考试安排", "删除考试安排", id, exam != null ? exam.getName() : null);
            return Result.ok("删除考试安排成功");
        } else {
            operationLogService.logFailure(operatorUserId, operatorUsername, "DELETE", "考试安排", "删除考试安排失败，ID: " + id);
            return Result.error("删除考试安排失败");
        }
    }
    
    /**
     * 根据ID获取考试安排
     */
    @RequestMapping("getExamArrangementById")
    public Result getExamArrangementById(Integer id) {
        ExamArrangement examArrangement = examArrangementService.findExamArrangementById(id);
        if (examArrangement != null) {
            return Result.ok().put("examArrangement", examArrangement);
        } else {
            return Result.error("未找到考试安排");
        }
    }
    
    /**
     * 根据ID获取考试安排及其试卷信息
     */
    @RequestMapping("getExamArrangementWithPaperById")
    public Result getExamArrangementWithPaperById(Integer id) {
        ExamArrangement examArrangement = examArrangementService.findExamArrangementWithPaperById(id);
        if (examArrangement != null) {
            return Result.ok().put("examArrangement", examArrangement);
        } else {
            return Result.error("未找到考试安排");
        }
    }
    
    /**
     * 获取所有考试安排
     */
    @RequestMapping("getAllExamArrangements")
    public Result getAllExamArrangements() {
        List<ExamArrangement> examArrangements = examArrangementService.findAllExamArrangements();
        return Result.ok().put("examArrangements", examArrangements);
    }
    
    /**
     * 搜索考试安排
     */
    @RequestMapping("searchExamArrangements")
    public Result searchExamArrangements(String name) {
        List<ExamArrangement> examArrangements = examArrangementService.findExamArrangementsByName(name);
        return Result.ok().put("examArrangements", examArrangements);
    }
    
    /**
     * 分页获取考试安排列表
     */
    @RequestMapping("getExamArrangementsByPage")
    public Result getExamArrangementsByPage(Integer pageNum, Integer pageSize) {
        if (pageNum == null || pageNum <= 0) {
            pageNum = 1;
        }
        if (pageSize == null || pageSize <= 0) {
            pageSize = 10;
        }
        
        // 修改这里，使用带Paper信息的查询方法
        List<ExamArrangement> examArrangements = examArrangementService.findExamArrangementsByPageWithPaper(pageNum, pageSize);
        int total = examArrangementService.countExamArrangements();
        
        Map<String, Object> result = new HashMap<>();
        result.put("list", examArrangements);
        result.put("total", total);
        result.put("pageNum", pageNum);
        result.put("pageSize", pageSize);
        
        return Result.ok().put("data", result);
    }
    
    /**
     * 分页搜索考试安排
     */
    @RequestMapping("searchExamArrangementsByPage")
    public Result searchExamArrangementsByPage(String name, Integer pageNum, Integer pageSize) {
        if (pageNum == null || pageNum <= 0) {
            pageNum = 1;
        }
        if (pageSize == null || pageSize <= 0) {
            pageSize = 10;
        }

        // 修改这里，使用带Paper信息的查询方法
        List<ExamArrangement> examArrangements = examArrangementService.searchExamArrangementsByPageWithPaper(name, pageNum, pageSize);
        int total = examArrangementService.countExamArrangementsByName(name);

        Map<String, Object> result = new HashMap<>();
        result.put("list", examArrangements);
        result.put("total", total);
        result.put("pageNum", pageNum);
        result.put("pageSize", pageSize);

        return Result.ok().put("data", result);
    }

    /**
     * 获取可用考试列表（用户端）
     * 只返回未开始和进行中的考试
     */
    @RequestMapping("getAvailableExams")
    public Result getAvailableExams(Integer pageNum, Integer pageSize) {
        if (pageNum == null || pageNum <= 0) {
            pageNum = 1;
        }
        if (pageSize == null || pageSize <= 0) {
            pageSize = 10;
        }

        // 获取所有考试（带试卷信息）
        List<ExamArrangement> allExams = examArrangementService.findAllExamArrangementsWithPaper();

        // 过滤出所有有效考试，并按优先级排序
        // 排序优先级：进行中(1) > 未开始(0) > 已结束(2)
        // 相同优先级下按开始时间升序排列
        List<ExamArrangement> availableExams = allExams.stream()
                .filter(exam -> exam.getStatus() != null) // 过滤掉无效状态
                .sorted((e1, e2) -> {
                    // 定义状态优先级：进行中(1)=1 > 未开始(0)=2 > 已结束(2)=3
                    Integer priority1 = getExamPriority(e1.getStatus());
                    Integer priority2 = getExamPriority(e2.getStatus());

                    // 首先按优先级排序
                    if (!priority1.equals(priority2)) {
                        return priority1 - priority2; // 升序：优先级数字小的排在前面
                    }

                    // 相同优先级下，按开始时间升序排列（早的开始排前面）
                    Date startTime1 = e1.getStartTime();
                    Date startTime2 = e2.getStartTime();

                    if (startTime1 != null && startTime2 != null) {
                        return startTime1.compareTo(startTime2);
                    } else if (startTime1 != null) {
                        return -1; // 有开始时间的排在前面
                    } else if (startTime2 != null) {
                        return 1;
                    } else {
                        return 0;
                    }
                })
                .collect(java.util.stream.Collectors.toList());

        System.out.println("=== 考试排序结果 ===");
        for (ExamArrangement exam : availableExams) {
            System.out.println("考试: " + exam.getName() +
                             ", 状态: " + getStatusText(exam.getStatus()) +
                             ", 开始时间: " + exam.getStartTime() +
                             ", 优先级: " + getExamPriority(exam.getStatus()));
        }

        // 手动分页
        int total = availableExams.size();
        int startIndex = (pageNum - 1) * pageSize;
        int endIndex = Math.min(startIndex + pageSize, total);

        List<ExamArrangement> pageList = startIndex < total ?
                availableExams.subList(startIndex, endIndex) :
                java.util.Collections.emptyList();

        Map<String, Object> result = new HashMap<>();
        result.put("list", pageList);
        result.put("total", total);
        result.put("pageNum", pageNum);
        result.put("pageSize", pageSize);

        return Result.ok().put("data", result);
    }

    /**
     * 根据状态获取考试列表（支持已完成和未完成）
     * @param pageNum 页码
     * @param pageSize 每页大小
     * @param status 状态类型：completed-已完成，uncompleted-未完成，all-全部
     * @param userId 用户ID（用于判断完成状态）
     * @return
     */
    @RequestMapping("getExamsByStatus")
    public Result getExamsByStatus(Integer pageNum, Integer pageSize, String status, Integer userId) {
        if (pageNum == null || pageNum <= 0) {
            pageNum = 1;
        }
        if (pageSize == null || pageSize <= 0) {
            pageSize = 10;
        }

        // 获取所有考试（带试卷信息）
        List<ExamArrangement> allExams = examArrangementService.findAllExamArrangementsWithPaper();

        // 根据状态类型过滤考试
        List<ExamArrangement> filteredExams = new java.util.ArrayList<>();

        if ("completed".equals(status)) {
            // 已完成的考试：用户已提交的考试
            if (userId != null) {
                // 获取用户已完成的所有考试记录
                List<ExamRecord> completedRecords = examRecordService.findExamRecordsByUserId(userId)
                        .stream()
                        .filter(record -> record.getStatus() != null && record.getStatus() == 1) // 已完成
                        .collect(java.util.stream.Collectors.toList());

                // 提取考试安排ID
                java.util.Set<Integer> completedExamIds = completedRecords.stream()
                        .map(ExamRecord::getExamArrangementId)
                        .filter(id -> id != null)
                        .collect(java.util.stream.Collectors.toSet());

                // 获取对应的考试安排
                filteredExams = allExams.stream()
                        .filter(exam -> completedExamIds.contains(exam.getId()))
                        .collect(java.util.stream.Collectors.toList());

                System.out.println("用户 " + userId + " 已完成考试数量: " + filteredExams.size());
            }
        } else if ("uncompleted".equals(status)) {
            // 未完成的考试：未开始或进行中但用户未完成的考试
            if (userId != null) {
                // 获取用户已完成的考试安排ID
                List<ExamRecord> completedRecords = examRecordService.findExamRecordsByUserId(userId)
                        .stream()
                        .filter(record -> record.getStatus() != null && record.getStatus() == 1)
                        .collect(java.util.stream.Collectors.toList());

                java.util.Set<Integer> completedExamIds = completedRecords.stream()
                        .map(ExamRecord::getExamArrangementId)
                        .filter(id -> id != null)
                        .collect(java.util.stream.Collectors.toSet());

                // 过滤出可用但未完成的考试
                filteredExams = allExams.stream()
                        .filter(exam -> exam.getStatus() != null && (exam.getStatus() == 0 || exam.getStatus() == 1))
                        .filter(exam -> !completedExamIds.contains(exam.getId())) // 排除已完成的
                        .collect(java.util.stream.Collectors.toList());

                System.out.println("用户 " + userId + " 未完成考试数量: " + filteredExams.size());
            }
        } else {
            // 全部考试：显示所有可用考试
            filteredExams = allExams.stream()
                    .filter(exam -> exam.getStatus() != null && (exam.getStatus() == 0 || exam.getStatus() == 1))
                    .collect(java.util.stream.Collectors.toList());
        }

        // 对所有过滤后的考试进行统一排序
        // 排序优先级：进行中(1) > 未开始(0) > 已结束(2)
        // 相同优先级下按开始时间升序排列
        filteredExams = filteredExams.stream()
                .sorted((e1, e2) -> {
                    // 使用统一的优先级排序
                    Integer priority1 = getExamPriority(e1.getStatus());
                    Integer priority2 = getExamPriority(e2.getStatus());

                    // 首先按优先级排序
                    if (!priority1.equals(priority2)) {
                        return priority1 - priority2; // 升序：优先级数字小的排在前面
                    }

                    // 相同优先级下，按开始时间升序排列（早的开始排前面）
                    Date startTime1 = e1.getStartTime();
                    Date startTime2 = e2.getStartTime();

                    if (startTime1 != null && startTime2 != null) {
                        return startTime1.compareTo(startTime2);
                    } else if (startTime1 != null) {
                        return -1; // 有开始时间的排在前面
                    } else if (startTime2 != null) {
                        return 1;
                    } else {
                        return 0;
                    }
                })
                .collect(java.util.stream.Collectors.toList());

        // 输出排序日志（仅在"全部"标签页时）
        if ("all".equals(status)) {
            System.out.println("=== 考试排序结果 (" + status + ") ===");
            for (ExamArrangement exam : filteredExams) {
                System.out.println("考试: " + exam.getName() +
                                 ", 状态: " + getStatusText(exam.getStatus()) +
                                 ", 开始时间: " + exam.getStartTime() +
                                 ", 优先级: " + getExamPriority(exam.getStatus()));
            }
        }

        // 手动分页
        int total = filteredExams.size();
        int startIndex = (pageNum - 1) * pageSize;
        int endIndex = Math.min(startIndex + pageSize, total);

        List<ExamArrangement> pageList = startIndex < total ?
                filteredExams.subList(startIndex, endIndex) :
                java.util.Collections.emptyList();

        Map<String, Object> result = new HashMap<>();
        result.put("list", pageList);
        result.put("total", total);
        result.put("pageNum", pageNum);
        result.put("pageSize", pageSize);

        return Result.ok().put("data", result);
    }

    /**
     * 获取考试状态优先级
     * @param status 考试状态 (0-未开始, 1-进行中, 2-已结束)
     * @return 优先级数值 (1-进行中, 2-未开始, 3-已结束)
     */
    private Integer getExamPriority(Integer status) {
        switch (status) {
            case 1:  // 进行中
                return 1;
            case 0:  // 未开始
                return 2;
            case 2:  // 已结束
                return 3;
            default:
                return 999; // 未知状态排在最后
        }
    }

    /**
     * 获取考试状态文本
     * @param status 考试状态
     * @return 状态文本
     */
    private String getStatusText(Integer status) {
        switch (status) {
            case 0:
                return "未开始";
            case 1:
                return "进行中";
            case 2:
                return "已结束";
            default:
                return "未知";
        }
    }

    /**
     * 发送考试通知给所有在线普通用户（通过 WebSocket）
     * @param exam 考试安排
     * @param notificationType 通知类型（新考试通知/考试提醒）
     */
    private void sendExamNotificationToAllUsers(ExamArrangement exam, String notificationType) {
        try {
            SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm");
            String startTimeStr = exam.getStartTime() != null ? sdf.format(exam.getStartTime()) : "待定";

            String title = notificationType + "：" + exam.getName();
            String content = "考试时间：" + startTimeStr + "，考试地点：" + (exam.getExamPlace() != null ? exam.getExamPlace() : "待定");

            // 通过 WebSocket 发送通知给所有在线普通用户
            notificationWebSocketHandler.sendExamNotification(title, content);

            System.out.println("已通过 WebSocket 发送" + notificationType + "给所有在线用户：" + exam.getName());
        } catch (Exception e) {
            System.err.println("发送考试通知失败：" + e.getMessage());
            e.printStackTrace();
        }
    }
}