package com.wangziyang.mes.basedata.entity;

import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableName;
import com.wangziyang.mes.common.BaseEntity;

/**
 * 库房实体
 */
@TableName("sp_warehouse")
public class SpWarehouse extends BaseEntity {

    private static final long serialVersionUID = 1L;

    /** 库房编码 */
    private String warehouseCode;

    /** 库房名称 */
    private String warehouseName;

    /** 库房类型(零件库/产品库/原材料库/半成品库) */
    private String warehouseType;

    /** 库房描述 */
    private String warehouseDesc;

    /** 库房规格-组数 */
    private Integer groupCount;

    /** 库房规格-排数 */
    private Integer rowCount;

    /** 库房规格-层数 */
    private Integer layerCount;

    /** 库房规格-列数 */
    private Integer colCount;

    @TableField(value = "is_deleted")
    private String deleted;

    public String getWarehouseCode() { return warehouseCode; }
    public void setWarehouseCode(String warehouseCode) { this.warehouseCode = warehouseCode; }
    public String getWarehouseName() { return warehouseName; }
    public void setWarehouseName(String warehouseName) { this.warehouseName = warehouseName; }
    public String getWarehouseType() { return warehouseType; }
    public void setWarehouseType(String warehouseType) { this.warehouseType = warehouseType; }
    public String getWarehouseDesc() { return warehouseDesc; }
    public void setWarehouseDesc(String warehouseDesc) { this.warehouseDesc = warehouseDesc; }
    public Integer getGroupCount() { return groupCount; }
    public void setGroupCount(Integer groupCount) { this.groupCount = groupCount; }
    public Integer getRowCount() { return rowCount; }
    public void setRowCount(Integer rowCount) { this.rowCount = rowCount; }
    public Integer getLayerCount() { return layerCount; }
    public void setLayerCount(Integer layerCount) { this.layerCount = layerCount; }
    public Integer getColCount() { return colCount; }
    public void setColCount(Integer colCount) { this.colCount = colCount; }
    public String getDeleted() { return deleted; }
    public void setDeleted(String deleted) { this.deleted = deleted; }
}
