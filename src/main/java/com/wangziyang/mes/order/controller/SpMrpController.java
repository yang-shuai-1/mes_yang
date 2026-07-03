package com.wangziyang.mes.order.controller;

import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.wangziyang.mes.common.BaseController;
import com.wangziyang.mes.common.BasePageReq;
import com.wangziyang.mes.common.Result;
import com.wangziyang.mes.order.entity.SpInboundOrder;
import com.wangziyang.mes.order.entity.SpMrpResult;
import com.wangziyang.mes.order.service.ISpInboundOrderService;
import com.wangziyang.mes.order.service.ISpMrpResultService;
import org.apache.commons.lang3.StringUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDate;
import java.time.format.DateTimeFormatter;

/**
 * 物料需求计划控制器 - 4.5 物料准备与配送管理
 * 管理MRP运算结果，支持生成入库单
 */
@Controller
@RequestMapping("/order/mrp")
public class SpMrpController extends BaseController {

    @Autowired
    private ISpMrpResultService mrpService;

    @Autowired
    private ISpInboundOrderService inboundService;

    @GetMapping("/list-ui")
    public String listUI() { return "order/mrp/list"; }

    @PostMapping("/page")
    @ResponseBody
    public Result page(BasePageReq req, String orderCode) {
        QueryWrapper<SpMrpResult> qw = new QueryWrapper<>();
        if (StringUtils.isNotEmpty(orderCode)) qw.eq("order_code", orderCode);
        qw.orderByAsc("materiel_code");
        IPage<SpMrpResult> result = mrpService.page(req, qw);
        return Result.success(result);
    }

    /**
     * 生成入库单：将选中的MRP物料行生成入库申请单
     * 入库单号格式: RK + 日期 + 序号
     */
    @PostMapping("/generate-inbound")
    @ResponseBody
    public Result generateInbound(@RequestParam String orderCode) {
        QueryWrapper<SpMrpResult> qw = new QueryWrapper<>();
        qw.eq("order_code", orderCode);
        java.util.List<SpMrpResult> list = mrpService.list(qw);

        if (list.isEmpty()) {
            return Result.failure("未找到物料需求明细");
        }

        String datePart = LocalDate.now().format(DateTimeFormatter.ofPattern("yyyyMMdd"));
        // 查询当天已有入库单数
        QueryWrapper<SpInboundOrder> inboundQw = new QueryWrapper<>();
        inboundQw.likeRight("inbound_code", "RK" + datePart);
        int baseCount = inboundService.count(inboundQw);

        int idx = 0;
        for (SpMrpResult item : list) {
            idx++;
            // 检查是否已生成入库单(避免重复)
            if ("已生成".equals(item.getInboundStatus())) continue;

            SpInboundOrder inbound = new SpInboundOrder();
            inbound.setInboundCode("RK" + datePart + "-" + String.format("%05d", baseCount + idx));
            inbound.setOrderCode(item.getOrderCode());
            inbound.setMaterielCode(item.getMaterielCode());
            inbound.setMaterielName(item.getMaterielName());
            inbound.setUnit(item.getUnit());
            inbound.setQty(item.getNetDemandQty());
            inbound.setStatus("待确认");
            inboundService.save(inbound);

            // 更新MRP状态
            item.setInboundStatus("已生成");
            item.setDeliveryStatus("已下发");
            mrpService.updateById(item);
        }
        return Result.success("已生成" + idx + "条入库单");
    }

    /**
     * 按周汇总视图(预留)
     */
    @GetMapping("/weekly-list-ui")
    public String weeklyListUI() { return "order/mrp/list"; }
}
