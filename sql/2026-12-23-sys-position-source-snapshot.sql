-- 职位表补充源系统名称快照字段，保证全量复刻数据展示与源系统一致
ALTER TABLE sys_position
  ADD COLUMN parent_name_snapshot varchar(100) DEFAULT NULL COMMENT '上级职位名称快照（源系统）',
  ADD COLUMN employee_names_snapshot varchar(1000) DEFAULT NULL COMMENT '对应员工名称快照（源系统）';
