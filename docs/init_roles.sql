-- MES 7种角色初始化 + 菜单权限分配
-- 先删除旧数据(如有)
DELETE FROM sp_sys_role_menu WHERE role_id IN ('ROLE001','ROLE002','ROLE003','ROLE004','ROLE005','ROLE006','ROLE007');
DELETE FROM sp_sys_role WHERE id IN ('ROLE001','ROLE002','ROLE003','ROLE004','ROLE005','ROLE006','ROLE007');

-- ======== 创建7种角色 ========
-- 1.数据员 - 基础数据中心
INSERT INTO sp_sys_role (id, name, code, descr, is_deleted, create_username, update_username, create_time, update_time)
VALUES ('ROLE001', '数据员', 'baseDataRole', '享有基础数据中心全部功能菜单', '01', 'admin', 'admin', NOW(), NOW());

-- 2.工艺员 - 产品数据中心(工艺管理+物料管理)
INSERT INTO sp_sys_role (id, name, code, descr, is_deleted, create_username, update_username, create_time, update_time)
VALUES ('ROLE002', '工艺员', 'technologyRole', '享有产品数据中心全部功能菜单', '01', 'admin', 'admin', NOW(), NOW());

-- 3.生产计划员 - 生产计划中心
INSERT INTO sp_sys_role (id, name, code, descr, is_deleted, create_username, update_username, create_time, update_time)
VALUES ('ROLE003', '生产计划员', 'productionPlannerRole', '享有生产计划中心全部功能菜单', '01', 'admin', 'admin', NOW(), NOW());

-- 4.生产主管 - 生产计划中心+设备管理中心
INSERT INTO sp_sys_role (id, name, code, descr, is_deleted, create_username, update_username, create_time, update_time)
VALUES ('ROLE004', '生产主管', 'productionManagerRole', '享有生产计划中心+设备管理中心全部功能菜单', '01', 'admin', 'admin', NOW(), NOW());

-- 5.生产作业员 - 生产执行中心
INSERT INTO sp_sys_role (id, name, code, descr, is_deleted, create_username, update_username, create_time, update_time)
VALUES ('ROLE005', '生产作业员', 'productionOperatorRole', '享有生产执行中心全部功能菜单', '01', 'admin', 'admin', NOW(), NOW());

-- 6.库房管理员 - 库房管理中心
INSERT INTO sp_sys_role (id, name, code, descr, is_deleted, create_username, update_username, create_time, update_time)
VALUES ('ROLE006', '库房管理员', 'warehouseManagerRole', '享有库房管理中心全部功能菜单', '01', 'admin', 'admin', NOW(), NOW());

-- 7.质量管理员 - 质量管理中心
INSERT INTO sp_sys_role (id, name, code, descr, is_deleted, create_username, update_username, create_time, update_time)
VALUES ('ROLE007', '质量管理员', 'qualityManagerRole', '享有质量管理中心全部功能菜单', '01', 'admin', 'admin', NOW(), NOW());

-- ======== 分配菜单权限 ========
-- 函数：获取某个父菜单及其所有子菜单的ID，然后批量插入 sp_sys_role_menu

-- 1.数据员 → 基础数据中心(= 常规管理 id=1 及其所有子孙菜单)
INSERT INTO sp_sys_role_menu (id, role_id, menu_id, create_username, update_username, create_time, update_time)
SELECT REPLACE(UUID(), '-', ''), 'ROLE001', id, 'admin', 'admin', NOW(), NOW()
FROM sp_sys_menu WHERE id IN ('1') OR parent_id = '1'
  OR parent_id IN (SELECT id FROM sp_sys_menu WHERE parent_id = '1');

-- 2.工艺员 → 产品数据中心(= 工艺管理id=15 + 物料管理id=13 及其子菜单)
INSERT INTO sp_sys_role_menu (id, role_id, menu_id, create_username, update_username, create_time, update_time)
SELECT REPLACE(UUID(), '-', ''), 'ROLE002', id, 'admin', 'admin', NOW(), NOW()
FROM sp_sys_menu WHERE id IN ('13','15') OR parent_id IN ('13','15');

-- 3.生产计划员 → 生产计划中心(= 计划管理id=12 及其子菜单)
INSERT INTO sp_sys_role_menu (id, role_id, menu_id, create_username, update_username, create_time, update_time)
SELECT REPLACE(UUID(), '-', ''), 'ROLE003', id, 'admin', 'admin', NOW(), NOW()
FROM sp_sys_menu WHERE id = '12' OR parent_id = '12';

-- 4.生产主管 → 生产计划中心 + 设备管理中心(= 计划管理id=12 + 在制品管理id=16)
INSERT INTO sp_sys_role_menu (id, role_id, menu_id, create_username, update_username, create_time, update_time)
SELECT REPLACE(UUID(), '-', ''), 'ROLE004', id, 'admin', 'admin', NOW(), NOW()
FROM sp_sys_menu WHERE id IN ('12','16') OR parent_id IN ('12','16');

-- 5.生产作业员 → 生产执行中心(id=18)
INSERT INTO sp_sys_role_menu (id, role_id, menu_id, create_username, update_username, create_time, update_time)
SELECT REPLACE(UUID(), '-', ''), 'ROLE005', id, 'admin', 'admin', NOW(), NOW()
FROM sp_sys_menu WHERE id = '18' OR parent_id = '18';

-- 6.库房管理员 → 库房管理中心(= 黑科数字孪生id=17 及其子菜单)
INSERT INTO sp_sys_role_menu (id, role_id, menu_id, create_username, update_username, create_time, update_time)
SELECT REPLACE(UUID(), '-', ''), 'ROLE006', id, 'admin', 'admin', NOW(), NOW()
FROM sp_sys_menu WHERE id = '17' OR parent_id = '17';

-- 7.质量管理员 → 质量管理中心(= 在制品管理id=16 及其子菜单)
-- (注: 现有菜单无独立质量管理中心,暂映射到在制品管理,后续可调整)
INSERT INTO sp_sys_role_menu (id, role_id, menu_id, create_username, update_username, create_time, update_time)
SELECT REPLACE(UUID(), '-', ''), 'ROLE007', id, 'admin', 'admin', NOW(), NOW()
FROM sp_sys_menu WHERE id = '16' OR parent_id = '16';
