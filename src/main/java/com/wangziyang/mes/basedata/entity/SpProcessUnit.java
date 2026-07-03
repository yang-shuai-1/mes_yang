package com.wangziyang.mes.basedata.entity;

import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableName;
import com.wangziyang.mes.common.BaseEntity;

/**
 * 加工单元实体
 */
@TableName("sp_process_unit")
public class SpProcessUnit extends BaseEntity {

    private static final long serialVersionUID = 1L;

    /** 加工单元代码 */
    private String unitCode;

    /** 加工单元名称 */
    private String unitName;

    /** 日标准产能(小时) */
    private Double standardCapacity;

    /** 是否有线边库(是/否) */
    private String hasLineWarehouse;

    /** 加工单元类型(人员作业单元/设备作业单元) */
    private String unitType;

    /** 加工单元描述 */
    private String unitDesc;

    /** 备注信息 */
    private String remark;

    @TableField(value = "is_deleted")
    private String deleted;

    public String getUnitCode() { return unitCode; }
    public void setUnitCode(String unitCode) { this.unitCode = unitCode; }
    public String getUnitName() { return unitName; }
    public void setUnitName(String unitName) { this.unitName = unitName; }
    public Double getStandardCapacity() { return standardCapacity; }
    public void setStandardCapacity(Double standardCapacity) { this.standardCapacity = standardCapacity; }
    public String getHasLineWarehouse() { return hasLineWarehouse; }
    public void setHasLineWarehouse(String hasLineWarehouse) { this.hasLineWarehouse = hasLineWarehouse; }
    public String getUnitType() { return unitType; }
    public void setUnitType(String unitType) { this.unitType = unitType; }
    public String getUnitDesc() { return unitDesc; }
    public void setUnitDesc(String unitDesc) { this.unitDesc = unitDesc; }
    public String getRemark() { return remark; }
    public void setRemark(String remark) { this.remark = remark; }
    public String getDeleted() { return deleted; }
    public void setDeleted(String deleted) { this.deleted = deleted; }
}
