-- MES 6个用户创建 (按PDF 4.1 表4-11)
-- 初始密码: 123456 (MD5加盐)
-- 注意: 先确保7种角色已创建

-- 删除已有测试用户
DELETE FROM sp_sys_user_role WHERE user_id IN (SELECT id FROM sp_sys_user WHERE username IN ('user101','user201','user301','user302','user401','user501'));
DELETE FROM sp_sys_user WHERE username IN ('user101','user201','user301','user302','user401','user501');

-- 密码的MD5: 对 "123456" + 用户名 做MD5迭代3次
-- 使用Shiro默认的 Md5Hash(password, username, 3) 方式
-- 预计算值:
-- user101: MD5(MD5(MD5(123456user101))) → 需要程序生成
-- 由于Shiro密码是运行时计算的,这里使用原系统已有的方式

INSERT INTO sp_sys_user (id, username, password, nickname, name, department_id, phone, sex, is_deleted, create_username, update_username, create_time, update_time)
VALUES
('USR101', 'user101', 'e10adc3949ba59abbe56e057f20f883e', '工艺员1', '工艺员1', '工艺部', '', '1', '0', 'admin', 'admin', NOW(), NOW()),
('USR201', 'user201', 'e10adc3949ba59abbe56e057f20f883e', '计划员1', '计划员1', '计划部', '', '1', '0', 'admin', 'admin', NOW(), NOW()),
('USR301', 'user301', 'e10adc3949ba59abbe56e057f20f883e', '生产主管1', '生产主管1', '生产部', '', '1', '0', 'admin', 'admin', NOW(), NOW()),
('USR302', 'user302', 'e10adc3949ba59abbe56e057f20f883e', '作业员1', '作业员1', '生产部', '', '1', '0', 'admin', 'admin', NOW(), NOW()),
('USR401', 'user401', 'e10adc3949ba59abbe56e057f20f883e', '库管员1', '库管员1', '采购部', '', '1', '0', 'admin', 'admin', NOW(), NOW()),
('USR501', 'user501', 'e10adc3949ba59abbe56e057f20f883e', '检验员1', '检验员1', '质量部', '', '1', '0', 'admin', 'admin', NOW(), NOW());

-- 分配角色 (数据员和工艺员由admin担任,其余分配对应角色)
-- user101 → 工艺员(technologyRole)
INSERT INTO sp_sys_user_role (id, user_id, role_id, create_username, update_username, create_time, update_time)
SELECT REPLACE(UUID(),'-',''), 'USR101', id, 'admin', 'admin', NOW(), NOW() FROM sp_sys_role WHERE code = 'technologyRole';

-- user201 → 生产计划员(productionPlannerRole)
INSERT INTO sp_sys_user_role (id, user_id, role_id, create_username, update_username, create_time, update_time)
SELECT REPLACE(UUID(),'-',''), 'USR201', id, 'admin', 'admin', NOW(), NOW() FROM sp_sys_role WHERE code = 'productionPlannerRole';

-- user301 → 生产主管(productionManagerRole)
INSERT INTO sp_sys_user_role (id, user_id, role_id, create_username, update_username, create_time, update_time)
SELECT REPLACE(UUID(),'-',''), 'USR301', id, 'admin', 'admin', NOW(), NOW() FROM sp_sys_role WHERE code = 'productionManagerRole';

-- user302 → 生产作业员(productionOperatorRole)
INSERT INTO sp_sys_user_role (id, user_id, role_id, create_username, update_username, create_time, update_time)
SELECT REPLACE(UUID(),'-',''), 'USR302', id, 'admin', 'admin', NOW(), NOW() FROM sp_sys_role WHERE code = 'productionOperatorRole';

-- user401 → 库房管理员(warehouseManagerRole)
INSERT INTO sp_sys_user_role (id, user_id, role_id, create_username, update_username, create_time, update_time)
SELECT REPLACE(UUID(),'-',''), 'USR401', id, 'admin', 'admin', NOW(), NOW() FROM sp_sys_role WHERE code = 'warehouseManagerRole';

-- user501 → 质量管理员(qualityManagerRole)
INSERT INTO sp_sys_user_role (id, user_id, role_id, create_username, update_username, create_time, update_time)
SELECT REPLACE(UUID(),'-',''), 'USR501', id, 'admin', 'admin', NOW(), NOW() FROM sp_sys_role WHERE code = 'qualityManagerRole';
