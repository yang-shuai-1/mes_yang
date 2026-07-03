package com.wangziyang.mes.order.controller;

import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.wangziyang.mes.basedata.entity.SpTableManager;
import com.wangziyang.mes.basedata.request.spMaterileReq;
import com.wangziyang.mes.common.BaseController;
import com.wangziyang.mes.common.Result;
import com.wangziyang.mes.order.entity.SpMrpResult;
import com.wangziyang.mes.order.entity.SpOrder;
import com.wangziyang.mes.order.entity.SpProductionPlan;
import com.wangziyang.mes.order.service.ISpMrpResultService;
import com.wangziyang.mes.order.service.ISpOrderService;
import com.wangziyang.mes.order.service.ISpProductionPlanService;
import com.wangziyang.mes.technology.entity.SpBom;
import com.wangziyang.mes.technology.entity.SpBomItem;
import com.wangziyang.mes.technology.entity.SpFlowOperRelation;
import com.wangziyang.mes.technology.entity.SpOper;
import com.wangziyang.mes.technology.service.ISpBomItemService;
import com.wangziyang.mes.technology.service.ISpBomService;
import com.wangziyang.mes.technology.service.ISpFlowOperRelationService;
import com.wangziyang.mes.technology.service.ISpOperService;
import io.swagger.annotations.ApiImplicitParam;
import io.swagger.annotations.ApiImplicitParams;
import io.swagger.annotations.ApiOperation;
import org.apache.commons.lang3.StringUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.*;

/**
 * 生产订单管理控制器 - 4.4 订单生产计划管理
 * 支持需求订单和预测订单的创建、审批、MRP运算
 */
@Controller
@RequestMapping("/order/release")
public class SpOrderController extends BaseController {

    @Autowired
    private ISpOrderService iSpOrderService;

    @Autowired
    private ISpBomService iSpBomService;

    @Autowired
    private ISpBomItemService iSpBomItemService;

    @Autowired
    private ISpFlowOperRelationService iSpFlowOperRelationService;

    @Autowired
    private ISpOperService iSpOperService;

    @Autowired
    private ISpProductionPlanService iSpProductionPlanService;

    @Autowired
    private ISpMrpResultService iSpMrpResultService;

    @GetMapping("/list-ui")
    public String listUI(Model model) {
        return "order/production/list";
    }

    @GetMapping("/add-demand-ui")
    public String addDemandUI(Model model, SpTableManager record) {
        if (StringUtils.isNotEmpty(record.getId())) {
            model.addAttribute("result", iSpOrderService.getById(record.getId()));
        }
        model.addAttribute("orderType", "需求订单");
        return "order/production/addOrUpdate";
    }

    @GetMapping("/add-forecast-ui")
    public String addForecastUI(Model model, SpTableManager record) {
        if (StringUtils.isNotEmpty(record.getId())) {
            model.addAttribute("result", iSpOrderService.getById(record.getId()));
        }
        model.addAttribute("orderType", "预测订单");
        return "order/production/addOrUpdate";
    }

    @PostMapping("/page")
    @ResponseBody
    public Result page(spMaterileReq req) {
        QueryWrapper<SpOrder> queryWrapper = new QueryWrapper<>();
        if (StringUtils.isNotEmpty(req.getMaterielLike())) {
            queryWrapper.like("materiel", req.getMaterielLike());
        }
        if (StringUtils.isNotEmpty(req.getMaterielDescLike())) {
            queryWrapper.like("materiel_desc", req.getMaterielDescLike());
        }
        queryWrapper.orderByDesc("create_time");
        IPage<SpOrder> result = iSpOrderService.page(req, queryWrapper);
        return Result.success(result);
    }

    @PostMapping("/add-or-update")
    @ResponseBody
    public Result addOrUpdate(SpOrder record) {
        if (StringUtils.isEmpty(record.getId())) {
            String datePart = LocalDate.now().format(DateTimeFormatter.ofPattern("yyyyMMdd"));
            QueryWrapper<SpOrder> qw = new QueryWrapper<>();
            qw.likeRight("order_code", "MO" + datePart);
            int count = iSpOrderService.count(qw);
            record.setOrderCode("MO" + datePart + "-" + String.format("%03d", count + 1));
            record.setWorkNo(datePart + "-" + String.format("%03d", count + 1));
            record.setAuditStatus("审核中");
            record.setCalcStatus("待运算");
            record.setStatue(1);
        }
        iSpOrderService.saveOrUpdate(record);
        return Result.success();
    }

    @PostMapping("/delete")
    @ResponseBody
    public Result delete(@RequestParam String id) {
        iSpOrderService.removeById(id);
        return Result.success();
    }

    /** 订单审批通过 */
    @PostMapping("/approve")
    @ResponseBody
    public Result approve(@RequestParam String id) {
        SpOrder order = iSpOrderService.getById(id);
        if (order != null && "审核中".equals(order.getAuditStatus())) {
            order.setAuditStatus("已完成");
            order.setCalcStatus("待运算");
            order.setStatue(2);
            iSpOrderService.updateById(order);
        }
        return Result.success();
    }

    /**
     * MRP运算：根据订单BOM生成生产计划和物料需求计划
     */
    @PostMapping("/mrp-calc")
    @ResponseBody
    public Result mrpCalc(@RequestParam String id) {
        SpOrder order = iSpOrderService.getById(id);
        if (order == null || !"待运算".equals(order.getCalcStatus())) {
            return Result.failure("订单状态不允许运算");
        }

        String materielCode = order.getMateriel();
        String orderCode = order.getOrderCode();
        Integer orderQty = order.getQty();
        String today = LocalDate.now().toString();

        // 1. 查找BOM
        QueryWrapper<SpBom> bomQw = new QueryWrapper<>();
        bomQw.eq("materiel_code", materielCode);
        SpBom bom = iSpBomService.getOne(bomQw);

        if (bom == null) {
            return Result.failure("未找到产品BOM，请先配置BOM");
        }

        // 2. 获取BOM物料项(子件物料)
        QueryWrapper<SpBomItem> itemQw = new QueryWrapper<>();
        itemQw.eq("bom_head_id", bom.getId());
        List<SpBomItem> items = iSpBomItemService.list(itemQw);

        // 3. 尝试通过BOM关联的流程获取工序
        // BOM节点通过bom-node/flow-ui绑定flow，查找所有关联到此BOM节点的工序
        List<SpOper> opers = new ArrayList<>();
        // 查询所有工序作为默认
        opers = iSpOperService.list();

        int planCount = 0;
        int mrpCount = 0;

        for (int i = 1; i <= orderQty; i++) {
            String productSn = "SN" + today.replace("-", "") + "-"
                + String.format("%03d", Math.abs(order.hashCode() % 1000)) + "-" + i;

            // 4. 根据工序生成生产计划
            int operIdx = 0;
            for (SpOper oper : opers) {
                if (!"是".equals(oper.getGeneratePlan())) continue;
                operIdx++;
                SpProductionPlan plan = new SpProductionPlan();
                plan.setOrderCode(orderCode);
                plan.setProductSn(productSn);
                plan.setTaskSn("FO" + today.replace("-", "") + "-"
                    + String.format("%03d", Math.abs(order.hashCode() % 1000)) + "-" + i + "-" + operIdx);
                plan.setProductName(order.getMaterielDesc());
                plan.setOperName(oper.getOperDesc() != null ? oper.getOperDesc() : oper.getOper());
                plan.setProcessUnitName(oper.getProcessUnitName());
                plan.setProcessUnitType(oper.getProcessUnitType());
                plan.setPlanStartDate(order.getPlanStartDate());
                plan.setPlanEndDate(order.getPlanDeliveryDate());
                plan.setManufacturingCycle(oper.getManufacturingCycle());
                plan.setOperHours(oper.getOperHours());
                plan.setPlanStatus("未下发");
                plan.setDemandQty(1);
                plan.setNeedInspection("是");
                iSpProductionPlanService.save(plan);
                planCount++;
            }

            // 如果没有工序标记为 generatePlan，至少创建一个默认工单
            if (operIdx == 0) {
                SpProductionPlan plan = new SpProductionPlan();
                plan.setOrderCode(orderCode);
                plan.setProductSn(productSn);
                plan.setTaskSn("FO" + today.replace("-", "") + "-"
                    + String.format("%03d", Math.abs(order.hashCode() % 1000)) + "-" + i + "-1");
                plan.setProductName(order.getMaterielDesc());
                plan.setOperName(order.getMaterielDesc() + "作业工序");
                plan.setPlanStartDate(order.getPlanStartDate());
                plan.setPlanEndDate(order.getPlanDeliveryDate());
                plan.setPlanStatus("未下发");
                plan.setDemandQty(1);
                plan.setNeedInspection("否");
                iSpProductionPlanService.save(plan);
                planCount++;
            }

            // 5. 生成MRP物料需求明细
            if (items != null && !items.isEmpty()) {
                for (SpBomItem item : items) {
                    SpMrpResult mrp = new SpMrpResult();
                    mrp.setOrderCode(orderCode);
                    mrp.setProductSn(productSn);
                    mrp.setTaskSn("FO" + today.replace("-", "") + "-"
                        + String.format("%03d", Math.abs(order.hashCode() % 1000)) + "-" + i + "-1");
                    mrp.setProductName(order.getMaterielDesc());
                    mrp.setMaterielCode(item.getMaterielItemCode());
                    mrp.setMaterielName(item.getMaterielItemDesc());
                    int itemQty = item.getItemNum() != null ? item.getItemNum().intValue() : 1;
                    mrp.setDemandQty(itemQty);
                    mrp.setNetDemandQty(itemQty);
                    mrp.setUnit(item.getItemUnit());
                    mrp.setDemandDate(order.getPlanDeliveryDate() != null ? order.getPlanDeliveryDate() : today);
                    mrp.setDeliveryStatus("未下发");
                    mrp.setOutQty(0);
                    mrp.setInboundStatus("未生成");
                    iSpMrpResultService.save(mrp);
                    mrpCount++;
                }
            }
        }

        order.setCalcStatus("运算完成");
        iSpOrderService.updateById(order);

        Map<String, Object> resultMap = new HashMap<>();
        resultMap.put("planCount", planCount);
        resultMap.put("mrpCount", mrpCount);
        return Result.success(resultMap);
    }

    /** Gantt chart data */
    @ResponseBody
    @RequestMapping(value = "/gantt/list", method = RequestMethod.POST, produces = "application/json")
    public Result getListGantt(Map<String, Object> params) {
        List<Map<String, Object>> result = new ArrayList<>();
        List<SpOrder> orders = iSpOrderService.list();
        for (SpOrder order : orders) {
            Map<String, Object> map = new HashMap<>(8);
            List<Map<String, Object>> values = new ArrayList<>();
            map.put("id", order.getId());
            map.put("name", order.getOrderCode() + " " + order.getMaterielDesc());
            map.put("desc", order.getOrderType() + " 数量:" + order.getQty());
            Map<String, Object> value = new HashMap<>(8);
            value.put("from", "/Date(" + System.currentTimeMillis() + ")/");
            value.put("to", "/Date(" + (System.currentTimeMillis() + 2000000000) + ")/");
            value.put("label", order.getMaterielDesc());
            value.put("desc", "状态:" + order.getAuditStatus());
            value.put("customClass", "ganttGreen");
            value.put("dataObj", order.getId());
            values.add(value);
            map.put("values", values);
            result.add(map);
        }
        return Result.success(result);
    }
}
