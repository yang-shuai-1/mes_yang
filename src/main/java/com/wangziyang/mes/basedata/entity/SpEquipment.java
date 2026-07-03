package com.wangziyang.mes.basedata.entity;

import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableName;
import com.wangziyang.mes.common.BaseEntity;

/**
 * 生产设备实体
 */
@TableName("sp_equipment")
public class SpEquipment extends BaseEntity {

    private static final long serialVersionUID = 1L;

    /** 设备编码 */
    private String equipmentCode;

    /** 设备名称 */
    private String equipmentName;

    /** 设备型号/规格 */
    private String equipmentModel;

    /** 生产工艺 */
    private String productionProcess;

    /** 设备连接方式(边缘智能网关/KingIOServe) */
    private String connectionType;

    /** 备注信息 */
    private String remark;

    @TableField(value = "is_deleted")
    private String deleted;

    public String getEquipmentCode() { return equipmentCode; }
    public void setEquipmentCode(String equipmentCode) { this.equipmentCode = equipmentCode; }
    public String getEquipmentName() { return equipmentName; }
    public void setEquipmentName(String equipmentName) { this.equipmentName = equipmentName; }
    public String getEquipmentModel() { return equipmentModel; }
    public void setEquipmentModel(String equipmentModel) { this.equipmentModel = equipmentModel; }
    public String getProductionProcess() { return productionProcess; }
    public void setProductionProcess(String productionProcess) { this.productionProcess = productionProcess; }
    public String getConnectionType() { return connectionType; }
    public void setConnectionType(String connectionType) { this.connectionType = connectionType; }
    public String getRemark() { return remark; }
    public void setRemark(String remark) { this.remark = remark; }
    public String getDeleted() { return deleted; }
    public void setDeleted(String deleted) { this.deleted = deleted; }
}
