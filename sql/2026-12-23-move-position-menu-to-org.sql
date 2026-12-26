-- 将「职位管理」菜单(2075)从「系统管理」(1)移入「组织管理」(2055)下，作为其子菜单
UPDATE sys_menu
SET parent_id = 2055,
    order_num = 4,
    update_time = sysdate()
WHERE menu_id = 2075;
