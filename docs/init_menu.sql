-- MES 系统菜单 - 新增4.1-4.7模块菜单项

-- 班组员工定义
INSERT INTO sp_sys_menu (id, code, name, url, parent_id, grade, sort_num, type, permission, icon, descr, create_username, update_username, create_time, update_time)
VALUES ('801', 'team:list', '班组员工定义', '/basedata/team/list-ui', '1', '2', 30, '1', 'basedata:team:list', 'layui-icon-user', '班组员工定义', 'admin', 'admin', NOW(), NOW());

-- 生产设备定义
INSERT INTO sp_sys_menu (id, code, name, url, parent_id, grade, sort_num, type, permission, icon, descr, create_username, update_username, create_time, update_time)
VALUES ('802', 'equipment:list', '生产设备定义', '/basedata/equipment/list-ui', '1', '2', 40, '1', 'basedata:equipment:list', 'layui-icon-set', '生产设备定义', 'admin', 'admin', NOW(), NOW());

-- 编组设备定义
INSERT INTO sp_sys_menu (id, code, name, url, parent_id, grade, sort_num, type, permission, icon, descr, create_username, update_username, create_time, update_time)
VALUES ('803', 'equipmentGroup:list', '编组设备定义', '/basedata/equipment-group/list-ui', '1', '2', 50, '1', 'basedata:equipmentGroup:list', 'layui-icon-set-fill', '编组设备定义', 'admin', 'admin', NOW(), NOW());

-- 加工单元定义
INSERT INTO sp_sys_menu (id, code, name, url, parent_id, grade, sort_num, type, permission, icon, descr, create_username, update_username, create_time, update_time)
VALUES ('804', 'processUnit:list', '加工单元定义', '/basedata/process-unit/list-ui', '1', '2', 60, '1', 'basedata:processUnit:list', 'layui-icon-component', '加工单元定义', 'admin', 'admin', NOW(), NOW());

-- 库房库位定义
INSERT INTO sp_sys_menu (id, code, name, url, parent_id, grade, sort_num, type, permission, icon, descr, create_username, update_username, create_time, update_time)
VALUES ('805', 'warehouse:list', '库房库位定义', '/basedata/warehouse/list-ui', '1', '2', 20, '1', 'basedata:warehouse:list', 'layui-icon-home', '库房库位定义', 'admin', 'admin', NOW(), NOW());

-- 零部件定义 (父菜单: 工艺管理 id=15)
INSERT INTO sp_sys_menu (id, code, name, url, parent_id, grade, sort_num, type, permission, icon, descr, create_username, update_username, create_time, update_time)
VALUES ('806', 'component:list', '零部件定义', '/technology/component/list-ui', '15', '2', 5, '1', 'technology:component:list', 'layui-icon-list', '零部件定义', 'admin', 'admin', NOW(), NOW());

-- 生产计划下发 (父菜单: 计划管理 id=12)
INSERT INTO sp_sys_menu (id, code, name, url, parent_id, grade, sort_num, type, permission, icon, descr, create_username, update_username, create_time, update_time)
VALUES ('807', 'plan:list', '生产计划下发', '/order/plan/list-ui', '12', '2', 10, '1', 'order:plan:list', 'layui-icon-flag', '生产计划下发', 'admin', 'admin', NOW(), NOW());

-- 物料需求计划 (父菜单: 计划管理 id=12)
INSERT INTO sp_sys_menu (id, code, name, url, parent_id, grade, sort_num, type, permission, icon, descr, create_username, update_username, create_time, update_time)
VALUES ('808', 'mrp:list', '物料需求计划', '/order/mrp/list-ui', '12', '2', 20, '1', 'order:mrp:list', 'layui-icon-cart-simple', '物料需求计划(明细)', 'admin', 'admin', NOW(), NOW());

-- 计划入库确认 (父菜单: 库存管理 id=17)
INSERT INTO sp_sys_menu (id, code, name, url, parent_id, grade, sort_num, type, permission, icon, descr, create_username, update_username, create_time, update_time)
VALUES ('809', 'inbound:list', '计划入库确认', '/order/inbound/list-ui', '17', '2', 10, '1', 'order:inbound:list', 'layui-icon-login-wechat', '计划入库确认', 'admin', 'admin', NOW(), NOW());

-- 配套出库确认 (父菜单: 库存管理 id=17)
INSERT INTO sp_sys_menu (id, code, name, url, parent_id, grade, sort_num, type, permission, icon, descr, create_username, update_username, create_time, update_time)
VALUES ('810', 'outbound:list', '配套出库确认', '/order/outbound/list-ui', '17', '2', 20, '1', 'order:outbound:list', 'layui-icon-logout', '配套出库确认', 'admin', 'admin', NOW(), NOW());

-- 质量标准管理 (父菜单: 质量管理 id=16)
INSERT INTO sp_sys_menu (id, code, name, url, parent_id, grade, sort_num, type, permission, icon, descr, create_username, update_username, create_time, update_time)
VALUES ('811', 'quality:list', '质量标准管理', '/basedata/quality/list-ui', '16', '2', 10, '1', 'basedata:quality:list', 'layui-icon-vercode', '质量标准管理', 'admin', 'admin', NOW(), NOW());

-- 生产执行中心 (新建父菜单)
INSERT INTO sp_sys_menu (id, code, name, url, parent_id, grade, sort_num, type, permission, icon, descr, create_username, update_username, create_time, update_time)
VALUES ('18', 'productionExec', '生产执行中心', '#', '1', '1', 80, '0', '', 'layui-icon-play', '生产执行中心', 'admin', 'admin', NOW(), NOW());

-- 员工作业派工
INSERT INTO sp_sys_menu (id, code, name, url, parent_id, grade, sort_num, type, permission, icon, descr, create_username, update_username, create_time, update_time)
VALUES ('812', 'dispatch:list', '员工作业派工', '/order/dispatch/list-ui', '18', '2', 10, '1', 'order:dispatch:list', 'layui-icon-username', '员工作业派工', 'admin', 'admin', NOW(), NOW());

-- 设备作业派工
INSERT INTO sp_sys_menu (id, code, name, url, parent_id, grade, sort_num, type, permission, icon, descr, create_username, update_username, create_time, update_time)
VALUES ('813', 'dispatch:equip', '设备作业派工', '/order/dispatch/equip-list-ui', '18', '2', 20, '1', 'order:dispatch:equip', 'layui-icon-slider', '设备作业派工', 'admin', 'admin', NOW(), NOW());
