package com.wangziyang.mes.technology.controller;

import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.wangziyang.mes.common.BaseController;
import com.wangziyang.mes.common.BasePageReq;
import com.wangziyang.mes.common.Result;
import com.wangziyang.mes.technology.entity.SpOper;
import com.wangziyang.mes.technology.service.ISpOperService;
import org.apache.commons.lang3.StringUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@Controller
@RequestMapping("/basedata/sp-oper")
public class SpOperController extends BaseController {

    @Autowired
    private ISpOperService spOperService;

    @GetMapping("/list-ui")
    public String listUI() { return "technology/oper/list"; }

    @PostMapping("/page")
    @ResponseBody
    public Result page(BasePageReq req, String operLike, String operDescLike) {
        QueryWrapper<SpOper> qw = new QueryWrapper<>();
        if (StringUtils.isNotEmpty(operLike)) {
            qw.like("oper", operLike);
        }
        if (StringUtils.isNotEmpty(operDescLike)) {
            qw.like("oper_desc", operDescLike);
        }
        qw.orderByAsc("oper");
        IPage<SpOper> result = spOperService.page(req, qw);
        return Result.success(result);
    }

    @GetMapping("/add-or-update-ui")
    public String addOrUpdateUI(Model model, SpOper record) {
        if (StringUtils.isNotEmpty(record.getId())) {
            model.addAttribute("result", spOperService.getById(record.getId()));
        }
        return "technology/oper/addOrUpdate";
    }

    @PostMapping("/add-or-update")
    @ResponseBody
    public Result addOrUpdate(SpOper record) {
        spOperService.saveOrUpdate(record);
        return Result.success(record.getId());
    }

    @PostMapping("/delete")
    @ResponseBody
    public Result delete(String id) {
        spOperService.removeById(id);
        return Result.success();
    }

    /** 获取全部工序列表(用于选择) */
    @GetMapping("/list-all")
    @ResponseBody
    public Result listAll() {
        QueryWrapper<SpOper> qw = new QueryWrapper<>();
        qw.orderByAsc("oper");
        List<SpOper> list = spOperService.list(qw);
        return Result.success(list);
    }
}
