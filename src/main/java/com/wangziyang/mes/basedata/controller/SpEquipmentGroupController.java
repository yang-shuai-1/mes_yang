package com.wangziyang.mes.basedata.controller;

import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.wangziyang.mes.basedata.entity.SpEquipment;
import com.wangziyang.mes.basedata.entity.SpEquipmentGroup;
import com.wangziyang.mes.basedata.entity.SpEquipmentGroupItem;
import com.wangziyang.mes.basedata.service.ISpEquipmentGroupService;
import com.wangziyang.mes.basedata.service.ISpEquipmentGroupItemService;
import com.wangziyang.mes.basedata.service.ISpEquipmentService;
import com.wangziyang.mes.common.BaseController;
import com.wangziyang.mes.common.BasePageReq;
import com.wangziyang.mes.common.Result;
import org.apache.commons.lang3.StringUtils;
import org.springframework.beans.factory.annotation.Autowired;

import java.util.*;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.bind.annotation.RequestParam;

@Controller
@RequestMapping("/basedata/equipment-group")
public class SpEquipmentGroupController extends BaseController {

    @Autowired
    private ISpEquipmentGroupService spEquipmentGroupService;

    @Autowired
    private ISpEquipmentGroupItemService spEquipmentGroupItemService;

    @Autowired
    private ISpEquipmentService spEquipmentService;

    @GetMapping("/list-ui")
    public String listUI() { return "basedata/equipmentGroup/list"; }

    @PostMapping("/page")
    @ResponseBody
    public Result page(BasePageReq req, @RequestParam(required = false) String groupCode, @RequestParam(required = false) String groupName) {
        QueryWrapper<SpEquipmentGroup> qw = new QueryWrapper<>();
if (StringUtils.isNotEmpty(groupCode)) qw.like("group_code", groupCode);        if (StringUtils.isNotEmpty(groupName)) qw.like("group_name", groupName);
        qw.orderByAsc("group_code");
        IPage<SpEquipmentGroup> result = spEquipmentGroupService.page(req, qw);
        return Result.success(result);
    }

    @GetMapping("/add-or-update-ui")
    public String addOrUpdateUI(Model model, SpEquipmentGroup record) {
        if (StringUtils.isNotEmpty(record.getId())) {
            model.addAttribute("result", spEquipmentGroupService.getById(record.getId()));
        }
        return "basedata/equipmentGroup/addOrUpdate";
    }

    @PostMapping("/add-or-update")
    @ResponseBody
    public Result addOrUpdate(SpEquipmentGroup record) {
        spEquipmentGroupService.saveOrUpdate(record);
        return Result.success(record.getId());
    }

    @PostMapping("/delete")
    @ResponseBody
    public Result delete(String id) {
        spEquipmentGroupService.removeById(id);
        return Result.success();
    }

    /** 编组内设备管理 */
    @GetMapping("/group-item-ui")
    public String groupItemUI(Model model, String groupId) {
        model.addAttribute("groupId", groupId);
        return "basedata/equipmentGroup/groupItem";
    }

    @PostMapping("/group-item/page")
    @ResponseBody
    public Result groupItemPage(BasePageReq req, String groupId) {
        QueryWrapper<SpEquipmentGroupItem> qw = new QueryWrapper<>();
        qw.eq("group_id", groupId);
        IPage<SpEquipmentGroupItem> result = spEquipmentGroupItemService.page(req, qw);
        return Result.success(result);
    }

    @PostMapping("/group-item/add")
    @ResponseBody
    public Result addGroupItem(SpEquipmentGroupItem record) {
        spEquipmentGroupItemService.save(record);
        return Result.success();
    }

    @PostMapping("/group-item/delete")
    @ResponseBody
    public Result deleteGroupItem(String id) {
        spEquipmentGroupItemService.removeById(id);
        return Result.success();
    }

    /** 设备选择页面 */
    @GetMapping("/equip-select-ui")
    public String equipSelectUI(Model model, String groupId) {
        model.addAttribute("groupId", groupId);
        return "basedata/equipmentGroup/equipSelect";
    }

    /** 查询可加入编组的设备(排除已加入的) */
    @GetMapping("/available-equipment")
    @ResponseBody
    public Result availableEquipment(@RequestParam String groupId) {
        // 查询编组已有的设备ID
        QueryWrapper<SpEquipmentGroupItem> qw = new QueryWrapper<>();
        qw.eq("group_id", groupId);
        List<SpEquipmentGroupItem> existing = spEquipmentGroupItemService.list(qw);
        java.util.Set<String> existingCodes = new java.util.HashSet<>();
        for (SpEquipmentGroupItem item : existing) {
            if (item.getEquipmentCode() != null) existingCodes.add(item.getEquipmentCode());
        }
        // 查询所有设备，排除已加入的
        List<SpEquipment> allEquip = spEquipmentService.list();
        List<Map<String, String>> result = new java.util.ArrayList<>();
        for (SpEquipment e : allEquip) {
            if (!existingCodes.contains(e.getEquipmentCode())) {
                Map<String, String> m = new java.util.HashMap<>();
                m.put("id", e.getId());
                m.put("equipmentCode", e.getEquipmentCode());
                m.put("equipmentName", e.getEquipmentName());
                m.put("equipmentModel", e.getEquipmentModel() != null ? e.getEquipmentModel() : "");
                result.add(m);
            }
        }
        return Result.success(result);
    }
}
