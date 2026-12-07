-- ----------------------------
-- 流程分类配置：增加「绑定流程定义」字段
-- 说明：分类叶子（末级分类）绑定到已部署的流程定义 KEY，流程节点配置页据此读取 BPMN 节点
-- 幂等：字段已存在时不重复添加
-- ----------------------------

SET @dbname = DATABASE();
SET @tablename = 'flow_category';
SET @columnname = 'proc_def_key';
SET @preparedStatement = (SELECT IF(
    (SELECT COUNT(*) FROM information_schema.COLUMNS
     WHERE TABLE_SCHEMA = @dbname
       AND TABLE_NAME = @tablename
       AND COLUMN_NAME = @columnname) > 0,
    'SELECT 1',
    CONCAT('ALTER TABLE ', @tablename,
           ' ADD COLUMN ', @columnname, ' varchar(64) DEFAULT NULL',
           ' COMMENT ''绑定的流程定义KEY，末级分类专用'' AFTER class_type')
));
PREPARE alterIfNotExists FROM @preparedStatement;
EXECUTE alterIfNotExists;
DEALLOCATE PREPARE alterIfNotExists;

-- 便于按流程定义反查绑定关系
SET @indexname = 'idx_flow_category_proc_def';
SET @preparedIndex = (SELECT IF(
    (SELECT COUNT(*) FROM information_schema.STATISTICS
     WHERE TABLE_SCHEMA = @dbname
       AND TABLE_NAME = @tablename
       AND INDEX_NAME = @indexname) > 0,
    'SELECT 1',
    CONCAT('ALTER TABLE ', @tablename, ' ADD INDEX ', @indexname, ' (proc_def_key)')
));
PREPARE addIndexIfNotExists FROM @preparedIndex;
EXECUTE addIndexIfNotExists;
DEALLOCATE PREPARE addIndexIfNotExists;
