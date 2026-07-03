package com.wangziyang.mes.technology.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import com.wangziyang.mes.common.BaseEntity;

/**
 * BOM节点实体 - 支持层次化BOM结构
 * 第0层:产品, 第1层:半成品, 第2层:组件, 第3层:物料
 */
@TableName("sp_bom_node")
public class SpBomNode extends BaseEntity {

    private static final long serialVersionUID = 1L;

    /** BOM头ID */
    private String bomId;

    /** 父节点ID */
    private String parentId;

    /** 节点名称 */
    private String nodeName;

    /** 节点编号(物料编码或零部件编号) */
    private String nodeCode;

    /** 节点层级(0产品/1半成品/2组件/3物料) */
    private Integer nodeLevel;

    /** 节点类型(产品/零部件/物料) */
    private String nodeType;

    /** 数量 */
    private Integer quantity;

    /** 排序号 */
    private Integer sortNum;

    /** 备注 */
    private String remark;

    public String getBomId() { return bomId; }
    public void setBomId(String bomId) { this.bomId = bomId; }
    public String getParentId() { return parentId; }
    public void setParentId(String parentId) { this.parentId = parentId; }
    public String getNodeName() { return nodeName; }
    public void setNodeName(String nodeName) { this.nodeName = nodeName; }
    public String getNodeCode() { return nodeCode; }
    public void setNodeCode(String nodeCode) { this.nodeCode = nodeCode; }
    public Integer getNodeLevel() { return nodeLevel; }
    public void setNodeLevel(Integer nodeLevel) { this.nodeLevel = nodeLevel; }
    public String getNodeType() { return nodeType; }
    public void setNodeType(String nodeType) { this.nodeType = nodeType; }
    public Integer getQuantity() { return quantity; }
    public void setQuantity(Integer quantity) { this.quantity = quantity; }
    public Integer getSortNum() { return sortNum; }
    public void setSortNum(Integer sortNum) { this.sortNum = sortNum; }
    public String getRemark() { return remark; }
    public void setRemark(String remark) { this.remark = remark; }
}
