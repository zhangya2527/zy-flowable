-- =============================================================
-- 流程管理 > 流程分类配置 菜单与按钮权限
-- 页面：ruoyi-ui/src/views/flowable/category/index.vue
-- 幂等：重复执行不会产生重复菜单/重复授权
-- 执行库：tony-flowable-boot4
-- =============================================================

SET NAMES utf8mb4;

-- 1. 菜单：流程管理(2020) 下新增「流程分类配置」
INSERT INTO sys_menu (
  menu_name, parent_id, order_num, path, component, query, route_name,
  is_frame, is_cache, menu_type, visible, status, perms, icon,
  create_by, create_time, remark
)
SELECT
  '流程分类配置', 2020, 6, 'category', 'flowable/category/index', '', '',
  1, 0, 'C', '0', '0', 'flowable:category:list', 'tree',
  'admin', SYSDATE(), '流程分类配置：分类树 + 分类信息维护'
FROM DUAL
WHERE NOT EXISTS (
  SELECT 1 FROM sys_menu WHERE parent_id = 2020 AND path = 'category'
);

-- 2. 按钮权限（F 类型）
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, query, route_name,
                      is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time)
SELECT '分类查询', m.menu_id, 1, '', '', '', '', 1, 0, 'F', '0', '0', 'flowable:category:query', '#', 'admin', SYSDATE()
FROM sys_menu m
WHERE m.parent_id = 2020 AND m.path = 'category'
  AND NOT EXISTS (SELECT 1 FROM sys_menu f WHERE f.perms = 'flowable:category:query');

INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, query, route_name,
                      is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time)
SELECT '分类新增', m.menu_id, 2, '', '', '', '', 1, 0, 'F', '0', '0', 'flowable:category:add', '#', 'admin', SYSDATE()
FROM sys_menu m
WHERE m.parent_id = 2020 AND m.path = 'category'
  AND NOT EXISTS (SELECT 1 FROM sys_menu f WHERE f.perms = 'flowable:category:add');

INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, query, route_name,
                      is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time)
SELECT '分类修改', m.menu_id, 3, '', '', '', '', 1, 0, 'F', '0', '0', 'flowable:category:edit', '#', 'admin', SYSDATE()
FROM sys_menu m
WHERE m.parent_id = 2020 AND m.path = 'category'
  AND NOT EXISTS (SELECT 1 FROM sys_menu f WHERE f.perms = 'flowable:category:edit');

INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, query, route_name,
                      is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time)
SELECT '分类删除', m.menu_id, 4, '', '', '', '', 1, 0, 'F', '0', '0', 'flowable:category:remove', '#', 'admin', SYSDATE()
FROM sys_menu m
WHERE m.parent_id = 2020 AND m.path = 'category'
  AND NOT EXISTS (SELECT 1 FROM sys_menu f WHERE f.perms = 'flowable:category:remove');

-- 3. 授权：超级管理员(1) 与 普通角色(2)，含菜单与按钮权限
INSERT INTO sys_role_menu (role_id, menu_id)
SELECT 1, m.menu_id
FROM sys_menu m
WHERE (
    (m.parent_id = 2020 AND m.path = 'category')
    OR m.parent_id = (SELECT menu_id FROM (SELECT menu_id FROM sys_menu WHERE parent_id = 2020 AND path = 'category' LIMIT 1) t)
  )
  AND NOT EXISTS (SELECT 1 FROM sys_role_menu rm WHERE rm.role_id = 1 AND rm.menu_id = m.menu_id);

INSERT INTO sys_role_menu (role_id, menu_id)
SELECT 2, m.menu_id
FROM sys_menu m
WHERE (
    (m.parent_id = 2020 AND m.path = 'category')
    OR m.parent_id = (SELECT menu_id FROM (SELECT menu_id FROM sys_menu WHERE parent_id = 2020 AND path = 'category' LIMIT 1) t)
  )
  AND NOT EXISTS (SELECT 1 FROM sys_role_menu rm WHERE rm.role_id = 2 AND rm.menu_id = m.menu_id);

-- 4. 校验
SELECT menu_id, menu_name, parent_id, order_num, menu_type, path, component, perms, icon
FROM sys_menu
WHERE (parent_id = 2020 AND path = 'category')
   OR parent_id = (SELECT menu_id FROM (SELECT menu_id FROM sys_menu WHERE parent_id = 2020 AND path = 'category' LIMIT 1) t)
ORDER BY order_num;
