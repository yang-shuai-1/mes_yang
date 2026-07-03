package com.wangziyang.mes.basedata.controller;

import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.wangziyang.mes.basedata.entity.SpWarehouse;
import com.wangziyang.mes.basedata.entity.SpWarehouseLocation;
import com.wangziyang.mes.basedata.service.ISpWarehouseService;
import com.wangziyang.mes.basedata.service.ISpWarehouseLocationService;
import com.wangziyang.mes.common.BaseController;
import com.wangziyang.mes.common.BasePageReq;
import com.wangziyang.mes.common.Result;
import org.apache.commons.lang3.StringUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.bind.annotation.RequestParam;

/**
 * 库房库位管理控制器
 */
@Controller
@RequestMapping("/basedata/warehouse")
public class SpWarehouseController extends BaseController {

    @Autowired
    private ISpWarehouseService spWarehouseService;

    @Autowired
    private ISpWarehouseLocationService spWarehouseLocationService;

    @GetMapping("/list-ui")
    public String listUI() { return "basedata/warehouse/list"; }

    @PostMapping("/page")
    @ResponseBody
    public Result page(BasePageReq req, @RequestParam(required = false) String warehouseCode, @RequestParam(required = false) String warehouseName) {
        QueryWrapper<SpWarehouse> qw = new QueryWrapper<>();
if (StringUtils.isNotEmpty(warehouseCode)) qw.like("warehouse_code", warehouseCode);        if (StringUtils.isNotEmpty(warehouseName)) qw.like("warehouse_name", warehouseName);
        qw.orderByAsc("warehouse_code");
        IPage<SpWarehouse> result = spWarehouseService.page(req, qw);
        return Result.success(result);
    }

    @GetMapping("/add-or-update-ui")
    public String addOrUpdateUI(Model model, SpWarehouse record) {
        if (StringUtils.isNotEmpty(record.getId())) {
            model.addAttribute("result", spWarehouseService.getById(record.getId()));
        }
        return "basedata/warehouse/addOrUpdate";
    }

    @PostMapping("/add-or-update")
    @ResponseBody
    public Result addOrUpdate(SpWarehouse record) {
        spWarehouseService.saveOrUpdate(record);
        // 根据库房规格自动生成库位
        generateLocations(record);
        return Result.success(record.getId());
    }

    private void generateLocations(SpWarehouse wh) {
        for (int g = 1; g <= wh.getGroupCount(); g++) {
            for (int r = 1; r <= wh.getRowCount(); r++) {
                for (int l = 1; l <= wh.getLayerCount(); l++) {
                    for (int c = 1; c <= wh.getColCount(); c++) {
                        SpWarehouseLocation loc = new SpWarehouseLocation();
                        loc.setWarehouseCode(wh.getWarehouseCode());
                        loc.setWarehouseId(wh.getId());
                        loc.setLocationCode(String.format("%s-%02d-%02d-%02d-%02d",
                                wh.getWarehouseCode(), g, r, l, c));
                        loc.setStatus("正常");
                        spWarehouseLocationService.save(loc);
                    }
                }
            }
        }
    }

    @PostMapping("/delete")
    @ResponseBody
    public Result delete(String id) {
        spWarehouseService.removeById(id);
        return Result.success();
    }

    /** 3D数字仿真 - 获取库房货架配置 */
    @GetMapping("/shelf-config")
    @ResponseBody
    public Result shelfConfig(@RequestParam(required = false) String warehouseId) {
        java.util.Map<String, Object> config = new java.util.HashMap<>();
        // 获取库房列表
        java.util.List<SpWarehouse> warehouses;
        if (StringUtils.isNotEmpty(warehouseId)) {
            SpWarehouse wh = spWarehouseService.getById(warehouseId);
            warehouses = wh != null ? java.util.Arrays.asList(wh) : new java.util.ArrayList<>();
        } else {
            warehouses = spWarehouseService.list();
        }
        // 构建货架配置
        java.util.List<java.util.Map<String, Object>> shelfList = new java.util.ArrayList<>();
        for (SpWarehouse wh : warehouses) {
            int groupCount = wh.getGroupCount() != null ? wh.getGroupCount() : 1;
            int layerCount = wh.getLayerCount() != null ? wh.getLayerCount() : 3;
            int colCount   = wh.getColCount() != null ? wh.getColCount() : 2;
            double spacing = 120; // 每组之间的间距
            double startX  = -((groupCount - 1) * spacing) / 2.0;
            for (int g = 0; g < groupCount; g++) {
                java.util.Map<String, Object> shelf = new java.util.HashMap<>();
                shelf.put("storageZoneId", "Z" + (g + 1));
                shelf.put("shelfId", wh.getWarehouseCode() + "-" + (g + 1));
                shelf.put("shelfName", wh.getWarehouseName() + "-组" + (g + 1));
                shelf.put("x", startX + g * spacing);
                shelf.put("y", 27);
                shelf.put("z", 0);
                shelf.put("layerNum", layerCount);
                shelf.put("colNum", colCount);
                shelfList.add(shelf);
            }
            config.put("layerNum", layerCount);
            config.put("colNum", colCount);
            config.put("warehouseName", wh.getWarehouseName());
            config.put("warehouseId", wh.getId());
        }
        config.put("shelfList", shelfList);
        config.put("shelfCount", shelfList.size());
        return Result.success(config);
    }

    /** 3D数字仿真 - 获取库位/货物数据 */
    @GetMapping("/cargo-data")
    @ResponseBody
    public Result cargoData(@RequestParam(required = false) String warehouseId) {
        java.util.List<java.util.Map<String, Object>> cargoList = new java.util.ArrayList<>();
        java.util.List<SpWarehouseLocation> locations;
        if (StringUtils.isNotEmpty(warehouseId)) {
            QueryWrapper<SpWarehouseLocation> qw = new QueryWrapper<>();
            qw.eq("warehouse_id", warehouseId).orderByAsc("location_code");
            locations = spWarehouseLocationService.list(qw);
        } else {
            locations = spWarehouseLocationService.list();
        }
        for (SpWarehouseLocation loc : locations) {
            java.util.Map<String, Object> cargo = new java.util.HashMap<>();
            cargo.put("locationCode", loc.getLocationCode());
            cargo.put("warehouseCode", loc.getWarehouseCode());
            cargo.put("warehouseId", loc.getWarehouseId());
            cargo.put("status", loc.getStatus());
            cargo.put("remark", loc.getRemark());
            cargoList.add(cargo);
        }
        return Result.success(cargoList);
    }

    /** 库位查询 */
    @GetMapping("/location-ui")
    public String locationUI(Model model, String warehouseId) {
        model.addAttribute("warehouseId", warehouseId);
        return "basedata/warehouse/locationList";
    }

    @PostMapping("/location/update")
    @ResponseBody
    public Result updateLocation(String id, String status, String remark) {
        SpWarehouseLocation loc = spWarehouseLocationService.getById(id);
        if (loc != null) {
            if (status != null) loc.setStatus(status);
            if (remark != null) loc.setRemark(remark);
            spWarehouseLocationService.updateById(loc);
        }
        return Result.success();
    }

    @PostMapping("/location/delete")
    @ResponseBody
    public Result deleteLocation(String id) {
        spWarehouseLocationService.removeById(id);
        return Result.success();
    }

    @PostMapping("/location/page")
    @ResponseBody
    public Result locationPage(BasePageReq req, String warehouseId) {
        QueryWrapper<SpWarehouseLocation> qw = new QueryWrapper<>();
        qw.eq("warehouse_id", warehouseId).orderByAsc("location_code");
        IPage<SpWarehouseLocation> result = spWarehouseLocationService.page(req, qw);
        return Result.success(result);
    }
}
