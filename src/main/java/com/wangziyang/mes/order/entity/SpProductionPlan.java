package com.wangziyang.mes.order.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import com.wangziyang.mes.common.BaseEntity;

/**
 * 生产计划/工单实体 - 4.4 订单生产计划管理
 * 订单经MRP运算后拆分为多个生产任务(工单)
 */
@TableName("sp_production_plan")
public class SpProductionPlan extends BaseEntity {

    private static final long serialVersionUID = 1L;

    /** 所属订单编号 */
    private String orderCode;

    /** 产品序列号(SNxxx) */
    private String productSn;

    /** 任务序列号(FOxxx) */
    private String taskSn;

    /** 产品物料名称 */
    private String productName;

    /** 工序名称 */
    private String operName;

    /** 加工单元名称 */
    private String processUnitName;

    /** 加工单元类型 */
    private String processUnitType;

    /** 计划开工日期 */
    private String planStartDate;

    /** 计划完工日期 */
    private String planEndDate;

    /** 制造周期(h) */
    private Double manufacturingCycle;

    /** 工时(h) */
    private Double operHours;

    /** 计划状态(未下发/已下发/已派工/已开工/已完工/待检验) */
    private String planStatus;

    /** 需求数量 */
    private Integer demandQty;

    /** 是否需要检验 */
    private String needInspection;

    /** 实际开工日期 */
    private String actualStartDate;

    /** 实际完工日期 */
    private String actualEndDate;

    /** 派工日期 */
    private String dispatchDate;

    /** 派工人员 */
    private String dispatchUser;

    public String getOrderCode() { return orderCode; }
    public void setOrderCode(String orderCode) { this.orderCode = orderCode; }
    public String getProductSn() { return productSn; }
    public void setProductSn(String productSn) { this.productSn = productSn; }
    public String getTaskSn() { return taskSn; }
    public void setTaskSn(String taskSn) { this.taskSn = taskSn; }
    public String getProductName() { return productName; }
    public void setProductName(String productName) { this.productName = productName; }
    public String getOperName() { return operName; }
    public void setOperName(String operName) { this.operName = operName; }
    public String getProcessUnitName() { return processUnitName; }
    public void setProcessUnitName(String processUnitName) { this.processUnitName = processUnitName; }
    public String getProcessUnitType() { return processUnitType; }
    public void setProcessUnitType(String processUnitType) { this.processUnitType = processUnitType; }
    public String getPlanStartDate() { return planStartDate; }
    public void setPlanStartDate(String planStartDate) { this.planStartDate = planStartDate; }
    public String getPlanEndDate() { return planEndDate; }
    public void setPlanEndDate(String planEndDate) { this.planEndDate = planEndDate; }
    public Double getManufacturingCycle() { return manufacturingCycle; }
    public void setManufacturingCycle(Double manufacturingCycle) { this.manufacturingCycle = manufacturingCycle; }
    public Double getOperHours() { return operHours; }
    public void setOperHours(Double operHours) { this.operHours = operHours; }
    public String getPlanStatus() { return planStatus; }
    public void setPlanStatus(String planStatus) { this.planStatus = planStatus; }
    public Integer getDemandQty() { return demandQty; }
    public void setDemandQty(Integer demandQty) { this.demandQty = demandQty; }
    public String getNeedInspection() { return needInspection; }
    public void setNeedInspection(String needInspection) { this.needInspection = needInspection; }
    public String getActualStartDate() { return actualStartDate; }
    public void setActualStartDate(String actualStartDate) { this.actualStartDate = actualStartDate; }
    public String getActualEndDate() { return actualEndDate; }
    public void setActualEndDate(String actualEndDate) { this.actualEndDate = actualEndDate; }
    public String getDispatchDate() { return dispatchDate; }
    public void setDispatchDate(String dispatchDate) { this.dispatchDate = dispatchDate; }
    public String getDispatchUser() { return dispatchUser; }
    public void setDispatchUser(String dispatchUser) { this.dispatchUser = dispatchUser; }
}
