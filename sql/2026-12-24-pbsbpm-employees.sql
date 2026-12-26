-- 同步源系统（pbsbpm）员工列表到 sys_user，作为「配置人员 → 人员列表分配」数据源
-- 幂等：重复执行不会重复插入；密码为随机 BCrypt 哈希，不对应任何已知明文（员工默认不可登录后台）
SET NAMES utf8mb4;
SET @c = (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'sys_user' AND COLUMN_NAME = 'en_name');
SET @s = IF(@c = 0, 'ALTER TABLE sys_user ADD COLUMN en_name varchar(64) DEFAULT NULL COMMENT ''英文名称''', 'SELECT 1');
PREPARE stmt FROM @s; EXECUTE stmt; DEALLOCATE PREPARE stmt;
SET @c = (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'sys_user' AND COLUMN_NAME = 'emp_no');
SET @s = IF(@c = 0, 'ALTER TABLE sys_user ADD COLUMN emp_no varchar(30) DEFAULT NULL COMMENT ''员工工号（源系统）''', 'SELECT 1');
PREPARE stmt FROM @s; EXECUTE stmt; DEALLOCATE PREPARE stmt;
SET @i = (SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'sys_user' AND INDEX_NAME = 'idx_user_emp_no');
SET @s = IF(@i = 0, 'ALTER TABLE sys_user ADD INDEX idx_user_emp_no (emp_no)', 'SELECT 1');
PREPARE stmt FROM @s; EXECUTE stmt; DEALLOCATE PREPARE stmt;

INSERT INTO sys_user (user_name, nick_name, en_name, emp_no, password, user_type, status, del_flag, create_by, create_time)
SELECT t.user_name, t.nick_name, t.en_name, t.emp_no, t.password, '00', '0', '0', 'pbsbpm-sync', NOW()
FROM (
  SELECT '000000' AS user_name, '谢馥羽' AS nick_name, '' AS en_name, '000000' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '000004' AS user_name, '郑瑾' AS nick_name, '' AS en_name, '000004' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '001005' AS user_name, '郭云峰' AS nick_name, '' AS en_name, '001005' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '002011' AS user_name, '赵涉' AS nick_name, '' AS en_name, '002011' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '002013' AS user_name, '吴伟华' AS nick_name, '' AS en_name, '002013' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '002015' AS user_name, '苗家军' AS nick_name, '' AS en_name, '002015' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '002017' AS user_name, '雷波' AS nick_name, '' AS en_name, '002017' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '002048' AS user_name, '薛道静' AS nick_name, '' AS en_name, '002048' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '006201' AS user_name, '郁燕玲' AS nick_name, '' AS en_name, '006201' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '006202' AS user_name, '张敏' AS nick_name, '' AS en_name, '006202' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '006205' AS user_name, '孙龙梅' AS nick_name, '' AS en_name, '006205' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '007019' AS user_name, '付志彬' AS nick_name, '' AS en_name, '007019' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '007029' AS user_name, '楚荣丽' AS nick_name, '' AS en_name, '007029' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '007033' AS user_name, '肖嫒' AS nick_name, '' AS en_name, '007033' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '007035' AS user_name, '钟春丽' AS nick_name, '' AS en_name, '007035' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '007037' AS user_name, '邹惠萍' AS nick_name, '' AS en_name, '007037' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '007040' AS user_name, '魏惠萍' AS nick_name, '' AS en_name, '007040' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '008001' AS user_name, '高书平' AS nick_name, '' AS en_name, '008001' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '008106' AS user_name, '魏璠' AS nick_name, '' AS en_name, '008106' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '008217' AS user_name, '王小琼' AS nick_name, '' AS en_name, '008217' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '008225' AS user_name, '吴雪花' AS nick_name, '' AS en_name, '008225' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '008230' AS user_name, '高山秀' AS nick_name, '' AS en_name, '008230' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '009206' AS user_name, '贺仕林' AS nick_name, '' AS en_name, '009206' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '009212' AS user_name, '李丽云' AS nick_name, '' AS en_name, '009212' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '009216' AS user_name, '曾晓露' AS nick_name, '' AS en_name, '009216' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '009222' AS user_name, '张雪松' AS nick_name, '' AS en_name, '009222' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '009224' AS user_name, '田敏敏' AS nick_name, '' AS en_name, '009224' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '009226' AS user_name, '张红琴' AS nick_name, '' AS en_name, '009226' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '009231' AS user_name, '王巧新' AS nick_name, '' AS en_name, '009231' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '009232' AS user_name, '徐秋芬' AS nick_name, '' AS en_name, '009232' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '009235' AS user_name, '黄俊颜' AS nick_name, '' AS en_name, '009235' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '009244' AS user_name, '徐苏青' AS nick_name, '' AS en_name, '009244' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '009245' AS user_name, '周瑶' AS nick_name, '' AS en_name, '009245' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '009248' AS user_name, '袁水姣' AS nick_name, '' AS en_name, '009248' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '009335' AS user_name, '胡秀仙' AS nick_name, '' AS en_name, '009335' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '009336' AS user_name, '熊绮' AS nick_name, '' AS en_name, '009336' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '009339' AS user_name, '罗刚' AS nick_name, '' AS en_name, '009339' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '009340' AS user_name, '苗胜男' AS nick_name, '' AS en_name, '009340' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '009501' AS user_name, '程孟全' AS nick_name, '' AS en_name, '009501' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '009602' AS user_name, '莫乃泽' AS nick_name, '' AS en_name, '009602' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '010027' AS user_name, '张春丽' AS nick_name, '' AS en_name, '010027' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '010037' AS user_name, '宣亚垒' AS nick_name, '' AS en_name, '010037' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '010040' AS user_name, '石梅伟' AS nick_name, '' AS en_name, '010040' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '010079' AS user_name, '唐晨' AS nick_name, '' AS en_name, '010079' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '010349' AS user_name, '王芳' AS nick_name, '' AS en_name, '010349' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '0126' AS user_name, '范耀银' AS nick_name, '' AS en_name, '0126' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '0127' AS user_name, '汤洋' AS nick_name, '' AS en_name, '0127' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '017232' AS user_name, '夏勇' AS nick_name, '' AS en_name, '017232' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '017235' AS user_name, '王冰冰' AS nick_name, '' AS en_name, '017235' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '10' AS user_name, '李10' AS nick_name, '' AS en_name, '10' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100000' AS user_name, '111' AS nick_name, '' AS en_name, '100000' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100000001' AS user_name, '200507' AS nick_name, '' AS en_name, '100000001' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '1000001' AS user_name, '123' AS nick_name, '' AS en_name, '1000001' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100001' AS user_name, '卜萍' AS nick_name, '' AS en_name, '100001' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '10000123' AS user_name, '张三_1' AS nick_name, '' AS en_name, '10000123' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '1000022' AS user_name, '测试' AS nick_name, '' AS en_name, '1000022' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '1000023' AS user_name, 'zhangya11' AS nick_name, '' AS en_name, '1000023' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100005' AS user_name, '曹国英' AS nick_name, '' AS en_name, '100005' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100008' AS user_name, '曹霞' AS nick_name, '' AS en_name, '100008' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100010' AS user_name, '陈爱和' AS nick_name, '' AS en_name, '100010' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100012' AS user_name, '程秀英' AS nick_name, '' AS en_name, '100012' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '1000121' AS user_name, '123456' AS nick_name, '' AS en_name, '1000121' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '1000123' AS user_name, '测试' AS nick_name, '' AS en_name, '1000123' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100013' AS user_name, '程振文' AS nick_name, '' AS en_name, '100013' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100017' AS user_name, '戴志华' AS nick_name, '' AS en_name, '100017' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100021' AS user_name, '董艳锋' AS nick_name, '' AS en_name, '100021' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100027' AS user_name, '方存永' AS nick_name, '' AS en_name, '100027' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100031' AS user_name, '杜希燕' AS nick_name, '' AS en_name, '100031' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100032' AS user_name, '龚荣海' AS nick_name, '' AS en_name, '100032' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100033' AS user_name, '古国坚' AS nick_name, '' AS en_name, '100033' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100035' AS user_name, '郭传法' AS nick_name, '' AS en_name, '100035' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100037' AS user_name, '郭雪莲' AS nick_name, '' AS en_name, '100037' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100040' AS user_name, '庞茂林' AS nick_name, '' AS en_name, '100040' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100042' AS user_name, '贺利群' AS nick_name, '' AS en_name, '100042' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100043' AS user_name, '贺仕林' AS nick_name, '' AS en_name, '100043' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100051' AS user_name, '黄金浓' AS nick_name, '' AS en_name, '100051' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100053' AS user_name, '黄凯兵' AS nick_name, '' AS en_name, '100053' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100054' AS user_name, '黄立涛' AS nick_name, '' AS en_name, '100054' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100057' AS user_name, '贾春明' AS nick_name, '' AS en_name, '100057' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100059' AS user_name, '贾学林' AS nick_name, '' AS en_name, '100059' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100060' AS user_name, '见福鹏' AS nick_name, '' AS en_name, '100060' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100061' AS user_name, '姜梅兰' AS nick_name, '' AS en_name, '100061' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100062' AS user_name, '蒋定贵' AS nick_name, '' AS en_name, '100062' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100064' AS user_name, '金鹰' AS nick_name, '' AS en_name, '100064' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100066' AS user_name, '柯尚景' AS nick_name, '' AS en_name, '100066' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100068' AS user_name, '民初12' AS nick_name, '' AS en_name, '100068' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100073' AS user_name, '李国军' AS nick_name, '' AS en_name, '100073' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100077' AS user_name, '李华' AS nick_name, '' AS en_name, '100077' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100078' AS user_name, '李健' AS nick_name, '' AS en_name, '100078' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100080' AS user_name, '封雪花' AS nick_name, '' AS en_name, '100080' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100081' AS user_name, '李利' AS nick_name, '' AS en_name, '100081' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100082' AS user_name, '李明高' AS nick_name, '' AS en_name, '100082' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100085' AS user_name, '李文武' AS nick_name, '' AS en_name, '100085' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100088' AS user_name, '李爱君' AS nick_name, '' AS en_name, '100088' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100089' AS user_name, '李彦' AS nick_name, '' AS en_name, '100089' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100091' AS user_name, '李勇民' AS nick_name, '' AS en_name, '100091' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100093' AS user_name, '李舟' AS nick_name, 'LI ZHOU' AS en_name, '100093' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100095' AS user_name, '彭先军' AS nick_name, '' AS en_name, '100095' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100099' AS user_name, '林静儒' AS nick_name, '' AS en_name, '100099' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100102' AS user_name, '林应创' AS nick_name, '' AS en_name, '100102' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
) t
WHERE NOT EXISTS (SELECT 1 FROM sys_user u WHERE u.user_name = t.user_name);
INSERT INTO sys_user (user_name, nick_name, en_name, emp_no, password, user_type, status, del_flag, create_by, create_time)
SELECT t.user_name, t.nick_name, t.en_name, t.emp_no, t.password, '00', '0', '0', 'pbsbpm-sync', NOW()
FROM (
  SELECT '100104' AS user_name, '林玉鹏' AS nick_name, '' AS en_name, '100104' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100108' AS user_name, '刘东霞' AS nick_name, '' AS en_name, '100108' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100109' AS user_name, '刘东璇' AS nick_name, '' AS en_name, '100109' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100110' AS user_name, '刘飞' AS nick_name, '' AS en_name, '100110' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100116' AS user_name, '刘妙达' AS nick_name, '' AS en_name, '100116' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100118' AS user_name, '刘念' AS nick_name, '' AS en_name, '100118' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100120' AS user_name, '刘秀林' AS nick_name, '' AS en_name, '100120' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100121' AS user_name, '刘秀青' AS nick_name, '' AS en_name, '100121' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100122' AS user_name, '刘学军' AS nick_name, '' AS en_name, '100122' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100123' AS user_name, '刘艳' AS nick_name, '' AS en_name, '100123' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100124' AS user_name, '刘拥军' AS nick_name, '' AS en_name, '100124' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100125' AS user_name, '刘源' AS nick_name, '' AS en_name, '100125' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100126' AS user_name, '刘志光' AS nick_name, '' AS en_name, '100126' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100128' AS user_name, '卢建' AS nick_name, '' AS en_name, '100128' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100130' AS user_name, '吕太杰' AS nick_name, '' AS en_name, '100130' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100131' AS user_name, '罗国兴' AS nick_name, '' AS en_name, '100131' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100133' AS user_name, '马惠婷' AS nick_name, '' AS en_name, '100133' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100139' AS user_name, '欧光艳' AS nick_name, '' AS en_name, '100139' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100142' AS user_name, '欧中云' AS nick_name, '' AS en_name, '100142' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100144' AS user_name, '庞小丽' AS nick_name, '' AS en_name, '100144' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100145' AS user_name, '彭凡' AS nick_name, '' AS en_name, '100145' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100146' AS user_name, '彭焕新' AS nick_name, '' AS en_name, '100146' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100148' AS user_name, '彭小强' AS nick_name, '' AS en_name, '100148' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100150' AS user_name, '祁会珍' AS nick_name, '' AS en_name, '100150' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100151' AS user_name, '阮红钢' AS nick_name, '' AS en_name, '100151' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100152' AS user_name, '佘锦锋' AS nick_name, '' AS en_name, '100152' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100155' AS user_name, '沈春华' AS nick_name, '' AS en_name, '100155' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100157' AS user_name, '沈沁' AS nick_name, '' AS en_name, '100157' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100162' AS user_name, '苏国廷' AS nick_name, '' AS en_name, '100162' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100163' AS user_name, '孙全庆' AS nick_name, '' AS en_name, '100163' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100164' AS user_name, '孙维远' AS nick_name, '' AS en_name, '100164' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100167' AS user_name, '覃冠池' AS nick_name, '' AS en_name, '100167' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100168' AS user_name, '谭卫琼' AS nick_name, '' AS en_name, '100168' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100174' AS user_name, '唐蓥' AS nick_name, '' AS en_name, '100174' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100177' AS user_name, '陶荣' AS nick_name, '' AS en_name, '100177' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100179' AS user_name, '万大伟' AS nick_name, '' AS en_name, '100179' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100180' AS user_name, '万庆博' AS nick_name, '' AS en_name, '100180' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100181' AS user_name, '万全' AS nick_name, '' AS en_name, '100181' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100183' AS user_name, '汪枫' AS nick_name, '' AS en_name, '100183' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100185' AS user_name, '王彪' AS nick_name, '' AS en_name, '100185' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100188' AS user_name, '王光庭' AS nick_name, '' AS en_name, '100188' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100189' AS user_name, '王惠民' AS nick_name, '' AS en_name, '100189' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100191' AS user_name, '王纪才' AS nick_name, '' AS en_name, '100191' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100192' AS user_name, '王杰平' AS nick_name, '' AS en_name, '100192' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100197' AS user_name, '王玮江' AS nick_name, '' AS en_name, '100197' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100198' AS user_name, '王晓辉' AS nick_name, '' AS en_name, '100198' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100204' AS user_name, '魏惠萍' AS nick_name, '' AS en_name, '100204' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100208' AS user_name, '吴建萍' AS nick_name, '' AS en_name, '100208' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100209' AS user_name, '吴水周' AS nick_name, '' AS en_name, '100209' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100210' AS user_name, '吴新苗' AS nick_name, '' AS en_name, '100210' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100212' AS user_name, '吴子逵' AS nick_name, '' AS en_name, '100212' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100214' AS user_name, '向广胜' AS nick_name, '' AS en_name, '100214' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100217' AS user_name, '谢红爽' AS nick_name, '' AS en_name, '100217' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100218' AS user_name, '谢娟' AS nick_name, '' AS en_name, '100218' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100219' AS user_name, '谢淑美' AS nick_name, '' AS en_name, '100219' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100220' AS user_name, '谢涛超' AS nick_name, '' AS en_name, '100220' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100221' AS user_name, '熊燕' AS nick_name, '' AS en_name, '100221' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100226' AS user_name, '薛道静' AS nick_name, '' AS en_name, '100226' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100228' AS user_name, '鄢华雯' AS nick_name, '' AS en_name, '100228' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100230' AS user_name, '钟金荣' AS nick_name, '' AS en_name, '100230' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100232' AS user_name, '杨春庭' AS nick_name, '' AS en_name, '100232' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100234' AS user_name, '杨虹' AS nick_name, '' AS en_name, '100234' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100235' AS user_name, '杨洁婷' AS nick_name, '' AS en_name, '100235' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100237' AS user_name, '杨为春' AS nick_name, '' AS en_name, '100237' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100241' AS user_name, '普高1' AS nick_name, '' AS en_name, '100241' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100244' AS user_name, '叶亮' AS nick_name, '' AS en_name, '100244' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100245' AS user_name, '叶少青' AS nick_name, '' AS en_name, '100245' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100247' AS user_name, '尹红文' AS nick_name, '' AS en_name, '100247' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100248' AS user_name, '于朋成' AS nick_name, '' AS en_name, '100248' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100251' AS user_name, '余有红' AS nick_name, '' AS en_name, '100251' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100253' AS user_name, '禹桥元' AS nick_name, '' AS en_name, '100253' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100254' AS user_name, '喻芳' AS nick_name, '' AS en_name, '100254' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100260' AS user_name, '曾静妮' AS nick_name, '' AS en_name, '100260' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100264' AS user_name, '张传午' AS nick_name, '' AS en_name, '100264' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100269' AS user_name, '张建峰' AS nick_name, '' AS en_name, '100269' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100270' AS user_name, '张健' AS nick_name, '' AS en_name, '100270' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100272' AS user_name, '张莉敏' AS nick_name, '' AS en_name, '100272' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100274' AS user_name, '张炜' AS nick_name, '' AS en_name, '100274' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100275' AS user_name, '张文伟' AS nick_name, '' AS en_name, '100275' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100278' AS user_name, '张徐先' AS nick_name, '' AS en_name, '100278' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100282' AS user_name, '张志' AS nick_name, '' AS en_name, '100282' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100283' AS user_name, '赵斌' AS nick_name, '' AS en_name, '100283' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100285' AS user_name, '赵涛' AS nick_name, '' AS en_name, '100285' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100288' AS user_name, '郑瑾' AS nick_name, '' AS en_name, '100288' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100289' AS user_name, '郑镜亮' AS nick_name, '' AS en_name, '100289' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100291' AS user_name, '郑韬' AS nick_name, '' AS en_name, '100291' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100292' AS user_name, '郑远南' AS nick_name, '' AS en_name, '100292' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100293' AS user_name, '钟锋' AS nick_name, '' AS en_name, '100293' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100294' AS user_name, '钟国芳' AS nick_name, '' AS en_name, '100294' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100296' AS user_name, '周国兴' AS nick_name, '' AS en_name, '100296' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '1002967' AS user_name, 'ce1002967' AS nick_name, '' AS en_name, '1002967' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100297' AS user_name, '周建勇' AS nick_name, '' AS en_name, '100297' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100299' AS user_name, '周腾' AS nick_name, '' AS en_name, '100299' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100300' AS user_name, '周艺超' AS nick_name, '' AS en_name, '100300' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100301' AS user_name, '朱东' AS nick_name, '' AS en_name, '100301' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100302' AS user_name, '朱立芳' AS nick_name, '' AS en_name, '100302' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100303' AS user_name, '朱敏' AS nick_name, '' AS en_name, '100303' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100305' AS user_name, '邹小英' AS nick_name, '' AS en_name, '100305' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100309' AS user_name, '汪阳' AS nick_name, '' AS en_name, '100309' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100311' AS user_name, '蒋佑鹏' AS nick_name, '' AS en_name, '100311' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
) t
WHERE NOT EXISTS (SELECT 1 FROM sys_user u WHERE u.user_name = t.user_name);
INSERT INTO sys_user (user_name, nick_name, en_name, emp_no, password, user_type, status, del_flag, create_by, create_time)
SELECT t.user_name, t.nick_name, t.en_name, t.emp_no, t.password, '00', '0', '0', 'pbsbpm-sync', NOW()
FROM (
  SELECT '100312' AS user_name, '邓定珍' AS nick_name, '' AS en_name, '100312' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100315' AS user_name, '刘娟' AS nick_name, '' AS en_name, '100315' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100317' AS user_name, '王红梅' AS nick_name, '' AS en_name, '100317' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100320' AS user_name, '朱璟' AS nick_name, '' AS en_name, '100320' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100321' AS user_name, '周其珍' AS nick_name, '' AS en_name, '100321' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100322' AS user_name, '杨好梅' AS nick_name, '' AS en_name, '100322' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100330' AS user_name, '宋保兴' AS nick_name, '' AS en_name, '100330' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100337' AS user_name, '李会英' AS nick_name, '' AS en_name, '100337' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100340' AS user_name, '李勇' AS nick_name, '' AS en_name, '100340' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100341' AS user_name, '岳太成' AS nick_name, '' AS en_name, '100341' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100352' AS user_name, '徐凯' AS nick_name, '' AS en_name, '100352' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100358' AS user_name, '杨艳' AS nick_name, '' AS en_name, '100358' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100361' AS user_name, '陈勇' AS nick_name, '' AS en_name, '100361' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100370' AS user_name, '张会云' AS nick_name, '' AS en_name, '100370' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100371' AS user_name, '程金陵' AS nick_name, '' AS en_name, '100371' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100372' AS user_name, '艾婧' AS nick_name, '' AS en_name, '100372' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100374' AS user_name, '冯淑梅' AS nick_name, '' AS en_name, '100374' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100388' AS user_name, '王军' AS nick_name, '' AS en_name, '100388' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100396' AS user_name, '殷一平' AS nick_name, '' AS en_name, '100396' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100398' AS user_name, '鲁邦海' AS nick_name, '' AS en_name, '100398' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100402' AS user_name, '张敏' AS nick_name, '' AS en_name, '100402' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100406' AS user_name, '张峰' AS nick_name, '' AS en_name, '100406' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100407' AS user_name, '韩丽' AS nick_name, '' AS en_name, '100407' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100409' AS user_name, '张莉霞' AS nick_name, '' AS en_name, '100409' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100413' AS user_name, '王莹' AS nick_name, '' AS en_name, '100413' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100431' AS user_name, '侯昱存' AS nick_name, '' AS en_name, '100431' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100432' AS user_name, '杜学兵' AS nick_name, '' AS en_name, '100432' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100433' AS user_name, '胡志林' AS nick_name, '' AS en_name, '100433' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100434' AS user_name, '刘建军' AS nick_name, '' AS en_name, '100434' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100435' AS user_name, '陆松娣' AS nick_name, '' AS en_name, '100435' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100437' AS user_name, '刘琦' AS nick_name, '' AS en_name, '100437' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100438' AS user_name, '覃群' AS nick_name, '' AS en_name, '100438' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100439' AS user_name, '王洁丽' AS nick_name, '' AS en_name, '100439' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100441' AS user_name, '唐凡' AS nick_name, '' AS en_name, '100441' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100443' AS user_name, '王路' AS nick_name, '' AS en_name, '100443' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100446' AS user_name, '陈泽尉' AS nick_name, '' AS en_name, '100446' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100449' AS user_name, '杨彦和' AS nick_name, '' AS en_name, '100449' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100463' AS user_name, '王在和' AS nick_name, '' AS en_name, '100463' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100464' AS user_name, '廖抗义' AS nick_name, '' AS en_name, '100464' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100472' AS user_name, '文霞' AS nick_name, '' AS en_name, '100472' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '10053' AS user_name, '张玉' AS nick_name, '' AS en_name, '10053' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100564' AS user_name, '江鹏' AS nick_name, '' AS en_name, '100564' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '100571' AS user_name, '李丹' AS nick_name, '' AS en_name, '100571' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101010' AS user_name, '测试人' AS nick_name, '' AS en_name, '101010' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '10123456' AS user_name, '1' AS nick_name, '' AS en_name, '10123456' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101255' AS user_name, '蔡玉林' AS nick_name, '' AS en_name, '101255' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101261' AS user_name, '胡其珍' AS nick_name, '' AS en_name, '101261' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101264' AS user_name, '黄贵龙' AS nick_name, '' AS en_name, '101264' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101270' AS user_name, '胡鼎立' AS nick_name, '' AS en_name, '101270' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101271' AS user_name, '庞信初' AS nick_name, '' AS en_name, '101271' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101272' AS user_name, '张川' AS nick_name, '' AS en_name, '101272' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101278' AS user_name, '王福全' AS nick_name, '' AS en_name, '101278' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101279' AS user_name, '常云辉' AS nick_name, '' AS en_name, '101279' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101287' AS user_name, '刘金发' AS nick_name, '' AS en_name, '101287' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101291' AS user_name, '向孙伟' AS nick_name, '' AS en_name, '101291' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101292' AS user_name, '郭彦成' AS nick_name, '' AS en_name, '101292' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101298' AS user_name, '吴洪' AS nick_name, '' AS en_name, '101298' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101303' AS user_name, '黄启平' AS nick_name, '' AS en_name, '101303' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101308' AS user_name, '郭现军' AS nick_name, '' AS en_name, '101308' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101310' AS user_name, '兰卫卫' AS nick_name, '' AS en_name, '101310' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101313' AS user_name, '测试姓名' AS nick_name, '' AS en_name, '101313' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101317' AS user_name, '焦显春' AS nick_name, '' AS en_name, '101317' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101320' AS user_name, '温中堂' AS nick_name, '' AS en_name, '101320' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101324' AS user_name, '高升' AS nick_name, '' AS en_name, '101324' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101329' AS user_name, '郭永军' AS nick_name, '' AS en_name, '101329' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101338' AS user_name, '黄海勤' AS nick_name, '' AS en_name, '101338' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101339' AS user_name, '吴学金' AS nick_name, '吴学金' AS en_name, '101339' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101363' AS user_name, '王鹤' AS nick_name, '' AS en_name, '101363' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101419' AS user_name, '曹赞' AS nick_name, '' AS en_name, '101419' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101420' AS user_name, '赵东涛' AS nick_name, '' AS en_name, '101420' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101424' AS user_name, '谢朝林' AS nick_name, '' AS en_name, '101424' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101431' AS user_name, '杨尔万' AS nick_name, '' AS en_name, '101431' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101449' AS user_name, '沈玉株' AS nick_name, '' AS en_name, '101449' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101454' AS user_name, '冯焕平' AS nick_name, '' AS en_name, '101454' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101464' AS user_name, '尼惹列色' AS nick_name, '' AS en_name, '101464' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101474' AS user_name, '李百忍' AS nick_name, '' AS en_name, '101474' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101479' AS user_name, '贺勇翔' AS nick_name, '' AS en_name, '101479' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101481' AS user_name, '古国荣' AS nick_name, '' AS en_name, '101481' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101483' AS user_name, '李元珍' AS nick_name, '' AS en_name, '101483' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101485' AS user_name, '郑淑蓉' AS nick_name, '' AS en_name, '101485' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101486' AS user_name, '米兰珍' AS nick_name, '' AS en_name, '101486' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101489' AS user_name, '谢兴兆' AS nick_name, '' AS en_name, '101489' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101490' AS user_name, '赵大江' AS nick_name, '' AS en_name, '101490' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101492' AS user_name, '黄佩芝' AS nick_name, '' AS en_name, '101492' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101494' AS user_name, '刘梅香' AS nick_name, '' AS en_name, '101494' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101495' AS user_name, '陈国宏' AS nick_name, '' AS en_name, '101495' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101496' AS user_name, '冯淑英' AS nick_name, '' AS en_name, '101496' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101498' AS user_name, '申爱真' AS nick_name, '' AS en_name, '101498' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101502' AS user_name, '刘新标' AS nick_name, '' AS en_name, '101502' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101503' AS user_name, '宋新敬' AS nick_name, '' AS en_name, '101503' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101504' AS user_name, '张启芬' AS nick_name, '' AS en_name, '101504' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101506' AS user_name, '杨远芳' AS nick_name, '' AS en_name, '101506' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101509' AS user_name, '曾运秀' AS nick_name, '' AS en_name, '101509' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101511' AS user_name, '陈炳玲' AS nick_name, '' AS en_name, '101511' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101512' AS user_name, '毛小花' AS nick_name, '' AS en_name, '101512' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101515' AS user_name, '胡均泽' AS nick_name, '' AS en_name, '101515' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101516' AS user_name, '黄顺立' AS nick_name, '' AS en_name, '101516' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101517' AS user_name, '蔡正友' AS nick_name, '' AS en_name, '101517' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101518' AS user_name, '吕庆坚' AS nick_name, '' AS en_name, '101518' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101523' AS user_name, '吴春梅' AS nick_name, '' AS en_name, '101523' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
) t
WHERE NOT EXISTS (SELECT 1 FROM sys_user u WHERE u.user_name = t.user_name);
INSERT INTO sys_user (user_name, nick_name, en_name, emp_no, password, user_type, status, del_flag, create_by, create_time)
SELECT t.user_name, t.nick_name, t.en_name, t.emp_no, t.password, '00', '0', '0', 'pbsbpm-sync', NOW()
FROM (
  SELECT '101524' AS user_name, '赵广琴' AS nick_name, '' AS en_name, '101524' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101525' AS user_name, '刘小英' AS nick_name, '' AS en_name, '101525' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101528' AS user_name, '罗梅利' AS nick_name, '' AS en_name, '101528' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101530' AS user_name, '陈正东' AS nick_name, '' AS en_name, '101530' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101531' AS user_name, '刘维松' AS nick_name, '' AS en_name, '101531' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101532' AS user_name, '夏菊花' AS nick_name, '' AS en_name, '101532' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101533' AS user_name, '万永国' AS nick_name, '' AS en_name, '101533' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101534' AS user_name, '刘球云' AS nick_name, '' AS en_name, '101534' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101537' AS user_name, '周小燕' AS nick_name, '' AS en_name, '101537' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101539' AS user_name, '罗冬玲' AS nick_name, '' AS en_name, '101539' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101540' AS user_name, '李晓英' AS nick_name, '' AS en_name, '101540' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101542' AS user_name, '李孟文' AS nick_name, '' AS en_name, '101542' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101543' AS user_name, '肖勤' AS nick_name, '' AS en_name, '101543' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101545' AS user_name, '刘汉成' AS nick_name, '' AS en_name, '101545' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101546' AS user_name, '郑兴云' AS nick_name, '' AS en_name, '101546' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101547' AS user_name, '廖意国' AS nick_name, '' AS en_name, '101547' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101548' AS user_name, '陈平仁' AS nick_name, '' AS en_name, '101548' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101552' AS user_name, '李祖芝' AS nick_name, '' AS en_name, '101552' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101553' AS user_name, '金清合' AS nick_name, '' AS en_name, '101553' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101556' AS user_name, '周美凤' AS nick_name, '' AS en_name, '101556' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101558' AS user_name, '周永凤' AS nick_name, '' AS en_name, '101558' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101559' AS user_name, '杨金娥' AS nick_name, '' AS en_name, '101559' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101563' AS user_name, '李碧华' AS nick_name, '' AS en_name, '101563' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101565' AS user_name, '罗芳志' AS nick_name, '' AS en_name, '101565' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101569' AS user_name, '张兰香' AS nick_name, '' AS en_name, '101569' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101572' AS user_name, '李田清' AS nick_name, '' AS en_name, '101572' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101573' AS user_name, '朱素云' AS nick_name, '' AS en_name, '101573' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101574' AS user_name, '周桂明' AS nick_name, '' AS en_name, '101574' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101575' AS user_name, '江玉香' AS nick_name, '' AS en_name, '101575' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101577' AS user_name, '刘美叶' AS nick_name, '' AS en_name, '101577' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101579' AS user_name, '肖桂春' AS nick_name, '' AS en_name, '101579' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101584' AS user_name, '王跃琼' AS nick_name, '' AS en_name, '101584' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101586' AS user_name, '邱正才' AS nick_name, '' AS en_name, '101586' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101587' AS user_name, '彭占林' AS nick_name, '' AS en_name, '101587' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101588' AS user_name, '夏克叶' AS nick_name, '' AS en_name, '101588' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101589' AS user_name, '张义明' AS nick_name, '' AS en_name, '101589' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101590' AS user_name, '唐中坤' AS nick_name, '' AS en_name, '101590' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101593' AS user_name, '谢传翠' AS nick_name, '' AS en_name, '101593' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101598' AS user_name, '夏菊英' AS nick_name, '' AS en_name, '101598' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101599' AS user_name, '江桂珍' AS nick_name, '' AS en_name, '101599' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101604' AS user_name, '吴继荣' AS nick_name, '' AS en_name, '101604' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101605' AS user_name, '谢先红' AS nick_name, '' AS en_name, '101605' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101607' AS user_name, '赵德素' AS nick_name, '' AS en_name, '101607' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101610' AS user_name, '陈早生' AS nick_name, '' AS en_name, '101610' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101612' AS user_name, '黄登英' AS nick_name, '' AS en_name, '101612' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101618' AS user_name, '朱永青' AS nick_name, '' AS en_name, '101618' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101619' AS user_name, '刘忠于' AS nick_name, '' AS en_name, '101619' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101620' AS user_name, '刘自平' AS nick_name, '' AS en_name, '101620' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101621' AS user_name, '董建国' AS nick_name, '' AS en_name, '101621' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101662' AS user_name, '周辉' AS nick_name, '' AS en_name, '101662' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101663' AS user_name, '谢增均' AS nick_name, '' AS en_name, '101663' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101664' AS user_name, '李伏光' AS nick_name, '' AS en_name, '101664' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101665' AS user_name, '陈创银' AS nick_name, '' AS en_name, '101665' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101667' AS user_name, '胡致牛' AS nick_name, '' AS en_name, '101667' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101668' AS user_name, '付德仁' AS nick_name, '' AS en_name, '101668' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101671' AS user_name, '李年松' AS nick_name, '' AS en_name, '101671' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101673' AS user_name, '申海英' AS nick_name, '' AS en_name, '101673' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101676' AS user_name, '刘喜伟' AS nick_name, '' AS en_name, '101676' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101681' AS user_name, '何定吾' AS nick_name, '' AS en_name, '101681' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101682' AS user_name, '罗寄长' AS nick_name, '' AS en_name, '101682' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101683' AS user_name, '杨建雄' AS nick_name, '' AS en_name, '101683' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101684' AS user_name, '冯天才' AS nick_name, '' AS en_name, '101684' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101685' AS user_name, '罗必受' AS nick_name, '' AS en_name, '101685' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101686' AS user_name, '周秩云' AS nick_name, '' AS en_name, '101686' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101687' AS user_name, '魏求堂' AS nick_name, '' AS en_name, '101687' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101692' AS user_name, '张俊' AS nick_name, '' AS en_name, '101692' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101694' AS user_name, '龚明点' AS nick_name, '' AS en_name, '101694' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101696' AS user_name, '钟友成' AS nick_name, '' AS en_name, '101696' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101699' AS user_name, '陈雅荣' AS nick_name, '' AS en_name, '101699' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101700' AS user_name, '崔新伦' AS nick_name, '' AS en_name, '101700' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101701' AS user_name, '刘振江' AS nick_name, '' AS en_name, '101701' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101702' AS user_name, '申友华' AS nick_name, '' AS en_name, '101702' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101703' AS user_name, '艾吉生' AS nick_name, '' AS en_name, '101703' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101705' AS user_name, '李宜干' AS nick_name, '' AS en_name, '101705' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101710' AS user_name, '范建广' AS nick_name, '' AS en_name, '101710' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101711' AS user_name, '徐国平' AS nick_name, '' AS en_name, '101711' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101714' AS user_name, '冉贞恒' AS nick_name, '' AS en_name, '101714' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101715' AS user_name, '张文才' AS nick_name, '' AS en_name, '101715' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101716' AS user_name, '杨建全' AS nick_name, '' AS en_name, '101716' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101717' AS user_name, '刘林美' AS nick_name, '' AS en_name, '101717' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101733' AS user_name, '林应培' AS nick_name, '' AS en_name, '101733' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101736' AS user_name, '赵琼' AS nick_name, '' AS en_name, '101736' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101737' AS user_name, '李小兰' AS nick_name, '' AS en_name, '101737' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101738' AS user_name, '李蓉' AS nick_name, '' AS en_name, '101738' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101740' AS user_name, '罗馨' AS nick_name, '' AS en_name, '101740' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101743' AS user_name, '陈辉' AS nick_name, '' AS en_name, '101743' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101746' AS user_name, '万晓霏' AS nick_name, '' AS en_name, '101746' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101747' AS user_name, '林华燕' AS nick_name, '' AS en_name, '101747' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101752' AS user_name, '张文' AS nick_name, '' AS en_name, '101752' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101754' AS user_name, '马宁' AS nick_name, '' AS en_name, '101754' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101762' AS user_name, '刘骏营' AS nick_name, '' AS en_name, '101762' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101766' AS user_name, '梅海年' AS nick_name, '' AS en_name, '101766' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101769' AS user_name, '邬非' AS nick_name, '' AS en_name, '101769' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101780' AS user_name, '代百栋' AS nick_name, '' AS en_name, '101780' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101787' AS user_name, '袁丁' AS nick_name, '' AS en_name, '101787' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101792' AS user_name, '徐勇' AS nick_name, '' AS en_name, '101792' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101794' AS user_name, '陈伟' AS nick_name, '' AS en_name, '101794' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101799' AS user_name, '张磊' AS nick_name, '' AS en_name, '101799' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101803' AS user_name, '杜超' AS nick_name, '' AS en_name, '101803' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101823' AS user_name, '孙玲玲' AS nick_name, '' AS en_name, '101823' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
) t
WHERE NOT EXISTS (SELECT 1 FROM sys_user u WHERE u.user_name = t.user_name);
INSERT INTO sys_user (user_name, nick_name, en_name, emp_no, password, user_type, status, del_flag, create_by, create_time)
SELECT t.user_name, t.nick_name, t.en_name, t.emp_no, t.password, '00', '0', '0', 'pbsbpm-sync', NOW()
FROM (
  SELECT '101826' AS user_name, '屈晖' AS nick_name, '' AS en_name, '101826' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101828' AS user_name, '梁小兰' AS nick_name, '' AS en_name, '101828' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101831' AS user_name, '李明丽' AS nick_name, '' AS en_name, '101831' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101832' AS user_name, '杨凤' AS nick_name, '' AS en_name, '101832' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101841' AS user_name, '廖云标' AS nick_name, '' AS en_name, '101841' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101845' AS user_name, '王松亮' AS nick_name, '' AS en_name, '101845' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101850' AS user_name, '邱正尧' AS nick_name, '' AS en_name, '101850' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101851' AS user_name, '罗国武' AS nick_name, '' AS en_name, '101851' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101853' AS user_name, '李建军' AS nick_name, '' AS en_name, '101853' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101856' AS user_name, '石良东' AS nick_name, '' AS en_name, '101856' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101863' AS user_name, '龚活利' AS nick_name, '' AS en_name, '101863' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101864' AS user_name, '黄丽兰' AS nick_name, '' AS en_name, '101864' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101865' AS user_name, '杨翔梁' AS nick_name, '' AS en_name, '101865' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101867' AS user_name, '莫光宁' AS nick_name, '' AS en_name, '101867' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101869' AS user_name, '王竹青' AS nick_name, '' AS en_name, '101869' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101872' AS user_name, '安中来' AS nick_name, '' AS en_name, '101872' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101877' AS user_name, '黄开文' AS nick_name, '' AS en_name, '101877' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101890' AS user_name, '贾跃明' AS nick_name, '' AS en_name, '101890' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101898' AS user_name, '张伦通' AS nick_name, '' AS en_name, '101898' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101905' AS user_name, '尹娜娜' AS nick_name, '' AS en_name, '101905' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101907' AS user_name, '刘维侠' AS nick_name, '' AS en_name, '101907' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101908' AS user_name, '刘大兰' AS nick_name, '' AS en_name, '101908' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101909' AS user_name, '王跃碧' AS nick_name, '' AS en_name, '101909' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101911' AS user_name, '郭巧' AS nick_name, '' AS en_name, '101911' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101912' AS user_name, '杨华琼' AS nick_name, '' AS en_name, '101912' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101913' AS user_name, '黄梅秋' AS nick_name, '' AS en_name, '101913' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101915' AS user_name, '谢秀青' AS nick_name, '' AS en_name, '101915' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101916' AS user_name, '王建侠' AS nick_name, '' AS en_name, '101916' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101917' AS user_name, '郭玉平' AS nick_name, '' AS en_name, '101917' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101919' AS user_name, '范正如' AS nick_name, '' AS en_name, '101919' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101921' AS user_name, '李秀萍' AS nick_name, '' AS en_name, '101921' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101922' AS user_name, '冯必娥' AS nick_name, '' AS en_name, '101922' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101923' AS user_name, '袁润兰' AS nick_name, '' AS en_name, '101923' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101924' AS user_name, '舒立银' AS nick_name, '' AS en_name, '101924' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101925' AS user_name, '梁金丽' AS nick_name, '' AS en_name, '101925' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101927' AS user_name, '杨刚' AS nick_name, '' AS en_name, '101927' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101928' AS user_name, '许小云' AS nick_name, '' AS en_name, '101928' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101930' AS user_name, '张中翠' AS nick_name, '' AS en_name, '101930' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101931' AS user_name, '侯守强' AS nick_name, '' AS en_name, '101931' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101932' AS user_name, '文声乙' AS nick_name, '' AS en_name, '101932' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101936' AS user_name, '杨天兴' AS nick_name, '' AS en_name, '101936' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101937' AS user_name, '黄存安' AS nick_name, '' AS en_name, '101937' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101939' AS user_name, '陈佰知' AS nick_name, '' AS en_name, '101939' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101940' AS user_name, '陈治军' AS nick_name, '' AS en_name, '101940' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101941' AS user_name, '王娥英' AS nick_name, '' AS en_name, '101941' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101944' AS user_name, '黄位新' AS nick_name, '' AS en_name, '101944' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101949' AS user_name, '袁朝碧' AS nick_name, '' AS en_name, '101949' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101950' AS user_name, '周凤英' AS nick_name, '' AS en_name, '101950' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101952' AS user_name, '田素芳' AS nick_name, '' AS en_name, '101952' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101954' AS user_name, '宋宝兰' AS nick_name, '' AS en_name, '101954' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101955' AS user_name, '刘小兰' AS nick_name, '' AS en_name, '101955' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101956' AS user_name, '邹庆春' AS nick_name, '' AS en_name, '101956' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101957' AS user_name, '易国辉' AS nick_name, '' AS en_name, '101957' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101962' AS user_name, '田正顺' AS nick_name, '' AS en_name, '101962' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101967' AS user_name, '张登臣' AS nick_name, '' AS en_name, '101967' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101973' AS user_name, '苏仁怀' AS nick_name, '' AS en_name, '101973' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101975' AS user_name, '李安' AS nick_name, '' AS en_name, '101975' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101976' AS user_name, '王振丽' AS nick_name, '' AS en_name, '101976' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101977' AS user_name, '刘云吉' AS nick_name, '' AS en_name, '101977' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101981' AS user_name, '孙广立' AS nick_name, '' AS en_name, '101981' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101982' AS user_name, '凡秀明' AS nick_name, '' AS en_name, '101982' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101984' AS user_name, '刘珍英' AS nick_name, '' AS en_name, '101984' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101986' AS user_name, '黄义惠' AS nick_name, '' AS en_name, '101986' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101988' AS user_name, '廖家斌' AS nick_name, '' AS en_name, '101988' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101991' AS user_name, '高小燕' AS nick_name, '' AS en_name, '101991' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '101993' AS user_name, '袁淑玲' AS nick_name, '' AS en_name, '101993' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102003' AS user_name, '贺海青' AS nick_name, '' AS en_name, '102003' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102018' AS user_name, '刘百付' AS nick_name, '' AS en_name, '102018' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102022' AS user_name, '杨莲生' AS nick_name, '' AS en_name, '102022' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102024' AS user_name, '程传礼' AS nick_name, '' AS en_name, '102024' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102025' AS user_name, '徐洪忠' AS nick_name, '' AS en_name, '102025' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102026' AS user_name, '王向军' AS nick_name, '' AS en_name, '102026' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102040' AS user_name, '仝玉春' AS nick_name, '' AS en_name, '102040' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102046' AS user_name, '赵玉娇' AS nick_name, '' AS en_name, '102046' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102048' AS user_name, '邓碧秀' AS nick_name, '' AS en_name, '102048' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102053' AS user_name, '朱小平' AS nick_name, '' AS en_name, '102053' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102073' AS user_name, '郭欣' AS nick_name, '' AS en_name, '102073' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102075' AS user_name, '肖玉平' AS nick_name, '' AS en_name, '102075' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102084' AS user_name, '李旋' AS nick_name, '' AS en_name, '102084' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102090' AS user_name, '黄爱平' AS nick_name, '' AS en_name, '102090' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102092' AS user_name, '孔飞雪' AS nick_name, '' AS en_name, '102092' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102097' AS user_name, '易斌' AS nick_name, '' AS en_name, '102097' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102098' AS user_name, '李东梅' AS nick_name, '' AS en_name, '102098' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102101' AS user_name, '王昭辉' AS nick_name, '' AS en_name, '102101' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102102' AS user_name, '张三' AS nick_name, '' AS en_name, '102102' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102106' AS user_name, '李秀妪' AS nick_name, '' AS en_name, '102106' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102109' AS user_name, '蒋基社' AS nick_name, '' AS en_name, '102109' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102110' AS user_name, '贺兴德' AS nick_name, '' AS en_name, '102110' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102111' AS user_name, '邓秋云' AS nick_name, '' AS en_name, '102111' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102119' AS user_name, '刘祖湖' AS nick_name, '' AS en_name, '102119' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102120' AS user_name, '章小妹' AS nick_name, '' AS en_name, '102120' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102121' AS user_name, '李友朋' AS nick_name, '' AS en_name, '102121' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102123' AS user_name, '冉庆玲' AS nick_name, '' AS en_name, '102123' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102124' AS user_name, '余绍瑞' AS nick_name, '' AS en_name, '102124' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102125' AS user_name, '杨中信' AS nick_name, '' AS en_name, '102125' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102129' AS user_name, '梁璟' AS nick_name, '' AS en_name, '102129' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102143' AS user_name, '尼惹有勒' AS nick_name, '' AS en_name, '102143' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102144' AS user_name, '叶勇' AS nick_name, '' AS en_name, '102144' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102145' AS user_name, '张祥' AS nick_name, '' AS en_name, '102145' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102146' AS user_name, '李新好' AS nick_name, '' AS en_name, '102146' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
) t
WHERE NOT EXISTS (SELECT 1 FROM sys_user u WHERE u.user_name = t.user_name);
INSERT INTO sys_user (user_name, nick_name, en_name, emp_no, password, user_type, status, del_flag, create_by, create_time)
SELECT t.user_name, t.nick_name, t.en_name, t.emp_no, t.password, '00', '0', '0', 'pbsbpm-sync', NOW()
FROM (
  SELECT '102150' AS user_name, '李国锋' AS nick_name, '' AS en_name, '102150' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102151' AS user_name, '陈荣' AS nick_name, '' AS en_name, '102151' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102153' AS user_name, '王亮刚' AS nick_name, '' AS en_name, '102153' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102157' AS user_name, '王荔颖' AS nick_name, '' AS en_name, '102157' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102159' AS user_name, '李明' AS nick_name, '' AS en_name, '102159' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102171' AS user_name, '唐忠祥' AS nick_name, '' AS en_name, '102171' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102172' AS user_name, '李秋丰' AS nick_name, '' AS en_name, '102172' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102179' AS user_name, '朱卫萍' AS nick_name, '' AS en_name, '102179' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102181' AS user_name, '汪霖' AS nick_name, '' AS en_name, '102181' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102183' AS user_name, '李燕红' AS nick_name, '' AS en_name, '102183' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102185' AS user_name, '邹飘' AS nick_name, '' AS en_name, '102185' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102188' AS user_name, '孟庆华' AS nick_name, '' AS en_name, '102188' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102192' AS user_name, '谢振涛' AS nick_name, '' AS en_name, '102192' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102193' AS user_name, '李珠婷' AS nick_name, '' AS en_name, '102193' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102197' AS user_name, '罗波' AS nick_name, '' AS en_name, '102197' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102200' AS user_name, '毛丽琴' AS nick_name, '' AS en_name, '102200' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102209' AS user_name, '艾印' AS nick_name, '' AS en_name, '102209' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102213' AS user_name, '曹松武' AS nick_name, '' AS en_name, '102213' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '10223' AS user_name, '11' AS nick_name, '' AS en_name, '10223' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102252' AS user_name, '杜时全' AS nick_name, '' AS en_name, '102252' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102256' AS user_name, '王国田' AS nick_name, '' AS en_name, '102256' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102257' AS user_name, '王型国' AS nick_name, '' AS en_name, '102257' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102258' AS user_name, '唐曼娇' AS nick_name, '' AS en_name, '102258' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102259' AS user_name, '曾玉贞' AS nick_name, '' AS en_name, '102259' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102262' AS user_name, '黄兰青' AS nick_name, '' AS en_name, '102262' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102266' AS user_name, '魏红军' AS nick_name, '' AS en_name, '102266' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102269' AS user_name, '张述文' AS nick_name, '' AS en_name, '102269' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102272' AS user_name, '鄢小荣' AS nick_name, '' AS en_name, '102272' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102273' AS user_name, '方传菊' AS nick_name, '' AS en_name, '102273' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102283' AS user_name, '李菊连' AS nick_name, '' AS en_name, '102283' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102286' AS user_name, '余乃霞' AS nick_name, '' AS en_name, '102286' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102289' AS user_name, '郑炳灵' AS nick_name, '' AS en_name, '102289' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102292' AS user_name, '刘雄生' AS nick_name, '' AS en_name, '102292' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102295' AS user_name, '尚亚雄' AS nick_name, '' AS en_name, '102295' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102296' AS user_name, '王继银' AS nick_name, '' AS en_name, '102296' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102297' AS user_name, '黄芸华' AS nick_name, '' AS en_name, '102297' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102303' AS user_name, '刘志华' AS nick_name, '' AS en_name, '102303' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102305' AS user_name, '李中仁' AS nick_name, '' AS en_name, '102305' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102308' AS user_name, '张永红' AS nick_name, '' AS en_name, '102308' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102314' AS user_name, '王修红' AS nick_name, '' AS en_name, '102314' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102316' AS user_name, '王行琼' AS nick_name, '' AS en_name, '102316' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102318' AS user_name, '王明俊' AS nick_name, '' AS en_name, '102318' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102319' AS user_name, '郭迪玉' AS nick_name, '' AS en_name, '102319' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102326' AS user_name, '徐苏青' AS nick_name, '' AS en_name, '102326' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102327' AS user_name, '王小哲' AS nick_name, '' AS en_name, '102327' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102329' AS user_name, '陈飞2' AS nick_name, '' AS en_name, '102329' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102331' AS user_name, '王光丽' AS nick_name, '' AS en_name, '102331' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102338' AS user_name, '陈茂国' AS nick_name, '' AS en_name, '102338' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102341' AS user_name, '杨雪' AS nick_name, '' AS en_name, '102341' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102342' AS user_name, '林学辛' AS nick_name, '' AS en_name, '102342' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102345' AS user_name, '1' AS nick_name, '' AS en_name, '102345' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '1023451' AS user_name, '111111' AS nick_name, '' AS en_name, '1023451' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '1023456' AS user_name, '112345' AS nick_name, '' AS en_name, '1023456' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102350' AS user_name, '邓科瑞' AS nick_name, '' AS en_name, '102350' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102352' AS user_name, '程保明' AS nick_name, '' AS en_name, '102352' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102354' AS user_name, '朱建华' AS nick_name, '' AS en_name, '102354' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102356' AS user_name, '3245' AS nick_name, '' AS en_name, '102356' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102357' AS user_name, '梁耀胜' AS nick_name, '' AS en_name, '102357' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102358' AS user_name, '叶春茂' AS nick_name, '' AS en_name, '102358' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102359' AS user_name, '张心春' AS nick_name, '' AS en_name, '102359' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102360' AS user_name, '杨小春' AS nick_name, '' AS en_name, '102360' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102375' AS user_name, '谢宇' AS nick_name, '' AS en_name, '102375' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102382' AS user_name, '冯勋坡' AS nick_name, '' AS en_name, '102382' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102387' AS user_name, '曹胜环' AS nick_name, '' AS en_name, '102387' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102396' AS user_name, '杜益飞' AS nick_name, '' AS en_name, '102396' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102419' AS user_name, '段伟新' AS nick_name, '' AS en_name, '102419' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102420' AS user_name, '孙方' AS nick_name, '' AS en_name, '102420' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102421' AS user_name, '高香萍' AS nick_name, '' AS en_name, '102421' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102424' AS user_name, '何晋宣' AS nick_name, '' AS en_name, '102424' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102433' AS user_name, '袁琴' AS nick_name, '' AS en_name, '102433' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102434' AS user_name, '林巧珠' AS nick_name, '' AS en_name, '102434' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102435' AS user_name, '卢贤兰' AS nick_name, '' AS en_name, '102435' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102436' AS user_name, '汪永平' AS nick_name, '' AS en_name, '102436' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102439' AS user_name, '黄万洪' AS nick_name, '' AS en_name, '102439' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102440' AS user_name, '武长波' AS nick_name, '' AS en_name, '102440' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102444' AS user_name, '龚春梅' AS nick_name, '' AS en_name, '102444' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102445' AS user_name, '王雪梅' AS nick_name, '' AS en_name, '102445' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102447' AS user_name, '李小琴' AS nick_name, '' AS en_name, '102447' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102454' AS user_name, '徐元敏' AS nick_name, '' AS en_name, '102454' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102455' AS user_name, '桂丽' AS nick_name, '' AS en_name, '102455' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102456' AS user_name, '颜邦蜜' AS nick_name, '' AS en_name, '102456' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102457' AS user_name, '冉林' AS nick_name, '' AS en_name, '102457' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102469' AS user_name, '胡常平' AS nick_name, '' AS en_name, '102469' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102474' AS user_name, '颜邦琴' AS nick_name, '' AS en_name, '102474' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102482' AS user_name, '邝远琴' AS nick_name, '' AS en_name, '102482' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102484' AS user_name, '何桂玉' AS nick_name, '' AS en_name, '102484' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102486' AS user_name, '董世田' AS nick_name, '' AS en_name, '102486' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102488' AS user_name, '陈贵英' AS nick_name, '' AS en_name, '102488' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102489' AS user_name, '陈际兰' AS nick_name, '' AS en_name, '102489' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102492' AS user_name, '周载联' AS nick_name, '' AS en_name, '102492' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102494' AS user_name, '邢英' AS nick_name, '' AS en_name, '102494' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102495' AS user_name, '余小凤' AS nick_name, '' AS en_name, '102495' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102497' AS user_name, '王自远' AS nick_name, '' AS en_name, '102497' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102530' AS user_name, '罗培信' AS nick_name, '' AS en_name, '102530' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102531' AS user_name, '何海威' AS nick_name, '' AS en_name, '102531' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102532' AS user_name, '张果' AS nick_name, '' AS en_name, '102532' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102533' AS user_name, '刘长姑' AS nick_name, '' AS en_name, '102533' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102538' AS user_name, '牟显坪' AS nick_name, '' AS en_name, '102538' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102542' AS user_name, '陈修莲' AS nick_name, '' AS en_name, '102542' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102545' AS user_name, '袁朝育' AS nick_name, '' AS en_name, '102545' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
) t
WHERE NOT EXISTS (SELECT 1 FROM sys_user u WHERE u.user_name = t.user_name);
INSERT INTO sys_user (user_name, nick_name, en_name, emp_no, password, user_type, status, del_flag, create_by, create_time)
SELECT t.user_name, t.nick_name, t.en_name, t.emp_no, t.password, '00', '0', '0', 'pbsbpm-sync', NOW()
FROM (
  SELECT '102546' AS user_name, '潘德琼' AS nick_name, '' AS en_name, '102546' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102548' AS user_name, '张安英' AS nick_name, '' AS en_name, '102548' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102557' AS user_name, '樊春梅' AS nick_name, '' AS en_name, '102557' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102558' AS user_name, '陈振鑫' AS nick_name, '' AS en_name, '102558' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102564' AS user_name, '何永春' AS nick_name, '' AS en_name, '102564' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102565' AS user_name, '马春霞' AS nick_name, '' AS en_name, '102565' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102575' AS user_name, '所各尔尼' AS nick_name, '' AS en_name, '102575' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102577' AS user_name, '黄焕成' AS nick_name, '' AS en_name, '102577' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102579' AS user_name, '蔡德才' AS nick_name, '' AS en_name, '102579' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102581' AS user_name, '魏明秀' AS nick_name, '' AS en_name, '102581' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102585' AS user_name, '欧光明' AS nick_name, '' AS en_name, '102585' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102590' AS user_name, '农敏' AS nick_name, '' AS en_name, '102590' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102591' AS user_name, '李友祥' AS nick_name, '' AS en_name, '102591' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102609' AS user_name, '王娟' AS nick_name, '' AS en_name, '102609' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102610' AS user_name, '梁秋连' AS nick_name, '' AS en_name, '102610' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102611' AS user_name, '于俊廷' AS nick_name, '' AS en_name, '102611' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102616' AS user_name, '薛强' AS nick_name, '' AS en_name, '102616' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102631' AS user_name, '田正武' AS nick_name, '' AS en_name, '102631' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102646' AS user_name, '王才贵' AS nick_name, '' AS en_name, '102646' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102657' AS user_name, '王郎郎' AS nick_name, '' AS en_name, '102657' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102672' AS user_name, '梁建军' AS nick_name, '' AS en_name, '102672' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102674' AS user_name, '夏爱云' AS nick_name, '' AS en_name, '102674' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102676' AS user_name, '宋绍云' AS nick_name, '' AS en_name, '102676' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102677' AS user_name, '杜顺秀' AS nick_name, '' AS en_name, '102677' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102678' AS user_name, '李梅香' AS nick_name, '' AS en_name, '102678' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102679' AS user_name, '邓细凤' AS nick_name, '' AS en_name, '102679' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102682' AS user_name, '李燕' AS nick_name, '' AS en_name, '102682' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102683' AS user_name, '胡湘农' AS nick_name, '' AS en_name, '102683' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102685' AS user_name, '葛梦' AS nick_name, '' AS en_name, '102685' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102696' AS user_name, '刘凯' AS nick_name, '' AS en_name, '102696' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102708' AS user_name, '杨继光' AS nick_name, '' AS en_name, '102708' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102711' AS user_name, '张田秀' AS nick_name, '' AS en_name, '102711' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102723' AS user_name, '潘善明' AS nick_name, '' AS en_name, '102723' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102746' AS user_name, '郭凯' AS nick_name, '' AS en_name, '102746' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102759' AS user_name, '曾志新' AS nick_name, '' AS en_name, '102759' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102760' AS user_name, '肖春娥' AS nick_name, '' AS en_name, '102760' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102765' AS user_name, '黄付海' AS nick_name, '' AS en_name, '102765' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102769' AS user_name, '曹海鸥' AS nick_name, '' AS en_name, '102769' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102774' AS user_name, '吴成玉' AS nick_name, '' AS en_name, '102774' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102776' AS user_name, '张云文' AS nick_name, '' AS en_name, '102776' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102782' AS user_name, '曹吉芬' AS nick_name, '' AS en_name, '102782' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102783' AS user_name, '胡太平' AS nick_name, '' AS en_name, '102783' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102788' AS user_name, '杨子琪' AS nick_name, '' AS en_name, '102788' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102789' AS user_name, '王博' AS nick_name, '' AS en_name, '102789' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102796' AS user_name, '文伟能' AS nick_name, '' AS en_name, '102796' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102802' AS user_name, '张士新' AS nick_name, '' AS en_name, '102802' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102806' AS user_name, '王艳' AS nick_name, '' AS en_name, '102806' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102808' AS user_name, '卢明秀' AS nick_name, '' AS en_name, '102808' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102810' AS user_name, '陈晓玲' AS nick_name, '' AS en_name, '102810' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102811' AS user_name, '何祖旺5' AS nick_name, '' AS en_name, '102811' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102812' AS user_name, '邱绍锋' AS nick_name, '' AS en_name, '102812' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102820' AS user_name, '谭放奇' AS nick_name, '' AS en_name, '102820' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102826' AS user_name, '林秀珍' AS nick_name, '' AS en_name, '102826' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102832' AS user_name, '黎镇' AS nick_name, '' AS en_name, '102832' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102836' AS user_name, '管尚发' AS nick_name, '' AS en_name, '102836' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102840' AS user_name, '刘声学' AS nick_name, '' AS en_name, '102840' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102842' AS user_name, '付浩明' AS nick_name, '' AS en_name, '102842' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102847' AS user_name, '何光胜' AS nick_name, '' AS en_name, '102847' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102854' AS user_name, '王兴飞' AS nick_name, '' AS en_name, '102854' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102855' AS user_name, '饶刚' AS nick_name, '' AS en_name, '102855' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102859' AS user_name, '李中秋' AS nick_name, '' AS en_name, '102859' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102860' AS user_name, '王德明' AS nick_name, '' AS en_name, '102860' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102862' AS user_name, '裴培' AS nick_name, '' AS en_name, '102862' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102863' AS user_name, '张录元' AS nick_name, '' AS en_name, '102863' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102871' AS user_name, '周振德' AS nick_name, '' AS en_name, '102871' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102872' AS user_name, '王月英' AS nick_name, '' AS en_name, '102872' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102873' AS user_name, '钟成生' AS nick_name, '' AS en_name, '102873' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102879' AS user_name, '邓世军' AS nick_name, '' AS en_name, '102879' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102880' AS user_name, '荣浩' AS nick_name, '' AS en_name, '102880' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102882' AS user_name, '杨国威' AS nick_name, '' AS en_name, '102882' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102883' AS user_name, '阮世成' AS nick_name, '' AS en_name, '102883' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102888' AS user_name, '贾东辽' AS nick_name, '' AS en_name, '102888' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102889' AS user_name, '吴保勤' AS nick_name, '' AS en_name, '102889' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102912' AS user_name, '蔡荣贵' AS nick_name, '' AS en_name, '102912' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102915' AS user_name, '付叶明' AS nick_name, '' AS en_name, '102915' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102916' AS user_name, '乐海军' AS nick_name, '' AS en_name, '102916' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102919' AS user_name, '刘镇瑜' AS nick_name, '' AS en_name, '102919' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102922' AS user_name, '李海波' AS nick_name, '' AS en_name, '102922' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102923' AS user_name, '张勉' AS nick_name, '' AS en_name, '102923' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102928' AS user_name, '周宗情' AS nick_name, '' AS en_name, '102928' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102934' AS user_name, '曾庆垒' AS nick_name, '' AS en_name, '102934' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102935' AS user_name, '唐国湘' AS nick_name, '' AS en_name, '102935' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102939' AS user_name, '陈刚文' AS nick_name, '' AS en_name, '102939' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102940' AS user_name, '王随香' AS nick_name, '' AS en_name, '102940' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102941' AS user_name, '艾立梅' AS nick_name, '' AS en_name, '102941' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102942' AS user_name, '张石朝' AS nick_name, '' AS en_name, '102942' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102943' AS user_name, '姚北维' AS nick_name, '' AS en_name, '102943' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102945' AS user_name, '李绍国' AS nick_name, '' AS en_name, '102945' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102946' AS user_name, '王进财' AS nick_name, '' AS en_name, '102946' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102949' AS user_name, '赵福香' AS nick_name, '' AS en_name, '102949' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102951' AS user_name, '欧徐' AS nick_name, '' AS en_name, '102951' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102957' AS user_name, '谭胜峰' AS nick_name, '' AS en_name, '102957' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102959' AS user_name, '吴雪红' AS nick_name, '' AS en_name, '102959' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102960' AS user_name, '段武' AS nick_name, '' AS en_name, '102960' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102963' AS user_name, '云东炳' AS nick_name, '' AS en_name, '102963' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102964' AS user_name, '孙军成' AS nick_name, '' AS en_name, '102964' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102966' AS user_name, '马现发' AS nick_name, '' AS en_name, '102966' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102967' AS user_name, '孙武弟' AS nick_name, '' AS en_name, '102967' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102972' AS user_name, '翟彬' AS nick_name, '' AS en_name, '102972' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102973' AS user_name, '王欢欢' AS nick_name, '' AS en_name, '102973' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
) t
WHERE NOT EXISTS (SELECT 1 FROM sys_user u WHERE u.user_name = t.user_name);
INSERT INTO sys_user (user_name, nick_name, en_name, emp_no, password, user_type, status, del_flag, create_by, create_time)
SELECT t.user_name, t.nick_name, t.en_name, t.emp_no, t.password, '00', '0', '0', 'pbsbpm-sync', NOW()
FROM (
  SELECT '102976' AS user_name, '马自娥' AS nick_name, '' AS en_name, '102976' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102977' AS user_name, '万瑞珍' AS nick_name, '' AS en_name, '102977' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102978' AS user_name, '徐清伟' AS nick_name, '' AS en_name, '102978' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102979' AS user_name, '刘水刚' AS nick_name, '' AS en_name, '102979' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102982' AS user_name, '李保强' AS nick_name, '' AS en_name, '102982' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102983' AS user_name, '党威' AS nick_name, '' AS en_name, '102983' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102985' AS user_name, '邹锋' AS nick_name, '' AS en_name, '102985' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '102999' AS user_name, '曾秋菊' AS nick_name, '' AS en_name, '102999' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103000' AS user_name, '王君' AS nick_name, '' AS en_name, '103000' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103001' AS user_name, '梁妍婷' AS nick_name, '' AS en_name, '103001' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103003' AS user_name, '黄心刚' AS nick_name, '' AS en_name, '103003' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103004' AS user_name, '明园' AS nick_name, '' AS en_name, '103004' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103008' AS user_name, '于凤伶' AS nick_name, '' AS en_name, '103008' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103012' AS user_name, '叶维杰' AS nick_name, '' AS en_name, '103012' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103013' AS user_name, '程其群' AS nick_name, '' AS en_name, '103013' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103014' AS user_name, '杨展' AS nick_name, '' AS en_name, '103014' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103015' AS user_name, '杨功勋' AS nick_name, '' AS en_name, '103015' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103019' AS user_name, '胡杰' AS nick_name, '' AS en_name, '103019' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103021' AS user_name, '陈全惠' AS nick_name, '' AS en_name, '103021' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103027' AS user_name, '段自才' AS nick_name, '' AS en_name, '103027' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103031' AS user_name, '刘水生' AS nick_name, '' AS en_name, '103031' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103033' AS user_name, '左小红' AS nick_name, '' AS en_name, '103033' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103035' AS user_name, '高中华' AS nick_name, '' AS en_name, '103035' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103036' AS user_name, '王跃' AS nick_name, '' AS en_name, '103036' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103037' AS user_name, '龙水清' AS nick_name, '' AS en_name, '103037' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103038' AS user_name, '吴纯华' AS nick_name, '' AS en_name, '103038' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103039' AS user_name, '吴世仁' AS nick_name, '' AS en_name, '103039' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103040' AS user_name, '黄春香' AS nick_name, '' AS en_name, '103040' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103041' AS user_name, '王娥娣' AS nick_name, '' AS en_name, '103041' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103053' AS user_name, '郭湾' AS nick_name, '' AS en_name, '103053' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103056' AS user_name, '张新辉' AS nick_name, '' AS en_name, '103056' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103057' AS user_name, '周争' AS nick_name, '' AS en_name, '103057' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103059' AS user_name, '王维' AS nick_name, '' AS en_name, '103059' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103060' AS user_name, '李玉贵' AS nick_name, '' AS en_name, '103060' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103067' AS user_name, '张剑霞' AS nick_name, '' AS en_name, '103067' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103069' AS user_name, '罗学科' AS nick_name, '' AS en_name, '103069' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103071' AS user_name, '邹群' AS nick_name, '' AS en_name, '103071' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103074' AS user_name, '李文化' AS nick_name, '' AS en_name, '103074' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103077' AS user_name, '燕辉' AS nick_name, '' AS en_name, '103077' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103079' AS user_name, '罗茂万' AS nick_name, '' AS en_name, '103079' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103086' AS user_name, '李鹏程' AS nick_name, '' AS en_name, '103086' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103087' AS user_name, '蒋兰美' AS nick_name, '' AS en_name, '103087' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103088' AS user_name, '彭金娇' AS nick_name, '' AS en_name, '103088' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103096' AS user_name, '刘敏' AS nick_name, '' AS en_name, '103096' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103097' AS user_name, '段俊林' AS nick_name, '' AS en_name, '103097' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103099' AS user_name, '莫燕军' AS nick_name, '' AS en_name, '103099' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103103' AS user_name, '沈德君' AS nick_name, '' AS en_name, '103103' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103104' AS user_name, '徐洪鑫' AS nick_name, '' AS en_name, '103104' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103105' AS user_name, '宋以华' AS nick_name, '' AS en_name, '103105' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103107' AS user_name, '叶飞' AS nick_name, '' AS en_name, '103107' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103109' AS user_name, '刘质鹏' AS nick_name, '' AS en_name, '103109' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103112' AS user_name, '犹春彬' AS nick_name, '' AS en_name, '103112' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103114' AS user_name, '陈敏' AS nick_name, '' AS en_name, '103114' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103117' AS user_name, '徐勇' AS nick_name, '' AS en_name, '103117' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103118' AS user_name, '段仁菊' AS nick_name, '' AS en_name, '103118' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103119' AS user_name, '陆国惠' AS nick_name, '' AS en_name, '103119' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103121' AS user_name, '刘祥凤' AS nick_name, '' AS en_name, '103121' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103124' AS user_name, '程世友' AS nick_name, '' AS en_name, '103124' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103125' AS user_name, '杨代敏' AS nick_name, '' AS en_name, '103125' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103129' AS user_name, '焦小平' AS nick_name, '' AS en_name, '103129' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103130' AS user_name, '王伟' AS nick_name, '' AS en_name, '103130' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103136' AS user_name, '谢建兵' AS nick_name, '' AS en_name, '103136' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103141' AS user_name, '唐成林' AS nick_name, '' AS en_name, '103141' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103143' AS user_name, '何海青' AS nick_name, '' AS en_name, '103143' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103144' AS user_name, '张绍学' AS nick_name, '' AS en_name, '103144' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103146' AS user_name, '罗飞' AS nick_name, '' AS en_name, '103146' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103152' AS user_name, '王金生' AS nick_name, '' AS en_name, '103152' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103154' AS user_name, '赵俊' AS nick_name, '' AS en_name, '103154' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103159' AS user_name, '杨琪' AS nick_name, '' AS en_name, '103159' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103161' AS user_name, '龚水勇' AS nick_name, '' AS en_name, '103161' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103162' AS user_name, '卢家珊' AS nick_name, '' AS en_name, '103162' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103167' AS user_name, '赖秀芹' AS nick_name, '' AS en_name, '103167' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103173' AS user_name, '马明飞' AS nick_name, '' AS en_name, '103173' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103175' AS user_name, '郑兴兰' AS nick_name, '' AS en_name, '103175' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103179' AS user_name, '李超' AS nick_name, '' AS en_name, '103179' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103181' AS user_name, '彭秋芳' AS nick_name, '' AS en_name, '103181' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103186' AS user_name, '汪亮' AS nick_name, '' AS en_name, '103186' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103201' AS user_name, '何维' AS nick_name, '' AS en_name, '103201' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103206' AS user_name, '谭长江' AS nick_name, '' AS en_name, '103206' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103207' AS user_name, '朱安国' AS nick_name, '' AS en_name, '103207' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103213' AS user_name, '罗洪朝' AS nick_name, '' AS en_name, '103213' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103215' AS user_name, '朱明葵' AS nick_name, '' AS en_name, '103215' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103220' AS user_name, '翟小敏' AS nick_name, '' AS en_name, '103220' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103224' AS user_name, '于海宁' AS nick_name, '' AS en_name, '103224' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103226' AS user_name, '江开然' AS nick_name, '' AS en_name, '103226' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103238' AS user_name, '曾小霞' AS nick_name, '' AS en_name, '103238' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103240' AS user_name, '全中良' AS nick_name, '' AS en_name, '103240' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103242' AS user_name, '谭贻模' AS nick_name, '' AS en_name, '103242' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103245' AS user_name, '王廷俊' AS nick_name, '' AS en_name, '103245' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103249' AS user_name, '徐东' AS nick_name, '' AS en_name, '103249' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103252' AS user_name, '何世裕' AS nick_name, '' AS en_name, '103252' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103264' AS user_name, '李正龙' AS nick_name, '' AS en_name, '103264' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103268' AS user_name, '朱钦芳' AS nick_name, '' AS en_name, '103268' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103269' AS user_name, '阮昌秀' AS nick_name, '' AS en_name, '103269' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103279' AS user_name, '苗清玉' AS nick_name, '' AS en_name, '103279' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103282' AS user_name, '李书红' AS nick_name, '' AS en_name, '103282' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103283' AS user_name, '朱云生' AS nick_name, '' AS en_name, '103283' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103285' AS user_name, '申海艳' AS nick_name, '' AS en_name, '103285' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103298' AS user_name, '李娟' AS nick_name, '' AS en_name, '103298' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103299' AS user_name, '王华明' AS nick_name, '' AS en_name, '103299' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
) t
WHERE NOT EXISTS (SELECT 1 FROM sys_user u WHERE u.user_name = t.user_name);
INSERT INTO sys_user (user_name, nick_name, en_name, emp_no, password, user_type, status, del_flag, create_by, create_time)
SELECT t.user_name, t.nick_name, t.en_name, t.emp_no, t.password, '00', '0', '0', 'pbsbpm-sync', NOW()
FROM (
  SELECT '103305' AS user_name, '李细英' AS nick_name, '' AS en_name, '103305' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103306' AS user_name, '何理位' AS nick_name, '' AS en_name, '103306' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103311' AS user_name, '许静华' AS nick_name, '' AS en_name, '103311' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103312' AS user_name, '张海珍' AS nick_name, '' AS en_name, '103312' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103313' AS user_name, '罗亚梅' AS nick_name, '' AS en_name, '103313' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103314' AS user_name, '罗菊梅' AS nick_name, '' AS en_name, '103314' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103316' AS user_name, '胡平' AS nick_name, '' AS en_name, '103316' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103317' AS user_name, '赖小弟' AS nick_name, '' AS en_name, '103317' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103322' AS user_name, '赖华新' AS nick_name, '' AS en_name, '103322' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103324' AS user_name, '黄健' AS nick_name, '' AS en_name, '103324' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103327' AS user_name, '贾泽梅' AS nick_name, '' AS en_name, '103327' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103332' AS user_name, '郑强' AS nick_name, '' AS en_name, '103332' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103333' AS user_name, '肖尤容' AS nick_name, '' AS en_name, '103333' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103335' AS user_name, '黄雪晶' AS nick_name, '' AS en_name, '103335' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103336' AS user_name, '杨德春' AS nick_name, '' AS en_name, '103336' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103337' AS user_name, '王磊' AS nick_name, '' AS en_name, '103337' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103338' AS user_name, '何文娟' AS nick_name, '' AS en_name, '103338' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103340' AS user_name, '张广优' AS nick_name, '' AS en_name, '103340' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103341' AS user_name, '魏春玲' AS nick_name, '' AS en_name, '103341' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103343' AS user_name, '张明' AS nick_name, '' AS en_name, '103343' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103344' AS user_name, '吕志锋' AS nick_name, '' AS en_name, '103344' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103346' AS user_name, '张文华' AS nick_name, '' AS en_name, '103346' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103347' AS user_name, '倪佑华' AS nick_name, '' AS en_name, '103347' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103348' AS user_name, '谭永林' AS nick_name, '' AS en_name, '103348' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103350' AS user_name, '杨苑俪' AS nick_name, '' AS en_name, '103350' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103351' AS user_name, '黄远峰' AS nick_name, '' AS en_name, '103351' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103352' AS user_name, '皮如攀' AS nick_name, '' AS en_name, '103352' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103355' AS user_name, '吴春涛' AS nick_name, '' AS en_name, '103355' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103356' AS user_name, '张亚' AS nick_name, '' AS en_name, '103356' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '10335611' AS user_name, 'administrator' AS nick_name, '' AS en_name, '10335611' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '1033562' AS user_name, '张亚' AS nick_name, '' AS en_name, '1033562' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '1033563' AS user_name, '11' AS nick_name, '' AS en_name, '1033563' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '1033564' AS user_name, '1111' AS nick_name, '' AS en_name, '1033564' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '10335645' AS user_name, '123' AS nick_name, '' AS en_name, '10335645' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103358' AS user_name, '王安平' AS nick_name, '' AS en_name, '103358' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103359' AS user_name, '万婷婷' AS nick_name, '' AS en_name, '103359' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103361' AS user_name, '苑琼莹' AS nick_name, '' AS en_name, '103361' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103370' AS user_name, '曾显会' AS nick_name, '' AS en_name, '103370' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103372' AS user_name, '刘珊' AS nick_name, '' AS en_name, '103372' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103379' AS user_name, '陈静' AS nick_name, '' AS en_name, '103379' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103382' AS user_name, '唐言民' AS nick_name, '' AS en_name, '103382' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103384' AS user_name, '梁洲' AS nick_name, '' AS en_name, '103384' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103385' AS user_name, '张军龙' AS nick_name, '' AS en_name, '103385' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103396' AS user_name, '朱国红' AS nick_name, '' AS en_name, '103396' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103399' AS user_name, '马燕飞' AS nick_name, '' AS en_name, '103399' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103406' AS user_name, '张世伍' AS nick_name, '' AS en_name, '103406' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103408' AS user_name, '郭上军' AS nick_name, '' AS en_name, '103408' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103409' AS user_name, '龚红彬' AS nick_name, '' AS en_name, '103409' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103410' AS user_name, '何旭' AS nick_name, '' AS en_name, '103410' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103415' AS user_name, '李昌本' AS nick_name, '' AS en_name, '103415' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103416' AS user_name, '张锴' AS nick_name, '' AS en_name, '103416' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103417' AS user_name, '郝晋生' AS nick_name, '' AS en_name, '103417' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103418' AS user_name, '杨春梅' AS nick_name, '' AS en_name, '103418' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103420' AS user_name, '张思霞' AS nick_name, '' AS en_name, '103420' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103424' AS user_name, '苏振和' AS nick_name, '' AS en_name, '103424' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103426' AS user_name, '任斐' AS nick_name, '' AS en_name, '103426' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103428' AS user_name, '罗安' AS nick_name, '' AS en_name, '103428' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103429' AS user_name, '付文凤' AS nick_name, '' AS en_name, '103429' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103430' AS user_name, '曾祥标' AS nick_name, '' AS en_name, '103430' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103434' AS user_name, '张嘉万' AS nick_name, '' AS en_name, '103434' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103439' AS user_name, '元秀' AS nick_name, '' AS en_name, '103439' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103440' AS user_name, '李锦华' AS nick_name, '' AS en_name, '103440' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103442' AS user_name, '陈春喜' AS nick_name, '' AS en_name, '103442' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103443' AS user_name, '朱平芝' AS nick_name, '' AS en_name, '103443' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103444' AS user_name, '张新华' AS nick_name, '' AS en_name, '103444' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103445' AS user_name, '谢得健' AS nick_name, '' AS en_name, '103445' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103449' AS user_name, '杨杰' AS nick_name, '' AS en_name, '103449' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103450' AS user_name, '曹敏' AS nick_name, '' AS en_name, '103450' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103451' AS user_name, '艾朦' AS nick_name, '' AS en_name, '103451' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103452' AS user_name, '季群' AS nick_name, '' AS en_name, '103452' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103453' AS user_name, '李长海' AS nick_name, '' AS en_name, '103453' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103455' AS user_name, '韦尊彬' AS nick_name, '' AS en_name, '103455' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103457' AS user_name, '朱恕艳' AS nick_name, '' AS en_name, '103457' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103460' AS user_name, '王小玲' AS nick_name, '' AS en_name, '103460' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103463' AS user_name, '孙太顺' AS nick_name, '' AS en_name, '103463' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103465' AS user_name, '蒋江云' AS nick_name, '' AS en_name, '103465' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103468' AS user_name, '李乃登' AS nick_name, '' AS en_name, '103468' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103471' AS user_name, '王艳莹' AS nick_name, '' AS en_name, '103471' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103472' AS user_name, '张钰峰' AS nick_name, '' AS en_name, '103472' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103473' AS user_name, '张美洁' AS nick_name, '' AS en_name, '103473' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103475' AS user_name, '赵鹏飞' AS nick_name, '' AS en_name, '103475' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103476' AS user_name, '陈娟' AS nick_name, '' AS en_name, '103476' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103477' AS user_name, '吴飞燕' AS nick_name, '' AS en_name, '103477' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103478' AS user_name, '闻慧' AS nick_name, '' AS en_name, '103478' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103479' AS user_name, '孟祥利' AS nick_name, '' AS en_name, '103479' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103484' AS user_name, '傅有其' AS nick_name, '' AS en_name, '103484' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103486' AS user_name, '唐进华' AS nick_name, '' AS en_name, '103486' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103488' AS user_name, '龚国容' AS nick_name, '' AS en_name, '103488' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103489' AS user_name, '王亿分' AS nick_name, '' AS en_name, '103489' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103491' AS user_name, '王小权' AS nick_name, '' AS en_name, '103491' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103492' AS user_name, '欧益昌' AS nick_name, '' AS en_name, '103492' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103494' AS user_name, '钟少青' AS nick_name, '' AS en_name, '103494' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103496' AS user_name, '陆忠诚' AS nick_name, '' AS en_name, '103496' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103498' AS user_name, '高雪绒' AS nick_name, '' AS en_name, '103498' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103500' AS user_name, '熊小英' AS nick_name, '' AS en_name, '103500' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103502' AS user_name, '李泽宇' AS nick_name, '' AS en_name, '103502' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103504' AS user_name, '李兵' AS nick_name, '' AS en_name, '103504' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103507' AS user_name, '陈中明' AS nick_name, '' AS en_name, '103507' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103509' AS user_name, '马静华' AS nick_name, '' AS en_name, '103509' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103511' AS user_name, '周家杰' AS nick_name, '' AS en_name, '103511' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
) t
WHERE NOT EXISTS (SELECT 1 FROM sys_user u WHERE u.user_name = t.user_name);
INSERT INTO sys_user (user_name, nick_name, en_name, emp_no, password, user_type, status, del_flag, create_by, create_time)
SELECT t.user_name, t.nick_name, t.en_name, t.emp_no, t.password, '00', '0', '0', 'pbsbpm-sync', NOW()
FROM (
  SELECT '103512' AS user_name, '邱光明' AS nick_name, '' AS en_name, '103512' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103518' AS user_name, '陈明' AS nick_name, '' AS en_name, '103518' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103519' AS user_name, '韦碧州' AS nick_name, '' AS en_name, '103519' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103520' AS user_name, '陈都' AS nick_name, '' AS en_name, '103520' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103523' AS user_name, '赵安华' AS nick_name, '' AS en_name, '103523' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103524' AS user_name, '王彦保' AS nick_name, '' AS en_name, '103524' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103533' AS user_name, '刘菊华' AS nick_name, '' AS en_name, '103533' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103534' AS user_name, '王佳良' AS nick_name, '' AS en_name, '103534' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103535' AS user_name, '周海锋' AS nick_name, '' AS en_name, '103535' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103537' AS user_name, '张志新' AS nick_name, '' AS en_name, '103537' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103540' AS user_name, '刘永长' AS nick_name, '' AS en_name, '103540' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103542' AS user_name, '阳红芳' AS nick_name, '' AS en_name, '103542' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103543' AS user_name, '潘美才' AS nick_name, '' AS en_name, '103543' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103544' AS user_name, '王沛' AS nick_name, '' AS en_name, '103544' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103547' AS user_name, '吉巴日吉' AS nick_name, '' AS en_name, '103547' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103548' AS user_name, '肖贤梦' AS nick_name, '' AS en_name, '103548' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103549' AS user_name, '王风良' AS nick_name, '' AS en_name, '103549' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103551' AS user_name, '王源' AS nick_name, '' AS en_name, '103551' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103552' AS user_name, '冯秀英' AS nick_name, '' AS en_name, '103552' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103554' AS user_name, '胡元富' AS nick_name, '' AS en_name, '103554' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103555' AS user_name, '孙春英' AS nick_name, '' AS en_name, '103555' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103556' AS user_name, '李时珍' AS nick_name, '' AS en_name, '103556' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103559' AS user_name, '唐智平' AS nick_name, '' AS en_name, '103559' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103560' AS user_name, '李晨晨' AS nick_name, '' AS en_name, '103560' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103562' AS user_name, '汤官艳' AS nick_name, '' AS en_name, '103562' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103563' AS user_name, '许耀辉' AS nick_name, '' AS en_name, '103563' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103564' AS user_name, '罗洪顺' AS nick_name, '' AS en_name, '103564' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103565' AS user_name, '黄色娇' AS nick_name, '' AS en_name, '103565' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103568' AS user_name, '王小安' AS nick_name, '' AS en_name, '103568' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103571' AS user_name, '甘新现' AS nick_name, '' AS en_name, '103571' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103572' AS user_name, '兰多样' AS nick_name, '' AS en_name, '103572' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103573' AS user_name, '王成树' AS nick_name, '' AS en_name, '103573' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103574' AS user_name, '张学军' AS nick_name, '' AS en_name, '103574' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103575' AS user_name, '覃铁成' AS nick_name, '' AS en_name, '103575' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103576' AS user_name, '鲍从友' AS nick_name, '' AS en_name, '103576' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103579' AS user_name, '莫思德' AS nick_name, '' AS en_name, '103579' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103580' AS user_name, '何青德' AS nick_name, '' AS en_name, '103580' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103582' AS user_name, '邬显林' AS nick_name, '' AS en_name, '103582' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103583' AS user_name, '田为才' AS nick_name, '' AS en_name, '103583' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103584' AS user_name, '何军辉' AS nick_name, '' AS en_name, '103584' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103585' AS user_name, '柳磊' AS nick_name, '' AS en_name, '103585' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103587' AS user_name, '张明克' AS nick_name, '' AS en_name, '103587' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103590' AS user_name, '邓冬碧' AS nick_name, '' AS en_name, '103590' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103594' AS user_name, '樊小利' AS nick_name, '' AS en_name, '103594' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103596' AS user_name, '王玉琢' AS nick_name, '' AS en_name, '103596' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103597' AS user_name, '刘景岩' AS nick_name, '' AS en_name, '103597' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103600' AS user_name, '吴元贵' AS nick_name, '' AS en_name, '103600' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103607' AS user_name, '所各尔拉' AS nick_name, '' AS en_name, '103607' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103610' AS user_name, '王新令' AS nick_name, '' AS en_name, '103610' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103612' AS user_name, '何惠敏' AS nick_name, '' AS en_name, '103612' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103613' AS user_name, '陈金红' AS nick_name, '' AS en_name, '103613' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103618' AS user_name, '陈雪锋' AS nick_name, '' AS en_name, '103618' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103621' AS user_name, '阳水水' AS nick_name, '' AS en_name, '103621' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103622' AS user_name, '唐叶萍' AS nick_name, '' AS en_name, '103622' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103630' AS user_name, '沈泉红' AS nick_name, '' AS en_name, '103630' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103632' AS user_name, '黄金水' AS nick_name, '' AS en_name, '103632' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103634' AS user_name, '邓福前' AS nick_name, '' AS en_name, '103634' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103636' AS user_name, '陈明琼' AS nick_name, '' AS en_name, '103636' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103637' AS user_name, '段庆红' AS nick_name, '' AS en_name, '103637' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103638' AS user_name, '朱子林' AS nick_name, '' AS en_name, '103638' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103639' AS user_name, '张成江' AS nick_name, '' AS en_name, '103639' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103640' AS user_name, '张显权' AS nick_name, '' AS en_name, '103640' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103642' AS user_name, '傅小林' AS nick_name, '' AS en_name, '103642' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103643' AS user_name, '黄永财' AS nick_name, '' AS en_name, '103643' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103644' AS user_name, '杨洪先' AS nick_name, '' AS en_name, '103644' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103645' AS user_name, '吴晓光' AS nick_name, '' AS en_name, '103645' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103646' AS user_name, '金娟' AS nick_name, '' AS en_name, '103646' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103647' AS user_name, '郭艳芳' AS nick_name, '' AS en_name, '103647' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103648' AS user_name, '马廷宾' AS nick_name, '' AS en_name, '103648' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103649' AS user_name, '王彦辉' AS nick_name, '' AS en_name, '103649' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103651' AS user_name, '朱美丽' AS nick_name, '' AS en_name, '103651' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103652' AS user_name, '杜宏斌' AS nick_name, '' AS en_name, '103652' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103653' AS user_name, '宋防超' AS nick_name, '' AS en_name, '103653' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103656' AS user_name, '余国飞' AS nick_name, '' AS en_name, '103656' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103658' AS user_name, '欧阳琼飞' AS nick_name, '' AS en_name, '103658' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103663' AS user_name, '马双龙' AS nick_name, '' AS en_name, '103663' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103664' AS user_name, '罗赛群' AS nick_name, '' AS en_name, '103664' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103665' AS user_name, '杨鹏' AS nick_name, '' AS en_name, '103665' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103670' AS user_name, '曾广荣' AS nick_name, '' AS en_name, '103670' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103673' AS user_name, '郑有嘿' AS nick_name, '' AS en_name, '103673' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103675' AS user_name, '陈举祥' AS nick_name, '' AS en_name, '103675' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103676' AS user_name, '黄小霞' AS nick_name, '' AS en_name, '103676' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103677' AS user_name, '陈秀兰' AS nick_name, '' AS en_name, '103677' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103678' AS user_name, '潘功军' AS nick_name, '' AS en_name, '103678' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103679' AS user_name, '说各你色' AS nick_name, '' AS en_name, '103679' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103680' AS user_name, '卜志远' AS nick_name, '' AS en_name, '103680' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103681' AS user_name, '刘萍' AS nick_name, '' AS en_name, '103681' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103683' AS user_name, '李新盛' AS nick_name, '' AS en_name, '103683' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103684' AS user_name, '蒋平' AS nick_name, '' AS en_name, '103684' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103685' AS user_name, '黄海' AS nick_name, '' AS en_name, '103685' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103687' AS user_name, '左宗东' AS nick_name, '' AS en_name, '103687' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103688' AS user_name, '陈清元' AS nick_name, '' AS en_name, '103688' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103689' AS user_name, '张维琴' AS nick_name, '' AS en_name, '103689' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103690' AS user_name, '冉玫' AS nick_name, '' AS en_name, '103690' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103693' AS user_name, '陈华真' AS nick_name, '' AS en_name, '103693' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103695' AS user_name, '张秀兰' AS nick_name, '' AS en_name, '103695' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103698' AS user_name, '马宗明' AS nick_name, '' AS en_name, '103698' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103701' AS user_name, '李善保' AS nick_name, '' AS en_name, '103701' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103702' AS user_name, '谭能忠' AS nick_name, '' AS en_name, '103702' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103707' AS user_name, '李峰' AS nick_name, '' AS en_name, '103707' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
) t
WHERE NOT EXISTS (SELECT 1 FROM sys_user u WHERE u.user_name = t.user_name);
INSERT INTO sys_user (user_name, nick_name, en_name, emp_no, password, user_type, status, del_flag, create_by, create_time)
SELECT t.user_name, t.nick_name, t.en_name, t.emp_no, t.password, '00', '0', '0', 'pbsbpm-sync', NOW()
FROM (
  SELECT '103708' AS user_name, '邓东海' AS nick_name, '' AS en_name, '103708' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103709' AS user_name, '吉史阿呷' AS nick_name, '' AS en_name, '103709' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103711' AS user_name, '陈良仕' AS nick_name, '' AS en_name, '103711' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103714' AS user_name, '林建华' AS nick_name, '' AS en_name, '103714' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103715' AS user_name, '宋增良' AS nick_name, '' AS en_name, '103715' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103717' AS user_name, '王景伟' AS nick_name, '' AS en_name, '103717' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103719' AS user_name, '林杰龙' AS nick_name, '' AS en_name, '103719' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103720' AS user_name, '涂正中' AS nick_name, '' AS en_name, '103720' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103723' AS user_name, '雷春玉' AS nick_name, '' AS en_name, '103723' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103728' AS user_name, '彭建良' AS nick_name, '' AS en_name, '103728' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103732' AS user_name, '蔡飞燕' AS nick_name, '' AS en_name, '103732' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103734' AS user_name, '陈员绘' AS nick_name, '' AS en_name, '103734' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103738' AS user_name, '李满香' AS nick_name, '' AS en_name, '103738' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103743' AS user_name, '催长明' AS nick_name, '' AS en_name, '103743' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103746' AS user_name, '戴中意' AS nick_name, '' AS en_name, '103746' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103750' AS user_name, '张剑' AS nick_name, '' AS en_name, '103750' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103752' AS user_name, '田景雷' AS nick_name, '' AS en_name, '103752' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103754' AS user_name, '管麟球' AS nick_name, '' AS en_name, '103754' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103755' AS user_name, '唐玉湖' AS nick_name, '' AS en_name, '103755' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103758' AS user_name, '朱国华' AS nick_name, '' AS en_name, '103758' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103759' AS user_name, '王增强' AS nick_name, '' AS en_name, '103759' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103760' AS user_name, '宋国' AS nick_name, '' AS en_name, '103760' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103761' AS user_name, '王海柳' AS nick_name, '' AS en_name, '103761' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103762' AS user_name, '谢爱国' AS nick_name, '' AS en_name, '103762' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103766' AS user_name, '林燕' AS nick_name, '' AS en_name, '103766' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103767' AS user_name, '邓沐旺' AS nick_name, '' AS en_name, '103767' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103771' AS user_name, '戚甫玺' AS nick_name, '' AS en_name, '103771' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103773' AS user_name, '刘莉' AS nick_name, '' AS en_name, '103773' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103774' AS user_name, '叶勤' AS nick_name, '' AS en_name, '103774' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103778' AS user_name, '赵亮' AS nick_name, '' AS en_name, '103778' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103779' AS user_name, '欧阳兵' AS nick_name, '' AS en_name, '103779' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103781' AS user_name, '马晗黎' AS nick_name, '' AS en_name, '103781' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103782' AS user_name, '向宋娥' AS nick_name, '' AS en_name, '103782' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103785' AS user_name, '吉布俄呷' AS nick_name, '' AS en_name, '103785' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103787' AS user_name, '谢水胜' AS nick_name, '' AS en_name, '103787' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103788' AS user_name, '谢木保' AS nick_name, '' AS en_name, '103788' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103790' AS user_name, '吴东亚' AS nick_name, '' AS en_name, '103790' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103791' AS user_name, '吴鹏飞' AS nick_name, '' AS en_name, '103791' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103792' AS user_name, '尹真' AS nick_name, '' AS en_name, '103792' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103793' AS user_name, '赵廷美' AS nick_name, '' AS en_name, '103793' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103794' AS user_name, '陈世沛' AS nick_name, '' AS en_name, '103794' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103796' AS user_name, '易修华' AS nick_name, '' AS en_name, '103796' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103797' AS user_name, '陈恒' AS nick_name, '' AS en_name, '103797' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103799' AS user_name, '邱华飞' AS nick_name, '' AS en_name, '103799' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103800' AS user_name, '廖烽超' AS nick_name, '' AS en_name, '103800' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103801' AS user_name, '张世虎' AS nick_name, '' AS en_name, '103801' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103802' AS user_name, '罗前红' AS nick_name, '' AS en_name, '103802' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103803' AS user_name, '宋善平' AS nick_name, '' AS en_name, '103803' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103804' AS user_name, '尚明成' AS nick_name, '' AS en_name, '103804' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103805' AS user_name, '陈炼' AS nick_name, '' AS en_name, '103805' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103806' AS user_name, '黄亮清' AS nick_name, '' AS en_name, '103806' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103807' AS user_name, '李之琴' AS nick_name, '' AS en_name, '103807' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103808' AS user_name, '李小娟' AS nick_name, '' AS en_name, '103808' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103809' AS user_name, '李远才' AS nick_name, '' AS en_name, '103809' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103810' AS user_name, '孙储容' AS nick_name, '' AS en_name, '103810' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103811' AS user_name, '吴陈艳' AS nick_name, '' AS en_name, '103811' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103812' AS user_name, '李康正' AS nick_name, '' AS en_name, '103812' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103813' AS user_name, '许国琪' AS nick_name, '' AS en_name, '103813' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103814' AS user_name, '刘盼' AS nick_name, '' AS en_name, '103814' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103815' AS user_name, '崔贺峰' AS nick_name, '' AS en_name, '103815' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103818' AS user_name, '卢德岳' AS nick_name, '' AS en_name, '103818' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103821' AS user_name, '李殿君' AS nick_name, '' AS en_name, '103821' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103826' AS user_name, '吉布次古' AS nick_name, '' AS en_name, '103826' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103828' AS user_name, '江显军' AS nick_name, '' AS en_name, '103828' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103829' AS user_name, '曹天宝' AS nick_name, '' AS en_name, '103829' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103830' AS user_name, '林连英' AS nick_name, '' AS en_name, '103830' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103831' AS user_name, '吴子恒' AS nick_name, '' AS en_name, '103831' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103832' AS user_name, '梁新泽' AS nick_name, '' AS en_name, '103832' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103833' AS user_name, '罗喜文' AS nick_name, '' AS en_name, '103833' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103834' AS user_name, '向才军' AS nick_name, '' AS en_name, '103834' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103835' AS user_name, '王才高' AS nick_name, '' AS en_name, '103835' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103836' AS user_name, '吕应贤' AS nick_name, '' AS en_name, '103836' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103837' AS user_name, '吕绍勇' AS nick_name, '' AS en_name, '103837' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103838' AS user_name, '王迎春' AS nick_name, '' AS en_name, '103838' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103839' AS user_name, '曹卫红' AS nick_name, '' AS en_name, '103839' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103841' AS user_name, '黄本菊' AS nick_name, '' AS en_name, '103841' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103842' AS user_name, '余建杰' AS nick_name, '' AS en_name, '103842' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103845' AS user_name, '潘展' AS nick_name, '' AS en_name, '103845' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103846' AS user_name, '罗远苗' AS nick_name, '' AS en_name, '103846' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103847' AS user_name, '廉伟炜' AS nick_name, '' AS en_name, '103847' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103848' AS user_name, '严光萍' AS nick_name, '' AS en_name, '103848' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103849' AS user_name, '马永超' AS nick_name, '' AS en_name, '103849' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103850' AS user_name, '涂和平' AS nick_name, '' AS en_name, '103850' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103851' AS user_name, '张冬梅' AS nick_name, '' AS en_name, '103851' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103852' AS user_name, '姚春喜' AS nick_name, '' AS en_name, '103852' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103855' AS user_name, '陈东' AS nick_name, '' AS en_name, '103855' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103856' AS user_name, '林瑞国' AS nick_name, '' AS en_name, '103856' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103858' AS user_name, '王全明' AS nick_name, '' AS en_name, '103858' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103861' AS user_name, '陈安庆' AS nick_name, '' AS en_name, '103861' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103862' AS user_name, '郑化云' AS nick_name, '' AS en_name, '103862' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103869' AS user_name, '刘春生' AS nick_name, '' AS en_name, '103869' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103872' AS user_name, '谭明勇' AS nick_name, '' AS en_name, '103872' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103873' AS user_name, '黄安明' AS nick_name, '' AS en_name, '103873' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103874' AS user_name, '李进' AS nick_name, '' AS en_name, '103874' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103876' AS user_name, '夏海燕' AS nick_name, '' AS en_name, '103876' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103877' AS user_name, '唐杨梅' AS nick_name, '' AS en_name, '103877' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103881' AS user_name, '罗名友' AS nick_name, '' AS en_name, '103881' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103882' AS user_name, '徐家英' AS nick_name, '' AS en_name, '103882' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103884' AS user_name, '杨川江' AS nick_name, '' AS en_name, '103884' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103886' AS user_name, '朱子平' AS nick_name, '' AS en_name, '103886' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
) t
WHERE NOT EXISTS (SELECT 1 FROM sys_user u WHERE u.user_name = t.user_name);
INSERT INTO sys_user (user_name, nick_name, en_name, emp_no, password, user_type, status, del_flag, create_by, create_time)
SELECT t.user_name, t.nick_name, t.en_name, t.emp_no, t.password, '00', '0', '0', 'pbsbpm-sync', NOW()
FROM (
  SELECT '103887' AS user_name, '马海桃' AS nick_name, '' AS en_name, '103887' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103889' AS user_name, '刘勤练' AS nick_name, '' AS en_name, '103889' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103890' AS user_name, '杨祖秀' AS nick_name, '' AS en_name, '103890' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103893' AS user_name, '李天珍' AS nick_name, '' AS en_name, '103893' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103894' AS user_name, '段茂群' AS nick_name, '' AS en_name, '103894' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103897' AS user_name, '徐昌鹏' AS nick_name, '' AS en_name, '103897' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103898' AS user_name, '段奎伟' AS nick_name, '' AS en_name, '103898' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103899' AS user_name, '李世静' AS nick_name, '' AS en_name, '103899' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103900' AS user_name, '李光群' AS nick_name, '' AS en_name, '103900' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103901' AS user_name, '余香元' AS nick_name, '' AS en_name, '103901' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103902' AS user_name, '邓吉春' AS nick_name, '' AS en_name, '103902' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103903' AS user_name, '刘正会' AS nick_name, '' AS en_name, '103903' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103908' AS user_name, '杨尔史' AS nick_name, '' AS en_name, '103908' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103911' AS user_name, '蔡玉康' AS nick_name, '' AS en_name, '103911' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103912' AS user_name, '李洪峰' AS nick_name, '' AS en_name, '103912' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103917' AS user_name, '黄士峰' AS nick_name, '' AS en_name, '103917' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103918' AS user_name, '何礼仁' AS nick_name, '' AS en_name, '103918' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103919' AS user_name, '和高升' AS nick_name, '' AS en_name, '103919' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103924' AS user_name, '张光喜' AS nick_name, '' AS en_name, '103924' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103926' AS user_name, '官胜坚' AS nick_name, '' AS en_name, '103926' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103927' AS user_name, '张小利' AS nick_name, '' AS en_name, '103927' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103933' AS user_name, '李文彬' AS nick_name, '' AS en_name, '103933' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103935' AS user_name, '成鑫' AS nick_name, '' AS en_name, '103935' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103940' AS user_name, '周华文' AS nick_name, '' AS en_name, '103940' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103943' AS user_name, '钟永茂' AS nick_name, '' AS en_name, '103943' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103944' AS user_name, '冯园飞' AS nick_name, '' AS en_name, '103944' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103947' AS user_name, '廖晓红' AS nick_name, '' AS en_name, '103947' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103949' AS user_name, '李江娃' AS nick_name, '' AS en_name, '103949' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103950' AS user_name, '龚炜翔' AS nick_name, '' AS en_name, '103950' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103953' AS user_name, '张雄' AS nick_name, '' AS en_name, '103953' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103957' AS user_name, '李启田' AS nick_name, '' AS en_name, '103957' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103958' AS user_name, '龙红兰' AS nick_name, '' AS en_name, '103958' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103961' AS user_name, '刘天麟' AS nick_name, '' AS en_name, '103961' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103962' AS user_name, '韦秀成' AS nick_name, '' AS en_name, '103962' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103971' AS user_name, '张明霞' AS nick_name, '' AS en_name, '103971' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103973' AS user_name, '邵元清' AS nick_name, '' AS en_name, '103973' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103975' AS user_name, '杨辉' AS nick_name, '' AS en_name, '103975' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103977' AS user_name, '吕家威' AS nick_name, '' AS en_name, '103977' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103979' AS user_name, '张书娟' AS nick_name, '' AS en_name, '103979' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103984' AS user_name, '马来祥' AS nick_name, '' AS en_name, '103984' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103990' AS user_name, '土比尼布' AS nick_name, '' AS en_name, '103990' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103993' AS user_name, '潘亮' AS nick_name, '' AS en_name, '103993' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103994' AS user_name, '卢道成' AS nick_name, '' AS en_name, '103994' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103995' AS user_name, '张小飞' AS nick_name, '' AS en_name, '103995' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103996' AS user_name, '贺智萍' AS nick_name, '' AS en_name, '103996' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103997' AS user_name, '陈红春' AS nick_name, '' AS en_name, '103997' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '103999' AS user_name, '刘秀华' AS nick_name, '' AS en_name, '103999' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104000' AS user_name, '于武男' AS nick_name, '' AS en_name, '104000' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104001' AS user_name, '侯海平' AS nick_name, '' AS en_name, '104001' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104006' AS user_name, '许家升' AS nick_name, '' AS en_name, '104006' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104007' AS user_name, '涂彬彬' AS nick_name, '' AS en_name, '104007' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104008' AS user_name, '孙龙梅' AS nick_name, '' AS en_name, '104008' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104010' AS user_name, '崔延宾' AS nick_name, '' AS en_name, '104010' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104012' AS user_name, '文艳' AS nick_name, '' AS en_name, '104012' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '1040123' AS user_name, '1231' AS nick_name, '' AS en_name, '1040123' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104013' AS user_name, '蔡杰' AS nick_name, '' AS en_name, '104013' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104014' AS user_name, '李江' AS nick_name, '' AS en_name, '104014' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104015' AS user_name, '柳阳' AS nick_name, '' AS en_name, '104015' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104016' AS user_name, '李靖' AS nick_name, '' AS en_name, '104016' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104017' AS user_name, '朱微兰' AS nick_name, '' AS en_name, '104017' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104018' AS user_name, '高山秀' AS nick_name, '' AS en_name, '104018' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104020' AS user_name, '赵东雨' AS nick_name, '' AS en_name, '104020' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104021' AS user_name, '熊子中' AS nick_name, '' AS en_name, '104021' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104022' AS user_name, '汪洋江' AS nick_name, '' AS en_name, '104022' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104026' AS user_name, '王富兵' AS nick_name, '' AS en_name, '104026' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104030' AS user_name, '周友全' AS nick_name, '' AS en_name, '104030' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104031' AS user_name, '卢维' AS nick_name, '' AS en_name, '104031' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104033' AS user_name, '朱少平' AS nick_name, '' AS en_name, '104033' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '1040333' AS user_name, '11100034' AS nick_name, '' AS en_name, '1040333' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '1040341' AS user_name, '123' AS nick_name, '' AS en_name, '1040341' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104039' AS user_name, '李文杰' AS nick_name, '' AS en_name, '104039' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '1040392' AS user_name, '11111' AS nick_name, '' AS en_name, '1040392' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '10403921' AS user_name, '111222' AS nick_name, '' AS en_name, '10403921' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '10403922' AS user_name, '111sasdas' AS nick_name, '' AS en_name, '10403922' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104040' AS user_name, '杨剑' AS nick_name, '' AS en_name, '104040' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104043' AS user_name, '曾仁安' AS nick_name, '' AS en_name, '104043' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104045' AS user_name, '许瑞典' AS nick_name, '' AS en_name, '104045' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104047' AS user_name, '成传千' AS nick_name, '' AS en_name, '104047' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104048' AS user_name, '徐泽明' AS nick_name, '' AS en_name, '104048' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104049' AS user_name, '何国培' AS nick_name, '' AS en_name, '104049' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104051' AS user_name, '舒庆' AS nick_name, '' AS en_name, '104051' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104053' AS user_name, '刘坦' AS nick_name, '' AS en_name, '104053' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104054' AS user_name, '黄梅' AS nick_name, '' AS en_name, '104054' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104056' AS user_name, '谢燕' AS nick_name, '' AS en_name, '104056' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104058' AS user_name, '王玲' AS nick_name, '' AS en_name, '104058' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104059' AS user_name, '刘伟英' AS nick_name, '' AS en_name, '104059' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104067' AS user_name, '苏翠玲' AS nick_name, '' AS en_name, '104067' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104075' AS user_name, '黄丽君' AS nick_name, '' AS en_name, '104075' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104076' AS user_name, '土比尔子' AS nick_name, '' AS en_name, '104076' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104077' AS user_name, '孙建来' AS nick_name, '' AS en_name, '104077' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104078' AS user_name, '史院' AS nick_name, '' AS en_name, '104078' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104086' AS user_name, '石红军' AS nick_name, '' AS en_name, '104086' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104089' AS user_name, '梁仁理' AS nick_name, '' AS en_name, '104089' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104091' AS user_name, '蒋崇俘' AS nick_name, '' AS en_name, '104091' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104094' AS user_name, '贾海飞' AS nick_name, '' AS en_name, '104094' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104101' AS user_name, '李惠宜' AS nick_name, '' AS en_name, '104101' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104102' AS user_name, '梁维波' AS nick_name, '' AS en_name, '104102' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104106' AS user_name, '何江江' AS nick_name, '' AS en_name, '104106' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104116' AS user_name, '刘光' AS nick_name, '' AS en_name, '104116' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104117' AS user_name, '王稳' AS nick_name, '' AS en_name, '104117' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
) t
WHERE NOT EXISTS (SELECT 1 FROM sys_user u WHERE u.user_name = t.user_name);
INSERT INTO sys_user (user_name, nick_name, en_name, emp_no, password, user_type, status, del_flag, create_by, create_time)
SELECT t.user_name, t.nick_name, t.en_name, t.emp_no, t.password, '00', '0', '0', 'pbsbpm-sync', NOW()
FROM (
  SELECT '104118' AS user_name, '覃士东' AS nick_name, '' AS en_name, '104118' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104119' AS user_name, '刘海刚' AS nick_name, '' AS en_name, '104119' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104126' AS user_name, '陈联明' AS nick_name, '' AS en_name, '104126' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104127' AS user_name, '陈智华' AS nick_name, '' AS en_name, '104127' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104129' AS user_name, '甘敏' AS nick_name, '' AS en_name, '104129' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104130' AS user_name, '沈力钢' AS nick_name, '' AS en_name, '104130' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104133' AS user_name, '齐家智' AS nick_name, '' AS en_name, '104133' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104134' AS user_name, '文香淼' AS nick_name, '' AS en_name, '104134' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104137' AS user_name, '张功才' AS nick_name, '' AS en_name, '104137' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104142' AS user_name, '许雨' AS nick_name, '' AS en_name, '104142' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104143' AS user_name, '曾绳皇' AS nick_name, '' AS en_name, '104143' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104145' AS user_name, '刘飞' AS nick_name, '' AS en_name, '104145' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104146' AS user_name, '阿苦你布' AS nick_name, '' AS en_name, '104146' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104151' AS user_name, '朱刚' AS nick_name, '' AS en_name, '104151' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104153' AS user_name, '杨启卉' AS nick_name, '' AS en_name, '104153' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104157' AS user_name, '周顺良' AS nick_name, '' AS en_name, '104157' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104159' AS user_name, '王国财' AS nick_name, '' AS en_name, '104159' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104163' AS user_name, '廖海稳' AS nick_name, '' AS en_name, '104163' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104166' AS user_name, '晏云' AS nick_name, '' AS en_name, '104166' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104168' AS user_name, '邵国和' AS nick_name, '' AS en_name, '104168' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104170' AS user_name, '徐功书' AS nick_name, '' AS en_name, '104170' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104172' AS user_name, '肖金有' AS nick_name, '' AS en_name, '104172' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104174' AS user_name, '李成航' AS nick_name, '' AS en_name, '104174' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104175' AS user_name, '袁桂菊' AS nick_name, '' AS en_name, '104175' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104183' AS user_name, '高才华' AS nick_name, '' AS en_name, '104183' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104186' AS user_name, '陈德敏' AS nick_name, '' AS en_name, '104186' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104190' AS user_name, '吴小华' AS nick_name, '' AS en_name, '104190' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104192' AS user_name, '田伟' AS nick_name, '' AS en_name, '104192' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104196' AS user_name, '蒋妮' AS nick_name, '' AS en_name, '104196' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104200' AS user_name, '刘志平' AS nick_name, '' AS en_name, '104200' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104201' AS user_name, '林萍' AS nick_name, '' AS en_name, '104201' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104202' AS user_name, '漆伟' AS nick_name, '' AS en_name, '104202' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104203' AS user_name, '刘璞' AS nick_name, '' AS en_name, '104203' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104204' AS user_name, '张涵' AS nick_name, '' AS en_name, '104204' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104205' AS user_name, '高玮' AS nick_name, '' AS en_name, '104205' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104206' AS user_name, '王平' AS nick_name, '' AS en_name, '104206' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104208' AS user_name, '吴亚玲' AS nick_name, '' AS en_name, '104208' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104209' AS user_name, '毛海英' AS nick_name, '' AS en_name, '104209' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104210' AS user_name, '王震' AS nick_name, '' AS en_name, '104210' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104220' AS user_name, '刘刚忠' AS nick_name, '' AS en_name, '104220' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104224' AS user_name, '程敏' AS nick_name, '' AS en_name, '104224' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104225' AS user_name, '吴国梅' AS nick_name, '' AS en_name, '104225' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104226' AS user_name, '康雨诚' AS nick_name, '' AS en_name, '104226' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104227' AS user_name, '梅李' AS nick_name, '' AS en_name, '104227' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104230' AS user_name, '陈家权' AS nick_name, '' AS en_name, '104230' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104231' AS user_name, '王荣' AS nick_name, '' AS en_name, '104231' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104238' AS user_name, '陈梅' AS nick_name, '' AS en_name, '104238' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104239' AS user_name, '刘抓' AS nick_name, '' AS en_name, '104239' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104243' AS user_name, '龚石荣' AS nick_name, '' AS en_name, '104243' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104244' AS user_name, '梁立红' AS nick_name, '' AS en_name, '104244' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104247' AS user_name, '梁青' AS nick_name, '' AS en_name, '104247' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104248' AS user_name, '朱玉山' AS nick_name, '' AS en_name, '104248' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104249' AS user_name, '杨正友' AS nick_name, '' AS en_name, '104249' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104251' AS user_name, '吕慧贤' AS nick_name, '' AS en_name, '104251' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104252' AS user_name, '陈美英' AS nick_name, '' AS en_name, '104252' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104254' AS user_name, '王京京' AS nick_name, '' AS en_name, '104254' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104255' AS user_name, '陈信举' AS nick_name, '' AS en_name, '104255' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104256' AS user_name, '李秀芹' AS nick_name, '' AS en_name, '104256' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104257' AS user_name, '谢大勇' AS nick_name, '' AS en_name, '104257' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104258' AS user_name, '叶运良' AS nick_name, '' AS en_name, '104258' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104259' AS user_name, '王士通' AS nick_name, '' AS en_name, '104259' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104260' AS user_name, '孙成顺' AS nick_name, '' AS en_name, '104260' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104261' AS user_name, '蒋勋' AS nick_name, '' AS en_name, '104261' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104262' AS user_name, '王爽' AS nick_name, '' AS en_name, '104262' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104264' AS user_name, '黎秋华' AS nick_name, '' AS en_name, '104264' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104265' AS user_name, '董赵俊' AS nick_name, '' AS en_name, '104265' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104266' AS user_name, '马万聪' AS nick_name, '' AS en_name, '104266' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104267' AS user_name, '丁忠宏' AS nick_name, '' AS en_name, '104267' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104268' AS user_name, '王海坡' AS nick_name, '' AS en_name, '104268' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104269' AS user_name, '税少均' AS nick_name, '' AS en_name, '104269' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104270' AS user_name, '张晚秀' AS nick_name, '' AS en_name, '104270' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104271' AS user_name, '王银州' AS nick_name, '' AS en_name, '104271' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104272' AS user_name, '王建' AS nick_name, '' AS en_name, '104272' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104273' AS user_name, '徐庆林' AS nick_name, '' AS en_name, '104273' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104276' AS user_name, '王才江' AS nick_name, '' AS en_name, '104276' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104277' AS user_name, '陈洪军' AS nick_name, '' AS en_name, '104277' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104278' AS user_name, '刘小刚' AS nick_name, '' AS en_name, '104278' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104279' AS user_name, '代丰吾' AS nick_name, '' AS en_name, '104279' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104280' AS user_name, '朱世兴' AS nick_name, '' AS en_name, '104280' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104281' AS user_name, '张扬' AS nick_name, '' AS en_name, '104281' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104282' AS user_name, '吴小平' AS nick_name, '' AS en_name, '104282' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104284' AS user_name, '朱屴' AS nick_name, '' AS en_name, '104284' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104286' AS user_name, '徐士宽' AS nick_name, '' AS en_name, '104286' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104287' AS user_name, '杨万情' AS nick_name, '' AS en_name, '104287' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104300' AS user_name, '洪余礼' AS nick_name, '' AS en_name, '104300' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104303' AS user_name, '廖英花' AS nick_name, '' AS en_name, '104303' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104305' AS user_name, '王小应' AS nick_name, '' AS en_name, '104305' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104307' AS user_name, '陈禹' AS nick_name, '' AS en_name, '104307' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104308' AS user_name, '黄嘉英' AS nick_name, '' AS en_name, '104308' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104309' AS user_name, '唐思琪' AS nick_name, '' AS en_name, '104309' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104310' AS user_name, '刘雪莲' AS nick_name, '' AS en_name, '104310' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104311' AS user_name, '郭先侨' AS nick_name, '' AS en_name, '104311' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104323' AS user_name, '李丹' AS nick_name, '' AS en_name, '104323' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104325' AS user_name, '董世胜' AS nick_name, '' AS en_name, '104325' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104331' AS user_name, '张红' AS nick_name, '' AS en_name, '104331' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104332' AS user_name, '胡莹' AS nick_name, '' AS en_name, '104332' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104334' AS user_name, '石顺杰' AS nick_name, '' AS en_name, '104334' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104340' AS user_name, '张锦超' AS nick_name, '' AS en_name, '104340' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104341' AS user_name, '向梅' AS nick_name, '' AS en_name, '104341' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104343' AS user_name, '赵周强' AS nick_name, '' AS en_name, '104343' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
) t
WHERE NOT EXISTS (SELECT 1 FROM sys_user u WHERE u.user_name = t.user_name);
INSERT INTO sys_user (user_name, nick_name, en_name, emp_no, password, user_type, status, del_flag, create_by, create_time)
SELECT t.user_name, t.nick_name, t.en_name, t.emp_no, t.password, '00', '0', '0', 'pbsbpm-sync', NOW()
FROM (
  SELECT '104344' AS user_name, '廖小春' AS nick_name, '' AS en_name, '104344' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104345' AS user_name, '董洪英' AS nick_name, '' AS en_name, '104345' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104358' AS user_name, '郑水鑫' AS nick_name, '' AS en_name, '104358' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104360' AS user_name, '谢琳颖' AS nick_name, '' AS en_name, '104360' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104361' AS user_name, '熊刘莉' AS nick_name, '' AS en_name, '104361' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104369' AS user_name, '段道银' AS nick_name, '' AS en_name, '104369' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104370' AS user_name, '杨咏清' AS nick_name, '' AS en_name, '104370' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104371' AS user_name, '丛国臣' AS nick_name, '' AS en_name, '104371' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104372' AS user_name, '陈琳' AS nick_name, '' AS en_name, '104372' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104373' AS user_name, '徐耀露' AS nick_name, '' AS en_name, '104373' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104374' AS user_name, '阳兆明' AS nick_name, '' AS en_name, '104374' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104375' AS user_name, '韦杨敏' AS nick_name, '' AS en_name, '104375' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104377' AS user_name, '雷林敏' AS nick_name, '' AS en_name, '104377' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104378' AS user_name, '胡元章' AS nick_name, '' AS en_name, '104378' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104379' AS user_name, '范正富' AS nick_name, '' AS en_name, '104379' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104382' AS user_name, '李文娟' AS nick_name, '' AS en_name, '104382' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104384' AS user_name, '孙孟孟' AS nick_name, '' AS en_name, '104384' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104385' AS user_name, '洪义华' AS nick_name, '' AS en_name, '104385' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104386' AS user_name, '叶荣' AS nick_name, '' AS en_name, '104386' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104389' AS user_name, '罗建涛' AS nick_name, '' AS en_name, '104389' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104392' AS user_name, '林东丽' AS nick_name, '' AS en_name, '104392' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104394' AS user_name, '肖自国' AS nick_name, '' AS en_name, '104394' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104395' AS user_name, '彭吉' AS nick_name, '' AS en_name, '104395' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104398' AS user_name, '陈海森' AS nick_name, '' AS en_name, '104398' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104399' AS user_name, '叶桂兵' AS nick_name, '' AS en_name, '104399' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104403' AS user_name, '刘安有' AS nick_name, '' AS en_name, '104403' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104407' AS user_name, '杨明强' AS nick_name, '' AS en_name, '104407' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104408' AS user_name, '李发刚' AS nick_name, '' AS en_name, '104408' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104409' AS user_name, '王佩祥' AS nick_name, '' AS en_name, '104409' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104410' AS user_name, '邓波' AS nick_name, '' AS en_name, '104410' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104413' AS user_name, '张锦文' AS nick_name, '' AS en_name, '104413' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104414' AS user_name, '杨文军' AS nick_name, '' AS en_name, '104414' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104415' AS user_name, '韦少君' AS nick_name, '' AS en_name, '104415' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104417' AS user_name, '任锡胜' AS nick_name, '' AS en_name, '104417' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104418' AS user_name, '黄木旺' AS nick_name, '' AS en_name, '104418' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104421' AS user_name, '黄龙' AS nick_name, '' AS en_name, '104421' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104422' AS user_name, '魏亮' AS nick_name, '' AS en_name, '104422' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104424' AS user_name, '蓝凯鑫' AS nick_name, '' AS en_name, '104424' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104425' AS user_name, '姚红建' AS nick_name, '' AS en_name, '104425' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104426' AS user_name, '吕阳莉' AS nick_name, '' AS en_name, '104426' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104430' AS user_name, '刘友得' AS nick_name, '' AS en_name, '104430' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104431' AS user_name, '罗道友' AS nick_name, '' AS en_name, '104431' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104432' AS user_name, '吴丹平' AS nick_name, '' AS en_name, '104432' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104434' AS user_name, '孙建华' AS nick_name, '' AS en_name, '104434' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104438' AS user_name, '刘佳明' AS nick_name, '' AS en_name, '104438' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104439' AS user_name, '潘彦祥' AS nick_name, '' AS en_name, '104439' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104441' AS user_name, '刘富才' AS nick_name, '' AS en_name, '104441' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104442' AS user_name, '徐梅钦' AS nick_name, '' AS en_name, '104442' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104447' AS user_name, '李仕民' AS nick_name, '' AS en_name, '104447' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104449' AS user_name, '张中国' AS nick_name, '' AS en_name, '104449' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104452' AS user_name, '高文杰' AS nick_name, '' AS en_name, '104452' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104454' AS user_name, '廖福平' AS nick_name, '' AS en_name, '104454' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104455' AS user_name, '郭森燕' AS nick_name, '' AS en_name, '104455' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104456' AS user_name, '余建飞' AS nick_name, '' AS en_name, '104456' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104457' AS user_name, '柳英虎' AS nick_name, '' AS en_name, '104457' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104459' AS user_name, '陈金福' AS nick_name, '' AS en_name, '104459' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104460' AS user_name, '邱榆强' AS nick_name, '' AS en_name, '104460' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104461' AS user_name, '罗远强' AS nick_name, '' AS en_name, '104461' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104464' AS user_name, '庄武阳' AS nick_name, '' AS en_name, '104464' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104466' AS user_name, '刘良文' AS nick_name, '' AS en_name, '104466' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104472' AS user_name, '何文静' AS nick_name, '' AS en_name, '104472' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104485' AS user_name, '汤洋' AS nick_name, '' AS en_name, '104485' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104487' AS user_name, '刘艳梅' AS nick_name, '' AS en_name, '104487' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104488' AS user_name, '王效伟' AS nick_name, '' AS en_name, '104488' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104489' AS user_name, '孙瞳' AS nick_name, '' AS en_name, '104489' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104490' AS user_name, '陈贤超' AS nick_name, '' AS en_name, '104490' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104497' AS user_name, '曾均平' AS nick_name, '' AS en_name, '104497' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104507' AS user_name, '谢群' AS nick_name, '' AS en_name, '104507' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104521' AS user_name, '黄福均' AS nick_name, '' AS en_name, '104521' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104523' AS user_name, '谢水胜' AS nick_name, '' AS en_name, '104523' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104532' AS user_name, '朱成若' AS nick_name, '' AS en_name, '104532' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104533' AS user_name, '邓建新' AS nick_name, '' AS en_name, '104533' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104535' AS user_name, '艾可佳' AS nick_name, '' AS en_name, '104535' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104538' AS user_name, '蔡盛岭' AS nick_name, '' AS en_name, '104538' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104539' AS user_name, '郭建兵' AS nick_name, '' AS en_name, '104539' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104541' AS user_name, '王平' AS nick_name, '' AS en_name, '104541' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104542' AS user_name, '金科佑' AS nick_name, '' AS en_name, '104542' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104545' AS user_name, '宦吉兵' AS nick_name, '' AS en_name, '104545' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104546' AS user_name, '熊刚' AS nick_name, '' AS en_name, '104546' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104547' AS user_name, '何纳新' AS nick_name, '' AS en_name, '104547' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104548' AS user_name, '杨思虹' AS nick_name, '' AS en_name, '104548' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104549' AS user_name, '吴成芬' AS nick_name, '' AS en_name, '104549' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104551' AS user_name, '谢星星' AS nick_name, '' AS en_name, '104551' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104553' AS user_name, '林三毛' AS nick_name, '' AS en_name, '104553' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104554' AS user_name, '龙成汉' AS nick_name, '' AS en_name, '104554' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104555' AS user_name, '汤德喜' AS nick_name, '' AS en_name, '104555' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104556' AS user_name, '肖传能' AS nick_name, '' AS en_name, '104556' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104557' AS user_name, '鲍棉珠' AS nick_name, '' AS en_name, '104557' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104558' AS user_name, '吴官庆' AS nick_name, '' AS en_name, '104558' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104559' AS user_name, '罗文斌' AS nick_name, '' AS en_name, '104559' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104561' AS user_name, '李宁' AS nick_name, '' AS en_name, '104561' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104563' AS user_name, '谭刘彪' AS nick_name, '' AS en_name, '104563' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104564' AS user_name, '孙伟维' AS nick_name, '' AS en_name, '104564' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104565' AS user_name, '苏生权' AS nick_name, '' AS en_name, '104565' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104566' AS user_name, '杨红梅' AS nick_name, '' AS en_name, '104566' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104567' AS user_name, '黄国颂' AS nick_name, '' AS en_name, '104567' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104568' AS user_name, '陈建新' AS nick_name, '' AS en_name, '104568' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104570' AS user_name, '龙瑞海' AS nick_name, '' AS en_name, '104570' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104571' AS user_name, '梁会会' AS nick_name, '' AS en_name, '104571' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104573' AS user_name, '欧阳景明' AS nick_name, '' AS en_name, '104573' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
) t
WHERE NOT EXISTS (SELECT 1 FROM sys_user u WHERE u.user_name = t.user_name);
INSERT INTO sys_user (user_name, nick_name, en_name, emp_no, password, user_type, status, del_flag, create_by, create_time)
SELECT t.user_name, t.nick_name, t.en_name, t.emp_no, t.password, '00', '0', '0', 'pbsbpm-sync', NOW()
FROM (
  SELECT '104574' AS user_name, '雷南' AS nick_name, '' AS en_name, '104574' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104575' AS user_name, '董兰均' AS nick_name, '' AS en_name, '104575' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104576' AS user_name, '郭东方' AS nick_name, '' AS en_name, '104576' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104579' AS user_name, '朱海军' AS nick_name, '' AS en_name, '104579' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104583' AS user_name, '黄乾喜' AS nick_name, '' AS en_name, '104583' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104584' AS user_name, '何龙龙' AS nick_name, '' AS en_name, '104584' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104586' AS user_name, '罗文斌' AS nick_name, '' AS en_name, '104586' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104588' AS user_name, '黄先锋' AS nick_name, '' AS en_name, '104588' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104589' AS user_name, '熊万' AS nick_name, '' AS en_name, '104589' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104590' AS user_name, '陈兴旺' AS nick_name, '' AS en_name, '104590' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104591' AS user_name, '唐爱平' AS nick_name, '' AS en_name, '104591' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104592' AS user_name, '杨浩康' AS nick_name, '' AS en_name, '104592' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104593' AS user_name, '赖波' AS nick_name, '' AS en_name, '104593' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104594' AS user_name, '谷志勇' AS nick_name, '' AS en_name, '104594' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104595' AS user_name, '苏锋' AS nick_name, '' AS en_name, '104595' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104596' AS user_name, '马吉轰' AS nick_name, '' AS en_name, '104596' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104597' AS user_name, '孙楠楠' AS nick_name, '' AS en_name, '104597' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104598' AS user_name, '胡小平' AS nick_name, '' AS en_name, '104598' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104599' AS user_name, '潘海林' AS nick_name, '' AS en_name, '104599' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104600' AS user_name, '吴进' AS nick_name, '' AS en_name, '104600' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104603' AS user_name, '龚志伟' AS nick_name, '' AS en_name, '104603' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104604' AS user_name, '林舜晓' AS nick_name, '' AS en_name, '104604' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104606' AS user_name, '吕红霞' AS nick_name, '' AS en_name, '104606' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104609' AS user_name, '严思华' AS nick_name, '' AS en_name, '104609' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104610' AS user_name, '李星宇' AS nick_name, '' AS en_name, '104610' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104611' AS user_name, '朱彰财' AS nick_name, '' AS en_name, '104611' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104612' AS user_name, '郭继国' AS nick_name, '' AS en_name, '104612' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104613' AS user_name, '郭刚' AS nick_name, '' AS en_name, '104613' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104615' AS user_name, '武磊' AS nick_name, '' AS en_name, '104615' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104616' AS user_name, '胡正强' AS nick_name, '' AS en_name, '104616' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104618' AS user_name, '邓天振' AS nick_name, '' AS en_name, '104618' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104619' AS user_name, '龚德田' AS nick_name, '' AS en_name, '104619' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104621' AS user_name, '覃忠德' AS nick_name, '' AS en_name, '104621' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104622' AS user_name, '李刚平' AS nick_name, '' AS en_name, '104622' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104625' AS user_name, '方建峰' AS nick_name, '' AS en_name, '104625' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104628' AS user_name, '周文明' AS nick_name, '' AS en_name, '104628' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104629' AS user_name, '廖冬秀' AS nick_name, '' AS en_name, '104629' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104630' AS user_name, '郭付林' AS nick_name, '' AS en_name, '104630' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104631' AS user_name, '李平' AS nick_name, '' AS en_name, '104631' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104632' AS user_name, '卢玉清' AS nick_name, '' AS en_name, '104632' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104633' AS user_name, '彭辉' AS nick_name, '' AS en_name, '104633' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104634' AS user_name, '邵星辉' AS nick_name, '' AS en_name, '104634' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104636' AS user_name, '李明洋' AS nick_name, '' AS en_name, '104636' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104638' AS user_name, '魏美华' AS nick_name, '' AS en_name, '104638' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104643' AS user_name, '吴春林' AS nick_name, '' AS en_name, '104643' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104658' AS user_name, '李定明' AS nick_name, '' AS en_name, '104658' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104662' AS user_name, '钟晓' AS nick_name, '' AS en_name, '104662' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104670' AS user_name, '尹军华' AS nick_name, '' AS en_name, '104670' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104671' AS user_name, '李彬' AS nick_name, 'Ben' AS en_name, '104671' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104672' AS user_name, '李晓' AS nick_name, '' AS en_name, '104672' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104673' AS user_name, '王雅逸' AS nick_name, '' AS en_name, '104673' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104674' AS user_name, '张玉莹' AS nick_name, '' AS en_name, '104674' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104675' AS user_name, '刘洋' AS nick_name, '' AS en_name, '104675' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104676' AS user_name, '邹帆' AS nick_name, '' AS en_name, '104676' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104677' AS user_name, '陈晓诘' AS nick_name, '' AS en_name, '104677' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104678' AS user_name, '王宏瑶' AS nick_name, '' AS en_name, '104678' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104679' AS user_name, '李纤云' AS nick_name, '' AS en_name, '104679' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104681' AS user_name, '熊韦唯' AS nick_name, '' AS en_name, '104681' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104682' AS user_name, '何婉月' AS nick_name, '' AS en_name, '104682' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104685' AS user_name, '阚亚洁' AS nick_name, '' AS en_name, '104685' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104686' AS user_name, '李小飞' AS nick_name, '' AS en_name, '104686' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104688' AS user_name, '段美玉' AS nick_name, '' AS en_name, '104688' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104690' AS user_name, '刘长梅' AS nick_name, '' AS en_name, '104690' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104692' AS user_name, '陆娜娜' AS nick_name, '' AS en_name, '104692' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104693' AS user_name, '邵志平' AS nick_name, '' AS en_name, '104693' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104694' AS user_name, '李红燕' AS nick_name, '' AS en_name, '104694' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104696' AS user_name, '张纯' AS nick_name, '' AS en_name, '104696' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104697' AS user_name, '姜岳林' AS nick_name, '' AS en_name, '104697' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104698' AS user_name, '杨霞' AS nick_name, '' AS en_name, '104698' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104700' AS user_name, '郑金泽' AS nick_name, '' AS en_name, '104700' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104701' AS user_name, '赵东芬' AS nick_name, '' AS en_name, '104701' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104702' AS user_name, '刘文歧' AS nick_name, '' AS en_name, '104702' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104704' AS user_name, '何智洁' AS nick_name, '' AS en_name, '104704' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104705' AS user_name, '向蓉' AS nick_name, '' AS en_name, '104705' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104707' AS user_name, '胡新保' AS nick_name, '' AS en_name, '104707' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104710' AS user_name, '庄簪妹' AS nick_name, '' AS en_name, '104710' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104711' AS user_name, '谢鸿渠' AS nick_name, '' AS en_name, '104711' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104712' AS user_name, '张梓锋' AS nick_name, '' AS en_name, '104712' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104716' AS user_name, '何文导' AS nick_name, '' AS en_name, '104716' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104721' AS user_name, '李强' AS nick_name, '' AS en_name, '104721' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104754' AS user_name, '王灵花' AS nick_name, '' AS en_name, '104754' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104762' AS user_name, '辛国勇' AS nick_name, '' AS en_name, '104762' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104763' AS user_name, '邹胜艳' AS nick_name, '' AS en_name, '104763' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104765' AS user_name, '黄中丽' AS nick_name, '' AS en_name, '104765' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104766' AS user_name, '周维' AS nick_name, '' AS en_name, '104766' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104767' AS user_name, '李娟' AS nick_name, '' AS en_name, '104767' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104768' AS user_name, '吴凡' AS nick_name, '' AS en_name, '104768' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104769' AS user_name, '游力' AS nick_name, '' AS en_name, '104769' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104770' AS user_name, '马楠' AS nick_name, '' AS en_name, '104770' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104771' AS user_name, '陈晓婷' AS nick_name, '' AS en_name, '104771' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104772' AS user_name, '曾兵兵' AS nick_name, '' AS en_name, '104772' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104773' AS user_name, '李旭萍' AS nick_name, '' AS en_name, '104773' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104779' AS user_name, '陈雪' AS nick_name, '' AS en_name, '104779' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104780' AS user_name, '顾伟' AS nick_name, '' AS en_name, '104780' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104781' AS user_name, '汪茂华' AS nick_name, '' AS en_name, '104781' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104782' AS user_name, '陈贵菊' AS nick_name, '' AS en_name, '104782' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104783' AS user_name, '林静' AS nick_name, '' AS en_name, '104783' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104784' AS user_name, '刘雪' AS nick_name, '' AS en_name, '104784' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104785' AS user_name, '袁科' AS nick_name, '' AS en_name, '104785' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104786' AS user_name, '朱黔' AS nick_name, '' AS en_name, '104786' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
) t
WHERE NOT EXISTS (SELECT 1 FROM sys_user u WHERE u.user_name = t.user_name);
INSERT INTO sys_user (user_name, nick_name, en_name, emp_no, password, user_type, status, del_flag, create_by, create_time)
SELECT t.user_name, t.nick_name, t.en_name, t.emp_no, t.password, '00', '0', '0', 'pbsbpm-sync', NOW()
FROM (
  SELECT '104787' AS user_name, '郭路' AS nick_name, '' AS en_name, '104787' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104788' AS user_name, '徐元英' AS nick_name, '' AS en_name, '104788' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104789' AS user_name, '周美霞' AS nick_name, '' AS en_name, '104789' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104790' AS user_name, '陈荣飞' AS nick_name, '' AS en_name, '104790' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104791' AS user_name, '代旭' AS nick_name, '' AS en_name, '104791' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104792' AS user_name, '黄玺力' AS nick_name, '' AS en_name, '104792' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104795' AS user_name, '林基宇' AS nick_name, '' AS en_name, '104795' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104805' AS user_name, '倪燕婷' AS nick_name, '' AS en_name, '104805' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104813' AS user_name, '罗娟' AS nick_name, '' AS en_name, '104813' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104814' AS user_name, '赵金红' AS nick_name, '' AS en_name, '104814' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104815' AS user_name, '马春义' AS nick_name, '' AS en_name, '104815' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104816' AS user_name, '李秀玲' AS nick_name, '' AS en_name, '104816' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104817' AS user_name, '解海洋' AS nick_name, '' AS en_name, '104817' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104828' AS user_name, '叶猛' AS nick_name, '' AS en_name, '104828' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104925' AS user_name, '姚永力' AS nick_name, '' AS en_name, '104925' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104926' AS user_name, '刘晓军' AS nick_name, '' AS en_name, '104926' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '1049261' AS user_name, '测试账号' AS nick_name, '' AS en_name, '1049261' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104927' AS user_name, '颜胜' AS nick_name, '' AS en_name, '104927' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104928' AS user_name, '宣亚垒' AS nick_name, '' AS en_name, '104928' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104929' AS user_name, '陈姝' AS nick_name, '' AS en_name, '104929' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104932' AS user_name, '曹恒强' AS nick_name, '' AS en_name, '104932' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104933' AS user_name, '贾兆东' AS nick_name, '' AS en_name, '104933' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104934' AS user_name, '欧阳友春' AS nick_name, '' AS en_name, '104934' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104935' AS user_name, '卢道俊' AS nick_name, '' AS en_name, '104935' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104936' AS user_name, '周蓉' AS nick_name, '' AS en_name, '104936' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104938' AS user_name, '温新莲' AS nick_name, '' AS en_name, '104938' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104939' AS user_name, '徐秀霞' AS nick_name, '' AS en_name, '104939' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104940' AS user_name, '曾祥华' AS nick_name, '' AS en_name, '104940' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104942' AS user_name, '李枝芳' AS nick_name, '' AS en_name, '104942' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104943' AS user_name, '桑利娜' AS nick_name, '' AS en_name, '104943' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104944' AS user_name, '马开芬' AS nick_name, '' AS en_name, '104944' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104945' AS user_name, '温清堂' AS nick_name, '' AS en_name, '104945' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104950' AS user_name, '李武达' AS nick_name, '' AS en_name, '104950' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104951' AS user_name, '张高洁' AS nick_name, '' AS en_name, '104951' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104952' AS user_name, '林丽珠' AS nick_name, '' AS en_name, '104952' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104955' AS user_name, '赵国胜' AS nick_name, '' AS en_name, '104955' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '104964' AS user_name, '李宁' AS nick_name, '' AS en_name, '104964' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '105058' AS user_name, '侯世杰' AS nick_name, '' AS en_name, '105058' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '105103' AS user_name, '徐敏达' AS nick_name, '' AS en_name, '105103' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '105105' AS user_name, '周丽娜' AS nick_name, '' AS en_name, '105105' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '105106' AS user_name, '262136' AS nick_name, '' AS en_name, '105106' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '105107' AS user_name, '谢东' AS nick_name, '' AS en_name, '105107' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '105108' AS user_name, '张永学' AS nick_name, '' AS en_name, '105108' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '105237' AS user_name, '王博' AS nick_name, '' AS en_name, '105237' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '105238' AS user_name, '王五' AS nick_name, '' AS en_name, '105238' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '105239' AS user_name, '杨六' AS nick_name, '' AS en_name, '105239' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '105245' AS user_name, '柯国连' AS nick_name, '' AS en_name, '105245' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '105465' AS user_name, '张娟' AS nick_name, '' AS en_name, '105465' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '105503' AS user_name, '陆继' AS nick_name, '' AS en_name, '105503' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '105506' AS user_name, '邹道贵' AS nick_name, '' AS en_name, '105506' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '105549' AS user_name, '诸葛瑞飞' AS nick_name, '' AS en_name, '105549' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '105690' AS user_name, '方敬民' AS nick_name, '' AS en_name, '105690' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '105698' AS user_name, '武兴林' AS nick_name, '' AS en_name, '105698' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '10569810' AS user_name, '武测试' AS nick_name, '' AS en_name, '10569810' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '105708' AS user_name, '李建文' AS nick_name, '' AS en_name, '105708' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '105895' AS user_name, '345' AS nick_name, '' AS en_name, '105895' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '105990' AS user_name, '谌瑶' AS nick_name, '' AS en_name, '105990' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '106000' AS user_name, '张1' AS nick_name, '' AS en_name, '106000' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '106404' AS user_name, '刘双双' AS nick_name, '' AS en_name, '106404' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '106405' AS user_name, '申娟' AS nick_name, '' AS en_name, '106405' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '106810' AS user_name, '郁燕玲' AS nick_name, '' AS en_name, '106810' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '107578' AS user_name, '王兰洪' AS nick_name, '' AS en_name, '107578' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '107656' AS user_name, '罗巧君' AS nick_name, '' AS en_name, '107656' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '107659' AS user_name, '陈秋诚' AS nick_name, '' AS en_name, '107659' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '107660' AS user_name, '章朝国栋' AS nick_name, '' AS en_name, '107660' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '107745' AS user_name, '刘卓思' AS nick_name, '' AS en_name, '107745' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '108100' AS user_name, '孙良泽' AS nick_name, '' AS en_name, '108100' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '108101' AS user_name, '曾志鹏' AS nick_name, '' AS en_name, '108101' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '108190' AS user_name, '马云翔' AS nick_name, '' AS en_name, '108190' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '108431' AS user_name, '蔡东媛' AS nick_name, '' AS en_name, '108431' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '1085241' AS user_name, '345235' AS nick_name, '' AS en_name, '1085241' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '108563' AS user_name, '吉昌林' AS nick_name, '' AS en_name, '108563' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '1085698' AS user_name, '456' AS nick_name, '' AS en_name, '1085698' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '108881' AS user_name, '唐方强' AS nick_name, '' AS en_name, '108881' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '108975' AS user_name, '升五' AS nick_name, '' AS en_name, '108975' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '108996' AS user_name, '郑爱民' AS nick_name, '' AS en_name, '108996' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '108999' AS user_name, '张总' AS nick_name, '' AS en_name, '108999' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '109054' AS user_name, '周靖' AS nick_name, '' AS en_name, '109054' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '109254' AS user_name, '高盼' AS nick_name, '' AS en_name, '109254' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '109256' AS user_name, '张静榆' AS nick_name, '' AS en_name, '109256' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '109299' AS user_name, '韦仁杰' AS nick_name, '' AS en_name, '109299' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '109315' AS user_name, '宁秀媛' AS nick_name, '' AS en_name, '109315' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '109759' AS user_name, '潘燕燕' AS nick_name, '' AS en_name, '109759' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '109803' AS user_name, '罗婷' AS nick_name, '' AS en_name, '109803' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '109868' AS user_name, '升水' AS nick_name, '' AS en_name, '109868' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '109876' AS user_name, '升六' AS nick_name, '' AS en_name, '109876' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '109898' AS user_name, '234' AS nick_name, '' AS en_name, '109898' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '109899' AS user_name, 'Chen' AS nick_name, '' AS en_name, '109899' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '109932' AS user_name, '吴传峰' AS nick_name, '' AS en_name, '109932' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '109999' AS user_name, '1' AS nick_name, '' AS en_name, '109999' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '11' AS user_name, '李11' AS nick_name, '' AS en_name, '11' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '110001' AS user_name, '王某某' AS nick_name, '' AS en_name, '110001' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '110002' AS user_name, '1' AS nick_name, '' AS en_name, '110002' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '110005' AS user_name, '1' AS nick_name, '' AS en_name, '110005' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '110011' AS user_name, '钱虹远' AS nick_name, '' AS en_name, '110011' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '110033' AS user_name, '扈拥军' AS nick_name, '' AS en_name, '110033' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '110110' AS user_name, '王小辉' AS nick_name, '' AS en_name, '110110' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '110298' AS user_name, '印静' AS nick_name, '' AS en_name, '110298' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '110334' AS user_name, '贾峰' AS nick_name, '' AS en_name, '110334' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '110377' AS user_name, '朱丽冰' AS nick_name, '' AS en_name, '110377' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
) t
WHERE NOT EXISTS (SELECT 1 FROM sys_user u WHERE u.user_name = t.user_name);
INSERT INTO sys_user (user_name, nick_name, en_name, emp_no, password, user_type, status, del_flag, create_by, create_time)
SELECT t.user_name, t.nick_name, t.en_name, t.emp_no, t.password, '00', '0', '0', 'pbsbpm-sync', NOW()
FROM (
  SELECT '110416' AS user_name, '刘尔含' AS nick_name, '' AS en_name, '110416' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '110435' AS user_name, '马楠' AS nick_name, '' AS en_name, '110435' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '110444' AS user_name, '和文东' AS nick_name, '' AS en_name, '110444' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '110507' AS user_name, '叶雯睿' AS nick_name, '' AS en_name, '110507' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '110604' AS user_name, '凌宏进' AS nick_name, '' AS en_name, '110604' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '110658' AS user_name, '刘松林' AS nick_name, '' AS en_name, '110658' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '110704' AS user_name, '凌华健' AS nick_name, '' AS en_name, '110704' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '110787' AS user_name, '汪枫' AS nick_name, '' AS en_name, '110787' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '110793' AS user_name, '莫文杰' AS nick_name, '' AS en_name, '110793' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '110818' AS user_name, '张琳洁' AS nick_name, '' AS en_name, '110818' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '111' AS user_name, '张三' AS nick_name, '' AS en_name, '111' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '111012' AS user_name, '陈仕斌' AS nick_name, '' AS en_name, '111012' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '111016' AS user_name, '朱军' AS nick_name, '' AS en_name, '111016' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '111026' AS user_name, '李锦华' AS nick_name, '' AS en_name, '111026' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '111091' AS user_name, '蔡明清' AS nick_name, '' AS en_name, '111091' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '111111' AS user_name, '12121' AS nick_name, '' AS en_name, '111111' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '111183' AS user_name, '黄小荣' AS nick_name, '' AS en_name, '111183' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '111417' AS user_name, '郑嘉俊' AS nick_name, '' AS en_name, '111417' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '112022' AS user_name, '张倩倩' AS nick_name, '' AS en_name, '112022' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '12' AS user_name, '李12' AS nick_name, '' AS en_name, '12' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '1213123' AS user_name, 'test' AS nick_name, '' AS en_name, '1213123' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '123456' AS user_name, '李1' AS nick_name, '' AS en_name, '123456' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '1235555' AS user_name, '宁七七' AS nick_name, '' AS en_name, '1235555' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '123564' AS user_name, '张亚10' AS nick_name, '' AS en_name, '123564' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '13' AS user_name, '李13' AS nick_name, '' AS en_name, '13' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '14' AS user_name, '李14' AS nick_name, '' AS en_name, '14' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '152458' AS user_name, '王文' AS nick_name, '' AS en_name, '152458' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '155555' AS user_name, '张三营' AS nick_name, '' AS en_name, '155555' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '17' AS user_name, '李17' AS nick_name, '' AS en_name, '17' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '180134' AS user_name, '黄靖榆' AS nick_name, '' AS en_name, '180134' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '180177' AS user_name, '詹惠琴' AS nick_name, '' AS en_name, '180177' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '180184' AS user_name, '李伟珍' AS nick_name, '' AS en_name, '180184' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '180221' AS user_name, '代辉' AS nick_name, '' AS en_name, '180221' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '190009' AS user_name, '丁志远' AS nick_name, '' AS en_name, '190009' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '190175' AS user_name, '刘玲' AS nick_name, '' AS en_name, '190175' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '190179' AS user_name, '于雷' AS nick_name, '' AS en_name, '190179' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '190212' AS user_name, '胡利锋' AS nick_name, '' AS en_name, '190212' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '190238' AS user_name, '刘媛媛' AS nick_name, '' AS en_name, '190238' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '199100' AS user_name, '李莉' AS nick_name, '' AS en_name, '199100' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '199999' AS user_name, '将某某' AS nick_name, '' AS en_name, '199999' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '2' AS user_name, '李2' AS nick_name, '' AS en_name, '2' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '200032' AS user_name, '吴培钦' AS nick_name, '' AS en_name, '200032' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '200040' AS user_name, '王鹏' AS nick_name, '' AS en_name, '200040' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '200041' AS user_name, '陈书' AS nick_name, '' AS en_name, '200041' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '200043' AS user_name, '李娜' AS nick_name, '' AS en_name, '200043' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '200147' AS user_name, '王娈玲' AS nick_name, '' AS en_name, '200147' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '200148' AS user_name, '许冰' AS nick_name, '' AS en_name, '200148' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '200150' AS user_name, '陈红玲' AS nick_name, '' AS en_name, '200150' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '200182' AS user_name, '段慧君' AS nick_name, '' AS en_name, '200182' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '201347' AS user_name, '雅丽' AS nick_name, '' AS en_name, '201347' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '20134743' AS user_name, '黑泽' AS nick_name, '' AS en_name, '20134743' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '20181102' AS user_name, '123' AS nick_name, '' AS en_name, '20181102' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '20181111' AS user_name, '123' AS nick_name, '' AS en_name, '20181111' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '210021' AS user_name, '肖情' AS nick_name, '' AS en_name, '210021' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '210044' AS user_name, '张伦嘉' AS nick_name, '' AS en_name, '210044' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '210048' AS user_name, '陈萌' AS nick_name, '' AS en_name, '210048' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '210062' AS user_name, '张建君' AS nick_name, '' AS en_name, '210062' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '210063' AS user_name, '韦尊彬' AS nick_name, '' AS en_name, '210063' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '220040' AS user_name, '朱明葵' AS nick_name, '' AS en_name, '220040' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '220215' AS user_name, '吴迪' AS nick_name, '' AS en_name, '220215' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '222222' AS user_name, '121' AS nick_name, '' AS en_name, '222222' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '230001' AS user_name, '马惠婷' AS nick_name, '' AS en_name, '230001' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '230038' AS user_name, '季艳萍' AS nick_name, '' AS en_name, '230038' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '230040' AS user_name, '李蔓婷' AS nick_name, '' AS en_name, '230040' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '230051' AS user_name, '胡园' AS nick_name, '' AS en_name, '230051' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '230222' AS user_name, '李蓉' AS nick_name, '' AS en_name, '230222' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '240034' AS user_name, '黄智贤' AS nick_name, '' AS en_name, '240034' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '240060' AS user_name, '蔡展鹏' AS nick_name, '' AS en_name, '240060' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '240160' AS user_name, '刘荣欣' AS nick_name, '' AS en_name, '240160' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '240161' AS user_name, '姚奕涵' AS nick_name, '' AS en_name, '240161' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '240170' AS user_name, '田武凯' AS nick_name, '' AS en_name, '240170' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '250104' AS user_name, '杨松' AS nick_name, '' AS en_name, '250104' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '250128' AS user_name, '胡欢' AS nick_name, '' AS en_name, '250128' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '3' AS user_name, '李3' AS nick_name, '' AS en_name, '3' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '4' AS user_name, '李4' AS nick_name, '' AS en_name, '4' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '5' AS user_name, '李5' AS nick_name, '' AS en_name, '5' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '567' AS user_name, '666' AS nick_name, '' AS en_name, '567' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '6' AS user_name, '李6' AS nick_name, '' AS en_name, '6' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '7' AS user_name, '李7' AS nick_name, '' AS en_name, '7' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '78978' AS user_name, '789' AS nick_name, '' AS en_name, '78978' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '8' AS user_name, '李8' AS nick_name, '' AS en_name, '8' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '88888' AS user_name, 'PP1' AS nick_name, '' AS en_name, '88888' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '888888' AS user_name, '高盼' AS nick_name, '' AS en_name, '888888' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT '9' AS user_name, '李9' AS nick_name, '' AS en_name, '9' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT 't-zhangxi' AS user_name, '测试张希' AS nick_name, '' AS en_name, 't-zhangxi' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT 'test-ss32705' AS user_name, '小二' AS nick_name, '' AS en_name, 'test-ss32705' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT 'test02' AS user_name, '流程管理员' AS nick_name, '' AS en_name, 'test02' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT 'test05' AS user_name, '管理元' AS nick_name, '' AS en_name, 'test05' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT 'weblogic' AS user_name, 'BPM管理员' AS nick_name, '' AS en_name, 'weblogic' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT 'z100014' AS user_name, '宗宏波' AS nick_name, '' AS en_name, 'z100014' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT 'z110065' AS user_name, '吴勇军' AS nick_name, '' AS en_name, 'z110065' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT 'z22113' AS user_name, '袁水姣' AS nick_name, '' AS en_name, 'z22113' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT 'z22114' AS user_name, '郭云峰' AS nick_name, '' AS en_name, 'z22114' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT 'z22115' AS user_name, '张三' AS nick_name, '' AS en_name, 'z22115' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT 'z22119' AS user_name, '王二' AS nick_name, '' AS en_name, 'z22119' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT 'z22120' AS user_name, '王二二' AS nick_name, '' AS en_name, 'z22120' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT 'z22121' AS user_name, '王三' AS nick_name, '' AS en_name, 'z22121' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
  UNION ALL
  SELECT 'z22122' AS user_name, '王四' AS nick_name, '' AS en_name, 'z22122' AS emp_no, '$2a$10$NNKE.4Oa8ob.ixeWP9Vvvy9GRkgrA5KxAufIFze6jJ.ynD/IkVGH6' AS password
) t
WHERE NOT EXISTS (SELECT 1 FROM sys_user u WHERE u.user_name = t.user_name);
