package com.wangziyang.mes.basedata.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import com.wangziyang.mes.common.BaseEntity;

/**
 * 设备编组-设备关联实体
 */
@TableName("sp_equipment_group_item")
public class SpEquipmentGroupItem extends BaseEntity {

    private static final long serialVersionUID = 1L;

    /** 编组ID */
    private String groupId;

    /** 设备编码 */
    private String equipmentCode;

    /** 备注信息 */
    private String remark;

    public String getGroupId() { return groupId; }
    public void setGroupId(String groupId) { this.groupId = groupId; }
    public String getEquipmentCode() { return equipmentCode; }
    public void setEquipmentCode(String equipmentCode) { this.equipmentCode = equipmentCode; }
    public String getRemark() { return remark; }
    public void setRemark(String remark) { this.remark = remark; }
}
