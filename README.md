# 黑科制造MES系统 — 部署文档

> **版本**：v1.0.0 | **更新日期**：2026-06-07 | **作者**：WangZiYang  
> **项目地址**：https://gitee.com/wangziyangyang/MES-Sprongboot

---

## 目录

- [1. 项目简介](#1-项目简介)
- [2. 技术栈](#2-技术栈)
- [3. 环境要求](#3-环境要求)
- [4. 快速开始](#4-快速开始)
- [5. 数据库初始化](#5-数据库初始化)
- [6. 配置说明](#6-配置说明)
- [7. 项目结构](#7-项目结构)
- [8. 运行与部署](#8-运行与部署)
- [9. 功能模块](#9-功能模块)
- [10. API接口文档](#10-api接口文档)
- [11. 常见问题](#11-常见问题)

---

## 1. 项目简介

**黑科制造MES系统**（Manufacturing Execution System）是一套面向离散制造业的生产制造执行管理平台。系统以台式电脑主机为典型产品，覆盖从资源分配、BOM管理、工艺设计、订单计划到作业派工的全流程制造管理。

### 核心能力

| 模块 | 功能 |
|------|------|
| 资源分配管理 | 角色权限、班组员工、编组设备、加工单元、物料信息、库房库位 |
| BOM与组件管理 | 零部件定义、产品BOM管理、BOM树形维护 |
| 工艺设计管理 | 工序定义、工艺流程、工艺内容编制（SOP）、产品工艺查询 |
| 订单生产管理 | 订单创建、MRP运算、生产计划、入库/出库确认 |
| 质量管理 | 质检标准定义 |
| 数字孪生 | 3D数字仿真仓库（Three.js） |
| 数字化大屏 | 生产数据可视化看板 |

---

## 2. 技术栈

| 层级 | 技术 | 版本 |
|------|------|------|
| **后端框架** | Spring Boot | 2.1.7.RELEASE |
| **ORM** | MyBatis-Plus | 3.1.2 |
| **安全框架** | Apache Shiro | 2.1.0 |
| **数据库** | MySQL | 8.0 |
| **连接池** | Druid | 1.1.9 |
| **缓存** | Redis + Ehcache | — |
| **模板引擎** | Freemarker | — |
| **前端UI** | Layui | 2.x |
| **3D引擎** | Three.js | — |
| **API文档** | Swagger | 3.0.0 |
| **工具库** | Hutool | 5.8.11 |
| **构建工具** | Maven | 3.x |
| **JDK** | Java | 1.8 |

---

## 3. 环境要求

### 3.1 必需环境

| 软件 | 最低版本 | 说明 |
|------|----------|------|
| JDK | 1.8+ | Java运行环境 |
| MySQL | 5.7+ | 推荐8.0，数据库名`mes` |
| Redis | 3.0+ | Session共享与缓存 |
| Maven | 3.3+ | 项目构建 |

### 3.2 推荐环境

| 软件 | 说明 |
|------|------|
| IntelliJ IDEA | 开发IDE |
| Navicat | 数据库管理工具 |
| Postman | API测试工具 |
| Git | 版本管理 |

### 3.3 端口规划

| 服务 | 端口 | 说明 |
|------|------|------|
| MES应用 | **9090** | Spring Boot内嵌Tomcat |
| MySQL | 3306 | 数据库服务 |
| Redis | 6379 | 缓存服务 |

---

## 4. 快速开始

### 4.1 克隆项目

```bash
git clone https://gitee.com/wangziyangyang/MES-Sprongboot.git
cd MES-Sprongboot/mes
```

### 4.2 一键启动（4步）

```bash
# 步骤1：创建数据库
mysql -u root -p -e "CREATE DATABASE IF NOT EXISTS mes DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;"

# 步骤2：导入数据（SQL文件位于项目docs/目录）
mysql -u root -p mes < docs/mes_init.sql

# 步骤3：修改数据库密码（如需要）
# 编辑 src/main/resources/application-dev.yml
# 修改 spring.datasource.password 为你的MySQL密码

# 步骤4：启动项目
mvn clean package -DskipTests
java -jar target/mes-1.0.0.jar
```

### 4.3 访问系统

启动成功后，打开浏览器访问：

```
http://localhost:9090
```

**默认管理员账号**：

| 用户名 | 密码 | 角色 |
|--------|------|------|
| admin | admin | 超级管理员 |

---

## 5. 数据库初始化

### 5.1 数据库表一览（36张表）

```sql
-- 系统管理（7张）
sp_sys_user          -- 用户信息表
sp_sys_role          -- 角色表
sp_sys_menu          -- 系统菜单表
sp_sys_role_menu     -- 角色-菜单关联表
sp_sys_user_role     -- 用户-角色关联表
sp_sys_dict          -- 系统字典表
sp_sys_department    -- 部门表

-- 基础数据-资源管理（13张）
sp_team              -- 班组表
sp_team_user         -- 班组-用户关联表
sp_equipment         -- 设备表
sp_equipment_group   -- 设备编组表
sp_equipment_group_item -- 编组-设备关联表
sp_process_unit      -- 加工单元表
sp_process_unit_team -- 加工单元-班组绑定表
sp_materile          -- 物料信息表
sp_warehouse         -- 库房表
sp_warehouse_location -- 库位表
sp_factroy           -- 工厂表
sp_work_shop         -- 车间表
sp_line              -- 产线表

-- 工艺技术（7张）
sp_bom               -- BOM头表
sp_bom_node          -- BOM节点表
sp_bom_item          -- BOM明细表
sp_component         -- 零部件表
sp_oper              -- 工序表
sp_flow              -- 工艺流程表
sp_flow_oper_relation -- 流程-工序关联表
sp_oper_content      -- 工艺内容编制表

-- 订单生产（5张）
sp_order             -- 订单表
sp_production_plan   -- 生产计划表
sp_mrp_result        -- MRP运算结果表
sp_inbound_order     -- 入库单表
sp_outbound_order    -- 出库单表（推测）

-- 公共数据（2张）
sp_table_manager     -- 通用数据管理
sp_table_manager_item -- 通用数据明细

-- 质量管理（1张）
sp_quality_standard  -- 质检标准表
```

### 5.2 手动建库脚本

```sql
CREATE DATABASE IF NOT EXISTS mes
  DEFAULT CHARACTER SET utf8mb4
  DEFAULT COLLATE utf8mb4_general_ci;

USE mes;

-- ============================================
-- 系统管理核心表
-- ============================================

CREATE TABLE sp_sys_user (
    id VARCHAR(32) NOT NULL COMMENT '主键ID(雪花算法)',
    username VARCHAR(64) NOT NULL COMMENT '用户名',
    password VARCHAR(128) NOT NULL COMMENT '密码(SHA256加密)',
    name VARCHAR(64) COMMENT '姓名',
    email VARCHAR(128) COMMENT '邮箱',
    mobile VARCHAR(32) COMMENT '手机号',
    tel VARCHAR(32) COMMENT '固定电话',
    sex VARCHAR(4) COMMENT '性别(0女/1男/2其他)',
    birthday VARCHAR(32) COMMENT '出生日期',
    dept_id VARCHAR(32) COMMENT '部门ID',
    pic_id VARCHAR(32) COMMENT '头像ID',
    id_card VARCHAR(32) COMMENT '身份证号',
    hobby VARCHAR(128) COMMENT '爱好',
    province VARCHAR(32) COMMENT '省份',
    city VARCHAR(32) COMMENT '城市',
    district VARCHAR(32) COMMENT '区县',
    street VARCHAR(64) COMMENT '街道',
    street_number VARCHAR(32) COMMENT '门牌号',
    descr VARCHAR(256) COMMENT '描述',
    is_deleted VARCHAR(4) DEFAULT '0' COMMENT '状态(0正常/1删除/2禁用)',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    create_username VARCHAR(64) COMMENT '创建人',
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    update_username VARCHAR(64) COMMENT '更新人',
    PRIMARY KEY (id),
    UNIQUE KEY uk_username (username)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户信息表';

CREATE TABLE sp_sys_role (
    id VARCHAR(32) NOT NULL,
    name VARCHAR(64) NOT NULL COMMENT '角色名称',
    code VARCHAR(64) NOT NULL COMMENT '角色编码',
    descr VARCHAR(256) COMMENT '描述',
    is_deleted VARCHAR(4) DEFAULT '0' COMMENT '状态',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    create_username VARCHAR(64),
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    update_username VARCHAR(64),
    PRIMARY KEY (id),
    UNIQUE KEY uk_code (code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='角色表';

CREATE TABLE sp_sys_menu (
    id VARCHAR(32) NOT NULL,
    name VARCHAR(64) NOT NULL COMMENT '菜单名称',
    url VARCHAR(256) COMMENT '菜单URL',
    parent_id VARCHAR(32) DEFAULT '0' COMMENT '父菜单ID',
    grade VARCHAR(4) COMMENT '层级(1/2/3)',
    sort_num INT COMMENT '排序号',
    type VARCHAR(4) COMMENT '类型(0目录/1菜单/2按钮)',
    permission VARCHAR(128) COMMENT '权限标识',
    icon VARCHAR(64) COMMENT '图标class',
    descr VARCHAR(256) COMMENT '描述',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    create_username VARCHAR(64),
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    update_username VARCHAR(64),
    PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='系统菜单表';

CREATE TABLE sp_sys_role_menu (
    id VARCHAR(32) NOT NULL,
    role_id VARCHAR(32) NOT NULL COMMENT '角色ID',
    menu_id VARCHAR(32) NOT NULL COMMENT '菜单ID',
    PRIMARY KEY (id),
    KEY idx_role_id (role_id),
    KEY idx_menu_id (menu_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='角色菜单关联表';

CREATE TABLE sp_sys_user_role (
    id VARCHAR(32) NOT NULL,
    user_id VARCHAR(32) NOT NULL COMMENT '用户ID',
    role_id VARCHAR(32) NOT NULL COMMENT '角色ID',
    PRIMARY KEY (id),
    KEY idx_user_id (user_id),
    KEY idx_role_id (role_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户角色关联表';

CREATE TABLE sp_sys_dict (
    id VARCHAR(32) NOT NULL,
    name VARCHAR(64) COMMENT '标签名',
    value VARCHAR(64) COMMENT '数据值',
    type VARCHAR(64) COMMENT '类型',
    descr VARCHAR(256) COMMENT '描述',
    sort_num INT COMMENT '排序',
    parent_id VARCHAR(32) DEFAULT '0' COMMENT '父级ID',
    is_deleted VARCHAR(4) DEFAULT '0' COMMENT '状态',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    create_username VARCHAR(64),
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    update_username VARCHAR(64),
    PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='系统字典表';

-- ============================================
-- 基础数据管理表
-- ============================================

CREATE TABLE sp_team (
    id VARCHAR(32) NOT NULL,
    team_code VARCHAR(64) NOT NULL COMMENT '班组代码',
    team_name VARCHAR(128) COMMENT '班组名称',
    team_desc VARCHAR(256) COMMENT '班组描述',
    remark VARCHAR(256) COMMENT '备注',
    is_deleted VARCHAR(4) DEFAULT '0' COMMENT '状态',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    create_username VARCHAR(64),
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    update_username VARCHAR(64),
    PRIMARY KEY (id),
    UNIQUE KEY uk_team_code (team_code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='班组表';

CREATE TABLE sp_team_user (
    id VARCHAR(32) NOT NULL,
    team_id VARCHAR(32) NOT NULL COMMENT '班组ID',
    user_id VARCHAR(32) NOT NULL COMMENT '用户ID',
    user_code VARCHAR(128) COMMENT '用户编码(冗余)',
    status VARCHAR(32) DEFAULT '正常' COMMENT '状态',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    create_username VARCHAR(64),
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    update_username VARCHAR(64),
    PRIMARY KEY (id),
    KEY idx_team_id (team_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='班组-用户关联表';

CREATE TABLE sp_materile (
    id VARCHAR(32) NOT NULL,
    materiel VARCHAR(64) COMMENT '物料编码',
    materiel_desc VARCHAR(256) COMMENT '物料描述',
    unit VARCHAR(32) COMMENT '基本单位',
    product_group VARCHAR(64) COMMENT '产品组',
    mat_type VARCHAR(32) COMMENT '物料类型',
    size VARCHAR(64) COMMENT '尺寸',
    model VARCHAR(64) COMMENT '规格型号',
    material VARCHAR(64) COMMENT '材质',
    source VARCHAR(32) COMMENT '来源(自制/外购)',
    safety_stock INT COMMENT '安全库存',
    lead_time INT COMMENT '提前期(天)',
    pic_url VARCHAR(256) COMMENT '图片URL',
    flow_id VARCHAR(32) COMMENT '工艺流程ID',
    flow_desc VARCHAR(256) COMMENT '流程描述(冗余)',
    is_deleted VARCHAR(4) DEFAULT '0' COMMENT '状态',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    create_username VARCHAR(64),
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    update_username VARCHAR(64),
    PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='物料信息表';

CREATE TABLE sp_warehouse (
    id VARCHAR(32) NOT NULL,
    warehouse_code VARCHAR(64) NOT NULL COMMENT '库房编码',
    warehouse_name VARCHAR(128) COMMENT '库房名称',
    warehouse_type VARCHAR(64) COMMENT '库房类型',
    group_count INT COMMENT '组数量',
    row_count INT COMMENT '排数量',
    layer_count INT COMMENT '层数量',
    col_count INT COMMENT '列数量',
    remark VARCHAR(256) COMMENT '备注',
    is_deleted VARCHAR(4) DEFAULT '0',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    create_username VARCHAR(64),
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    update_username VARCHAR(64),
    PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='库房表';

CREATE TABLE sp_warehouse_location (
    id VARCHAR(32) NOT NULL,
    warehouse_id VARCHAR(32) NOT NULL COMMENT '库房ID',
    location_code VARCHAR(128) COMMENT '库位编码',
    status VARCHAR(32) COMMENT '状态',
    remark VARCHAR(256) COMMENT '备注',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    KEY idx_warehouse_id (warehouse_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='库位表';

CREATE TABLE sp_equipment (
    id VARCHAR(32) NOT NULL,
    equipment_code VARCHAR(64) NOT NULL COMMENT '设备编码',
    equipment_name VARCHAR(128) COMMENT '设备名称',
    equipment_type VARCHAR(64) COMMENT '设备类型',
    status VARCHAR(32) COMMENT '状态',
    remark VARCHAR(256) COMMENT '备注',
    is_deleted VARCHAR(4) DEFAULT '0',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    create_username VARCHAR(64),
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    update_username VARCHAR(64),
    PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='设备表';

CREATE TABLE sp_equipment_group (
    id VARCHAR(32) NOT NULL,
    group_code VARCHAR(64) NOT NULL COMMENT '编组代码',
    group_name VARCHAR(128) COMMENT '编组名称',
    group_desc VARCHAR(256) COMMENT '编组描述',
    is_deleted VARCHAR(4) DEFAULT '0',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    create_username VARCHAR(64),
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    update_username VARCHAR(64),
    PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='设备编组表';

CREATE TABLE sp_equipment_group_item (
    id VARCHAR(32) NOT NULL,
    group_id VARCHAR(32) NOT NULL COMMENT '编组ID',
    equipment_id VARCHAR(32) NOT NULL COMMENT '设备ID',
    equipment_code VARCHAR(64) COMMENT '设备编码(冗余)',
    remark VARCHAR(256) COMMENT '备注',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    KEY idx_group_id (group_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='编组-设备关联表';

CREATE TABLE sp_process_unit (
    id VARCHAR(32) NOT NULL,
    unit_code VARCHAR(64) NOT NULL COMMENT '加工单元代码',
    unit_name VARCHAR(128) COMMENT '加工单元名称',
    unit_type VARCHAR(64) COMMENT '单元类型',
    standard_capacity VARCHAR(64) COMMENT '标准产能',
    has_line_warehouse VARCHAR(4) COMMENT '是否有线边库',
    remark VARCHAR(256) COMMENT '备注',
    is_deleted VARCHAR(4) DEFAULT '0',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    create_username VARCHAR(64),
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    update_username VARCHAR(64),
    PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='加工单元表';

CREATE TABLE sp_process_unit_team (
    id VARCHAR(32) NOT NULL,
    unit_id VARCHAR(32) NOT NULL COMMENT '加工单元ID',
    team_id VARCHAR(32) NOT NULL COMMENT '班组ID',
    team_code VARCHAR(64) COMMENT '班组代码(冗余)',
    team_name VARCHAR(128) COMMENT '班组名称(冗余)',
    remark VARCHAR(256),
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    KEY idx_unit_id (unit_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='加工单元-班组绑定表';

-- ============================================
-- 工艺技术管理表
-- ============================================

CREATE TABLE sp_component (
    id VARCHAR(32) NOT NULL,
    component_code VARCHAR(64) NOT NULL COMMENT '零部件编号',
    component_name VARCHAR(128) COMMENT '零部件名称',
    component_desc VARCHAR(256) COMMENT '描述',
    is_deleted VARCHAR(4) DEFAULT '0',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    create_username VARCHAR(64),
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    update_username VARCHAR(64),
    PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='零部件表';

CREATE TABLE sp_bom (
    id VARCHAR(32) NOT NULL,
    bom_code VARCHAR(64) NOT NULL COMMENT 'BOM编码',
    materiel_code VARCHAR(64) COMMENT '物料编码',
    materiel_desc VARCHAR(256) COMMENT '物料描述',
    version_number VARCHAR(32) DEFAULT '1' COMMENT '版本号',
    state VARCHAR(32) DEFAULT 'creat' COMMENT 'BOM状态',
    factory VARCHAR(64) COMMENT '工厂',
    remark VARCHAR(512) COMMENT '备注',
    is_deleted VARCHAR(4) DEFAULT '0',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    create_username VARCHAR(64),
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    update_username VARCHAR(64),
    PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='BOM头表';

CREATE TABLE sp_bom_node (
    id VARCHAR(32) NOT NULL,
    bom_id VARCHAR(32) NOT NULL COMMENT 'BOM ID',
    parent_id VARCHAR(32) DEFAULT '0' COMMENT '父节点ID',
    node_level INT DEFAULT 0 COMMENT '节点层级',
    component_code VARCHAR(64) COMMENT '零部件编码',
    component_name VARCHAR(128) COMMENT '零部件名称',
    quantity DECIMAL(10,2) DEFAULT 1 COMMENT '用量',
    oper_code VARCHAR(64) COMMENT '工序编码',
    sort_num INT COMMENT '排序号',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    KEY idx_bom_id (bom_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='BOM节点表';

CREATE TABLE sp_oper (
    id VARCHAR(32) NOT NULL,
    oper VARCHAR(64) COMMENT '工序编号',
    oper_desc VARCHAR(256) COMMENT '工序名称',
    oper_hours DOUBLE COMMENT '工时(h)',
    manufacturing_cycle DOUBLE COMMENT '制造周期(h)',
    process_unit_name VARCHAR(128) COMMENT '加工单元名称',
    process_unit_type VARCHAR(64) COMMENT '加工单元类型',
    generate_plan VARCHAR(8) DEFAULT '是' COMMENT '是否生成计划',
    remark VARCHAR(512) COMMENT '备注',
    is_deleted VARCHAR(4) DEFAULT '0',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    create_username VARCHAR(64),
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    update_username VARCHAR(64),
    PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='工序表';

CREATE TABLE sp_flow (
    id VARCHAR(32) NOT NULL,
    flow VARCHAR(64) COMMENT '流程编码',
    flow_desc VARCHAR(256) COMMENT '流程描述',
    process VARCHAR(512) COMMENT '流程时序(A→B→C)',
    is_deleted VARCHAR(4) DEFAULT '0',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    create_username VARCHAR(64),
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    update_username VARCHAR(64),
    PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='工艺流程表';

CREATE TABLE sp_flow_oper_relation (
    id VARCHAR(32) NOT NULL,
    flow_id VARCHAR(32) NOT NULL COMMENT '流程ID',
    oper_id VARCHAR(32) NOT NULL COMMENT '工序ID',
    sort_num INT COMMENT '工序顺序号',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    KEY idx_flow_id (flow_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='流程-工序关联表';

-- ============================================
-- 初始化数据
-- ============================================

-- 默认管理员 (密码: admin, SHA256)
INSERT INTO sp_sys_user (id, username, password, name, is_deleted)
VALUES ('1', 'admin', '8c6976e5b5410415bde908bd4dee15dfb167a9c873fc4bb8a81f6f2ab448a918', '系统管理员', '0');

-- 默认角色
INSERT INTO sp_sys_role (id, name, code, descr, is_deleted)
VALUES ('1', '超级管理员', 'admin', '系统超级管理员角色', '0');

-- 用户-角色关联
INSERT INTO sp_sys_user_role (id, user_id, role_id)
VALUES ('1', '1', '1');
```

---

## 6. 配置说明

### 6.1 主配置文件（application.yml）

```yaml
server:
  session-timeout: 1800         # Session超时（秒）

spring:
  profiles:
    active: dev                  # 激活dev环境配置
  cache:
    type: ehcache                # 本地缓存类型
    ehcache:
      config: classpath:config/ehcache.xml

shiro:
  caseInsensitive: true          # URL匹配不区分大小写
```

### 6.2 开发环境配置（application-dev.yml）

```yaml
server:
  port: 9090                     # 服务端口

spring:
  mvc:
    view:
      prefix: /templates/        # Freemarker模板前缀
      suffix: .ftl               # 模板文件后缀
  datasource:
    type: com.alibaba.druid.pool.DruidDataSource
    driver-class-name: com.mysql.cj.jdbc.Driver
    url: jdbc:mysql://localhost:3306/mes?useUnicode=true&characterEncoding=utf8&useSSL=false&serverTimezone=Hongkong&allowPublicKeyRetrieval=true
    username: root                # 数据库用户名
    password: 1234                # 数据库密码（生产环境务必修改）
    druid:
      initial-size: 8            # 初始连接数
      min-idle: 5                # 最小空闲连接
      max-active: 10             # 最大活跃连接
  redis:
    host: localhost
    port: 6379
    password:                    # Redis密码（如有）
    timeout: 10000
```

### 6.3 生产环境配置建议

创建 `application-prod.yml`：

```yaml
server:
  port: 9090

spring:
  datasource:
    url: jdbc:mysql://your-prod-host:3306/mes?useUnicode=true&characterEncoding=utf8&useSSL=true&serverTimezone=Asia/Shanghai
    username: mes_user           # 使用专用数据库账户
    password: ${DB_PASSWORD}     # 从环境变量读取
    druid:
      initial-size: 20
      min-idle: 10
      max-active: 50
  redis:
    host: your-redis-host
    port: 6379
    password: ${REDIS_PASSWORD}

logging:
  level:
    root: warn
    com.wangziyang: info
```

### 6.4 环境变量方式（推荐生产使用）

```bash
# Linux/Mac
export DB_PASSWORD=your_prod_password
export REDIS_PASSWORD=your_redis_password
java -jar mes-1.0.0.jar --spring.profiles.active=prod

# Windows PowerShell
$env:DB_PASSWORD="your_prod_password"
$env:REDIS_PASSWORD="your_redis_password"
java -jar mes-1.0.0.jar --spring.profiles.active=prod
```

---

## 7. 项目结构

```
mes/
├── pom.xml                          # Maven配置
├── docs/                            # 文档与SQL脚本
│   ├── MES-实验报告.md
│   └── mes_init.sql
├── src/main/
│   ├── java/com/wangziyang/mes/
│   │   ├── SparchetypeApplication.java  # 启动类
│   │   ├── basedata/                    # 基础数据模块
│   │   │   ├── controller/              # 班组/设备/物料/库房/加工单元/质检
│   │   │   ├── entity/                  # 实体类
│   │   │   ├── service/                 # 服务接口与实现
│   │   │   ├── mapper/                  # MyBatis Mapper
│   │   │   └── common/                  # 公共字典/通用数据管理
│   │   ├── technology/                  # 工艺技术模块
│   │   │   ├── controller/              # BOM/工序/工艺流程/零部件/工艺查询
│   │   │   ├── entity/
│   │   │   ├── service/
│   │   │   └── mapper/
│   │   ├── order/                       # 订单生产模块
│   │   │   └── controller/              # 订单/计划/MRP/入库/出库/派工
│   │   ├── system/                      # 系统管理模块
│   │   │   ├── controller/admin/        # 用户/角色/菜单/部门
│   │   │   ├── config/shiro/            # Shiro安全配置
│   │   │   ├── entity/
│   │   │   └── service/
│   │   ├── digitization/                # 数字化大屏
│   │   ├── dst/                         # 数字仿真(3D)
│   │   └── common/                      # 公共基类/工具类
│   └── resources/
│       ├── application.yml              # 主配置
│       ├── application-dev.yml          # 开发环境配置
│       ├── templates/                   # Freemarker模板（38个页面）
│       │   ├── admin/                   # 系统管理页面
│       │   ├── basedata/                # 基础数据页面
│       │   ├── technology/              # 工艺技术页面
│       │   ├── order/                   # 订单页面
│       │   ├── common/                  # 公共组件
│       │   └── digitization/            # 大屏/3D页面
│       ├── static/                      # 静态资源
│       │   ├── js/                      # JavaScript模块
│       │   ├── css/                     # 样式文件
│       │   └── lib/                     # 第三方库
│       └── mapper/                      # MyBatis XML映射
```

---

## 8. 运行与部署

### 8.1 IDE运行（IntelliJ IDEA）

```
1. File → Open → 选择 mes/ 目录
2. 等待Maven依赖下载完成
3. 找到 SparchetypeApplication.java
4. 右键 → Run 'SparchetypeApplication'
5. 浏览器访问 http://localhost:9090
```

### 8.2 Maven命令行

```bash
# 编译
mvn clean compile

# 打包（跳过测试）
mvn clean package -DskipTests

# 运行
java -jar target/mes-1.0.0.jar

# 指定配置文件运行
java -jar target/mes-1.0.0.jar --spring.profiles.active=prod
```

### 8.3 Docker部署

```dockerfile
# Dockerfile (src/main/docker/Dockerfile)
FROM openjdk:8-jre-alpine
VOLUME /tmp
ADD mes-1.0.0.jar app.jar
EXPOSE 9090
ENTRYPOINT ["java", "-Djava.security.egd=file:/dev/./urandom", "-jar", "/app.jar"]
```

```bash
# 构建镜像
mvn clean package docker:build -DskipTests

# 运行容器
docker run -d \
  --name mes-app \
  -p 9090:9090 \
  -e DB_PASSWORD=your_password \
  -e REDIS_PASSWORD=your_redis_password \
  sparchetype/mes:1.0.0
```

### 8.4 Docker Compose（推荐）

```yaml
# docker-compose.yml
version: '3.8'
services:
  mysql:
    image: mysql:8.0
    container_name: mes-mysql
    environment:
      MYSQL_ROOT_PASSWORD: root123
      MYSQL_DATABASE: mes
      MYSQL_CHARSET: utf8mb4
    ports:
      - "3306:3306"
    volumes:
      - ./docs/mes_init.sql:/docker-entrypoint-initdb.d/init.sql
      - mysql_data:/var/lib/mysql

  redis:
    image: redis:6-alpine
    container_name: mes-redis
    ports:
      - "6379:6379"

  mes-app:
    build: .
    container_name: mes-app
    ports:
      - "9090:9090"
    depends_on:
      - mysql
      - redis
    environment:
      SPRING_DATASOURCE_URL: jdbc:mysql://mysql:3306/mes?useUnicode=true&characterEncoding=utf8&useSSL=false&serverTimezone=Asia/Shanghai
      SPRING_DATASOURCE_USERNAME: root
      SPRING_DATASOURCE_PASSWORD: root123
      SPRING_REDIS_HOST: redis

volumes:
  mysql_data:
```

```bash
# 启动所有服务
docker-compose up -d

# 查看日志
docker-compose logs -f mes-app

# 停止
docker-compose down
```

---

## 9. 功能模块

### 9.1 系统管理

| 菜单 | URL | 功能 |
|------|-----|------|
| 用户管理 | `/admin/sys/user/list-ui` | 用户CRUD、角色分配 |
| 角色管理 | `/admin/sys/role/list-ui` | 角色CRUD、权限分配（菜单树） |
| 部门管理 | `/admin/sys/department/list-ui` | 部门CRUD |
| 菜单管理 | `/admin/sys/menu/list-ui` | 菜单树维护 |
| 字典管理 | `/admin/sys/dict/list-ui` | 数据字典维护 |

### 9.2 资源分配管理（基础数据）

| 菜单 | URL | 功能 |
|------|-----|------|
| 班组员工管理 | `/basedata/team/list-ui` | 班组CRUD、部门-用户树选择员工 |
| 编组设备管理 | `/basedata/equipment-group/list-ui` | 设备编组+设备关联 |
| 设备管理 | `/basedata/equipment/list-ui` | 设备CRUD |
| 加工单元定义 | `/basedata/process-unit/list-ui` | 加工单元+班组绑定 |
| 物料信息维护 | `/basedata/materile/list-ui` | 物料主数据+工艺流程关联 |
| 库房库位管理 | `/basedata/warehouse/list-ui` | 库房+库位联动+3D仓库 |
| 质检标准定义 | `/basedata/quality/list-ui` | 质检标准CRUD |

### 9.3 工艺技术管理

| 菜单 | URL | 功能 |
|------|-----|------|
| 零部件定义 | `/technology/component/list-ui` | 零部件CRUD |
| 产品BOM管理 | `/technology/bom/list-ui` | BOM头表+物料搜索+BOM树 |
| 工序信息定义 | `/basedata/sp-oper/list-ui` | 工序CRUD |
| 工艺流程管理 | `/basedata/flow/process/list-ui` | 流程+工序穿梭框 |
| 工艺内容编制 | `/technology/oper-content/list-ui` | 工序SOP编制 |
| 产品工艺查询 | `/technology/oper-query/list-ui` | 多维度工艺查询 |

### 9.4 订单生产管理

| 菜单 | URL | 功能 |
|------|-----|------|
| 订单下发 | `/order/release/list-ui` | 生产订单管理 |
| 生产计划 | `/order/plan/list-ui` | 生产计划/MRP |
| 入库确认 | `/order/inbound/list-ui` | 完工入库 |
| 出库确认 | `/order/outbound/list-ui` | 物料出库 |
| 人员派工 | `/order/dispatch/list-ui` | 人员作业派工 |
| 设备派工 | `/order/dispatch/equip-list-ui` | 设备作业派工 |

### 9.5 数字化平台

| 菜单 | URL | 功能 |
|------|-----|------|
| 智慧大屏 | `/digitization/plan/plan-ui` | 生产数据可视化看板 |
| 数字仿真3D仓库 | `/digital/simulation/list-ui` | Three.js 3D仓库仿真 |

---

## 10. API接口文档

启动项目后，访问 Swagger UI：

```
http://localhost:9090/swagger-ui.html
```

### 10.1 通用响应格式

```json
{
  "code": 0,
  "msg": "操作成功",
  "data": {
    "records": [...],
    "total": 100,
    "size": 10,
    "current": 1
  }
}
```

| code | 含义 |
|------|------|
| 0 | 操作成功 |
| 非0 | 操作失败（msg字段包含错误信息） |

### 10.2 核心API端点

```
# 系统管理
POST  /admin/sys/user/page              # 用户分页查询
POST  /admin/sys/user/add-or-update     # 用户新增/修改
POST  /admin/sys/role/save-menu         # 保存角色权限
GET   /admin/sys/role/menu-tree         # 获取菜单树（带权限标记）
GET   /admin/list/index/menu/tree       # 首页菜单树

# 基础数据
POST  /basedata/materile/page           # 物料分页查询
POST  /basedata/materile/add-or-update  # 物料新增/修改
GET   /basedata/flow/list               # 流程全部数据（下拉框用）
GET   /basedata/dict/list/{type}        # 字典数据（按类型）
POST  /basedata/team/team-user/add      # 添加班组员工
GET   /basedata/team/dept-user-tree     # 部门-用户树

# 工艺技术
POST  /technology/bom/page              # BOM分页查询
POST  /technology/bom/add-or-update     # BOM新增/修改
POST  /basedata/sp-oper/page            # 工序分页查询
POST  /technology/oper-content/save     # 保存工艺内容
POST  /technology/oper-query/page       # 工艺查询
```

---

## 11. 常见问题

### 11.1 端口被占用

```
错误：Port 9090 is already in use
解决：修改 application-dev.yml 中 server.port 的值，或终止占用进程
     netstat -ano | findstr 9090    # Windows
     lsof -i:9090                    # Linux/Mac
```

### 11.2 数据库连接失败

```
错误：Communications link failure
检查：
  1. MySQL服务是否启动
  2. application-dev.yml 中数据库URL/用户名/密码是否正确
  3. 数据库 mes 是否已创建
  4. MySQL时区设置：SET GLOBAL time_zone = '+8:00';
```

### 11.3 Redis连接失败

```
错误：Unable to connect to Redis
解决：
  1. 检查Redis服务是否启动：redis-cli ping
  2. 如果不需要Redis，可临时注释掉Redis相关依赖和配置
```

### 11.4 Freemarker模板找不到

```
错误：Template "xxx" not found
检查：
  1. 模板文件是否存在于 src/main/resources/templates/ 目录
  2. application-dev.yml 中 freemarker.templateLoaderPath 配置是否正确
  3. 开发环境设置 cache: false 确保模板实时生效
```

### 11.5 登录后页面404

```
可能原因：
  1. 数据库 sp_sys_menu 表中菜单URL与实际控制器路径不匹配
  2. 控制器中的 @RequestMapping 路径与菜单URL不一致
查询菜单URL：
  SELECT id, name, url FROM mes.sp_sys_menu WHERE grade IN ('2','3');
对比控制器路径确认一致性。
```

### 11.6 静态资源404

```
解决：
  确认 application-dev.yml 中配置了：
  spring.mvc.static-path-pattern: /static/**
  静态资源放在 src/main/resources/static/ 目录
```

---

## 附录

### A. 快速启动检查清单

- [ ] JDK 1.8 已安装：`java -version`
- [ ] Maven 已安装：`mvn -v`
- [ ] MySQL 已启动：`mysql -u root -p -e "SELECT 1"`
- [ ] Redis 已启动：`redis-cli ping`
- [ ] 数据库 `mes` 已创建
- [ ] 数据表已建好
- [ ] `application-dev.yml` 密码已修改
- [ ] 端口 9090 未被占用

### B. 默认账号密码

| 用户 | 密码 | 角色 |
|------|------|------|
| admin | admin | 超级管理员 |

> ⚠️ **安全提醒**：生产环境部署前务必修改默认管理员密码，使用SHA256加密存储。

### C. 相关链接

| 资源 | 地址 |
|------|------|
| 项目仓库 | https://gitee.com/wangziyangyang/MES-Sprongboot |
| Spring Boot文档 | https://docs.spring.io/spring-boot/docs/2.1.7.RELEASE/reference/html/ |
| MyBatis-Plus文档 | https://baomidou.com/ |
| Layui文档 | https://layui.dev/ |
| Shiro文档 | https://shiro.apache.org/ |
