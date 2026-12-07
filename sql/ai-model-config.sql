-- ------------------------------------------------------------
-- 大模型接口密钥配置（独立模块）
-- 说明：可重复执行，已存在的数据不会重复插入
-- ------------------------------------------------------------

-- 1. 配置表
CREATE TABLE IF NOT EXISTS `sys_ai_model_config` (
  `config_id`    bigint(20)   NOT NULL AUTO_INCREMENT COMMENT '配置主键',
  `config_name`  varchar(100) NOT NULL                COMMENT '配置名称',
  `platform`     varchar(50)  NOT NULL DEFAULT 'deepseek' COMMENT '平台标识',
  `base_url`     varchar(255) NOT NULL                COMMENT '接口地址',
  `model`        varchar(100) NOT NULL                COMMENT '模型名称',
  `api_key`      varchar(1000) NOT NULL               COMMENT 'API密钥（AES-GCM 加密存储）',
  `timeout`      int(11)      NOT NULL DEFAULT 120    COMMENT '超时时间（秒）',
  `is_default`   char(1)      NOT NULL DEFAULT 'N'    COMMENT '是否默认（Y是 N否）',
  `status`       char(1)      NOT NULL DEFAULT '0'    COMMENT '状态（0正常 1停用）',
  `remark`       varchar(500) DEFAULT NULL            COMMENT '备注',
  `create_by`    varchar(64)  DEFAULT NULL            COMMENT '创建者',
  `create_time`  datetime     DEFAULT NULL            COMMENT '创建时间',
  `update_by`    varchar(64)  DEFAULT NULL            COMMENT '更新者',
  `update_time`  datetime     DEFAULT NULL            COMMENT '更新时间',
  PRIMARY KEY (`config_id`),
  KEY `idx_ai_model_platform` (`platform`),
  KEY `idx_ai_model_default` (`is_default`, `status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='大模型接口密钥配置表';

-- 2. 平台字典
INSERT INTO `sys_dict_type` (`dict_name`, `dict_type`, `status`, `create_by`, `create_time`, `remark`)
SELECT '大模型平台', 'sys_ai_platform', '0', 'admin', NOW(), '大模型接口密钥配置的平台类型'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM `sys_dict_type` WHERE `dict_type` = 'sys_ai_platform');

INSERT INTO `sys_dict_data` (`dict_sort`, `dict_label`, `dict_value`, `dict_type`, `css_class`, `list_class`, `is_default`, `status`, `create_by`, `create_time`, `remark`)
SELECT 1, 'DeepSeek', 'deepseek', 'sys_ai_platform', '', 'primary', 'Y', '0', 'admin', NOW(), '深度求索'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM `sys_dict_data` WHERE `dict_type` = 'sys_ai_platform' AND `dict_value` = 'deepseek');

INSERT INTO `sys_dict_data` (`dict_sort`, `dict_label`, `dict_value`, `dict_type`, `css_class`, `list_class`, `is_default`, `status`, `create_by`, `create_time`, `remark`)
SELECT 2, 'OpenAI', 'openai', 'sys_ai_platform', '', 'success', 'N', '0', 'admin', NOW(), 'OpenAI 官方'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM `sys_dict_data` WHERE `dict_type` = 'sys_ai_platform' AND `dict_value` = 'openai');

INSERT INTO `sys_dict_data` (`dict_sort`, `dict_label`, `dict_value`, `dict_type`, `css_class`, `list_class`, `is_default`, `status`, `create_by`, `create_time`, `remark`)
SELECT 3, '通义千问', 'qwen', 'sys_ai_platform', '', 'warning', 'N', '0', 'admin', NOW(), '阿里云百炼 DashScope 兼容模式'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM `sys_dict_data` WHERE `dict_type` = 'sys_ai_platform' AND `dict_value` = 'qwen');

INSERT INTO `sys_dict_data` (`dict_sort`, `dict_label`, `dict_value`, `dict_type`, `css_class`, `list_class`, `is_default`, `status`, `create_by`, `create_time`, `remark`)
SELECT 4, 'Kimi', 'moonshot', 'sys_ai_platform', '', 'info', 'N', '0', 'admin', NOW(), '月之暗面 Moonshot'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM `sys_dict_data` WHERE `dict_type` = 'sys_ai_platform' AND `dict_value` = 'moonshot');

INSERT INTO `sys_dict_data` (`dict_sort`, `dict_label`, `dict_value`, `dict_type`, `css_class`, `list_class`, `is_default`, `status`, `create_by`, `create_time`, `remark`)
SELECT 5, '智谱 GLM', 'zhipu', 'sys_ai_platform', '', 'danger', 'N', '0', 'admin', NOW(), '智谱 AI 开放平台'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM `sys_dict_data` WHERE `dict_type` = 'sys_ai_platform' AND `dict_value` = 'zhipu');

INSERT INTO `sys_dict_data` (`dict_sort`, `dict_label`, `dict_value`, `dict_type`, `css_class`, `list_class`, `is_default`, `status`, `create_by`, `create_time`, `remark`)
SELECT 9, '自定义（OpenAI 兼容）', 'custom', 'sys_ai_platform', '', '', 'N', '0', 'admin', NOW(), '任意兼容 OpenAI 协议的网关'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM `sys_dict_data` WHERE `dict_type` = 'sys_ai_platform' AND `dict_value` = 'custom');

-- 3. 菜单（系统管理 → 大模型配置）
INSERT INTO `sys_menu` (`menu_id`, `menu_name`, `parent_id`, `order_num`, `path`, `component`, `query`, `is_frame`, `is_cache`, `menu_type`, `visible`, `status`, `perms`, `icon`, `create_by`, `create_time`, `remark`)
SELECT 2050, '大模型配置', 1, 10, 'aiModel', 'system/aiModel/index', '', 1, 0, 'C', '0', '0', 'system:aiModel:list', 'lock', 'admin', NOW(), '大模型接口密钥配置菜单'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM `sys_menu` WHERE `menu_id` = 2050);

INSERT INTO `sys_menu` (`menu_id`, `menu_name`, `parent_id`, `order_num`, `path`, `component`, `query`, `is_frame`, `is_cache`, `menu_type`, `visible`, `status`, `perms`, `icon`, `create_by`, `create_time`, `remark`)
SELECT 2051, '大模型配置查询', 2050, 1, '', '', '', 1, 0, 'F', '0', '0', 'system:aiModel:query', '#', 'admin', NOW(), ''
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM `sys_menu` WHERE `menu_id` = 2051);

INSERT INTO `sys_menu` (`menu_id`, `menu_name`, `parent_id`, `order_num`, `path`, `component`, `query`, `is_frame`, `is_cache`, `menu_type`, `visible`, `status`, `perms`, `icon`, `create_by`, `create_time`, `remark`)
SELECT 2052, '大模型配置新增', 2050, 2, '', '', '', 1, 0, 'F', '0', '0', 'system:aiModel:add', '#', 'admin', NOW(), ''
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM `sys_menu` WHERE `menu_id` = 2052);

INSERT INTO `sys_menu` (`menu_id`, `menu_name`, `parent_id`, `order_num`, `path`, `component`, `query`, `is_frame`, `is_cache`, `menu_type`, `visible`, `status`, `perms`, `icon`, `create_by`, `create_time`, `remark`)
SELECT 2053, '大模型配置修改', 2050, 3, '', '', '', 1, 0, 'F', '0', '0', 'system:aiModel:edit', '#', 'admin', NOW(), ''
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM `sys_menu` WHERE `menu_id` = 2053);

INSERT INTO `sys_menu` (`menu_id`, `menu_name`, `parent_id`, `order_num`, `path`, `component`, `query`, `is_frame`, `is_cache`, `menu_type`, `visible`, `status`, `perms`, `icon`, `create_by`, `create_time`, `remark`)
SELECT 2054, '大模型配置删除', 2050, 4, '', '', '', 1, 0, 'F', '0', '0', 'system:aiModel:remove', '#', 'admin', NOW(), ''
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM `sys_menu` WHERE `menu_id` = 2054);

-- 4. 授权：普通角色可见（admin 拥有 *:*:* 无需单独授权）
INSERT INTO `sys_role_menu` (`role_id`, `menu_id`)
SELECT 2, m.menu_id FROM `sys_menu` m
WHERE m.menu_id IN (2050, 2051, 2052, 2053, 2054)
  AND NOT EXISTS (SELECT 1 FROM `sys_role_menu` rm WHERE rm.role_id = 2 AND rm.menu_id = m.menu_id);
