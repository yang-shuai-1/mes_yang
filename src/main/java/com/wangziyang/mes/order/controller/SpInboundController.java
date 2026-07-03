package com.wangziyang.mes.order.controller;

import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.wangziyang.mes.basedata.entity.SpWarehouse;
import com.wangziyang.mes.basedata.entity.SpWarehouseLocation;
import com.wangziyang.mes.basedata.service.ISpWarehouseLocationService;
import com.wangziyang.mes.basedata.service.ISpWarehouseService;
import com.wangziyang.mes.common.BaseController;
import com.wangziyang.mes.common.BasePageReq;
import com.wangziyang.mes.common.Result;
import com.wangziyang.mes.order.entity.SpInboundOrder;
import com.wangziyang.mes.order.service.ISpInboundOrderService;
import org.apache.commons.lang3.StringUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * 计划入库控制器 - 4.5 物料准备与配送管理
 * 确认入库单，选择库房库位，完成入库登账
 */
@Controller
@RequestMapping("/order/inbound")
public class SpInboundController extends BaseController {

    @Autowired
    private ISpInboundOrderService inboundService;

    @Autowired
    private ISpWarehouseService warehouseService;

    @Autowired
    private ISpWarehouseLocationService locationService;

    @GetMapping("/list-ui")
    public String listUI() { return "order/inbound/list"; }

    @PostMapping("/page")
    @ResponseBody
    public Result page(BasePageReq req, String status) {
        QueryWrapper<SpInboundOrder> qw = new QueryWrapper<>();
        if (StringUtils.isNotEmpty(status)) qw.eq("status", status);
        qw.orderByDesc("create_time");
        IPage<SpInboundOrder> result = inboundService.page(req, qw);
        return Result.success(result);
    }

    /** 入库登账页面 */
    @GetMapping("/register-ui")
    public String registerUI(Model model, String id) {
        if (StringUtils.isNotEmpty(id)) {
            model.addAttribute("result", inboundService.getById(id));
        }
        // 获取库房列表
        List<SpWarehouse> warehouses = warehouseService.list();
        model.addAttribute("warehouses", warehouses);
        return "order/inbound/register";
    }

    /** 获取库位列表(根据库房) */
    @PostMapping("/locations")
    @ResponseBody
    public Result getLocations(@RequestParam String warehouseCode) {
        QueryWrapper<SpWarehouseLocation> qw = new QueryWrapper<>();
        qw.eq("warehouse_code", warehouseCode);
        List<SpWarehouseLocation> locations = locationService.list(qw);
        return Result.success(locations);
    }

    /** 入库登账 */
    @PostMapping("/register")
    @ResponseBody
    public Result register(String id, String warehouseCode, String locationCode) {
        SpInboundOrder order = inboundService.getById(id);
        if (order != null) {
            order.setWarehouseCode(warehouseCode);
            order.setLocationCode(locationCode);
            order.setBatchNo(java.time.LocalDate.now().toString());
            order.setStatus("已登账");
            inboundService.updateById(order);
        }
        return Result.success();
    }
}
