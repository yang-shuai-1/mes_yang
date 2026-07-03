package com.wangziyang.mes.order.controller;

import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.wangziyang.mes.basedata.entity.SpTeam;
import com.wangziyang.mes.basedata.entity.SpTeamUser;
import com.wangziyang.mes.basedata.service.ISpTeamService;
import com.wangziyang.mes.basedata.service.ISpTeamUserService;
import com.wangziyang.mes.common.BaseController;
import com.wangziyang.mes.common.BasePageReq;
import com.wangziyang.mes.common.Result;
import com.wangziyang.mes.order.entity.SpDispatchOrder;
import com.wangziyang.mes.order.service.ISpDispatchOrderService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * 作业派工控制器 - 4.7 作业派工的管理
 * 支持人员作业派工和设备作业派工
 * 派工单是最小生产指令
 */
@Controller
@RequestMapping("/order/dispatch")
public class SpDispatchController extends BaseController {

    @Autowired
    private ISpDispatchOrderService dispatchService;

    @Autowired
    private ISpTeamService teamService;

    @Autowired
    private ISpTeamUserService teamUserService;

    /** 员工作业派工页面 */
    @GetMapping("/list-ui")
    public String listUI() { return "order/dispatch/list"; }

    /** 设备作业派工页面 */
    @GetMapping("/equip-list-ui")
    public String equipListUI() { return "order/dispatch/equipList"; }

    /** 人员作业派工列表 */
    @PostMapping("/page")
    @ResponseBody
    public Result page(BasePageReq req, String taskSn) {
        QueryWrapper<SpDispatchOrder> qw = new QueryWrapper<>();
        if (taskSn != null && !taskSn.isEmpty()) qw.like("task_sn", taskSn);
        qw.eq("dispatch_type", "人员作业");
        qw.orderByAsc("dispatch_code");
        IPage<SpDispatchOrder> result = dispatchService.page(req, qw);
        return Result.success(result);
    }

    /** 设备作业派工列表 */
    @PostMapping("/equip-page")
    @ResponseBody
    public Result equipPage(BasePageReq req) {
        QueryWrapper<SpDispatchOrder> qw = new QueryWrapper<>();
        qw.eq("dispatch_type", "设备作业");
        qw.orderByAsc("dispatch_code");
        IPage<SpDispatchOrder> result = dispatchService.page(req, qw);
        return Result.success(result);
    }

    /** 获取班组列表 */
    @PostMapping("/teams")
    @ResponseBody
    public Result getTeams() {
        List<SpTeam> teams = teamService.list();
        return Result.success(teams);
    }

    /** 获取班组成员 */
    @PostMapping("/team-users")
    @ResponseBody
    public Result getTeamUsers(@RequestParam String teamId) {
        QueryWrapper<SpTeamUser> qw = new QueryWrapper<>();
        qw.eq("team_id", teamId);
        List<SpTeamUser> users = teamUserService.list(qw);
        return Result.success(users);
    }

    /** 人员作业派工 */
    @PostMapping("/assign")
    @ResponseBody
    public Result assign(String id, String teamName, String workerName, String isFirstPiece, String productionCondition) {
        SpDispatchOrder order = dispatchService.getById(id);
        if (order != null) {
            order.setTeamName(teamName);
            order.setWorkerName(workerName);
            order.setIsFirstPiece(isFirstPiece != null ? isFirstPiece : "否");
            order.setProductionCondition(productionCondition != null ? productionCondition : "生产条件具备");
            order.setTaskStatus("已派工");
            order.setDispatchDate(java.time.LocalDate.now().toString());
            dispatchService.updateById(order);
        }
        return Result.success();
    }

    /** 撤销派工 */
    @PostMapping("/revoke")
    @ResponseBody
    public Result revoke(String id) {
        SpDispatchOrder order = dispatchService.getById(id);
        if (order != null) {
            order.setTaskStatus("已下发");
            order.setTeamName(null);
            order.setWorkerName(null);
            order.setDispatchDate(null);
            dispatchService.updateById(order);
        }
        return Result.success();
    }

    /** 更新生产条件 */
    @PostMapping("/update-condition")
    @ResponseBody
    public Result updateCondition(String id, String productionCondition) {
        SpDispatchOrder order = dispatchService.getById(id);
        if (order != null) {
            order.setProductionCondition(productionCondition);
            dispatchService.updateById(order);
        }
        return Result.success();
    }

    /** 更新首件标志 */
    @PostMapping("/update-first-piece")
    @ResponseBody
    public Result updateFirstPiece(String id, String isFirstPiece) {
        SpDispatchOrder order = dispatchService.getById(id);
        if (order != null) {
            order.setIsFirstPiece(isFirstPiece);
            dispatchService.updateById(order);
        }
        return Result.success();
    }
}
