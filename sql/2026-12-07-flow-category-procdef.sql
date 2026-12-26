-- =============================================================
-- 流程分类与流程定义关联表
-- 说明：一个分类可关联多个已部署流程；保留 flow_category.proc_def_key 作为「主流程」兼容旧逻辑
-- 幂等：重复执行不会重复建表、不会重复迁移数据
-- 执行库：tony-flowable-boot4
-- =============================================================

SET NAMES utf8mb4;

-- 1. 关联表
CREATE TABLE IF NOT EXISTS flow_category_procdef (
  id           bigint      NOT NULL AUTO_INCREMENT COMMENT '主键',
  category_id  bigint      NOT NULL                COMMENT '分类ID',
  proc_def_key varchar(64) NOT NULL                COMMENT '流程定义KEY',
  sort_num     int         DEFAULT 1               COMMENT '排序号，越小越靠前',
  create_by    varchar(64) DEFAULT ''              COMMENT '创建者',
  create_time  datetime    DEFAULT NULL            COMMENT '创建时间',
  PRIMARY KEY (id),
  UNIQUE KEY uk_category_procdef (category_id, proc_def_key),
  KEY idx_category_id (category_id),
  KEY idx_proc_def_key (proc_def_key)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='流程分类与流程定义关联';

-- 2. 迁移历史单值绑定数据（flow_category.proc_def_key -> 关联表）
INSERT INTO flow_category_procdef (category_id, proc_def_key, sort_num, create_by, create_time)
SELECT c.category_id, c.proc_def_key, 1, 'migrate', SYSDATE()
FROM flow_category c
WHERE c.del_flag = '0'
  AND c.proc_def_key IS NOT NULL
  AND c.proc_def_key <> ''
  AND NOT EXISTS (
    SELECT 1 FROM flow_category_procdef p
    WHERE p.category_id = c.category_id
      AND p.proc_def_key = c.proc_def_key
  );

-- 3. 校验
SELECT c.category_id, c.category_name, p.proc_def_key, p.create_by
FROM flow_category c
LEFT JOIN flow_category_procdef p ON p.category_id = c.category_id
WHERE c.del_flag = '0'
ORDER BY c.category_id;
