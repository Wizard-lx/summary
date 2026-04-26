-- 设置数据库编码
SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- 用户表
CREATE TABLE IF NOT EXISTS `users` (
  `user_id` INT NOT NULL AUTO_INCREMENT COMMENT '用户ID',
  `username` VARCHAR(50) NOT NULL COMMENT '用户名',
  `password` VARCHAR(100) NOT NULL COMMENT '密码（加密存储）',
  `email` VARCHAR(100) COMMENT '邮箱',
  `phone` VARCHAR(20) COMMENT '手机号',
  `register_time` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '注册时间',
  `last_login_time` TIMESTAMP NULL DEFAULT NULL COMMENT '最后登录时间',
  `account_status` ENUM('ACTIVE', 'INACTIVE', 'LOCKED') DEFAULT 'ACTIVE' COMMENT '账户状态',
  PRIMARY KEY (`user_id`),
  UNIQUE KEY `uk_username` (`username`),
  UNIQUE KEY `uk_email` (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户表';

-- 交易表
CREATE TABLE IF NOT EXISTS `transactions` (
  `transaction_id` INT NOT NULL AUTO_INCREMENT COMMENT '交易ID',
  `user_id` INT NOT NULL COMMENT '用户ID',
  `transaction_type` ENUM('INCOME', 'EXPENSE') NOT NULL COMMENT '交易类型：收入/支出',
  `amount` DECIMAL(15,2) NOT NULL COMMENT '金额',
  `category` VARCHAR(50) NOT NULL COMMENT '类别',
  `subcategory` VARCHAR(50) COMMENT '子类别',
  `description` VARCHAR(500) COMMENT '描述',
  `transaction_date` DATE NOT NULL COMMENT '交易日期',
  `create_time` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `payment_method` VARCHAR(50) COMMENT '支付方式',
  `location` VARCHAR(200) COMMENT '地点',
  `tags` VARCHAR(200) COMMENT '标签（逗号分隔）',
  PRIMARY KEY (`transaction_id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_transaction_date` (`transaction_date`),
  KEY `idx_category` (`category`),
  CONSTRAINT `fk_transactions_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='交易表';

-- 预算表
CREATE TABLE IF NOT EXISTS `budgets` (
  `budget_id` INT NOT NULL AUTO_INCREMENT COMMENT '预算ID',
  `user_id` INT NOT NULL COMMENT '用户ID',
  `category` VARCHAR(50) NOT NULL COMMENT '类别',
  `budget_amount` DECIMAL(15,2) NOT NULL COMMENT '预算金额',
  `period` ENUM('DAILY', 'WEEKLY', 'MONTHLY', 'YEARLY') NOT NULL DEFAULT 'MONTHLY' COMMENT '周期',
  `start_date` DATE NOT NULL COMMENT '开始日期',
  `end_date` DATE COMMENT '结束日期',
  `current_spending` DECIMAL(15,2) DEFAULT 0.00 COMMENT '当前支出',
  `notification_threshold` INT DEFAULT 80 COMMENT '通知阈值（百分比）',
  `is_active` TINYINT(1) DEFAULT 1 COMMENT '是否激活',
  `create_time` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (`budget_id`),
  UNIQUE KEY `uk_user_category` (`user_id`, `category`, `period`, `start_date`),
  CONSTRAINT `fk_budgets_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='预算表';

-- 投资模拟表
CREATE TABLE IF NOT EXISTS `investments` (
  `investment_id` INT NOT NULL AUTO_INCREMENT COMMENT '投资ID',
  `user_id` INT NOT NULL COMMENT '用户ID',
  `investment_name` VARCHAR(100) NOT NULL COMMENT '投资名称',
  `investment_type` ENUM('STOCK', 'FUND', 'BOND', 'REAL_ESTATE', 'OTHER') NOT NULL COMMENT '投资类型',
  `principal_amount` DECIMAL(15,2) NOT NULL COMMENT '本金金额',
  `annual_return_rate` DECIMAL(5,2) NOT NULL COMMENT '年回报率（百分比）',
  `investment_years` INT NOT NULL COMMENT '投资年限',
  `expected_amount` DECIMAL(15,2) COMMENT '预期金额',
  `risk_level` ENUM('LOW', 'MEDIUM', 'HIGH') DEFAULT 'MEDIUM' COMMENT '风险等级',
  `start_date` DATE NOT NULL COMMENT '开始日期',
  `notes` VARCHAR(500) COMMENT '备注',
  `create_time` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (`investment_id`),
  KEY `idx_user_id` (`user_id`),
  CONSTRAINT `fk_investments_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='投资模拟表';

-- 系统日志表
CREATE TABLE IF NOT EXISTS `system_logs` (
  `log_id` INT NOT NULL AUTO_INCREMENT COMMENT '日志ID',
  `user_id` INT COMMENT '用户ID',
  `log_level` ENUM('INFO', 'WARNING', 'ERROR') NOT NULL COMMENT '日志级别',
  `log_module` VARCHAR(50) NOT NULL COMMENT '日志模块',
  `log_message` TEXT NOT NULL COMMENT '日志消息',
  `ip_address` VARCHAR(45) COMMENT 'IP地址',
  `create_time` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (`log_id`),
  KEY `idx_create_time` (`create_time`),
  KEY `idx_user_id` (`user_id`),
  CONSTRAINT `fk_logs_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='系统日志表';

-- 插入测试数据
INSERT INTO `users` (`username`, `password`, `email`) VALUES
('testuser', '123456', 'test@example.com'),
('admin', 'admin123', 'admin@example.com');

INSERT INTO `transactions` (`user_id`, `transaction_type`, `amount`, `category`, `description`, `transaction_date`) VALUES
(1, 'EXPENSE', 25.50, '餐饮', '午餐外卖', '2025-01-15'),
(1, 'EXPENSE', 8.00, '交通', '地铁卡充值', '2025-01-16'),
(1, 'INCOME', 5000.00, '工资', '一月工资', '2025-01-20'),
(1, 'EXPENSE', 1200.00, '房租', '月租', '2025-01-05');

INSERT INTO `budgets` (`user_id`, `category`, `budget_amount`, `period`, `start_date`) VALUES
(1, '餐饮', 800.00, 'MONTHLY', '2025-01-01'),
(1, '交通', 200.00, 'MONTHLY', '2025-01-01'),
(1, '娱乐', 500.00, 'MONTHLY', '2025-01-01');

INSERT INTO `investments` (`user_id`, `investment_name`, `investment_type`, `principal_amount`, `annual_return_rate`, `investment_years`, `start_date`) VALUES
(1, '定期存款', 'FUND', 10000.00, 3.5, 3, '2025-01-01'),
(1, '股票投资', 'STOCK', 5000.00, 8.0, 5, '2025-01-01');

SET FOREIGN_KEY_CHECKS = 1;