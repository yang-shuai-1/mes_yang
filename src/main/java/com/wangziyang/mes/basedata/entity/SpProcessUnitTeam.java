package com.wangziyang.mes.basedata.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import com.wangziyang.mes.common.BaseEntity;

/**
 * 加工单元-班组绑定实体
 */
@TableName("sp_process_unit_team")
public class SpProcessUnitTeam extends BaseEntity {

    private static final long serialVersionUID = 1L;

    /** 加工单元ID */
    private String unitId;

    /** 班组代码 */
    private String teamCode;

    /** 班组名称 */
    private String teamName;

    /** 备注信息 */
    private String remark;

    public String getUnitId() { return unitId; }
    public void setUnitId(String unitId) { this.unitId = unitId; }
    public String getTeamCode() { return teamCode; }
    public void setTeamCode(String teamCode) { this.teamCode = teamCode; }
    public String getTeamName() { return teamName; }
    public void setTeamName(String teamName) { this.teamName = teamName; }
    public String getRemark() { return remark; }
    public void setRemark(String remark) { this.remark = remark; }
}
