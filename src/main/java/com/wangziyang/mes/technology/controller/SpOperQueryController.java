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
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseBody;

/**
 * 产品工艺查询控制器
 *
 * @author WangZiYang
 * @since 2020-03-14
 */
@Controller
@RequestMapping("/technology/oper-query")
public class SpOperQueryController extends BaseController {

    @Autowired
    private ISpOperService spOperService;

    /**
     * 产品工艺查询界面 - BOM编制进度查看
     */
    @GetMapping("/list-ui")
    public String listUI(Model model) {
        return "technology/operQuery/list";
    }

    /**
     * 产品工艺分页查询 - 返回工序列表(兼容旧版)
     */
    @PostMapping("/page")
    @ResponseBody
    public Result page(BasePageReq req, String operLike, String operDescLike, String processUnitNameLike) {
        QueryWrapper<SpOper> qw = new QueryWrapper<>();
        if (StringUtils.isNotEmpty(operLike)) {
            qw.like("oper", operLike);
        }
        if (StringUtils.isNotEmpty(operDescLike)) {
            qw.like("oper_desc", operDescLike);
        }
        if (StringUtils.isNotEmpty(processUnitNameLike)) {
            qw.like("process_unit_name", processUnitNameLike);
        }
        qw.orderByAsc("oper");
        IPage<SpOper> result = spOperService.page(req, qw);
        return Result.success(result);
    }
}
