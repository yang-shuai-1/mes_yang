package com.wangziyang.mes.basedata.controller;

import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.wangziyang.mes.basedata.entity.SpProcessUnit;
import com.wangziyang.mes.basedata.entity.SpProcessUnitTeam;
import com.wangziyang.mes.basedata.service.ISpProcessUnitService;
import com.wangziyang.mes.basedata.service.ISpProcessUnitTeamService;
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
@RequestMapping("/basedata/process-unit")
public class SpProcessUnitController extends BaseController {

    @Autowired
    private ISpProcessUnitService spProcessUnitService;

    @Autowired
    private ISpProcessUnitTeamService spProcessUnitTeamService;

    @GetMapping("/list-ui")
    public String listUI() { return "basedata/processUnit/list"; }

    @PostMapping("/page")
    @ResponseBody
    public Result page(BasePageReq req, @RequestParam(required = false) String unitCode, @RequestParam(required = false) String unitName) {
        QueryWrapper<SpProcessUnit> qw = new QueryWrapper<>();
if (StringUtils.isNotEmpty(unitCode)) qw.like("unit_code", unitCode);        if (StringUtils.isNotEmpty(unitName)) qw.like("unit_name", unitName);
        qw.orderByAsc("unit_code");
        IPage<SpProcessUnit> result = spProcessUnitService.page(req, qw);
        return Result.success(result);
    }

    @GetMapping("/add-or-update-ui")
    public String addOrUpdateUI(Model model, @RequestParam(required = false) String id) {
        if (StringUtils.isNotEmpty(id)) {
            model.addAttribute("result", spProcessUnitService.getById(id));
        }
        return "basedata/processUnit/addOrUpdate";
    }

    @PostMapping("/add-or-update")
    @ResponseBody
    public Result addOrUpdate(SpProcessUnit record) {
        spProcessUnitService.saveOrUpdate(record);
        return Result.success(record.getId());
    }

    @PostMapping("/delete")
    @ResponseBody
    public Result delete(String id) {
        spProcessUnitService.removeById(id);
        return Result.success();
    }

    /** 加工单元班组绑定 */
    @GetMapping("/unit-team-ui")
    public String unitTeamUI(Model model, String unitId) {
        model.addAttribute("unitId", unitId);
        return "basedata/processUnit/unitTeam";
    }

    @PostMapping("/unit-team/page")
    @ResponseBody
    public Result unitTeamPage(BasePageReq req, String unitId) {
        QueryWrapper<SpProcessUnitTeam> qw = new QueryWrapper<>();
        qw.eq("unit_id", unitId);
        IPage<SpProcessUnitTeam> result = spProcessUnitTeamService.page(req, qw);
        return Result.success(result);
    }

    @PostMapping("/unit-team/add")
    @ResponseBody
    public Result addUnitTeam(SpProcessUnitTeam record) {
        spProcessUnitTeamService.save(record);
        return Result.success();
    }

    @PostMapping("/unit-team/delete")
    @ResponseBody
    public Result deleteUnitTeam(String id) {
        spProcessUnitTeamService.removeById(id);
        return Result.success();
    }
}
