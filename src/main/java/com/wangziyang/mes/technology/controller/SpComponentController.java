package com.wangziyang.mes.technology.controller;

import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.wangziyang.mes.common.BaseController;
import com.wangziyang.mes.common.BasePageReq;
import com.wangziyang.mes.common.Result;
import com.wangziyang.mes.technology.entity.SpComponent;
import com.wangziyang.mes.technology.service.ISpComponentService;
import org.apache.commons.lang3.StringUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;

/**
 * 零部件(组件)定义控制器
 */
@Controller
@RequestMapping("/technology/component")
public class SpComponentController extends BaseController {

    @Autowired
    private ISpComponentService spComponentService;

    @GetMapping("/list-ui")
    public String listUI() { return "technology/component/list"; }

    @PostMapping("/page")
    @ResponseBody
    public Result page(BasePageReq req, String componentName) {
        QueryWrapper<SpComponent> qw = new QueryWrapper<>();
        if (StringUtils.isNotEmpty(componentName)) {
            qw.like("component_name", componentName);
        }
        qw.orderByAsc("component_code");
        IPage<SpComponent> result = spComponentService.page(req, qw);
        return Result.success(result);
    }

    @GetMapping("/add-or-update-ui")
    public String addOrUpdateUI(Model model, @RequestParam(required = false) String id) {
        if (StringUtils.isNotEmpty(id)) {
            model.addAttribute("result", spComponentService.getById(id));
        }
        return "technology/component/addOrUpdate";
    }

    @PostMapping("/add-or-update")
    @ResponseBody
    public Result addOrUpdate(SpComponent record) {
        spComponentService.saveOrUpdate(record);
        return Result.success(record.getId());
    }

    @PostMapping("/delete")
    @ResponseBody
    public Result delete(String id) {
        spComponentService.removeById(id);
        return Result.success();
    }
}
