package com.wangziyang.mes.order.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import com.wangziyang.mes.common.BaseEntity;

/**
 * 派工单实体 - 4.7 作业派工的管理
 * 派工单是最小生产指令，下发到工位
 */
@TableName("sp_dispatch_order")
public class SpDispatchOrder extends BaseEntity {

    private static final long serialVersionUID = 1L;

    /** 派工单号 */
    private String dispatchCode;

    /** 任务序列号(关联生产计划) */
    private String taskSn;

    /** 产品序列号 */
    private String productSn;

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

    /** 工时(h) */
    private Double operHours;

    /** 任务状态(已下发/已派工/已开工/已完工/待检验/废补) */
    private String taskStatus;

    /** 实际开工日期 */
    private String actualStartDate;

    /** 实际完工日期 */
    private String actualEndDate;

    /** 派工日期 */
    private String dispatchDate;

    /** 派工类型(人员作业/设备作业) */
    private String dispatchType;

    /** 派工班组 */
    private String teamName;

    /** 派工作业员 */
    private String workerName;

    /** 是否需要检验 */
    private String needInspection;

    /** 是否首件 */
    private String isFirstPiece;

    /** 生产条件(具备/不具备) */
    private String productionCondition;

    /** 备注 */
    private String remark;

    public String getDispatchCode() { return dispatchCode; }
    public void setDispatchCode(String dispatchCode) { this.dispatchCode = dispatchCode; }
    public String getTaskSn() { return taskSn; }
    public void setTaskSn(String taskSn) { this.taskSn = taskSn; }
    public String getProductSn() { return productSn; }
    public void setProductSn(String productSn) { this.productSn = productSn; }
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
    public Double getOperHours() { return operHours; }
    public void setOperHours(Double operHours) { this.operHours = operHours; }
    public String getTaskStatus() { return taskStatus; }
    public void setTaskStatus(String taskStatus) { this.taskStatus = taskStatus; }
    public String getActualStartDate() { return actualStartDate; }
    public void setActualStartDate(String actualStartDate) { this.actualStartDate = actualStartDate; }
    public String getActualEndDate() { return actualEndDate; }
    public void setActualEndDate(String actualEndDate) { this.actualEndDate = actualEndDate; }
    public String getDispatchDate() { return dispatchDate; }
    public void setDispatchDate(String dispatchDate) { this.dispatchDate = dispatchDate; }
    public String getDispatchType() { return dispatchType; }
    public void setDispatchType(String dispatchType) { this.dispatchType = dispatchType; }
    public String getTeamName() { return teamName; }
    public void setTeamName(String teamName) { this.teamName = teamName; }
    public String getWorkerName() { return workerName; }
    public void setWorkerName(String workerName) { this.workerName = workerName; }
    public String getNeedInspection() { return needInspection; }
    public void setNeedInspection(String needInspection) { this.needInspection = needInspection; }
    public String getIsFirstPiece() { return isFirstPiece; }
    public void setIsFirstPiece(String isFirstPiece) { this.isFirstPiece = isFirstPiece; }
    public String getProductionCondition() { return productionCondition; }
    public void setProductionCondition(String productionCondition) { this.productionCondition = productionCondition; }
    public String getRemark() { return remark; }
    public void setRemark(String remark) { this.remark = remark; }
}
