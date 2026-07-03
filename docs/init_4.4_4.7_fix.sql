-- ============================================================
-- MES 4.4-4.7 模块完善 - 数据库补充脚本
-- ============================================================

-- ===================== 生产订单表 (如果不存在则创建) =====================
CREATE TABLE IF NOT EXISTS `sp_order` (
    `id` varchar(32) NOT NULL COMMENT '主键',
    `order_code` varchar(50) COMMENT '订单编号(如MO20240815-001)',
    `order_description` varchar(255) COMMENT '订单描述',
    `qty` int(11) DEFAULT 1 COMMENT '订单数量',
    `order_type` varchar(20) COMMENT '订单类型(需求订单/预测订单)',
    `materiel` varchar(50) COMMENT '产品物料编码',
    `materiel_desc` varchar(100) COMMENT '产品物料名称',
    `product_process` varchar(100) COMMENT '产品工艺编号',
    `work_no` varchar(50) COMMENT '工作号',
    `plan_start_date` varchar(20) COMMENT '计划开工日期',
    `plan_delivery_date` varchar(20) COMMENT '计划交付日期',
    `plan_end_time` varchar(20) COMMENT '计划结束时间',
    `audit_status` varchar(20) DEFAULT '审核中' COMMENT '审核状态(审核中/已完成)',
    `calc_status` varchar(20) DEFAULT '待运算' COMMENT '运算状态(待运算/运算完成)',
    `flow_id` varchar(50) COMMENT '流程ID',
    `statue` int(1) DEFAULT 1 COMMENT '状态 1创建 2进行中 3结束 4终结',
    `remark` varchar(255) COMMENT '备注信息',
    `create_time` datetime DEFAULT NULL,
    `create_username` varchar(50) DEFAULT NULL,
    `update_time` datetime DEFAULT NULL,
    `update_username` varchar(50) DEFAULT NULL,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_order_code` (`order_code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='生产订单表';

-- ===================== 库位表 (如果不存在则创建) =====================
CREATE TABLE IF NOT EXISTS `sp_warehouse_location` (
    `id` varchar(32) NOT NULL COMMENT '主键',
    `location_code` varchar(100) COMMENT '库位编码',
    `warehouse_code` varchar(50) COMMENT '所属库房编码',
    `warehouse_id` varchar(32) COMMENT '所属库房ID',
    `status` varchar(20) DEFAULT '正常' COMMENT '库位状态(正常/占用/锁定)',
    `remark` varchar(255) COMMENT '备注信息',
    `is_deleted` varchar(2) DEFAULT '01' COMMENT '00删除;01正常;02禁用',
    `create_time` datetime DEFAULT NULL,
    `create_username` varchar(50) DEFAULT NULL,
    `update_time` datetime DEFAULT NULL,
    `update_username` varchar(50) DEFAULT NULL,
    PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='库位表';

-- ===================== 插入测试数据 =====================

-- 库房数据 (如果不存在)
INSERT IGNORE INTO sp_warehouse (id, warehouse_code, warehouse_name, warehouse_type, group_count, row_count, layer_count, col_count, is_deleted, create_time, update_time)
VALUES
(REPLACE(UUID(),'-',''), 'KF001', '电脑配件库', '零件库', 2, 10, 5, 5, '01', NOW(), NOW()),
(REPLACE(UUID(),'-',''), 'KF002', '台式主机产品库', '产品库', 1, 5, 3, 3, '01', NOW(), NOW());

-- 库位数据 (为KF001创建库位)
INSERT IGNORE INTO sp_warehouse_location (id, location_code, warehouse_code, warehouse_id, status, is_deleted, create_time, update_time)
SELECT REPLACE(UUID(),'-',''),
       CONCAT('KF001-01-01-01-', LPAD(n, 2, '0')),
       'KF001',
       (SELECT id FROM sp_warehouse WHERE warehouse_code='KF001' LIMIT 1),
       '正常', '01', NOW(), NOW()
FROM (
    SELECT 1 AS n UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4 UNION ALL SELECT 5
    UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9 UNION ALL SELECT 10
) AS nums;

-- 库位数据 (为KF002创建库位)
INSERT IGNORE INTO sp_warehouse_location (id, location_code, warehouse_code, warehouse_id, status, is_deleted, create_time, update_time)
SELECT REPLACE(UUID(),'-',''),
       CONCAT('KF002-01-01-01-', LPAD(n, 2, '0')),
       'KF002',
       (SELECT id FROM sp_warehouse WHERE warehouse_code='KF002' LIMIT 1),
       '正常', '01', NOW(), NOW()
FROM (
    SELECT 1 AS n UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4 UNION ALL SELECT 5
) AS nums;

-- ===================== 生产订单录入菜单 (如果不存在则添加) =====================
INSERT IGNORE INTO sp_sys_menu (id, code, name, url, parent_id, grade, sort_num, type, permission, icon, descr, create_username, update_username, create_time, update_time)
VALUES ('814', 'order:list', '生产订单录入', '/order/release/list-ui', '12', '2', 5, '1', 'order:release:list', 'layui-icon-file-b', '生产订单录入 - 新增需求订单和预测订单', 'admin', 'admin', NOW(), NOW());

-- ===================== 菜单权限补充 (给生产主管和库管员授权) =====================
-- 给计划员(ROLE002)授权生产订单管理
INSERT IGNORE INTO sp_sys_role_menu (id, role_id, menu_id, create_username, update_username, create_time, update_time)
SELECT REPLACE(UUID(), '-', ''), 'ROLE002', menu_id, 'admin', 'admin', NOW(), NOW()
FROM (
    SELECT '814' AS menu_id
) AS menus;

-- 给生产主管(ROLE003)授权4.4-4.7模块菜单
INSERT IGNORE INTO sp_sys_role_menu (id, role_id, menu_id, create_username, update_username, create_time, update_time)
SELECT REPLACE(UUID(), '-', ''), 'ROLE003', menu_id, 'admin', 'admin', NOW(), NOW()
FROM (
    SELECT '807' AS menu_id UNION ALL SELECT '808' UNION ALL SELECT '812' UNION ALL SELECT '813'
) AS menus;

-- 给库管员(ROLE004)授权库存管理菜单
INSERT IGNORE INTO sp_sys_role_menu (id, role_id, menu_id, create_username, update_username, create_time, update_time)
SELECT REPLACE(UUID(), '-', ''), 'ROLE004', menu_id, 'admin', 'admin', NOW(), NOW()
FROM (
    SELECT '809' AS menu_id UNION ALL SELECT '810' UNION ALL SELECT '805'
) AS menus;

-- 给质检员(ROLE005)授权质量管理菜单
INSERT IGNORE INTO sp_sys_role_menu (id, role_id, menu_id, create_username, update_username, create_time, update_time)
SELECT REPLACE(UUID(), '-', ''), 'ROLE005', menu_id, 'admin', 'admin', NOW(), NOW()
FROM (
    SELECT '811' AS menu_id
) AS menus;

-- 给管理员授权所有新菜单
INSERT IGNORE INTO sp_sys_role_menu (id, role_id, menu_id, create_username, update_username, create_time, update_time)
SELECT REPLACE(UUID(), '-', ''), 'ROLE001', menu_id, 'admin', 'admin', NOW(), NOW()
FROM (
    SELECT '807' AS menu_id UNION ALL SELECT '808' UNION ALL SELECT '809' UNION ALL SELECT '810' UNION ALL SELECT '811' UNION ALL SELECT '812' UNION ALL SELECT '813' UNION ALL SELECT '814'
) AS menus;
