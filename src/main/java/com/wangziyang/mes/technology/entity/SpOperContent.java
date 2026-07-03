package com.wangziyang.mes.technology.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import com.wangziyang.mes.common.BaseEntity;

/**
 * 工艺内容编制(SOP)实体 - 4.3 工艺设计管理
 * 每道工序的详细作业指导书内容
 */
@TableName("sp_oper_content")
public class SpOperContent extends BaseEntity {

    private static final long serialVersionUID = 1L;

    /** 工艺编号(关联工艺流程) */
    private String flowOperId;

    /** 工序编号 */
    private String operCode;

    /** 工序主信息-JSON */
    private String mainInfo;

    /** 工序内容(操作步骤) */
    private String operContent;

    /** 工序要求(技术要求/是否需检验) */
    private String operRequirement;

    /** 注意事项 */
    private String precautions;

    /** 工装设备(JSON) */
    private String equipment;

    /** 技术文档URL */
    private String techDocUrl;

    /** 备料清单(JSON) */
    private String materialList;

    /** 是否完成编制 */
    private String isCompleted;

    public String getFlowOperId() { return flowOperId; }
    public void setFlowOperId(String flowOperId) { this.flowOperId = flowOperId; }
    public String getOperCode() { return operCode; }
    public void setOperCode(String operCode) { this.operCode = operCode; }
    public String getMainInfo() { return mainInfo; }
    public void setMainInfo(String mainInfo) { this.mainInfo = mainInfo; }
    public String getOperContent() { return operContent; }
    public void setOperContent(String operContent) { this.operContent = operContent; }
    public String getOperRequirement() { return operRequirement; }
    public void setOperRequirement(String operRequirement) { this.operRequirement = operRequirement; }
    public String getPrecautions() { return precautions; }
    public void setPrecautions(String precautions) { this.precautions = precautions; }
    public String getEquipment() { return equipment; }
    public void setEquipment(String equipment) { this.equipment = equipment; }
    public String getTechDocUrl() { return techDocUrl; }
    public void setTechDocUrl(String techDocUrl) { this.techDocUrl = techDocUrl; }
    public String getMaterialList() { return materialList; }
    public void setMaterialList(String materialList) { this.materialList = materialList; }
    public String getIsCompleted() { return isCompleted; }
    public void setIsCompleted(String isCompleted) { this.isCompleted = isCompleted; }
}
