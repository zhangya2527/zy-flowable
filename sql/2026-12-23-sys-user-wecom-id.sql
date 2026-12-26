-- =============================================================
-- 用户管理：新增企业微信ID字段（幂等，可重复执行）
-- 同时约定页面文案：用户名称 -> 员工工号，用户昵称 -> 员工姓名
-- 执行库：tony-flowable-boot4
-- =============================================================

SET NAMES utf8mb4;

SET @colExists = (SELECT COUNT(*) FROM information_schema.COLUMNS
                  WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'sys_user' AND COLUMN_NAME = 'wecom_id');
SET @sql = IF(@colExists = 0,
    'ALTER TABLE sys_user ADD COLUMN wecom_id varchar(64) DEFAULT NULL COMMENT ''企业微信ID'' AFTER user_name',
    'SELECT ''column wecom_id already exists'' AS msg');
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @idxExists = (SELECT COUNT(*) FROM information_schema.STATISTICS
                  WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'sys_user' AND INDEX_NAME = 'idx_user_wecom_id');
SET @sql = IF(@idxExists = 0,
    'CREATE INDEX idx_user_wecom_id ON sys_user(wecom_id)',
    'SELECT ''index idx_user_wecom_id already exists'' AS msg');
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- 校验
SHOW COLUMNS FROM sys_user LIKE 'wecom_id';
