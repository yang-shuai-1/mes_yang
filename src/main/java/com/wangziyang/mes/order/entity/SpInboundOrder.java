package com.wangziyang.mes.order.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import com.wangziyang.mes.common.BaseEntity;

/** 入库单实体 - 4.5 物料准备与配送管理 */
@TableName("sp_inbound_order")
public class SpInboundOrder extends BaseEntity {

    private static final long serialVersionUID = 1L;

    private String inboundCode;    // 入库单号(如RK20240817-00001)
    private String orderCode;      // 关联订单编号
    private String materielCode;   // 物料编码
    private String materielName;   // 物料名称
    private String unit;           // 计量单位
    private String batchNo;        // 批次号
    private String warehouseCode;  // 库房编码
    private String locationCode;   // 库位编码
    private Integer qty;           // 数量
    private String status;         // 状态(待确认/已登账)
    private String remark;

    public String getInboundCode() { return inboundCode; }
    public void setInboundCode(String inboundCode) { this.inboundCode = inboundCode; }
    public String getOrderCode() { return orderCode; }
    public void setOrderCode(String orderCode) { this.orderCode = orderCode; }
    public String getMaterielCode() { return materielCode; }
    public void setMaterielCode(String materielCode) { this.materielCode = materielCode; }
    public String getMaterielName() { return materielName; }
    public void setMaterielName(String materielName) { this.materielName = materielName; }
    public String getUnit() { return unit; }
    public void setUnit(String unit) { this.unit = unit; }
    public String getBatchNo() { return batchNo; }
    public void setBatchNo(String batchNo) { this.batchNo = batchNo; }
    public String getWarehouseCode() { return warehouseCode; }
    public void setWarehouseCode(String warehouseCode) { this.warehouseCode = warehouseCode; }
    public String getLocationCode() { return locationCode; }
    public void setLocationCode(String locationCode) { this.locationCode = locationCode; }
    public Integer getQty() { return qty; }
    public void setQty(Integer qty) { this.qty = qty; }
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
    public String getRemark() { return remark; }
    public void setRemark(String remark) { this.remark = remark; }
}
