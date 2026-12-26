-- 用户管理：新增独立「默认职位」字段
-- 说明：默认职位仅记录用户在「修改用户」弹窗中选择的默认职位，
--       不再写入 sys_position_user（该表保留给「职位管理 → 配置人员」与组织树使用）
-- 幂等：可重复执行
SET NAMES utf8mb4;

SET @c = (SELECT COUNT(*) FROM information_schema.COLUMNS
          WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'sys_user'
            AND COLUMN_NAME = 'default_position_id');
SET @s = IF(@c = 0,
    'ALTER TABLE sys_user ADD COLUMN default_position_id bigint DEFAULT NULL COMMENT ''默认职位ID''',
    'SELECT 1');
PREPARE stmt FROM @s; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @i = (SELECT COUNT(*) FROM information_schema.STATISTICS
          WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'sys_user'
            AND INDEX_NAME = 'idx_user_default_position');
SET @s2 = IF(@i = 0,
    'ALTER TABLE sys_user ADD INDEX idx_user_default_position (default_position_id)',
    'SELECT 1');
PREPARE stmt2 FROM @s2; EXECUTE stmt2; DEALLOCATE PREPARE stmt2;
