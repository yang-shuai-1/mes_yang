-- MES 4.2 BOM与组件数据管理 - 新增表结构

-- 零部件(组件)定义表
CREATE TABLE IF NOT EXISTS `sp_component` (
    `id` varchar(32) NOT NULL COMMENT '主键',
    `component_code` varchar(50) NOT NULL COMMENT '零部件编号(系统生成,如BOM000002)',
    `component_name` varchar(100) NOT NULL COMMENT '零部件名称',
    `component_desc` varchar(255) DEFAULT NULL COMMENT '零部件描述',
    `remark` varchar(255) DEFAULT NULL COMMENT '备注',
    `is_deleted` varchar(2) DEFAULT '01' COMMENT '00删除;01正常;02禁用',
    `create_time` datetime DEFAULT NULL,
    `create_username` varchar(50) DEFAULT NULL,
    `update_time` datetime DEFAULT NULL,
    `update_username` varchar(50) DEFAULT NULL,
    PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='零部件(组件)定义表';

-- BOM节点表(支持层次化BOM结构)
CREATE TABLE IF NOT EXISTS `sp_bom_node` (
    `id` varchar(32) NOT NULL COMMENT '主键',
    `bom_id` varchar(32) NOT NULL COMMENT 'BOM头ID',
    `parent_id` varchar(32) DEFAULT NULL COMMENT '父节点ID',
    `node_name` varchar(100) NOT NULL COMMENT '节点名称',
    `node_code` varchar(50) NOT NULL COMMENT '节点编号(物料编码或零部件编号)',
    `node_level` int(11) DEFAULT 0 COMMENT '节点层级(0产品/1半成品/2组件/3物料)',
    `node_type` varchar(20) DEFAULT NULL COMMENT '节点类型(产品/零部件/物料)',
    `quantity` int(11) DEFAULT 1 COMMENT '数量',
    `sort_num` int(11) DEFAULT 30 COMMENT '排序号',
    `remark` varchar(255) DEFAULT NULL COMMENT '备注',
    `create_time` datetime DEFAULT NULL,
    `create_username` varchar(50) DEFAULT NULL,
    `update_time` datetime DEFAULT NULL,
    `update_username` varchar(50) DEFAULT NULL,
    PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='BOM节点表';

-- 物料表新增字段(ALTER TABLE)
-- ALTER TABLE sp_materile ADD COLUMN material varchar(50) COMMENT '材质';
-- ALTER TABLE sp_materile ADD COLUMN source varchar(20) COMMENT '物料来源(自制/外购)';
-- ALTER TABLE sp_materile ADD COLUMN safety_stock int(11) DEFAULT 0 COMMENT '安全库存';
-- ALTER TABLE sp_materile ADD COLUMN lead_time int(11) DEFAULT 0 COMMENT '物料需求提前期(天)';
-- ALTER TABLE sp_materile ADD COLUMN pic_url varchar(255) COMMENT '图片URL';
