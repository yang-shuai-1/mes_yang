-- MES 4.3-4.7 全部新增表结构

-- ===================== 4.3 工艺设计管理 =====================
-- 工序表新增字段
-- ALTER TABLE sp_oper ADD COLUMN oper_hours decimal(10,1) COMMENT '工序工时(h)';
-- ALTER TABLE sp_oper ADD COLUMN manufacturing_cycle decimal(10,1) COMMENT '制造周期(h)';
-- ALTER TABLE sp_oper ADD COLUMN process_unit_name varchar(100) COMMENT '加工单元名称';
-- ALTER TABLE sp_oper ADD COLUMN process_unit_type varchar(50) COMMENT '加工单元类型';
-- ALTER TABLE sp_oper ADD COLUMN generate_plan varchar(2) COMMENT '是否生成生产计划';
-- ALTER TABLE sp_oper ADD COLUMN remark varchar(255) COMMENT '备注';

-- 工艺内容编制(SOP)表
CREATE TABLE IF NOT EXISTS `sp_oper_content` (
    `id` varchar(32) NOT NULL,
    `flow_oper_id` varchar(32) COMMENT '工艺编号',
    `oper_code` varchar(50) COMMENT '工序编号',
    `main_info` text COMMENT '工序主信息JSON',
    `oper_content` text COMMENT '工序内容(操作步骤)',
    `oper_requirement` text COMMENT '工序要求',
    `precautions` text COMMENT '注意事项',
    `equipment` text COMMENT '工装设备JSON',
    `tech_doc_url` varchar(500) COMMENT '技术文档URL',
    `material_list` text COMMENT '备料清单JSON',
    `is_completed` varchar(2) DEFAULT '否' COMMENT '是否完成编制',
    `create_time` datetime DEFAULT NULL,
    `create_username` varchar(50) DEFAULT NULL,
    `update_time` datetime DEFAULT NULL,
    `update_username` varchar(50) DEFAULT NULL,
    PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='工艺内容编制表';

-- ===================== 4.4 订单生产计划管理 =====================
-- 生产计划/工单表
CREATE TABLE IF NOT EXISTS `sp_production_plan` (
    `id` varchar(32) NOT NULL,
    `order_code` varchar(50) COMMENT '所属订单编号',
    `product_sn` varchar(50) COMMENT '产品序列号(SNxxx)',
    `task_sn` varchar(50) COMMENT '任务序列号(FOxxx)',
    `product_name` varchar(100) COMMENT '产品物料名称',
    `oper_name` varchar(100) COMMENT '工序名称',
    `process_unit_name` varchar(100) COMMENT '加工单元名称',
    `process_unit_type` varchar(50) COMMENT '加工单元类型',
    `plan_start_date` varchar(20) COMMENT '计划开工日期',
    `plan_end_date` varchar(20) COMMENT '计划完工日期',
    `manufacturing_cycle` decimal(10,1) COMMENT '制造周期(h)',
    `oper_hours` decimal(10,1) COMMENT '工时(h)',
    `plan_status` varchar(20) DEFAULT '未下发' COMMENT '状态',
    `demand_qty` int(11) DEFAULT 1 COMMENT '需求数量',
    `need_inspection` varchar(2) COMMENT '是否需要检验',
    `actual_start_date` varchar(20) COMMENT '实际开工日期',
    `actual_end_date` varchar(20) COMMENT '实际完工日期',
    `dispatch_date` varchar(20) COMMENT '派工日期',
    `dispatch_user` varchar(50) COMMENT '派工人员',
    `create_time` datetime DEFAULT NULL,
    `create_username` varchar(50) DEFAULT NULL,
    `update_time` datetime DEFAULT NULL,
    `update_username` varchar(50) DEFAULT NULL,
    PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='生产计划/工单表';

-- ===================== 4.5 物料准备与配送管理 =====================
-- MRP运算结果表
CREATE TABLE IF NOT EXISTS `sp_mrp_result` (
    `id` varchar(32) NOT NULL,
    `order_code` varchar(50) COMMENT '所属订单编号',
    `product_sn` varchar(50) COMMENT '产品序列号',
    `task_sn` varchar(50) COMMENT '任务序列号',
    `product_name` varchar(100) COMMENT '产品物料名称',
    `process_unit_name` varchar(100) COMMENT '加工单元名称',
    `materiel_code` varchar(50) COMMENT '物料编码',
    `materiel_name` varchar(100) COMMENT '物料名称',
    `demand_qty` int(11) COMMENT '需求数量',
    `unit` varchar(20) COMMENT '计量单位',
    `demand_date` varchar(20) COMMENT '需求日期',
    `net_demand_qty` int(11) COMMENT '净需求数量',
    `delivery_status` varchar(20) DEFAULT '未下发' COMMENT '配送状态',
    `out_qty` int(11) DEFAULT 0 COMMENT '出库数量',
    `inbound_status` varchar(20) DEFAULT '未生成' COMMENT '生成入库单状态',
    `create_time` datetime DEFAULT NULL,
    `create_username` varchar(50) DEFAULT NULL,
    `update_time` datetime DEFAULT NULL,
    `update_username` varchar(50) DEFAULT NULL,
    PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='MRP运算结果表';

-- 入库单表
CREATE TABLE IF NOT EXISTS `sp_inbound_order` (
    `id` varchar(32) NOT NULL,
    `inbound_code` varchar(50) COMMENT '入库单号',
    `order_code` varchar(50) COMMENT '关联订单编号',
    `materiel_code` varchar(50) COMMENT '物料编码',
    `materiel_name` varchar(100) COMMENT '物料名称',
    `unit` varchar(20) COMMENT '计量单位',
    `batch_no` varchar(50) COMMENT '批次号',
    `warehouse_code` varchar(50) COMMENT '库房编码',
    `location_code` varchar(100) COMMENT '库位编码',
    `qty` int(11) COMMENT '数量',
    `status` varchar(20) DEFAULT '待确认' COMMENT '状态',
    `remark` varchar(255) COMMENT '备注',
    `create_time` datetime DEFAULT NULL,
    `create_username` varchar(50) DEFAULT NULL,
    `update_time` datetime DEFAULT NULL,
    `update_username` varchar(50) DEFAULT NULL,
    PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='入库单表';

-- ===================== 4.6 质量活动的准备 =====================
CREATE TABLE IF NOT EXISTS `sp_quality_standard` (
    `id` varchar(32) NOT NULL,
    `standard_code` varchar(50) COMMENT '标准编号',
    `standard_name` varchar(100) COMMENT '标准名称',
    `standard_type` varchar(50) COMMENT '标准类型(检验方法/检验标准/检验规则/质量问题类型)',
    `oper_code` varchar(50) COMMENT '适用工序',
    `content` text COMMENT '标准内容JSON',
    `defect_level` varchar(10) COMMENT '缺陷级别(A/B/C/D)',
    `remark` varchar(255) COMMENT '备注',
    `create_time` datetime DEFAULT NULL,
    `create_username` varchar(50) DEFAULT NULL,
    `update_time` datetime DEFAULT NULL,
    `update_username` varchar(50) DEFAULT NULL,
    PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='质量标准表';

-- ===================== 4.7 作业派工的管理 =====================
CREATE TABLE IF NOT EXISTS `sp_dispatch_order` (
    `id` varchar(32) NOT NULL,
    `dispatch_code` varchar(50) COMMENT '派工单号',
    `task_sn` varchar(50) COMMENT '任务序列号',
    `product_sn` varchar(50) COMMENT '产品序列号',
    `product_name` varchar(100) COMMENT '产品物料名称',
    `oper_name` varchar(100) COMMENT '工序名称',
    `process_unit_name` varchar(100) COMMENT '加工单元名称',
    `process_unit_type` varchar(50) COMMENT '加工单元类型',
    `plan_start_date` varchar(20) COMMENT '计划开工日期',
    `plan_end_date` varchar(20) COMMENT '计划完工日期',
    `oper_hours` decimal(10,1) COMMENT '工时(h)',
    `task_status` varchar(20) DEFAULT '已下发' COMMENT '任务状态',
    `actual_start_date` varchar(20) COMMENT '实际开工日期',
    `actual_end_date` varchar(20) COMMENT '实际完工日期',
    `dispatch_date` varchar(20) COMMENT '派工日期',
    `dispatch_type` varchar(20) COMMENT '派工类型(人员作业/设备作业)',
    `team_name` varchar(100) COMMENT '派工班组',
    `worker_name` varchar(100) COMMENT '派工作业员',
    `need_inspection` varchar(2) COMMENT '是否需要检验',
    `is_first_piece` varchar(2) COMMENT '是否首件',
    `production_condition` varchar(20) COMMENT '生产条件',
    `remark` varchar(255) COMMENT '备注',
    `create_time` datetime DEFAULT NULL,
    `create_username` varchar(50) DEFAULT NULL,
    `update_time` datetime DEFAULT NULL,
    `update_username` varchar(50) DEFAULT NULL,
    PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='派工单表';
