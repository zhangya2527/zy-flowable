-- =============================================================
-- 流程管理 > 运维管理 菜单与按钮权限
-- 说明：展示全部已发起流程实例，支持运维换人（当前节点 + 尚未到达的未来节点）
-- 页面：ruoyi-ui/src/views/flowable/opsManage/index.vue
-- 幂等：重复执行不会产生重复菜单/重复授权
-- 执行库：tony-flowable-boot4
-- =============================================================

SET NAMES utf8mb4;

-- 1. 菜单：流程管理(2020) 下新增「运维管理」
INSERT INTO sys_menu (
  menu_name, parent_id, order_num, path, component, query, route_name,
  is_frame, is_cache, menu_type, visible, status, perms, icon,
  create_by, create_time, remark
)
SELECT
  '运维管理', 2020, 7, 'opsManage', 'flowable/opsManage/index', '', '',
  1, 0, 'C', '0', '0', 'flowable:opsManage:list', 'tools',
  'admin', SYSDATE(), '运维管理：全部流程实例与运维换人'
FROM DUAL
WHERE NOT EXISTS (
  SELECT 1 FROM sys_menu WHERE parent_id = 2020 AND path = 'opsManage'
);

-- 2. 按钮权限（F 类型）：运维换人
INSERT INTO sys_menu (
  menu_name, parent_id, order_num, path, component, query, route_name,
  is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time
)
SELECT '运维换人', m.menu_id, 1, '', '', '', '', 1, 0, 'F', '0', '0',
       'flowable:opsManage:changeAssignee', '#', 'admin', SYSDATE()
FROM sys_menu m
WHERE m.parent_id = 2020 AND m.path = 'opsManage'
  AND NOT EXISTS (
    SELECT 1 FROM sys_menu f WHERE f.perms = 'flowable:opsManage:changeAssignee'
  );

-- 3. 授权：超级管理员(1) 与 普通角色(2)，含菜单与按钮权限
INSERT INTO sys_role_menu (role_id, menu_id)
SELECT 1, m.menu_id
FROM sys_menu m
WHERE (
    (m.parent_id = 2020 AND m.path = 'opsManage')
    OR m.parent_id = (SELECT menu_id FROM (SELECT menu_id FROM sys_menu WHERE parent_id = 2020 AND path = 'opsManage' LIMIT 1) t)
  )
  AND NOT EXISTS (SELECT 1 FROM sys_role_menu rm WHERE rm.role_id = 1 AND rm.menu_id = m.menu_id);

INSERT INTO sys_role_menu (role_id, menu_id)
SELECT 2, m.menu_id
FROM sys_menu m
WHERE (
    (m.parent_id = 2020 AND m.path = 'opsManage')
    OR m.parent_id = (SELECT menu_id FROM (SELECT menu_id FROM sys_menu WHERE parent_id = 2020 AND path = 'opsManage' LIMIT 1) t)
  )
  AND NOT EXISTS (SELECT 1 FROM sys_role_menu rm WHERE rm.role_id = 2 AND rm.menu_id = m.menu_id);

-- 4. 校验
SELECT menu_id, menu_name, parent_id, order_num, menu_type, path, component, perms, icon
FROM sys_menu
WHERE (parent_id = 2020 AND path = 'opsManage')
   OR parent_id = (SELECT menu_id FROM (SELECT menu_id FROM sys_menu WHERE parent_id = 2020 AND path = 'opsManage' LIMIT 1) t)
ORDER BY order_num;
