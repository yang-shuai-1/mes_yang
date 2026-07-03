-- MES 4.1 资源分配管理 - 新增表结构
-- 数据库: mes

-- 班组表
CREATE TABLE IF NOT EXISTS `sp_team` (
    `id` varchar(32) NOT NULL COMMENT '主键',
    `team_code` varchar(50) NOT NULL COMMENT '班组代码',
    `team_name` varchar(100) NOT NULL COMMENT '班组名称',
    `team_desc` varchar(255) DEFAULT NULL COMMENT '班组描述',
    `remark` varchar(255) DEFAULT NULL COMMENT '备注',
    `is_deleted` varchar(2) DEFAULT '01' COMMENT '00删除;01正常;02禁用',
    `create_time` datetime DEFAULT NULL,
    `create_username` varchar(50) DEFAULT NULL,
    `update_time` datetime DEFAULT NULL,
    `update_username` varchar(50) DEFAULT NULL,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_team_code` (`team_code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='班组表';

-- 班组-用户关联表
CREATE TABLE IF NOT EXISTS `sp_team_user` (
    `id` varchar(32) NOT NULL COMMENT '主键',
    `team_id` varchar(32) NOT NULL COMMENT '班组ID',
    `user_id` varchar(32) DEFAULT NULL COMMENT '用户ID',
    `user_code` varchar(50) DEFAULT NULL COMMENT '用户编码',
    `status` varchar(10) DEFAULT '正常' COMMENT '状态',
    `create_time` datetime DEFAULT NULL,
    `create_username` varchar(50) DEFAULT NULL,
    `update_time` datetime DEFAULT NULL,
    `update_username` varchar(50) DEFAULT NULL,
    PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='班组-用户关联表';

-- 生产设备表
CREATE TABLE IF NOT EXISTS `sp_equipment` (
    `id` varchar(32) NOT NULL COMMENT '主键',
    `equipment_code` varchar(50) NOT NULL COMMENT '设备编码',
    `equipment_name` varchar(100) NOT NULL COMMENT '设备名称',
    `equipment_model` varchar(100) DEFAULT NULL COMMENT '型号/规格',
    `production_process` varchar(100) DEFAULT NULL COMMENT '生产工艺',
    `connection_type` varchar(100) DEFAULT NULL COMMENT '连接方式',
    `remark` varchar(255) DEFAULT NULL COMMENT '备注',
    `is_deleted` varchar(2) DEFAULT '01' COMMENT '00删除;01正常;02禁用',
    `create_time` datetime DEFAULT NULL,
    `create_username` varchar(50) DEFAULT NULL,
    `update_time` datetime DEFAULT NULL,
    `update_username` varchar(50) DEFAULT NULL,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_equipment_code` (`equipment_code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='生产设备表';

-- 设备编组表
CREATE TABLE IF NOT EXISTS `sp_equipment_group` (
    `id` varchar(32) NOT NULL COMMENT '主键',
    `group_code` varchar(50) NOT NULL COMMENT '编组代码',
    `group_name` varchar(100) NOT NULL COMMENT '编组名称',
    `group_desc` varchar(255) DEFAULT NULL COMMENT '编组描述',
    `remark` varchar(255) DEFAULT NULL COMMENT '备注',
    `is_deleted` varchar(2) DEFAULT '01' COMMENT '00删除;01正常;02禁用',
    `create_time` datetime DEFAULT NULL,
    `create_username` varchar(50) DEFAULT NULL,
    `update_time` datetime DEFAULT NULL,
    `update_username` varchar(50) DEFAULT NULL,
    PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='设备编组表';

-- 设备编组-设备关联表
CREATE TABLE IF NOT EXISTS `sp_equipment_group_item` (
    `id` varchar(32) NOT NULL COMMENT '主键',
    `group_id` varchar(32) NOT NULL COMMENT '编组ID',
    `equipment_code` varchar(50) NOT NULL COMMENT '设备编码',
    `remark` varchar(255) DEFAULT NULL COMMENT '备注',
    `create_time` datetime DEFAULT NULL,
    `create_username` varchar(50) DEFAULT NULL,
    `update_time` datetime DEFAULT NULL,
    `update_username` varchar(50) DEFAULT NULL,
    PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='设备编组-设备关联表';

-- 加工单元表
CREATE TABLE IF NOT EXISTS `sp_process_unit` (
    `id` varchar(32) NOT NULL COMMENT '主键',
    `unit_code` varchar(50) NOT NULL COMMENT '加工单元代码',
    `unit_name` varchar(100) NOT NULL COMMENT '加工单元名称',
    `standard_capacity` decimal(10,1) DEFAULT 8.0 COMMENT '日标准产能(小时)',
    `has_line_warehouse` varchar(2) DEFAULT '否' COMMENT '是否有线边库',
    `unit_type` varchar(50) DEFAULT NULL COMMENT '单元类型(人员作业单元/设备作业单元)',
    `unit_desc` varchar(255) DEFAULT NULL COMMENT '加工单元描述',
    `remark` varchar(255) DEFAULT NULL COMMENT '备注',
    `is_deleted` varchar(2) DEFAULT '01' COMMENT '00删除;01正常;02禁用',
    `create_time` datetime DEFAULT NULL,
    `create_username` varchar(50) DEFAULT NULL,
    `update_time` datetime DEFAULT NULL,
    `update_username` varchar(50) DEFAULT NULL,
    PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='加工单元表';

-- 加工单元-班组绑定表
CREATE TABLE IF NOT EXISTS `sp_process_unit_team` (
    `id` varchar(32) NOT NULL COMMENT '主键',
    `unit_id` varchar(32) NOT NULL COMMENT '加工单元ID',
    `team_code` varchar(50) DEFAULT NULL COMMENT '班组代码',
    `team_name` varchar(100) DEFAULT NULL COMMENT '班组名称',
    `remark` varchar(255) DEFAULT NULL COMMENT '备注',
    `create_time` datetime DEFAULT NULL,
    `create_username` varchar(50) DEFAULT NULL,
    `update_time` datetime DEFAULT NULL,
    `update_username` varchar(50) DEFAULT NULL,
    PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='加工单元-班组绑定表';

-- 库房表
CREATE TABLE IF NOT EXISTS `sp_warehouse` (
    `id` varchar(32) NOT NULL COMMENT '主键',
    `warehouse_code` varchar(50) NOT NULL COMMENT '库房编码',
    `warehouse_name` varchar(100) NOT NULL COMMENT '库房名称',
    `warehouse_type` varchar(50) DEFAULT NULL COMMENT '库房类型(零件库/产品库/原材料库/半成品库)',
    `warehouse_desc` varchar(255) DEFAULT NULL COMMENT '库房描述',
    `group_count` int(11) DEFAULT 1 COMMENT '组数',
    `row_count` int(11) DEFAULT 2 COMMENT '排数',
    `layer_count` int(11) DEFAULT 3 COMMENT '层数',
    `col_count` int(11) DEFAULT 4 COMMENT '列数',
    `is_deleted` varchar(2) DEFAULT '01' COMMENT '00删除;01正常;02禁用',
    `create_time` datetime DEFAULT NULL,
    `create_username` varchar(50) DEFAULT NULL,
    `update_time` datetime DEFAULT NULL,
    `update_username` varchar(50) DEFAULT NULL,
    PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='库房表';

-- 库位表
CREATE TABLE IF NOT EXISTS `sp_warehouse_location` (
    `id` varchar(32) NOT NULL COMMENT '主键',
    `location_code` varchar(100) NOT NULL COMMENT '库位编码',
    `warehouse_code` varchar(50) DEFAULT NULL COMMENT '所属库房编码',
    `warehouse_id` varchar(32) DEFAULT NULL COMMENT '所属库房ID',
    `status` varchar(20) DEFAULT '正常' COMMENT '状态',
    `remark` varchar(255) DEFAULT NULL COMMENT '备注',
    `is_deleted` varchar(2) DEFAULT '01' COMMENT '00删除;01正常;02禁用',
    `create_time` datetime DEFAULT NULL,
    `create_username` varchar(50) DEFAULT NULL,
    `update_time` datetime DEFAULT NULL,
    `update_username` varchar(50) DEFAULT NULL,
    PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='库位表';
