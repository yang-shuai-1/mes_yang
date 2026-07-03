package com.wangziyang.mes.basedata.controller;

import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.wangziyang.mes.basedata.entity.SpQualityStandard;
import com.wangziyang.mes.basedata.service.ISpQualityStandardService;
import com.wangziyang.mes.common.BaseController;
import com.wangziyang.mes.common.BasePageReq;
import com.wangziyang.mes.common.Result;
import org.apache.commons.lang3.StringUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.bind.annotation.RequestParam;

/** 质量标准控制器 - 4.6 */
@Controller
@RequestMapping("/basedata/quality")
public class SpQualityController extends BaseController {

    @Autowired
    private ISpQualityStandardService qualityService;

    @GetMapping("/list-ui")
    public String listUI() { return "basedata/quality/list"; }

    @PostMapping("/page")
    @ResponseBody
    public Result page(BasePageReq req, @RequestParam(required = false) String standardType, @RequestParam(required = false) String standardName) {
        QueryWrapper<SpQualityStandard> qw = new QueryWrapper<>();
if (StringUtils.isNotEmpty(standardType)) qw.like("standard_type", standardType);        if (StringUtils.isNotEmpty(standardName)) qw.like("standard_name", standardName);
        qw.orderByAsc("standard_type", "standard_code");
        IPage<SpQualityStandard> result = qualityService.page(req, qw);
        return Result.success(result);
    }

    @GetMapping("/add-or-update-ui")
    public String addOrUpdateUI(Model model, SpQualityStandard record) {
        if (StringUtils.isNotEmpty(record.getId()))
            model.addAttribute("result", qualityService.getById(record.getId()));
        return "basedata/quality/addOrUpdate";
    }

    @PostMapping("/add-or-update")
    @ResponseBody
    public Result addOrUpdate(SpQualityStandard record) {
        qualityService.saveOrUpdate(record);
        return Result.success(record.getId());
    }

    @PostMapping("/delete")
    @ResponseBody
    public Result delete(String id) {
        qualityService.removeById(id);
        return Result.success();
    }
}
