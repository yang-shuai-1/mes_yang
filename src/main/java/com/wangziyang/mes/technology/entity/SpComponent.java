package com.wangziyang.mes.technology.entity;

import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableName;
import com.wangziyang.mes.common.BaseEntity;

/**
 * 零部件(组件)定义实体 - 4.2 BOM与组件数据管理
 * 组件为自制半成品，如主板单元、机箱单元
 */
@TableName("sp_component")
public class SpComponent extends BaseEntity {

    private static final long serialVersionUID = 1L;

    /** 零部件编号(系统自动生成, 如BOM000002) */
    private String componentCode;

    /** 零部件名称 */
    private String componentName;

    /** 零部件描述 */
    private String componentDesc;

    /** 备注信息 */
    private String remark;

    @TableField(value = "is_deleted")
    private String deleted;

    public String getComponentCode() { return componentCode; }
    public void setComponentCode(String componentCode) { this.componentCode = componentCode; }
    public String getComponentName() { return componentName; }
    public void setComponentName(String componentName) { this.componentName = componentName; }
    public String getComponentDesc() { return componentDesc; }
    public void setComponentDesc(String componentDesc) { this.componentDesc = componentDesc; }
    public String getRemark() { return remark; }
    public void setRemark(String remark) { this.remark = remark; }
    public String getDeleted() { return deleted; }
    public void setDeleted(String deleted) { this.deleted = deleted; }
}
