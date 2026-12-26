-- =============================================================
-- 节点自定义配置：补齐「自定义界面名称 / 自定义代码名称」两个字段
-- 问题：页面表单有这两个输入框，但此前没有数据库列，保存后被丢弃
-- 幂等：重复执行不会报错（MySQL 8 不支持 ADD COLUMN IF NOT EXISTS，用 information_schema 判断）
-- 执行库：tony-flowable-boot4
-- =============================================================

SET NAMES utf8mb4;

SET @db_name = DATABASE();

SET @sql_add_page_name = IF(
  (SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = @db_name AND TABLE_NAME = 'flow_custom_node_config'
      AND COLUMN_NAME = 'custom_page_name') = 0,
  'ALTER TABLE flow_custom_node_config ADD COLUMN custom_page_name varchar(100) DEFAULT NULL COMMENT ''自定义界面名称'' AFTER custom_page',
  'SELECT 1'
);
PREPARE stmt FROM @sql_add_page_name;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @sql_add_code_name = IF(
  (SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = @db_name AND TABLE_NAME = 'flow_custom_node_config'
      AND COLUMN_NAME = 'custom_code_name') = 0,
  'ALTER TABLE flow_custom_node_config ADD COLUMN custom_code_name varchar(100) DEFAULT NULL COMMENT ''自定义代码名称'' AFTER custom_code',
  'SELECT 1'
);
PREPARE stmt FROM @sql_add_code_name;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;
