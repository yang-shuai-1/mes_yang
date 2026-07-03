package com.wangziyang.mes.basedata.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import com.wangziyang.mes.common.BaseEntity;

/**
 * 质量标准实体 - 4.6 质量活动的准备
 * 定义检验方法、检验标准、检验规则、质量问题类型
 */
@TableName("sp_quality_standard")
public class SpQualityStandard extends BaseEntity {

    private static final long serialVersionUID = 1L;

    /** 标准编号 */
    private String standardCode;

    /** 标准名称 */
    private String standardName;

    /** 标准类型(检验方法/检验标准/检验规则/质量问题类型) */
    private String standardType;

    /** 适用工序 */
    private String operCode;

    /** 标准内容(JSON) */
    private String content;

    /** 缺陷级别(A致命/B严重/C一般/D轻微) */
    private String defectLevel;

    /** 备注 */
    private String remark;

    public String getStandardCode() { return standardCode; }
    public void setStandardCode(String standardCode) { this.standardCode = standardCode; }
    public String getStandardName() { return standardName; }
    public void setStandardName(String standardName) { this.standardName = standardName; }
    public String getStandardType() { return standardType; }
    public void setStandardType(String standardType) { this.standardType = standardType; }
    public String getOperCode() { return operCode; }
    public void setOperCode(String operCode) { this.operCode = operCode; }
    public String getContent() { return content; }
    public void setContent(String content) { this.content = content; }
    public String getDefectLevel() { return defectLevel; }
    public void setDefectLevel(String defectLevel) { this.defectLevel = defectLevel; }
    public String getRemark() { return remark; }
    public void setRemark(String remark) { this.remark = remark; }
}
