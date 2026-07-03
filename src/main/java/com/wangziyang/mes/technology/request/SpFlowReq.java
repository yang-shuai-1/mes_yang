package com.wangziyang.mes.technology.request;

import com.wangziyang.mes.common.BasePageReq;
/**
 * 流程分页对象
 * @author wangziyang
 * @since 2020/03/15
 */
public class SpFlowReq extends BasePageReq {

    /**
     * 流程编码模糊搜索
     */
    private String flowLike;

    /**
     * 流程描述模糊搜索
     */
    private String flowDescLike;

    public String getFlowLike() {
        return flowLike;
    }

    public void setFlowLike(String flowLike) {
        this.flowLike = flowLike;
    }

    public String getFlowDescLike() {
        return flowDescLike;
    }

    public void setFlowDescLike(String flowDescLike) {
        this.flowDescLike = flowDescLike;
    }
}
