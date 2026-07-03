package com.wangziyang.mes.basedata.entity;

import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableName;
import com.wangziyang.mes.common.BaseEntity;

/**
 * 库位实体
 */
@TableName("sp_warehouse_location")
public class SpWarehouseLocation extends BaseEntity {

    private static final long serialVersionUID = 1L;

    /** 库位编码 */
    private String locationCode;

    /** 所属库房编码 */
    private String warehouseCode;

    /** 所属库房ID */
    private String warehouseId;

    /** 库位状态(正常/占用/锁定) */
    private String status;

    /** 备注信息 */
    private String remark;

    @TableField(value = "is_deleted")
    private String deleted;

    public String getLocationCode() { return locationCode; }
    public void setLocationCode(String locationCode) { this.locationCode = locationCode; }
    public String getWarehouseCode() { return warehouseCode; }
    public void setWarehouseCode(String warehouseCode) { this.warehouseCode = warehouseCode; }
    public String getWarehouseId() { return warehouseId; }
    public void setWarehouseId(String warehouseId) { this.warehouseId = warehouseId; }
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
    public String getRemark() { return remark; }
    public void setRemark(String remark) { this.remark = remark; }
    public String getDeleted() { return deleted; }
    public void setDeleted(String deleted) { this.deleted = deleted; }
}
