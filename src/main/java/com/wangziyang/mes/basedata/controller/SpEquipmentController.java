package com.wangziyang.mes.basedata.controller;

import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.wangziyang.mes.basedata.entity.SpEquipment;
import com.wangziyang.mes.basedata.service.ISpEquipmentService;
import com.wangziyang.mes.common.BaseController;
import com.wangziyang.mes.common.BasePageReq;
import com.wangziyang.mes.common.Result;
import org.apache.commons.lang3.StringUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.bind.annotation.RequestParam;

@Controller
@RequestMapping("/basedata/equipment")
public class SpEquipmentController extends BaseController {

    @Autowired
    private ISpEquipmentService spEquipmentService;

    @GetMapping("/list-ui")
    public String listUI() { return "basedata/equipment/list"; }

    @PostMapping("/page")
    @ResponseBody
    public Result page(BasePageReq req, @RequestParam(required = false) String equipmentCode, @RequestParam(required = false) String equipmentName) {
        QueryWrapper<SpEquipment> qw = new QueryWrapper<>();
if (StringUtils.isNotEmpty(equipmentCode)) qw.like("equipment_code", equipmentCode);        if (StringUtils.isNotEmpty(equipmentName)) qw.like("equipment_name", equipmentName);
        qw.orderByAsc("equipment_code");
        IPage<SpEquipment> result = spEquipmentService.page(req, qw);
        return Result.success(result);
    }

    @GetMapping("/add-or-update-ui")
    public String addOrUpdateUI(Model model, SpEquipment record) {
        if (StringUtils.isNotEmpty(record.getId())) {
            model.addAttribute("result", spEquipmentService.getById(record.getId()));
        }
        return "basedata/equipment/addOrUpdate";
    }

    @PostMapping("/add-or-update")
    @ResponseBody
    public Result addOrUpdate(SpEquipment record) {
        spEquipmentService.saveOrUpdate(record);
        return Result.success(record.getId());
    }

    @PostMapping("/delete")
    @ResponseBody
    public Result delete(String id) {
        spEquipmentService.removeById(id);
        return Result.success();
    }
}
