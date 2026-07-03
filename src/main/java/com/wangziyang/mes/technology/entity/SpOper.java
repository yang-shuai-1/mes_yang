package com.wangziyang.mes.technology.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import com.wangziyang.mes.common.BaseEntity;

/**
 * <p>
 *工序实体类
 * </p>
 *
 * @author WangZiYang
 * @since 2020-03-14
 */
@TableName(value = "sp_oper")
public class SpOper extends BaseEntity {

    private static final long serialVersionUID = 1L;
    /**
     * 工序
     */
    private String oper;
    /**
     * 工序描述
     */
    private String operDesc;

    /** 工序工时(h) */
    private Double operHours;

    /** 制造周期(h) */
    private Double manufacturingCycle;

    /** 加工单元名称 */
    private String processUnitName;

    /** 加工单元类型(人员作业单元/设备作业单元) */
    private String processUnitType;

    /** 是否生成生产计划 */
    private String generatePlan;

    /** 备注信息 */
    private String remark;


    @Override
    public String toString() {
        return "SpOper{" +
                "oper=" + oper +
                ", operDesc=" + operDesc +
                "}";
    }

    /**
     * 获取 工序
     *
     * @return oper 工序
     */
    public String getOper() {
        return this.oper;
    }

    /**
     * 设置 工序
     *
     * @param oper 工序
     */
    public void setOper(String oper) {
        this.oper = oper;
    }

    /**
     * 获取 工序描述
     *
     * @return operDesc 工序描述
     */
    public String getOperDesc() {
        return this.operDesc;
    }

    /**
     * 设置 工序描述
     *
     * @param operDesc 工序描述
     */
    public void setOperDesc(String operDesc) {
        this.operDesc = operDesc;
    }

    public Double getOperHours() { return operHours; }
    public void setOperHours(Double operHours) { this.operHours = operHours; }
    public Double getManufacturingCycle() { return manufacturingCycle; }
    public void setManufacturingCycle(Double manufacturingCycle) { this.manufacturingCycle = manufacturingCycle; }
    public String getProcessUnitName() { return processUnitName; }
    public void setProcessUnitName(String processUnitName) { this.processUnitName = processUnitName; }
    public String getProcessUnitType() { return processUnitType; }
    public void setProcessUnitType(String processUnitType) { this.processUnitType = processUnitType; }
    public String getGeneratePlan() { return generatePlan; }
    public void setGeneratePlan(String generatePlan) { this.generatePlan = generatePlan; }
    public String getRemark() { return remark; }
    public void setRemark(String remark) { this.remark = remark; }
}
