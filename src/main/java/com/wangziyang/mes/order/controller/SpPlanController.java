package com.wangziyang.mes.order.controller;

import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.wangziyang.mes.common.BaseController;
import com.wangziyang.mes.common.BasePageReq;
import com.wangziyang.mes.common.Result;
import com.wangziyang.mes.order.entity.SpDispatchOrder;
import com.wangziyang.mes.order.entity.SpProductionPlan;
import com.wangziyang.mes.order.service.ISpDispatchOrderService;
import com.wangziyang.mes.order.service.ISpProductionPlanService;
import org.apache.commons.lang3.StringUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;

/**
 * 生产计划下发控制器 - 4.4 订单生产计划管理
 * 订单MRP运算后生成生产计划，通过此模块下发到派工环节
 */
@Controller
@RequestMapping("/order/plan")
public class SpPlanController extends BaseController {

    @Autowired
    private ISpProductionPlanService planService;

    @Autowired
    private ISpDispatchOrderService dispatchService;

    @GetMapping("/list-ui")
    public String listUI() { return "order/plan/list"; }

    @PostMapping("/page")
    @ResponseBody
    public Result page(BasePageReq req, String orderCode) {
        QueryWrapper<SpProductionPlan> qw = new QueryWrapper<>();
        if (StringUtils.isNotEmpty(orderCode)) qw.eq("order_code", orderCode);
        qw.orderByAsc("task_sn");
        IPage<SpProductionPlan> result = planService.page(req, qw);
        return Result.success(result);
    }

    /** 计划下发 - 状态从未下发到已下发 */
    @PostMapping("/issue")
    @ResponseBody
    public Result issue(String id) {
        SpProductionPlan plan = planService.getById(id);
        if (plan != null && "未下发".equals(plan.getPlanStatus())) {
            plan.setPlanStatus("已下发");
            planService.updateById(plan);
            // 同时创建一条派工记录
            SpDispatchOrder dispatch = new SpDispatchOrder();
            dispatch.setTaskSn(plan.getTaskSn());
            dispatch.setProductSn(plan.getProductSn());
            dispatch.setProductName(plan.getProductName());
            dispatch.setOperName(plan.getOperName());
            dispatch.setProcessUnitName(plan.getProcessUnitName());
            dispatch.setProcessUnitType(plan.getProcessUnitType());
            dispatch.setPlanStartDate(plan.getPlanStartDate());
            dispatch.setPlanEndDate(plan.getPlanEndDate());
            dispatch.setOperHours(plan.getOperHours());
            dispatch.setTaskStatus("已下发");
            dispatch.setNeedInspection(plan.getNeedInspection());
            dispatch.setDispatchCode("DP" + plan.getTaskSn());
            if ("人员作业单元".equals(plan.getProcessUnitType())) {
                dispatch.setDispatchType("人员作业");
            } else {
                dispatch.setDispatchType("设备作业");
            }
            dispatch.setProductionCondition("生产条件具备");
            dispatch.setIsFirstPiece("否");
            dispatchService.save(dispatch);
        }
        return Result.success();
    }

    /** 撤销下发 */
    @PostMapping("/revoke")
    @ResponseBody
    public Result revoke(String id) {
        SpProductionPlan plan = planService.getById(id);
        if (plan != null && "已下发".equals(plan.getPlanStatus())) {
            plan.setPlanStatus("未下发");
            planService.updateById(plan);
            // 同时删除对应的派工记录
            QueryWrapper<SpDispatchOrder> qw = new QueryWrapper<>();
            qw.eq("task_sn", plan.getTaskSn());
            dispatchService.remove(qw);
        }
        return Result.success();
    }
}
