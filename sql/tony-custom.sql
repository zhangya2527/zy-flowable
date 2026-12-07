SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

DROP TABLE IF EXISTS `sys_deploy_form`;

CREATE TABLE `sys_deploy_form` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT COMMENT '主键',
  `form_id` bigint(20) DEFAULT NULL COMMENT '表单主键',
  `deploy_id` varchar(50) DEFAULT NULL COMMENT '流程实例主键',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE=InnoDB AUTO_INCREMENT=9623 DEFAULT CHARSET=utf8mb4 COMMENT='流程实例关联表单';

INSERT INTO `sys_deploy_form` (`id`, `form_id`, `deploy_id`) VALUES
(9620, 3935, '1'),
(9621, 3935, '7501'),
(9622, 3935, '7553');

DROP TABLE IF EXISTS `sys_expression`;

CREATE TABLE `sys_expression` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT COMMENT '表单主键',
  `name` varchar(50) DEFAULT NULL COMMENT '表达式名称',
  `expression` varchar(255) DEFAULT NULL COMMENT '表达式内容',
  `data_type` varchar(255) DEFAULT NULL COMMENT '表达式类型',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_time` datetime DEFAULT NULL COMMENT '更新时间',
  `create_by` bigint(20) DEFAULT NULL COMMENT '创建人员',
  `update_by` bigint(20) DEFAULT NULL COMMENT '更新人员',
  `status` tinyint(2) DEFAULT '0' COMMENT '状态',
  `remark` varchar(255) DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE=InnoDB AUTO_INCREMENT=69 DEFAULT CHARSET=utf8mb4 COMMENT='流程表达式';

INSERT INTO `sys_expression` (`id`, `name`, `expression`, `data_type`, `create_time`, `update_time`, `create_by`, `update_by`, `status`, `remark`) VALUES
(67, '流程发起人', '${INITIATOR}', 'fixed', '2024-03-12 08:52:44', '2024-09-05 21:57:20', NULL, NULL, 0, NULL),
(68, '审批流程指定接收人', '${approval}', 'dynamic', '2024-03-12 09:18:28', '2024-09-05 22:00:02', NULL, NULL, 0, NULL);

DROP TABLE IF EXISTS `sys_form`;

CREATE TABLE `sys_form` (
  `form_id` bigint(20) NOT NULL AUTO_INCREMENT COMMENT '表单主键',
  `form_name` varchar(50) DEFAULT NULL COMMENT '表单名称',
  `form_content` longtext COMMENT '表单内容',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_time` datetime DEFAULT NULL COMMENT '更新时间',
  `create_by` bigint(20) DEFAULT NULL COMMENT '创建人员',
  `update_by` bigint(20) DEFAULT NULL COMMENT '更新人员',
  `remark` varchar(255) DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`form_id`) USING BTREE
) ENGINE=InnoDB AUTO_INCREMENT=3936 DEFAULT CHARSET=utf8mb4 COMMENT='流程表单';

INSERT INTO `sys_form` (`form_id`, `form_name`, `form_content`, `create_time`, `update_time`, `create_by`, `update_by`, `remark`) VALUES (3935, '请假', '{"widgetList":[{"type":"radio","icon":"radio-field","formItemFlag":true,"options":{"name":"type","label":"请假类型","labelAlign":"","defaultValue":"1","columnWidth":"200px","size":"","displayStyle":"inline","buttonStyle":true,"border":false,"labelWidth":null,"labelHidden":false,"disabled":false,"hidden":false,"optionItems":[{"value":"1","label":"事假"},{"value":"2","label":"病假"},{"value":"3","label":"婚假"},{"value":4,"label":"产假"},{"value":5,"label":"年假"}],"required":true,"requiredHint":"","validation":"","validationHint":"","customClass":[],"labelIconClass":null,"labelIconPosition":"rear","labelTooltip":null,"onCreated":"","onMounted":"","onChange":"","onValidate":""},"id":"radio82983"},{"key":44740,"type":"date-range","icon":"date-range-field","formItemFlag":true,"options":{"name":"time","label":"请假日期","labelAlign":"","type":"daterange","defaultValue":null,"startPlaceholder":"","endPlaceholder":"","columnWidth":"200px","size":"","autoFullWidth":false,"labelWidth":null,"labelHidden":false,"readonly":false,"disabled":false,"hidden":false,"clearable":true,"editable":false,"format":"yyyy-MM-dd","valueFormat":"yyyy-MM-dd","required":true,"requiredHint":"","validation":"","validationHint":"","customClass":[],"labelIconClass":null,"labelIconPosition":"rear","labelTooltip":null,"onCreated":"","onMounted":"","onChange":"var dateTime = this.getWidgetRef(''days'');\\ndateTime.setValue(window.calculateDateInterval(value)+1);\\ndateTime.setDisabled(true);","onFocus":"","onBlur":"","onValidate":""},"id":"daterange60173"},{"type":"input","icon":"text-field","formItemFlag":true,"options":{"name":"days","label":"请假天数","labelAlign":"","type":"text","defaultValue":"","placeholder":"","columnWidth":"200px","size":"","labelWidth":null,"labelHidden":false,"readonly":false,"disabled":true,"hidden":false,"clearable":false,"showPassword":false,"required":true,"requiredHint":"","validation":"number","validationHint":"","customClass":["module-input-width"],"labelIconClass":"","labelIconPosition":"rear","labelTooltip":"","minLength":null,"maxLength":null,"showWordLimit":false,"prefixIcon":"","suffixIcon":"","appendButton":false,"appendButtonDisabled":false,"buttonIcon":"el-icon-search","onCreated":"","onMounted":"","onInput":"","onChange":"","onFocus":"","onBlur":"","onValidate":"","onAppendButtonClick":"","appendText":"天"},"id":"input75922"},{"type":"textarea","icon":"textarea-field","formItemFlag":true,"options":{"name":"remark","label":"请假备注","labelAlign":"","rows":3,"defaultValue":"","placeholder":"","columnWidth":"200px","size":"","labelWidth":null,"labelHidden":false,"readonly":false,"disabled":false,"hidden":false,"required":true,"requiredHint":"","validation":"","validationHint":"","customClass":["module-width"],"labelIconClass":null,"labelIconPosition":"rear","labelTooltip":null,"minLength":null,"maxLength":null,"showWordLimit":false,"onCreated":"","onMounted":"","onInput":"","onChange":"","onFocus":"","onBlur":"","onValidate":""},"id":"textarea47449"}],"formConfig":{"modelName":"formData","refName":"vForm","rulesName":"rules","labelWidth":80,"labelPosition":"left","size":"","labelAlign":"label-left-align","cssCode":"/* 组件宽度*/\\n.module-width {\\n  width: 50%;\\n}\\n\\n.module-input-width {\\n  width: 30%;\\n}","customClass":[],"functions":" //计算时间间隔\\nfunction calculateDateInterval (dateRegion) {\\n  if(dateRegion){\\n    var day1 = dateRegion[0];\\n    var day2 = dateRegion[1]\\n    let startTime = new Date(day1); // 开始时间\\n    let endTime = new Date(day2); // 结束时间\\n    var dateInterval = endTime.getTime() - startTime.getTime()  //获取时间差毫秒\\n    // //计算出相差天数\\n    var days = Math.floor(dateInterval / (24 * 60 * 60 * 1000));\\n    return days;\\n  }\\n}","layoutType":"PC","onFormCreated":"","onFormMounted":"","onFormDataChange":"","jsonVersion":3,"onFormValidate":"","dataSources":[{"dataSourceId":"ds89296","uniqueName":"test","requestURL":"test","requestURLType":"String","description":"","headers":[],"params":[],"data":[],"requestMethod":"get","configHandlerCode":"  return config","dataHandlerCode":"  return result.data.data;","errorHandlerCode":"  $message.error(error.message);","dataSetEnabled":false,"dataSets":[]}],"colon":false,"inputAlign":"left"}}', '2024-03-12 08:51:15', '2024-09-05 20:44:28', NULL, NULL, NULL);

DROP TABLE IF EXISTS `sys_listener`;

CREATE TABLE `sys_listener` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT COMMENT '表单主键',
  `name` varchar(128) DEFAULT NULL COMMENT '名称',
  `type` char(2) DEFAULT NULL COMMENT '监听类型',
  `event_type` varchar(32) DEFAULT NULL COMMENT '事件类型',
  `value_type` varchar(32) DEFAULT NULL COMMENT '值类型',
  `value` varchar(255) DEFAULT NULL COMMENT '执行内容',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_time` datetime DEFAULT NULL COMMENT '更新时间',
  `create_by` bigint(20) DEFAULT NULL COMMENT '创建人员',
  `update_by` bigint(20) DEFAULT NULL COMMENT '更新人员',
  `status` tinyint(2) DEFAULT '0' COMMENT '状态',
  `remark` varchar(255) DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COMMENT='流程监听';

INSERT INTO `sys_listener` (`id`, `name`, `type`, `event_type`, `value_type`, `value`, `create_time`, `update_time`, `create_by`, `update_by`, `status`, `remark`) VALUES
(1, 'test', '2', 'start', 'classListener', 'com.test', '2024-09-05 21:25:11', '2024-09-05 21:41:18', NULL, NULL, 0, NULL),
(2, '任务监听', '1', 'create', 'classListener', 'com.test.testTaskListenter', '2024-09-05 21:42:41', NULL, NULL, NULL, 0, NULL);

SET FOREIGN_KEY_CHECKS = 1;



INSERT INTO `sys_menu` (`menu_id`, `menu_name`, `parent_id`, `order_num`, `path`, `component`, `query`, `route_name`, `is_frame`, `is_cache`, `menu_type`, `visible`, `status`, `perms`, `icon`, `create_by`, `create_time`, `update_by`, `update_time`, `remark`) VALUES
                                                                                                                                                                                                                                                                       (2020, '流程管理', 0, 6, 'flowable', NULL, NULL, NULL, 1, 0, 'M', '0', '0', '', 'cascader', 'tony', '2021-03-25 11:35:09', 'admin', '2022-12-29 17:39:22', ''),
                                                                                                                                                                                                                                                                       (2022, '流程定义', 2020, 2, 'definition', 'flowable/definition/index', NULL, NULL, 1, 0, 'C', '0', '0', '', 'job', 'tony', '2021-03-25 13:53:55', 'admin', '2022-12-29 17:40:39', ''),
                                                                                                                                                                                                                                                                       (2023, '任务管理', 0, 7, 'task', NULL, NULL, NULL, 1, 0, 'M', '0', '0', '', 'dict', 'tony', '2021-03-26 10:53:10', 'admin', '2021-03-29 09:37:40', ''),
                                                                                                                                                                                                                                                                       (2024, '待办任务', 2023, 2, 'todo', 'flowable/task/todo/index', NULL, NULL, 1, 1, 'C', '0', '0', '', 'cascader', 'admin', '2021-03-26 10:55:52', 'admin', '2021-03-30 09:26:36', ''),
                                                                                                                                                                                                                                                                       (2025, '已办任务', 2023, 3, 'finished', 'flowable/task/finished/index', NULL, NULL, 1, 1, 'C', '0', '0', '', 'time-range', 'admin', '2021-03-26 10:57:54', 'admin', '2021-03-30 09:26:50', ''),
                                                                                                                                                                                                                                                                       (2026, '已发任务', 2023, 1, 'process', 'flowable/task/myProcess/index', NULL, NULL, 1, 1, 'C', '0', '0', '', 'guide', 'admin', '2021-03-30 09:26:23', 'admin', '2022-12-12 09:58:07', ''),
                                                                                                                                                                                                                                                                       (2027, '表单配置', 2020, 2, 'form', 'flowable/task/form/index', NULL, NULL, 1, 1, 'C', '0', '0', 'flowable:form:list', 'form', 'admin', '2021-03-30 22:55:12', 'admin', '2023-08-19 15:54:57', ''),
                                                                                                                                                                                                                                                                       (2028, '新增', 2027, 1, '', NULL, NULL, NULL, 1, 0, 'F', '0', '0', 'flowable:form:add', '#', 'admin', '2021-07-07 14:23:37', 'admin', '2023-08-16 09:17:38', ''),
                                                                                                                                                                                                                                                                       (2029, '删除', 2027, 3, '', NULL, NULL, NULL, 1, 0, 'F', '0', '0', 'flowable:form:remove', '#', 'admin', '2021-07-07 14:24:10', '', NULL, ''),
                                                                                                                                                                                                                                                                       (2030, '编辑', 2027, 2, '', NULL, NULL, NULL, 1, 0, 'F', '0', '0', 'flowable:form:edit', '#', 'admin', '2021-07-07 14:24:31', '', NULL, ''),
                                                                                                                                                                                                                                                                       (2031, '新增', 2026, 1, '', NULL, NULL, NULL, 1, 0, 'F', '0', '0', 'system:deployment:add', '#', 'admin', '2021-07-07 14:25:22', '', NULL, ''),
                                                                                                                                                                                                                                                                       (2032, '编辑', 2026, 2, '', NULL, NULL, NULL, 1, 0, 'F', '0', '0', 'system:deployment:edit', '#', 'admin', '2021-07-07 14:25:47', '', NULL, ''),
                                                                                                                                                                                                                                                                       (2033, '删除', 2026, 3, '', NULL, NULL, NULL, 1, 0, 'F', '0', '0', 'system:deployment:remove', '#', 'admin', '2021-07-07 14:26:02', '', NULL, ''),
                                                                                                                                                                                                                                                                       (2034, '查询', 2027, 4, '', NULL, NULL, NULL, 1, 0, 'F', '0', '0', 'flowable:form:query', '#', 'admin', '2021-07-08 14:05:22', '', NULL, '');

INSERT INTO `sys_menu` (`menu_id`, `menu_name`, `parent_id`, `order_num`, `path`, `component`, `query`, `route_name`, `is_frame`, `is_cache`, `menu_type`, `visible`, `status`, `perms`, `icon`, `create_by`, `create_time`, `update_by`, `update_time`, `remark`) VALUES
                                                                                                                                                                                                                                                                       (2036, '流程表达式', 2020, 3, 'expression', 'flowable/expression/index', NULL, NULL, 1, 1, 'C', '0', '0', 'system:expression:list', 'list', 'admin', '2022-12-12 17:12:19', 'admin', '2022-12-12 17:13:44', '流程达式菜单'),
                                                                                                                                                                                                                                                                       (2037, '流程达式查询', 2036, 1, '#', '', NULL, NULL, 1, 0, 'F', '0', '0', 'system:expression:query', '#', 'admin', '2022-12-12 17:12:19', '', NULL, ''),
                                                                                                                                                                                                                                                                       (2038, '流程达式新增', 2036, 2, '#', '', NULL, NULL, 1, 0, 'F', '0', '0', 'system:expression:add', '#', 'admin', '2022-12-12 17:12:19', '', NULL, ''),
                                                                                                                                                                                                                                                                       (2039, '流程达式修改', 2036, 3, '#', '', NULL, NULL, 1, 0, 'F', '0', '0', 'system:expression:edit', '#', 'admin', '2022-12-12 17:12:19', '', NULL, ''),
                                                                                                                                                                                                                                                                       (2040, '流程达式删除', 2036, 4, '#', '', NULL, NULL, 1, 0, 'F', '0', '0', 'system:expression:remove', '#', 'admin', '2022-12-12 17:12:19', '', NULL, ''),
                                                                                                                                                                                                                                                                       (2041, '流程达式导出', 2036, 5, '#', '', NULL, NULL, 1, 0, 'F', '0', '0', 'system:expression:export', '#', 'admin', '2022-12-12 17:12:19', '', NULL, ''),
                                                                                                                                                                                                                                                                       (2042, '流程监听', 2020, 4, 'listener', 'flowable/listener/index', NULL, NULL, 1, 0, 'C', '0', '0', 'system:listener:list', 'monitor', 'admin', '2022-12-25 11:44:16', 'admin', '2022-12-29 08:59:21', '流程监听菜单'),
                                                                                                                                                                                                                                                                       (2043, '流程监听查询', 2042, 1, '#', '', NULL, NULL, 1, 0, 'F', '0', '0', 'system:listener:query', '#', 'admin', '2022-12-25 11:44:16', '', NULL, ''),
                                                                                                                                                                                                                                                                       (2044, '流程监听新增', 2042, 2, '#', '', NULL, NULL, 1, 0, 'F', '0', '0', 'system:listener:add', '#', 'admin', '2022-12-25 11:44:16', '', NULL, ''),
                                                                                                                                                                                                                                                                       (2045, '流程监听修改', 2042, 3, '#', '', NULL, NULL, 1, 0, 'F', '0', '0', 'system:listener:edit', '#', 'admin', '2022-12-25 11:44:16', '', NULL, ''),
                                                                                                                                                                                                                                                                       (2046, '流程监听删除', 2042, 4, '#', '', NULL, NULL, 1, 0, 'F', '0', '0', 'system:listener:remove', '#', 'admin', '2022-12-25 11:44:16', '', NULL, ''),
                                                                                                                                                                                                                                                                       (2047, '流程监听导出', 2042, 5, '#', '', NULL, NULL, 1, 0, 'F', '0', '0', 'system:listener:export', '#', 'admin', '2022-12-25 11:44:16', '', NULL, '');

INSERT INTO `sys_dict_type` (`dict_id`, `dict_name`, `dict_type`, `status`, `create_by`, `create_time`, `update_by`, `update_time`, `remark`) VALUES
                                                                                                                                                  (100, '表达式类型', 'exp_data_type', '0', 'admin', '2024-03-12 09:03:02', '', NULL, NULL),
                                                                                                                                                  (102, '监听类型', 'sys_listener_type', '0', 'admin', '2022-12-18 22:03:07', '', NULL, NULL),
                                                                                                                                                  (103, '监听值类型', 'sys_listener_value_type', '0', 'admin', '2022-12-18 22:03:39', '', NULL, NULL),
                                                                                                                                                  (104, '监听属性', 'sys_listener_event_type', '0', 'admin', '2022-12-18 22:04:29', '', NULL, NULL),
                                                                                                                                                  (105, '流程分类', 'sys_process_category', '0', 'admin', '2024-03-12 09:08:18', '', NULL, NULL);

INSERT INTO `sys_dict_data` (`dict_code`, `dict_sort`, `dict_label`, `dict_value`, `dict_type`, `css_class`, `list_class`, `is_default`, `status`, `create_by`, `create_time`, `update_by`, `update_time`, `remark`) VALUES
                                                                                                                                                                                                                         (100, 0, '系统指定', 'fixed', 'exp_data_type', NULL, 'default', 'N', '0', 'admin', '2024-03-12 09:04:46', '', NULL, NULL),
                                                                                                                                                                                                                         (101, 0, '动态选择', 'dynamic', 'exp_data_type', NULL, 'default', 'N', '0', 'admin', '2024-03-12 09:05:02', '', NULL, NULL),
                                                                                                                                                                                                                         (104, 0, '任务监听', '1', 'sys_listener_type', NULL, 'default', 'N', '0', 'admin', '2022-12-25 11:47:26', '', NULL, NULL),
                                                                                                                                                                                                                         (105, 2, '执行监听', '2', 'sys_listener_type', NULL, 'default', 'N', '0', 'admin', '2022-12-25 11:47:37', '', NULL, NULL),
                                                                                                                                                                                                                         (106, 0, 'JAVA类', 'classListener', 'sys_listener_value_type', NULL, 'default', 'N', '0', 'admin', '2022-12-25 11:48:55', 'admin', '2024-09-05 21:38:02', NULL),
                                                                                                                                                                                                                         (107, 0, '表达式', 'expressionListener', 'sys_listener_value_type', NULL, 'default', 'N', '0', 'admin', '2022-12-25 11:49:05', 'admin', '2024-09-05 21:38:10', NULL),
                                                                                                                                                                                                                         (108, 0, '代理表达式', 'delegateExpressionListener', 'sys_listener_value_type', NULL, 'default', 'N', '0', 'admin', '2022-12-25 11:49:16', 'admin', '2024-09-05 21:38:16', NULL),
                                                                                                                                                                                                                         (109, 0, '请假', 'leave', 'sys_process_category', NULL, 'default', 'N', '0', 'admin', '2024-03-12 09:08:42', '', NULL, NULL),
                                                                                                                                                                                                                         (110, 0, '报销', 'expense', 'sys_process_category', NULL, 'default', 'N', '0', 'admin', '2024-03-12 09:09:02', '', NULL, NULL);
