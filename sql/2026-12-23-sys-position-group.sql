-- =============================================================
-- 组织管理 > 岗位组管理（参考界面：岗位组名称/排序/等级/备注 + 配置岗位组）
-- 说明：岗位组通过关联 sys_position 实现「公司 -> 部门 -> 职位」配置
-- 幂等：可重复执行
-- 执行库：tony-flowable-boot4
-- =============================================================

SET NAMES utf8mb4;

-- 1. 岗位组主表
CREATE TABLE IF NOT EXISTS sys_position_group (
  group_id    bigint       NOT NULL AUTO_INCREMENT COMMENT '岗位组ID',
  group_name  varchar(100) NOT NULL                COMMENT '岗位组名称',
  order_num   int          DEFAULT '0'             COMMENT '排序',
  level       int          DEFAULT '1'             COMMENT '等级',
  remark      varchar(500) DEFAULT NULL            COMMENT '备注',
  create_by   varchar(64)  DEFAULT ''              COMMENT '创建者',
  create_time datetime     DEFAULT NULL            COMMENT '创建时间',
  update_by   varchar(64)  DEFAULT ''              COMMENT '更新者',
  update_time datetime     DEFAULT NULL            COMMENT '更新时间',
  PRIMARY KEY (group_id),
  UNIQUE KEY uk_position_group_name (group_name),
  KEY idx_position_group_order (order_num)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='岗位组信息表';

-- 2. 岗位组与职位关联表
CREATE TABLE IF NOT EXISTS sys_position_group_item (
  group_id    bigint   NOT NULL COMMENT '岗位组ID',
  position_id bigint   NOT NULL COMMENT '职位ID',
  PRIMARY KEY (group_id, position_id),
  KEY idx_position_group_item_pid (position_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='岗位组与职位关联表';

-- 3. 菜单：组织管理(2055) 下新增「岗位组管理」
INSERT INTO sys_menu (
  menu_name, parent_id, order_num, path, component, query, route_name,
  is_frame, is_cache, menu_type, visible, status, perms, icon,
  create_by, create_time, remark
)
SELECT
  '岗位组管理', m.menu_id, 1, 'positionGroup', 'system/positionGroup/index', '', '',
  1, 0, 'C', '0', '0', 'system:positionGroup:list', 'peoples',
  'admin', SYSDATE(), '岗位组管理：维护岗位组并配置组内职位'
FROM sys_menu m
WHERE m.parent_id = 0 AND m.menu_name = '组织管理'
  AND NOT EXISTS (SELECT 1 FROM sys_menu x WHERE x.parent_id = m.menu_id AND x.path = 'positionGroup');

-- 4. 按钮权限
INSERT INTO sys_menu (
  menu_name, parent_id, order_num, path, component, query, route_name,
  is_frame, is_cache, menu_type, visible, status, perms, icon,
  create_by, create_time, remark
)
SELECT '岗位组查询', m.menu_id, 1, '', '', '', '', 1, 0, 'F', '0', '0',
       'system:positionGroup:query', '#', 'admin', SYSDATE(), ''
FROM sys_menu m WHERE m.parent_id = (SELECT menu_id FROM sys_menu WHERE parent_id = 0 AND menu_name = '组织管理' LIMIT 1)
  AND m.path = 'positionGroup'
  AND NOT EXISTS (SELECT 1 FROM sys_menu WHERE perms = 'system:positionGroup:query');

INSERT INTO sys_menu (
  menu_name, parent_id, order_num, path, component, query, route_name,
  is_frame, is_cache, menu_type, visible, status, perms, icon,
  create_by, create_time, remark
)
SELECT '岗位组新增', m.menu_id, 2, '', '', '', '', 1, 0, 'F', '0', '0',
       'system:positionGroup:add', '#', 'admin', SYSDATE(), ''
FROM sys_menu m WHERE m.parent_id = (SELECT menu_id FROM sys_menu WHERE parent_id = 0 AND menu_name = '组织管理' LIMIT 1)
  AND m.path = 'positionGroup'
  AND NOT EXISTS (SELECT 1 FROM sys_menu WHERE perms = 'system:positionGroup:add');

INSERT INTO sys_menu (
  menu_name, parent_id, order_num, path, component, query, route_name,
  is_frame, is_cache, menu_type, visible, status, perms, icon,
  create_by, create_time, remark
)
SELECT '岗位组修改', m.menu_id, 3, '', '', '', '', 1, 0, 'F', '0', '0',
       'system:positionGroup:edit', '#', 'admin', SYSDATE(), ''
FROM sys_menu m WHERE m.parent_id = (SELECT menu_id FROM sys_menu WHERE parent_id = 0 AND menu_name = '组织管理' LIMIT 1)
  AND m.path = 'positionGroup'
  AND NOT EXISTS (SELECT 1 FROM sys_menu WHERE perms = 'system:positionGroup:edit');

INSERT INTO sys_menu (
  menu_name, parent_id, order_num, path, component, query, route_name,
  is_frame, is_cache, menu_type, visible, status, perms, icon,
  create_by, create_time, remark
)
SELECT '岗位组删除', m.menu_id, 4, '', '', '', '', 1, 0, 'F', '0', '0',
       'system:positionGroup:remove', '#', 'admin', SYSDATE(), ''
FROM sys_menu m WHERE m.parent_id = (SELECT menu_id FROM sys_menu WHERE parent_id = 0 AND menu_name = '组织管理' LIMIT 1)
  AND m.path = 'positionGroup'
  AND NOT EXISTS (SELECT 1 FROM sys_menu WHERE perms = 'system:positionGroup:remove');

INSERT INTO sys_menu (
  menu_name, parent_id, order_num, path, component, query, route_name,
  is_frame, is_cache, menu_type, visible, status, perms, icon,
  create_by, create_time, remark
)
SELECT '配置岗位组', m.menu_id, 5, '', '', '', '', 1, 0, 'F', '0', '0',
       'system:positionGroup:config', '#', 'admin', SYSDATE(), ''
FROM sys_menu m WHERE m.parent_id = (SELECT menu_id FROM sys_menu WHERE parent_id = 0 AND menu_name = '组织管理' LIMIT 1)
  AND m.path = 'positionGroup'
  AND NOT EXISTS (SELECT 1 FROM sys_menu WHERE perms = 'system:positionGroup:config');

-- 5. 授权：超级管理员(1) 与普通角色(2)
INSERT INTO sys_role_menu (role_id, menu_id)
SELECT 1, m.menu_id FROM sys_menu m
WHERE (m.perms LIKE 'system:positionGroup:%'
       OR (m.parent_id = (SELECT menu_id FROM sys_menu WHERE parent_id = 0 AND menu_name = '组织管理' LIMIT 1)
           AND m.path = 'positionGroup'))
  AND NOT EXISTS (SELECT 1 FROM sys_role_menu rm WHERE rm.role_id = 1 AND rm.menu_id = m.menu_id);

INSERT INTO sys_role_menu (role_id, menu_id)
SELECT 2, m.menu_id FROM sys_menu m
WHERE (m.perms LIKE 'system:positionGroup:%'
       OR (m.parent_id = (SELECT menu_id FROM sys_menu WHERE parent_id = 0 AND menu_name = '组织管理' LIMIT 1)
           AND m.path = 'positionGroup'))
  AND NOT EXISTS (SELECT 1 FROM sys_role_menu rm WHERE rm.role_id = 2 AND rm.menu_id = m.menu_id);

-- 6. 校验
SELECT menu_id, parent_id, menu_name, menu_type, perms, path, component
FROM sys_menu
WHERE perms LIKE 'system:positionGroup:%'
   OR (parent_id = (SELECT menu_id FROM sys_menu WHERE parent_id = 0 AND menu_name = '组织管理' LIMIT 1)
       AND path = 'positionGroup')
ORDER BY menu_id;
