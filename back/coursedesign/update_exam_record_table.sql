-- 为 exam_record 表添加缺失的字段
-- 执行时间: 2025-12-21

USE coursedesign;

-- 添加 exam_arrangement_id 字段（考试安排ID）
ALTER TABLE exam_record ADD COLUMN exam_arrangement_id INT DEFAULT NULL COMMENT '考试安排ID';

-- 添加 total_time 字段（考试总时长，分钟）
ALTER TABLE exam_record ADD COLUMN total_time INT DEFAULT NULL COMMENT '考试总时长(分钟)';

-- 添加 start_time 字段（开始时间）
ALTER TABLE exam_record ADD COLUMN start_time DATETIME DEFAULT NULL COMMENT '考试开始时间';

-- 添加 end_time 字段（结束时间）
ALTER TABLE exam_record ADD COLUMN end_time DATETIME DEFAULT NULL COMMENT '考试结束时间';

-- 添加 time_used 字段（用时，秒）
ALTER TABLE exam_record ADD COLUMN time_used INT DEFAULT NULL COMMENT '考试用时(秒)';

-- 添加 update_time 字段（更新时间）
ALTER TABLE exam_record ADD COLUMN update_time DATETIME DEFAULT NULL COMMENT '更新时间';

-- 查看表结构
DESCRIBE exam_record;

-- 检查现有数据
SELECT id, user_id, paper_id, exam_arrangement_id, total_time, start_time, end_time, time_used, status, create_time, update_time
FROM exam_record
ORDER BY id DESC
LIMIT 10;