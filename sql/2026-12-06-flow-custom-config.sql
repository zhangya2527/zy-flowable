-- ----------------------------
-- 流程自定义配置：流程级 / 节点级 / 发布版本
-- 约束：配置仅用于自定义流程界面与后台代码，不依赖现有表单定义。
-- 数据库：tony-flowable-boot4
-- ----------------------------

SET NAMES utf8mb4;

-- ----------------------------
-- 1. 流程级自定义配置表
-- ----------------------------
CREATE TABLE IF NOT EXISTS flow_custom_config
(
    config_id        bigint NOT NULL AUTO_INCREMENT COMMENT '流程自定义配置ID',
    category_id      bigint NOT NULL COMMENT '末级流程分类ID',
    proc_def_key     varchar(64) NOT NULL COMMENT '流程定义KEY',
    model_category   varchar(32) NOT NULL DEFAULT 'A1' COMMENT '模型分类，用于生成代码目录',
    package_path     varchar(128) DEFAULT NULL COMMENT '生成代码包路径',
    chinese_name     varchar(100) NOT NULL COMMENT '流程中文名称',
    english_name     varchar(100) DEFAULT NULL COMMENT '流程英文名称，用于生成目录名',
    template_node    varchar(64) DEFAULT 'Start' COMMENT '模版节点KEY',
    custom_page      char(1) NOT NULL DEFAULT '0' COMMENT '是否启用自定义页面：0否 1是',
    custom_code      char(1) NOT NULL DEFAULT '0' COMMENT '是否启用自定义后台代码：0否 1是',
    custom_print     char(1) NOT NULL DEFAULT '0' COMMENT '是否启用自定义打印：0否 1是',
    draft_strategy   varchar(20) DEFAULT 'self' COMMENT '起草角色策略，基础配置',
    repeat_skip      char(1) DEFAULT '1' COMMENT '重复审批跳过规则，基础配置',
    flow_chart_file  varchar(255) DEFAULT NULL COMMENT '业务流程图附件，基础配置',
    content_json     text COMMENT '流程级自定义配置扩展JSON',
    schema_version   varchar(20) NOT NULL DEFAULT '1.0' COMMENT '配置包结构版本',
    status           varchar(16) NOT NULL DEFAULT 'draft' COMMENT '配置状态：draft草稿 published已发布',
    version          int NOT NULL DEFAULT 1 COMMENT '当前配置版本号',
    published_version int DEFAULT NULL COMMENT '当前已发布版本号',
    del_flag         char(1) NOT NULL DEFAULT '0' COMMENT '删除标志：0存在 2删除',
    create_by        varchar(64) DEFAULT '' COMMENT '创建者',
    create_time      datetime DEFAULT NULL COMMENT '创建时间',
    update_by        varchar(64) DEFAULT '' COMMENT '更新者',
    update_time      datetime DEFAULT NULL COMMENT '更新时间',
    remark           varchar(500) DEFAULT NULL COMMENT '备注',
    PRIMARY KEY (config_id),
    KEY idx_fcc_category_id (category_id),
    KEY idx_fcc_proc_def_key (proc_def_key),
    KEY idx_fcc_status (status),
    KEY idx_fcc_del_flag (del_flag)
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='流程自定义配置表';

-- ----------------------------
-- 2. 节点级自定义配置表
-- ----------------------------
CREATE TABLE IF NOT EXISTS flow_custom_node_config
(
    node_config_id    bigint NOT NULL AUTO_INCREMENT COMMENT '节点自定义配置ID',
    config_id         bigint NOT NULL COMMENT '流程自定义配置ID',
    proc_def_key      varchar(64) NOT NULL COMMENT '流程定义KEY',
    node_key          varchar(64) NOT NULL COMMENT 'BPMN节点KEY',
    node_name         varchar(100) DEFAULT NULL COMMENT '节点名称',
    alias             varchar(64) NOT NULL COMMENT '节点别名，页面与代码生成标识',
    table_name        varchar(64) DEFAULT NULL COMMENT '业务表名，生成后台代码时使用',
    node_category     varchar(20) DEFAULT NULL COMMENT '节点类别：start/approval/condition/end',
    custom_code       char(1) NOT NULL DEFAULT '0' COMMENT '是否生成后台代码：0否 1是',
    custom_code_name  varchar(100) DEFAULT NULL COMMENT '自定义代码名称',
    custom_page       char(1) NOT NULL DEFAULT '0' COMMENT '是否生成自定义页面：0否 1是',
    custom_page_name  varchar(100) DEFAULT NULL COMMENT '自定义界面名称',
    custom_print      char(1) NOT NULL DEFAULT '0' COMMENT '是否启用自定义打印：0否 1是',
    page_title        varchar(100) DEFAULT NULL COMMENT '自定义页面标题',
    description       varchar(500) DEFAULT NULL COMMENT '节点描述，用于页面与接口说明',
    params_json       text COMMENT '节点参数JSON，参与后台DTO生成',
    field_schema_json text COMMENT '自定义字段schema JSON，不引用现有表单定义',
    children_json     text COMMENT '子节点配置JSON',
    approval_rules_json text COMMENT '审批规则配置JSON',
    basic_json        text COMMENT '基础配置JSON，仅存储不参与代码生成',
    sort_num          int NOT NULL DEFAULT 1 COMMENT '节点排序',
    status            varchar(16) NOT NULL DEFAULT 'draft' COMMENT '配置状态：draft草稿 published已发布',
    version           int NOT NULL DEFAULT 1 COMMENT '当前配置版本号',
    del_flag          char(1) NOT NULL DEFAULT '0' COMMENT '删除标志：0存在 2删除',
    create_by         varchar(64) DEFAULT '' COMMENT '创建者',
    create_time       datetime DEFAULT NULL COMMENT '创建时间',
    update_by         varchar(64) DEFAULT '' COMMENT '更新者',
    update_time       datetime DEFAULT NULL COMMENT '更新时间',
    remark            varchar(500) DEFAULT NULL COMMENT '备注',
    PRIMARY KEY (node_config_id),
    KEY idx_fcnc_config_id (config_id),
    KEY idx_fcnc_proc_node (proc_def_key, node_key),
    KEY idx_fcnc_alias (alias),
    KEY idx_fcnc_status (status),
    KEY idx_fcnc_del_flag (del_flag)
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='节点自定义配置表';

-- ----------------------------
-- 3. 配置发布版本表
-- ----------------------------
CREATE TABLE IF NOT EXISTS flow_custom_release
(
    release_id       bigint NOT NULL AUTO_INCREMENT COMMENT '发布版本ID',
    config_id        bigint NOT NULL COMMENT '流程自定义配置ID',
    proc_def_key     varchar(64) NOT NULL COMMENT '流程定义KEY',
    version          int NOT NULL COMMENT '发布版本号',
    schema_version   varchar(20) NOT NULL DEFAULT '1.0' COMMENT '配置包结构版本',
    status           varchar(16) NOT NULL DEFAULT 'published' COMMENT '发布状态：published已发布 rollback已回滚',
    package_json     mediumtext COMMENT '完整配置包JSON',
    generated_files  text COMMENT '生成文件清单JSON',
    checksum         varchar(64) DEFAULT NULL COMMENT '配置包校验值',
    publish_by       varchar(64) DEFAULT '' COMMENT '发布者',
    publish_time     datetime DEFAULT NULL COMMENT '发布时间',
    del_flag         char(1) NOT NULL DEFAULT '0' COMMENT '删除标志：0存在 2删除',
    create_by        varchar(64) DEFAULT '' COMMENT '创建者',
    create_time      datetime DEFAULT NULL COMMENT '创建时间',
    update_by        varchar(64) DEFAULT '' COMMENT '更新者',
    update_time      datetime DEFAULT NULL COMMENT '更新时间',
    remark           varchar(500) DEFAULT NULL COMMENT '备注',
    PRIMARY KEY (release_id),
    UNIQUE KEY uk_fcr_config_version (config_id, version),
    KEY idx_fcr_proc_def_key (proc_def_key),
    KEY idx_fcr_status (status),
    KEY idx_fcr_del_flag (del_flag)
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='流程自定义配置发布版本表';
