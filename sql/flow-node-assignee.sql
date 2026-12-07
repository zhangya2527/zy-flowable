-- ------------------------------------------------------------
-- 流程节点审批人配置
-- 说明：可重复执行，按「流程定义KEY + 节点标识」唯一保存，流程升级版本后配置仍生效
-- ------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `sys_flow_node_assignee` (
  `id`             bigint(20)   NOT NULL AUTO_INCREMENT COMMENT '主键',
  `proc_def_key`   varchar(64)  NOT NULL                COMMENT '流程定义KEY',
  `proc_def_id`    varchar(64)  DEFAULT NULL            COMMENT '最近一次配置的流程定义ID',
  `node_key`       varchar(64)  NOT NULL                COMMENT '节点标识',
  `node_name`      varchar(100) DEFAULT NULL            COMMENT '节点名称',
  `assignee_type`  varchar(20)  NOT NULL                COMMENT '审批人类型（initiator发起人 user指定人员 role候选角色）',
  `assignee_value` varchar(500) DEFAULT NULL            COMMENT '审批人取值（用户ID或角色KEY，多个逗号分隔）',
  `create_by`      varchar(64)  DEFAULT NULL            COMMENT '创建者',
  `create_time`    datetime     DEFAULT NULL            COMMENT '创建时间',
  `update_by`      varchar(64)  DEFAULT NULL            COMMENT '更新者',
  `update_time`    datetime     DEFAULT NULL            COMMENT '更新时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_flow_node` (`proc_def_key`, `node_key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='流程节点审批人配置表';
