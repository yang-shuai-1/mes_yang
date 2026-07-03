package com.wangziyang.mes.order.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import com.wangziyang.mes.common.BaseEntity;

/**
 * 生产订单实体 - 4.4 订单生产计划管理
 * 支持需求订单和预测订单两种类型
 *
 * @author WangZiYang
 * @since 2020-07-01
 */
@TableName("sp_order")
public class SpOrder extends BaseEntity {

    private static final long serialVersionUID = 1L;

    /** 订单编号(如MO20240815-002) */
    private String orderCode;

    /** 订单描述 */
    private String orderDescription;

    /** 订单数量 */
    private Integer qty;

    /** 订单类型: 需求订单/预测订单 */
    private String orderType;

    /** 产品物料编码(BOM) */
    private String materiel;

    /** 产品物料名称 */
    private String materielDesc;

    /** 产品工艺编号 */
    private String productProcess;

    /** 工作号 */
    private String workNo;

    /** 计划开工日期 */
    private String planStartDate;

    /** 计划交付日期(需求订单按此逆向排产) */
    private String planDeliveryDate;

    /** 计划结束时间 */
    private String planEndTime;

    /** 审核状态: 审核中/已完成 */
    private String auditStatus;

    /** 运算状态: 待运算/运算完成 */
    private String calcStatus;

    /** 流程ID */
    private String flowId;

    /** 状态 1创建 2进行中 3订单结束 4订单终结 */
    private Integer statue;

    /** 备注信息 */
    private String remark;

    // ========== getters and setters ==========

    public String getOrderCode() { return orderCode; }
    public void setOrderCode(String orderCode) { this.orderCode = orderCode; }

    public String getOrderDescription() { return orderDescription; }
    public void setOrderDescription(String orderDescription) { this.orderDescription = orderDescription; }

    public Integer getQty() { return qty; }
    public void setQty(Integer qty) { this.qty = qty; }

    public String getOrderType() { return orderType; }
    public void setOrderType(String orderType) { this.orderType = orderType; }

    public String getMateriel() { return materiel; }
    public void setMateriel(String materiel) { this.materiel = materiel; }

    public String getMaterielDesc() { return materielDesc; }
    public void setMaterielDesc(String materielDesc) { this.materielDesc = materielDesc; }

    public String getProductProcess() { return productProcess; }
    public void setProductProcess(String productProcess) { this.productProcess = productProcess; }

    public String getWorkNo() { return workNo; }
    public void setWorkNo(String workNo) { this.workNo = workNo; }

    public String getPlanStartDate() { return planStartDate; }
    public void setPlanStartDate(String planStartDate) { this.planStartDate = planStartDate; }

    public String getPlanDeliveryDate() { return planDeliveryDate; }
    public void setPlanDeliveryDate(String planDeliveryDate) { this.planDeliveryDate = planDeliveryDate; }

    public String getPlanEndTime() { return planEndTime; }
    public void setPlanEndTime(String planEndTime) { this.planEndTime = planEndTime; }

    public String getAuditStatus() { return auditStatus; }
    public void setAuditStatus(String auditStatus) { this.auditStatus = auditStatus; }

    public String getCalcStatus() { return calcStatus; }
    public void setCalcStatus(String calcStatus) { this.calcStatus = calcStatus; }

    public String getFlowId() { return flowId; }
    public void setFlowId(String flowId) { this.flowId = flowId; }

    public Integer getStatue() { return statue; }
    public void setStatue(Integer statue) { this.statue = statue; }

    public String getRemark() { return remark; }
    public void setRemark(String remark) { this.remark = remark; }

    @Override
    public String toString() {
        return "SpOrder{" +
            "orderCode=" + orderCode +
            ", orderType=" + orderType +
            ", materiel=" + materiel +
            ", qty=" + qty +
            ", auditStatus=" + auditStatus +
            ", calcStatus=" + calcStatus +
        "}";
    }
}
