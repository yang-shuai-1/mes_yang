-- ============================================================
-- MES 修复脚本: 添加4.2+4.3 工艺管理模块缺失菜单
-- 执行方式: 在MySQL中执行此SQL，然后重新登录系统
-- 父菜单: 工艺管理 (id=15)
-- ============================================================

-- 1. 产品BOM管理 (如果菜单已存在则更新URL)
INSERT INTO sp_sys_menu (id, code, name, url, parent_id, grade, sort_num, type, permission, icon, descr, create_username, update_username, create_time, update_time)
VALUES ('814', 'bom:list', '产品BOM管理', '/technology/bom/list-ui', '15', '2', 10, '1', 'technology:bom:list', 'layui-icon-template-1', '产品BOM管理 - 创建和管理产品物料清单', 'admin', 'admin', NOW(), NOW())
ON DUPLICATE KEY UPDATE url = '/technology/bom/list-ui', sort_num = 10, name = '产品BOM管理';

-- 2. 工艺流程管理 - BOM层级工序绑定
INSERT INTO sp_sys_menu (id, code, name, url, parent_id, grade, sort_num, type, permission, icon, descr, create_username, update_username, create_time, update_time)
VALUES ('815', 'bomFlow:list', '工艺流程管理', '/technology/bom-node/flow-ui', '15', '2', 20, '1', 'technology:bomFlow:list', 'layui-icon-set', '工艺流程管理 - 为BOM各层级节点绑定工序', 'admin', 'admin', NOW(), NOW())
ON DUPLICATE KEY UPDATE url = '/technology/bom-node/flow-ui', sort_num = 20, name = '工艺流程管理';

-- 3. 工艺内容编制 - SOP作业指导书编制
INSERT INTO sp_sys_menu (id, code, name, url, parent_id, grade, sort_num, type, permission, icon, descr, create_username, update_username, create_time, update_time)
VALUES ('816', 'operContent:list', '工艺内容编制', '/technology/oper-content/list-ui', '15', '2', 30, '1', 'technology:operContent:list', 'layui-icon-edit', '工艺内容编制 - SOP作业指导书编制', 'admin', 'admin', NOW(), NOW())
ON DUPLICATE KEY UPDATE url = '/technology/oper-content/list-ui', sort_num = 30, name = '工艺内容编制';

-- 4. 产品工艺查询 - 查看BOM各节点编制完成状态
INSERT INTO sp_sys_menu (id, code, name, url, parent_id, grade, sort_num, type, permission, icon, descr, create_username, update_username, create_time, update_time)
VALUES ('817', 'operQuery:list', '产品工艺查询', '/technology/oper-query/list-ui', '15', '2', 40, '1', 'technology:operQuery:list', 'layui-icon-about', '产品工艺查询 - 查看BOM各层级编制是否完成', 'admin', 'admin', NOW(), NOW())
ON DUPLICATE KEY UPDATE url = '/technology/oper-query/list-ui', sort_num = 40, name = '产品工艺查询';

-- 5. 给工艺员(ROLE002)授权这4个新菜单
INSERT IGNORE INTO sp_sys_role_menu (id, role_id, menu_id, create_username, update_username, create_time, update_time)
SELECT REPLACE(UUID(), '-', ''), 'ROLE002', '814', 'admin', 'admin', NOW(), NOW();
INSERT IGNORE INTO sp_sys_role_menu (id, role_id, menu_id, create_username, update_username, create_time, update_time)
SELECT REPLACE(UUID(), '-', ''), 'ROLE002', '815', 'admin', 'admin', NOW(), NOW();
INSERT IGNORE INTO sp_sys_role_menu (id, role_id, menu_id, create_username, update_username, create_time, update_time)
SELECT REPLACE(UUID(), '-', ''), 'ROLE002', '816', 'admin', 'admin', NOW(), NOW();
INSERT IGNORE INTO sp_sys_role_menu (id, role_id, menu_id, create_username, update_username, create_time, update_time)
SELECT REPLACE(UUID(), '-', ''), 'ROLE002', '817', 'admin', 'admin', NOW(), NOW();

-- 验证SQL: 检查菜单是否添加成功
-- SELECT id, code, name, url, parent_id FROM sp_sys_menu WHERE parent_id = '15' ORDER BY sort_num;
-- 验证SQL: 检查工艺员是否有这4个菜单权限
-- SELECT rm.*, m.name FROM sp_sys_role_menu rm JOIN sp_sys_menu m ON rm.menu_id = m.id WHERE rm.role_id = 'ROLE002' AND rm.menu_id IN ('814','815','816','817');
