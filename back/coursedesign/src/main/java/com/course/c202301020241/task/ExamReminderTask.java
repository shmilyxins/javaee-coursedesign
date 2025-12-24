package com.course.c202301020241.task;

import com.course.c202301020241.model.ExamArrangement;
import com.course.c202301020241.config.NotificationWebSocketHandler;
import com.course.c202301020241.service.ExamArrangementService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

import java.text.SimpleDateFormat;
import java.util.Calendar;
import java.util.Date;
import java.util.List;

/**
 * 考试提醒定时任务
 * 检查即将开始的考试并发送提醒通知
 */
@Component
public class ExamReminderTask {

    @Autowired
    private ExamArrangementService examArrangementService;

    @Autowired
    private NotificationWebSocketHandler notificationWebSocketHandler;

    /**
     * 每小时检查一次是否有考试将在2小时内开始
     * cron表达式: 每小时的第0分钟执行
     */
    @Scheduled(cron = "0 0 * * * ?")
    public void checkUpcomingExams() {
        try {
            System.out.println("=== 开始检查即将开始的考试 ===");

            // 获取所有考试安排
            List<ExamArrangement> allExams = examArrangementService.findAllExamArrangements();

            if (allExams == null || allExams.isEmpty()) {
                System.out.println("没有找到任何考试安排");
                return;
            }

            // 获取当前时间和2小时后的时间
            Calendar now = Calendar.getInstance();
            Calendar twoHoursLater = Calendar.getInstance();
            twoHoursLater.add(Calendar.HOUR, 2);

            SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss");

            for (ExamArrangement exam : allExams) {
                // 跳过已结束的考试
                if (exam.getStatus() == null || exam.getStatus() == 2) {
                    continue;
                }

                Date startTime = exam.getStartTime();
                if (startTime == null) {
                    continue;
                }

                // 检查考试是否在接下来2小时内开始
                if (startTime.after(now.getTime()) && startTime.before(twoHoursLater.getTime())) {
                    sendExamReminder(exam);
                }
            }

            System.out.println("=== 考试提醒检查完成 ===");
        } catch (Exception e) {
            System.err.println("考试提醒任务执行失败：" + e.getMessage());
            e.printStackTrace();
        }
    }

    /**
     * 发送考试提醒通知给所有在线普通用户（通过 WebSocket）
     */
    private void sendExamReminder(ExamArrangement exam) {
        try {
            SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm");
            String startTimeStr = sdf.format(exam.getStartTime());

            String title = "考试提醒：" + exam.getName();
            String content = "考试将在2小时内开始！考试时间：" + startTimeStr +
                           "，考试地点：" + (exam.getExamPlace() != null ? exam.getExamPlace() : "待定") +
                           "，请准时参加。";

            // 通过 WebSocket 发送通知给所有在线普通用户
            notificationWebSocketHandler.sendExamNotification(title, content);

            System.out.println("已通过 WebSocket 发送考试提醒：" + exam.getName() + " - " + startTimeStr);
        } catch (Exception e) {
            System.err.println("发送考试提醒失败：" + e.getMessage());
            e.printStackTrace();
        }
    }
}
