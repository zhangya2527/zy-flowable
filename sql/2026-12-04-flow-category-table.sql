-- =============================================================
-- 流程分类表（流程管理 > 流程分类配置）
-- 执行库：tony-flowable-boot4
-- 说明：支持多级分类（parent_id + ancestors），逻辑删除（del_flag）
-- 幂等：重复执行不会重建表、不会重复插入示例数据
-- =============================================================

SET NAMES utf8mb4;

CREATE TABLE IF NOT EXISTS `flow_category` (
  `category_id`   bigint(20)   NOT NULL AUTO_INCREMENT COMMENT '分类ID',
  `parent_id`     bigint(20)   NOT NULL DEFAULT 0       COMMENT '上级分类ID，0 为一级分类',
  `category_name` varchar(50)  NOT NULL                 COMMENT '分类名称',
  `sort_num`      int(4)       NOT NULL DEFAULT 1       COMMENT '排序号，同级升序',
  `class_type`    varchar(20)  DEFAULT 'A1'             COMMENT '分类类型 bxs.model.classType',
  `visible`       tinyint(1)   NOT NULL DEFAULT 1       COMMENT '是否展示：1 是 0 否',
  `ancestors`     varchar(500) DEFAULT '0'              COMMENT '祖级列表，逗号分隔',
  `del_flag`      char(1)      NOT NULL DEFAULT '0'     COMMENT '删除标志：0 存在 2 删除',
  `create_by`     varchar(64)  DEFAULT ''               COMMENT '创建者',
  `create_time`   datetime     DEFAULT NULL             COMMENT '创建时间',
  `update_by`     varchar(64)  DEFAULT ''               COMMENT '更新者',
  `update_time`   datetime     DEFAULT NULL             COMMENT '更新时间',
  `remark`        varchar(500) DEFAULT NULL             COMMENT '备注',
  PRIMARY KEY (`category_id`),
  KEY `idx_parent_id` (`parent_id`),
  KEY `idx_del_flag` (`del_flag`)
) ENGINE=InnoDB AUTO_INCREMENT=100 DEFAULT CHARSET=utf8mb4 COMMENT='流程分类表';

-- 示例数据：与页面原型一致（人力资源 / 财务 / 行政）
INSERT INTO `flow_category`
  (`category_id`, `parent_id`, `category_name`, `sort_num`, `class_type`, `visible`, `ancestors`, `del_flag`, `create_by`, `create_time`)
SELECT t.id, t.pid, t.name, t.sort, t.ct, t.vis, t.anc, '0', 'admin', NOW()
FROM (
            SELECT 1  AS id, 0  AS pid, '人力资源管理' AS name, 1  AS sort, 'A1' AS ct, 1 AS vis, '0'     AS anc
  UNION ALL SELECT 2,  1,  '考核管理',     1,  'A1', 1, '0,1'
  UNION ALL SELECT 3,  1,  '培训管理',     2,  'A1', 1, '0,1'
  UNION ALL SELECT 4,  1,  '薪酬管理',     3,  'A1', 1, '0,1'
  UNION ALL SELECT 5,  1,  '员工管理',     4,  'A1', 1, '0,1'
  UNION ALL SELECT 6,  1,  '组织机构管理', 5,  'A1', 1, '0,1'
  UNION ALL SELECT 7,  6,  '部门设置',     1,  'A1', 1, '0,1,6'
  UNION ALL SELECT 8,  6,  '岗位设置',     2,  'A1', 1, '0,1,6'
  UNION ALL SELECT 9,  1,  '行政管理',     6,  'A1', 1, '0,1'
  UNION ALL SELECT 10, 1,  '信息资源管理', 7,  'A1', 1, '0,1'
  UNION ALL SELECT 11, 1,  '项目管理',     8,  'A1', 1, '0,1'
  UNION ALL SELECT 12, 1,  '资产管理',     9,  'A1', 1, '0,1'
  UNION ALL SELECT 13, 1,  '材料管理',     10, 'A1', 1, '0,1'
  UNION ALL SELECT 14, 1,  '供应商平台',   11, 'A1', 1, '0,1'
  UNION ALL SELECT 15, 1,  '合同管理',     12, 'A1', 1, '0,1'
  UNION ALL SELECT 16, 1,  '商业运营',     13, 'A1', 1, '0,1'
  UNION ALL SELECT 17, 1,  '明源流程',     14, 'A1', 1, '0,1'
  UNION ALL SELECT 18, 0,  '财务流程',     2,  'A1', 1, '0'
  UNION ALL SELECT 19, 18, '费用报销',     1,  'A1', 1, '0,18'
  UNION ALL SELECT 20, 18, '付款申请',     2,  'A1', 1, '0,18'
  UNION ALL SELECT 21, 18, '预算调整',     3,  'A1', 0, '0,18'
  UNION ALL SELECT 22, 0,  '行政流程',     3,  'A2', 1, '0'
  UNION ALL SELECT 23, 22, '用印申请',     1,  'A2', 1, '0,22'
  UNION ALL SELECT 24, 22, '用车申请',     2,  'A2', 1, '0,22'
) t
WHERE NOT EXISTS (SELECT 1 FROM `flow_category`);

-- 校验
SELECT COUNT(*) AS total FROM `flow_category`;
SELECT category_id, parent_id, category_name, sort_num, class_type, visible, ancestors
FROM `flow_category` ORDER BY parent_id, sort_num, category_id LIMIT 30;
