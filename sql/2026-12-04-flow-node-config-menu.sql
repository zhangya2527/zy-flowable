-- =============================================================
-- 流程管理 > 流程节点配置 菜单
-- 说明：仅新增菜单入口，页面见 ruoyi-ui/src/views/flowable/nodeConfig/index.vue
-- 幂等：重复执行不会产生重复菜单/重复授权
-- 执行库：tony-flowable-boot4
-- =============================================================

SET NAMES utf8mb4;

-- 1. 菜单：流程管理(2020) 下新增「流程节点配置」
INSERT INTO sys_menu (
  menu_name, parent_id, order_num, path, component, query, route_name,
  is_frame, is_cache, menu_type, visible, status, perms, icon,
  create_by, create_time, remark
)
SELECT
  '流程节点配置', 2020, 5, 'nodeConfig', 'flowable/nodeConfig/index', '', '',
  1, 0, 'C', '0', '0', 'flowable:nodeConfig:list', 'tree-table',
  'admin', SYSDATE(), '流程节点配置：流程名称一级、流程节点二级，按流程图顺序展示'
FROM DUAL
WHERE NOT EXISTS (
  SELECT 1 FROM sys_menu WHERE parent_id = 2020 AND path = 'nodeConfig'
);

-- 2. 授权：超级管理员(1) 与 普通角色(2)
INSERT INTO sys_role_menu (role_id, menu_id)
SELECT 1, m.menu_id
FROM sys_menu m
WHERE m.parent_id = 2020 AND m.path = 'nodeConfig'
  AND NOT EXISTS (
    SELECT 1 FROM sys_role_menu rm WHERE rm.role_id = 1 AND rm.menu_id = m.menu_id
  );

INSERT INTO sys_role_menu (role_id, menu_id)
SELECT 2, m.menu_id
FROM sys_menu m
WHERE m.parent_id = 2020 AND m.path = 'nodeConfig'
  AND NOT EXISTS (
    SELECT 1 FROM sys_role_menu rm WHERE rm.role_id = 2 AND rm.menu_id = m.menu_id
  );

-- 3. 校验
SELECT m.menu_id, m.menu_name, m.parent_id, m.order_num, m.path, m.component, m.perms, m.icon
FROM sys_menu m
WHERE m.parent_id = 2020 AND m.path = 'nodeConfig';
