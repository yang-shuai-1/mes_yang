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
import org.springframework.web.bind.annotation.*;

/**
 * 配套出库控制器 - 4.5 物料准备与配送管理
 * 根据生产任务进行配套出库，按FIFO原则自动分配库存
 */
@Controller
@RequestMapping("/order/outbound")
public class SpOutboundController extends BaseController {

    @Autowired
    private ISpInboundOrderService inboundOrderService;

    @Autowired
    private ISpMrpResultService mrpService;

    @GetMapping("/list-ui")
    public String listUI() { return "order/inbound/list"; }

    /** 查询可以出库的记录(已登账的入库单，可作为出库依据) */
    @PostMapping("/page")
    @ResponseBody
    public Result page(BasePageReq req, String taskSn) {
        QueryWrapper<SpInboundOrder> qw = new QueryWrapper<>();
        qw.eq("status", "已登账");  // 只显示已登账的(有库存的)
        qw.orderByAsc("create_time"); // FIFO: 按入库时间排序
        IPage<SpInboundOrder> result = inboundOrderService.page(req, qw);
        return Result.success(result);
    }

    /** 配套出库 - 按FIFO原则进行出库登账 */
    @PostMapping("/outbound-register")
    @ResponseBody
    public Result outboundRegister(@RequestParam String id, @RequestParam String taskSn) {
        SpInboundOrder order = inboundOrderService.getById(id);
        if (order == null || !"已登账".equals(order.getStatus())) {
            return Result.failure("该物料库存不足或未入库");
        }
        // 更新入库单状态为已出库
        order.setStatus("已出库");
        order.setRemark("配套出库-任务:" + taskSn);
        inboundOrderService.updateById(order);

        // 更新MRP出库数量
        QueryWrapper<SpMrpResult> mrpQw = new QueryWrapper<>();
        mrpQw.eq("materiel_code", order.getMaterielCode());
        mrpQw.eq("order_code", order.getOrderCode());
        SpMrpResult mrp = mrpService.getOne(mrpQw);
        if (mrp != null) {
            mrp.setOutQty((mrp.getOutQty() != null ? mrp.getOutQty() : 0) + (order.getQty() != null ? order.getQty() : 1));
            mrpService.updateById(mrp);
        }

        return Result.success();
    }
}
