-- =============================================================
-- 代办授权管理：授权表 + 菜单 + 按钮权限 + 角色授权
-- 功能：管理员配置「授权人 -> 代理人」在指定时间范围内对指定流程的代办授权，
--       授权生效后代理人可在待办列表看到并办理授权人的待办（保留原办理人痕迹）。
-- 页面：ruoyi-ui/src/views/flowable/todoAuth/index.vue
-- 幂等：重复执行不会产生重复表/菜单/权限
-- 执行库：tony-flowable-boot4
-- =============================================================

SET NAMES utf8mb4;

-- 1. 授权表
CREATE TABLE IF NOT EXISTS flow_todo_authorization (
  auth_id         BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键',
  authorizer_id   BIGINT       NOT NULL COMMENT '授权人用户ID',
  authorizer_name VARCHAR(64)  DEFAULT NULL COMMENT '授权人名称',
  proxy_id        BIGINT       NOT NULL COMMENT '代理人用户ID',
  proxy_name      VARCHAR(64)  DEFAULT NULL COMMENT '代理人名称',
  proc_def_keys   TEXT         NOT NULL COMMENT '授权流程KEY，多个用英文逗号分隔',
  proc_def_names  VARCHAR(1000) DEFAULT NULL COMMENT '授权流程名称（展示用，多个用逗号分隔）',
  start_time      DATETIME     NOT NULL COMMENT '生效开始时间',
  end_time        DATETIME     NOT NULL COMMENT '生效结束时间',
  remark          VARCHAR(500) DEFAULT NULL COMMENT '备注',
  enabled         CHAR(1)      NOT NULL DEFAULT '1' COMMENT '是否启用：0停用 1启用',
  del_flag        CHAR(1)      NOT NULL DEFAULT '0' COMMENT '删除标志：0存在 2删除',
  create_by       VARCHAR(64)  DEFAULT NULL,
  create_time     DATETIME     DEFAULT NULL,
  update_by       VARCHAR(64)  DEFAULT NULL,
  update_time     DATETIME     DEFAULT NULL,
  PRIMARY KEY (auth_id),
  KEY idx_proxy (proxy_id, del_flag),
  KEY idx_authorizer (authorizer_id, del_flag)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='代办授权表';

-- 2. 菜单：流程管理(2020) 下新增「代办授权管理」，放在运维管理之后
INSERT INTO sys_menu (
  menu_name, parent_id, order_num, path, component, query, route_name,
  is_frame, is_cache, menu_type, visible, status, perms, icon,
  create_by, create_time, remark
)
SELECT
  '代办授权管理', 2020, 8, 'todoAuth', 'flowable/todoAuth/index', '', '',
  1, 0, 'C', '0', '0', 'flowable:todoAuth:list', 'peoples',
  'admin', SYSDATE(), '代办授权管理：配置授权人->代理人的流程代办授权'
FROM DUAL
WHERE NOT EXISTS (
  SELECT 1 FROM sys_menu WHERE parent_id = 2020 AND path = 'todoAuth'
);

-- 3. 按钮权限（F 类型）
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, query, route_name,
                      is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time)
SELECT '代办授权查询', m.menu_id, 1, '', '', '', '', 1, 0, 'F', '0', '0', 'flowable:todoAuth:query', '#', 'admin', SYSDATE()
FROM sys_menu m
WHERE m.parent_id = 2020 AND m.path = 'todoAuth'
  AND NOT EXISTS (SELECT 1 FROM sys_menu f WHERE f.perms = 'flowable:todoAuth:query');

INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, query, route_name,
                      is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time)
SELECT '代办授权新增', m.menu_id, 2, '', '', '', '', 1, 0, 'F', '0', '0', 'flowable:todoAuth:add', '#', 'admin', SYSDATE()
FROM sys_menu m
WHERE m.parent_id = 2020 AND m.path = 'todoAuth'
  AND NOT EXISTS (SELECT 1 FROM sys_menu f WHERE f.perms = 'flowable:todoAuth:add');

INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, query, route_name,
                      is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time)
SELECT '代办授权修改', m.menu_id, 3, '', '', '', '', 1, 0, 'F', '0', '0', 'flowable:todoAuth:edit', '#', 'admin', SYSDATE()
FROM sys_menu m
WHERE m.parent_id = 2020 AND m.path = 'todoAuth'
  AND NOT EXISTS (SELECT 1 FROM sys_menu f WHERE f.perms = 'flowable:todoAuth:edit');

INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, query, route_name,
                      is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time)
SELECT '代办授权删除', m.menu_id, 4, '', '', '', '', 1, 0, 'F', '0', '0', 'flowable:todoAuth:remove', '#', 'admin', SYSDATE()
FROM sys_menu m
WHERE m.parent_id = 2020 AND m.path = 'todoAuth'
  AND NOT EXISTS (SELECT 1 FROM sys_menu f WHERE f.perms = 'flowable:todoAuth:remove');

-- 4. 授权：超级管理员(1) 与 普通角色(2)
INSERT INTO sys_role_menu (role_id, menu_id)
SELECT 1, m.menu_id
FROM sys_menu m
WHERE (
    (m.parent_id = 2020 AND m.path = 'todoAuth')
    OR m.parent_id = (SELECT menu_id FROM (SELECT menu_id FROM sys_menu WHERE parent_id = 2020 AND path = 'todoAuth' LIMIT 1) t)
  )
  AND NOT EXISTS (SELECT 1 FROM sys_role_menu rm WHERE rm.role_id = 1 AND rm.menu_id = m.menu_id);

INSERT INTO sys_role_menu (role_id, menu_id)
SELECT 2, m.menu_id
FROM sys_menu m
WHERE (
    (m.parent_id = 2020 AND m.path = 'todoAuth')
    OR m.parent_id = (SELECT menu_id FROM (SELECT menu_id FROM sys_menu WHERE parent_id = 2020 AND path = 'todoAuth' LIMIT 1) t)
  )
  AND NOT EXISTS (SELECT 1 FROM sys_role_menu rm WHERE rm.role_id = 2 AND rm.menu_id = m.menu_id);

-- 5. 校验
SELECT auth_id, authorizer_name, proxy_name, proc_def_keys, start_time, end_time, enabled FROM flow_todo_authorization;
SELECT menu_id, menu_name, parent_id, order_num, menu_type, path, component, perms
FROM sys_menu
WHERE (parent_id = 2020 AND path = 'todoAuth')
   OR parent_id = (SELECT menu_id FROM (SELECT menu_id FROM sys_menu WHERE parent_id = 2020 AND path = 'todoAuth' LIMIT 1) t)
ORDER BY order_num;
