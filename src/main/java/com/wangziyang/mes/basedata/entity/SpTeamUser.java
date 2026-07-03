package com.wangziyang.mes.basedata.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import com.wangziyang.mes.common.BaseEntity;

/**
 * 班组-用户关联实体
 */
@TableName("sp_team_user")
public class SpTeamUser extends BaseEntity {

    private static final long serialVersionUID = 1L;

    /** 班组ID */
    private String teamId;

    /** 用户ID */
    private String userId;

    /** 用户编码 */
    private String userCode;

    /** 状态 */
    private String status;

    public String getTeamId() { return teamId; }
    public void setTeamId(String teamId) { this.teamId = teamId; }
    public String getUserId() { return userId; }
    public void setUserId(String userId) { this.userId = userId; }
    public String getUserCode() { return userCode; }
    public void setUserCode(String userCode) { this.userCode = userCode; }
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
}
