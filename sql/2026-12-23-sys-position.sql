-- =============================================================
-- 系统管理 > 职位管理（参考界面：职位名/上级职位/部门名称/公司名称/对应员工/是否为虚拟）
-- 说明：独立职位体系，不改动现有「岗位管理 sys_post」与「用户岗位 sys_user_post」
-- 幂等：可重复执行
-- 执行库：tony-flowable-boot4
-- =============================================================

SET NAMES utf8mb4;

-- 1. 职位表
CREATE TABLE IF NOT EXISTS sys_position (
  position_id   bigint       NOT NULL AUTO_INCREMENT COMMENT '职位ID',
  position_name varchar(100) NOT NULL                COMMENT '职位名',
  parent_id     bigint       DEFAULT '0'             COMMENT '上级职位ID',
  dept_id       bigint       DEFAULT NULL            COMMENT '所属部门ID',
  company_id    bigint       DEFAULT NULL            COMMENT '所属公司ID（组织树公司级节点）',
  is_virtual    char(1)      DEFAULT '0'             COMMENT '是否为虚拟（0否 1是）',
  order_num     int          DEFAULT '0'             COMMENT '显示顺序',
  status        char(1)      DEFAULT '0'             COMMENT '状态（0正常 1停用）',
  create_by     varchar(64)  DEFAULT ''              COMMENT '创建者',
  create_time   datetime     DEFAULT NULL            COMMENT '创建时间',
  update_by     varchar(64)  DEFAULT ''              COMMENT '更新者',
  update_time   datetime     DEFAULT NULL            COMMENT '更新时间',
  remark        varchar(500) DEFAULT NULL            COMMENT '备注',
  PRIMARY KEY (position_id),
  KEY idx_position_name (position_name),
  KEY idx_position_parent (parent_id),
  KEY idx_position_dept (dept_id),
  KEY idx_position_company (company_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='职位信息表';

-- 2. 职位与人员关联表
CREATE TABLE IF NOT EXISTS sys_position_user (
  position_id bigint NOT NULL COMMENT '职位ID',
  user_id     bigint NOT NULL COMMENT '用户ID',
  PRIMARY KEY (position_id, user_id),
  KEY idx_position_user_uid (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='职位与人员关联表';

-- 3. 菜单：系统管理(1) 下新增「职位管理」
INSERT INTO sys_menu (
  menu_name, parent_id, order_num, path, component, query, route_name,
  is_frame, is_cache, menu_type, visible, status, perms, icon,
  create_by, create_time, remark
)
SELECT
  '职位管理', 1, 11, 'position', 'system/position/index', '', '',
  1, 0, 'C', '0', '0', 'system:position:list', 'post',
  'admin', SYSDATE(), '职位管理：维护职位层级、所属部门/公司及对应人员'
FROM DUAL
WHERE NOT EXISTS (
  SELECT 1 FROM sys_menu WHERE parent_id = 1 AND path = 'position'
);

-- 4. 按钮权限
INSERT INTO sys_menu (
  menu_name, parent_id, order_num, path, component, query, route_name,
  is_frame, is_cache, menu_type, visible, status, perms, icon,
  create_by, create_time, remark
)
SELECT '职位查询', m.menu_id, 1, '', '', '', '', 1, 0, 'F', '0', '0',
       'system:position:query', '#', 'admin', SYSDATE(), ''
FROM sys_menu m WHERE m.parent_id = 1 AND m.path = 'position'
  AND NOT EXISTS (SELECT 1 FROM sys_menu WHERE perms = 'system:position:query');

INSERT INTO sys_menu (
  menu_name, parent_id, order_num, path, component, query, route_name,
  is_frame, is_cache, menu_type, visible, status, perms, icon,
  create_by, create_time, remark
)
SELECT '职位新增', m.menu_id, 2, '', '', '', '', 1, 0, 'F', '0', '0',
       'system:position:add', '#', 'admin', SYSDATE(), ''
FROM sys_menu m WHERE m.parent_id = 1 AND m.path = 'position'
  AND NOT EXISTS (SELECT 1 FROM sys_menu WHERE perms = 'system:position:add');

INSERT INTO sys_menu (
  menu_name, parent_id, order_num, path, component, query, route_name,
  is_frame, is_cache, menu_type, visible, status, perms, icon,
  create_by, create_time, remark
)
SELECT '职位修改', m.menu_id, 3, '', '', '', '', 1, 0, 'F', '0', '0',
       'system:position:edit', '#', 'admin', SYSDATE(), ''
FROM sys_menu m WHERE m.parent_id = 1 AND m.path = 'position'
  AND NOT EXISTS (SELECT 1 FROM sys_menu WHERE perms = 'system:position:edit');

INSERT INTO sys_menu (
  menu_name, parent_id, order_num, path, component, query, route_name,
  is_frame, is_cache, menu_type, visible, status, perms, icon,
  create_by, create_time, remark
)
SELECT '职位删除', m.menu_id, 4, '', '', '', '', 1, 0, 'F', '0', '0',
       'system:position:remove', '#', 'admin', SYSDATE(), ''
FROM sys_menu m WHERE m.parent_id = 1 AND m.path = 'position'
  AND NOT EXISTS (SELECT 1 FROM sys_menu WHERE perms = 'system:position:remove');

INSERT INTO sys_menu (
  menu_name, parent_id, order_num, path, component, query, route_name,
  is_frame, is_cache, menu_type, visible, status, perms, icon,
  create_by, create_time, remark
)
SELECT '配置人员', m.menu_id, 5, '', '', '', '', 1, 0, 'F', '0', '0',
       'system:position:user', '#', 'admin', SYSDATE(), ''
FROM sys_menu m WHERE m.parent_id = 1 AND m.path = 'position'
  AND NOT EXISTS (SELECT 1 FROM sys_menu WHERE perms = 'system:position:user');

-- 5. 授权：超级管理员(1) 与普通角色(2)
INSERT INTO sys_role_menu (role_id, menu_id)
SELECT 1, m.menu_id FROM sys_menu m
WHERE (
    m.parent_id = (SELECT menu_id FROM sys_menu WHERE parent_id = 1 AND path = 'position' LIMIT 1)
    OR m.perms LIKE 'system:position:%'
  )
  AND NOT EXISTS (SELECT 1 FROM sys_role_menu rm WHERE rm.role_id = 1 AND rm.menu_id = m.menu_id);

INSERT INTO sys_role_menu (role_id, menu_id)
SELECT 2, m.menu_id FROM sys_menu m
WHERE (
    m.parent_id = (SELECT menu_id FROM sys_menu WHERE parent_id = 1 AND path = 'position' LIMIT 1)
    OR m.perms LIKE 'system:position:%'
  )
  AND NOT EXISTS (SELECT 1 FROM sys_role_menu rm WHERE rm.role_id = 2 AND rm.menu_id = m.menu_id);

-- 6. 校验
SELECT menu_id, menu_name, parent_id, menu_type, perms, path, component
FROM sys_menu
WHERE parent_id = (SELECT menu_id FROM sys_menu WHERE parent_id = 1 AND path = 'position' LIMIT 1)
   OR perms LIKE 'system:position:%'
ORDER BY menu_id;
