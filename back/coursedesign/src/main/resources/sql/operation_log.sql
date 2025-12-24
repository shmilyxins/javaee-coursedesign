-- 操作日志表
CREATE TABLE IF NOT EXISTS operation_log (
    id INT PRIMARY KEY AUTO_INCREMENT COMMENT '日志ID',
    user_id INT COMMENT '操作用户ID',
    username VARCHAR(50) COMMENT '操作用户名',
    operation VARCHAR(20) NOT NULL COMMENT '操作类型：LOGIN/REGISTER/ADD/UPDATE/DELETE/EXPORT/IMPORT等',
    module VARCHAR(50) COMMENT '模块名称：用户/题目/试卷/考试/成绩等',
    description VARCHAR(500) COMMENT '操作描述',
    target_id INT COMMENT '操作对象ID',
    target_name VARCHAR(200) COMMENT '操作对象名称',
    ip VARCHAR(50) COMMENT 'IP地址',
    status TINYINT DEFAULT 1 COMMENT '操作状态：0-失败 1-成功',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '操作时间',
    INDEX idx_user_id (user_id),
    INDEX idx_create_time (create_time),
    INDEX idx_operation (operation),
    INDEX idx_module (module)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='操作日志表';
