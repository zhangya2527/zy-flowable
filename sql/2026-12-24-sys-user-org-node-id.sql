-- =============================================================
-- 用户管理：归属部门采用最新组织树，新增 org_node_id（幂等，可重复执行）
-- 执行库：tony-flowable-boot4
-- =============================================================

SET NAMES utf8mb4;

SET @colExists = (SELECT COUNT(*) FROM information_schema.COLUMNS
                  WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'sys_user' AND COLUMN_NAME = 'org_node_id');
SET @sql = IF(@colExists = 0,
    'ALTER TABLE sys_user ADD COLUMN org_node_id varchar(64) DEFAULT NULL COMMENT ''归属组织树节点ID（最新组织树）'' AFTER dept_id',
    'SELECT ''column org_node_id already exists'' AS msg');
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @idxExists = (SELECT COUNT(*) FROM information_schema.STATISTICS
                  WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'sys_user' AND INDEX_NAME = 'idx_user_org_node_id');
SET @sql = IF(@idxExists = 0,
    'CREATE INDEX idx_user_org_node_id ON sys_user(org_node_id)',
    'SELECT ''index idx_user_org_node_id already exists'' AS msg');
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- 历史用户回填：沿旧 sys_dept.ancestors 找名称匹配 org_company 的最近一级公司
UPDATE sys_user u
LEFT JOIN sys_dept d ON d.dept_id = u.dept_id
SET u.org_node_id = (
    SELECT CONCAT('c_', c.id)
    FROM sys_dept sd
    JOIN org_company c ON CONVERT(c.comp_name USING utf8mb4) COLLATE utf8mb4_general_ci = sd.dept_name
    WHERE d.dept_id IS NOT NULL AND (FIND_IN_SET(sd.dept_id, d.ancestors) > 0 OR sd.dept_id = d.dept_id)
    ORDER BY LENGTH(sd.ancestors) DESC, sd.dept_id DESC
    LIMIT 1
)
WHERE u.org_node_id IS NULL;

-- 校验
SHOW COLUMNS FROM sys_user LIKE 'org_node_id';
SELECT user_id, user_name, dept_id, org_node_id FROM sys_user WHERE del_flag = '0';
