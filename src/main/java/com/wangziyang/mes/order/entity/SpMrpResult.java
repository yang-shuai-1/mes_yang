package com.wangziyang.mes.order.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import com.wangziyang.mes.common.BaseEntity;

/**
 * MRP运算结果 - 物料需求计划明细 - 4.5 物料准备与配送管理
 */
@TableName("sp_mrp_result")
public class SpMrpResult extends BaseEntity {

    private static final long serialVersionUID = 1L;

    /** 所属订单编号 */
    private String orderCode;

    /** 产品序列号 */
    private String productSn;

    /** 任务序列号 */
    private String taskSn;

    /** 产品物料名称 */
    private String productName;

    /** 加工单元名称 */
    private String processUnitName;

    /** 物料编码 */
    private String materielCode;

    /** 物料名称 */
    private String materielName;

    /** 需求数量 */
    private Integer demandQty;

    /** 计量单位 */
    private String unit;

    /** 需求日期 */
    private String demandDate;

    /** 净需求数量 */
    private Integer netDemandQty;

    /** 配送状态(未下发/已下发) */
    private String deliveryStatus;

    /** 出库数量 */
    private Integer outQty;

    /** 生成入库单状态(未生成/已生成) */
    private String inboundStatus;

    public String getOrderCode() { return orderCode; }
    public void setOrderCode(String orderCode) { this.orderCode = orderCode; }
    public String getProductSn() { return productSn; }
    public void setProductSn(String productSn) { this.productSn = productSn; }
    public String getTaskSn() { return taskSn; }
    public void setTaskSn(String taskSn) { this.taskSn = taskSn; }
    public String getProductName() { return productName; }
    public void setProductName(String productName) { this.productName = productName; }
    public String getProcessUnitName() { return processUnitName; }
    public void setProcessUnitName(String processUnitName) { this.processUnitName = processUnitName; }
    public String getMaterielCode() { return materielCode; }
    public void setMaterielCode(String materielCode) { this.materielCode = materielCode; }
    public String getMaterielName() { return materielName; }
    public void setMaterielName(String materielName) { this.materielName = materielName; }
    public Integer getDemandQty() { return demandQty; }
    public void setDemandQty(Integer demandQty) { this.demandQty = demandQty; }
    public String getUnit() { return unit; }
    public void setUnit(String unit) { this.unit = unit; }
    public String getDemandDate() { return demandDate; }
    public void setDemandDate(String demandDate) { this.demandDate = demandDate; }
    public Integer getNetDemandQty() { return netDemandQty; }
    public void setNetDemandQty(Integer netDemandQty) { this.netDemandQty = netDemandQty; }
    public String getDeliveryStatus() { return deliveryStatus; }
    public void setDeliveryStatus(String deliveryStatus) { this.deliveryStatus = deliveryStatus; }
    public Integer getOutQty() { return outQty; }
    public void setOutQty(Integer outQty) { this.outQty = outQty; }
    public String getInboundStatus() { return inboundStatus; }
    public void setInboundStatus(String inboundStatus) { this.inboundStatus = inboundStatus; }
}
