package com.wangziyang.mes.technology.controller;

import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.wangziyang.mes.basedata.entity.SpMaterile;
import com.wangziyang.mes.basedata.service.ISpMaterileService;
import com.wangziyang.mes.common.Result;
import com.wangziyang.mes.technology.entity.SpBom;
import com.wangziyang.mes.technology.entity.SpBomNode;
import com.wangziyang.mes.technology.entity.SpComponent;
import com.wangziyang.mes.technology.entity.SpFlow;
import com.wangziyang.mes.technology.entity.SpFlowOperRelation;
import com.wangziyang.mes.technology.entity.SpOper;
import com.wangziyang.mes.technology.service.ISpBomNodeService;
import com.wangziyang.mes.technology.service.ISpBomService;
import com.wangziyang.mes.technology.service.ISpComponentService;
import com.wangziyang.mes.technology.service.ISpFlowOperRelationService;
import com.wangziyang.mes.technology.service.ISpFlowService;
import com.wangziyang.mes.technology.service.ISpOperService;
import org.apache.commons.lang3.StringUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;

import java.util.*;

/**
 * BOM节点管理控制器 - 支持层次化BOM构建和锁定
 * 对应4.2 BOM与组件数据管理
 */
@Controller
@RequestMapping("/technology/bom-node")
public class SpBomNodeController {

    @Autowired
    private ISpBomNodeService spBomNodeService;

    @Autowired
    private ISpBomService spBomService;

    @Autowired
    private ISpMaterileService spMaterileService;

    @Autowired
    private ISpComponentService spComponentService;

    @Autowired
    private ISpFlowService spFlowService;

    @Autowired
    private ISpOperService spOperService;

    @Autowired
    private ISpFlowOperRelationService spFlowOperRelationService;

    /** BOM结构编辑页面 */
    @GetMapping("/tree-ui")
    public String treeUI(Model model, String bomId) {
        model.addAttribute("bomId", bomId);
        SpBom bom = spBomService.getById(bomId);
        model.addAttribute("bom", bom);
        return "technology/bom/bomTree";
    }

    /** 获取BOM树节点(层级列表) */
    @PostMapping("/list-by-bom")
    @ResponseBody
    public Result listByBom(String bomId) {
        QueryWrapper<SpBomNode> qw = new QueryWrapper<>();
        qw.eq("bom_id", bomId).orderByAsc("node_level", "sort_num");
        List<SpBomNode> nodes = spBomNodeService.list(qw);
        // 构建层级展示
        List<Map<String, Object>> result = new ArrayList<>();
        for (SpBomNode node : nodes) {
            Map<String, Object> map = new HashMap<>();
            map.put("id", node.getId());
            map.put("bomId", node.getBomId());
            map.put("parentId", node.getParentId());
            map.put("nodeName", node.getNodeName());
            map.put("nodeCode", node.getNodeCode());
            map.put("nodeLevel", node.getNodeLevel());
            map.put("nodeType", node.getNodeType());
            map.put("quantity", node.getQuantity());
            map.put("sortNum", node.getSortNum());
            map.put("remark", node.getRemark());
            // 显示层级前缀
            map.put("displayName", getLevelPrefix(node.getNodeLevel()) + " " + node.getNodeName());
            result.add(map);
        }
        return Result.success(result);
    }

    private String getLevelPrefix(Integer level) {
        if (level == null) return "";
        switch (level) {
            case 0: return "▉";
            case 1: return "  ▷";
            case 2: return "    ●";
            case 3: return "      ▪";
            default: return "        -";
        }
    }

    /** 新增BOM节点 */
    @PostMapping("/add")
    @ResponseBody
    public Result addNode(SpBomNode node) {
        spBomNodeService.save(node);
        return Result.success(node);
    }

    /** 更新BOM节点 */
    @PostMapping("/update")
    @ResponseBody
    public Result updateNode(SpBomNode node) {
        spBomNodeService.updateById(node);
        return Result.success();
    }

    /** 删除BOM节点(连同子节点) */
    @PostMapping("/delete")
    @ResponseBody
    public Result deleteNode(String id) {
        // 递归删除子节点
        deleteChildren(id);
        spBomNodeService.removeById(id);
        return Result.success();
    }

    private void deleteChildren(String parentId) {
        QueryWrapper<SpBomNode> qw = new QueryWrapper<>();
        qw.eq("parent_id", parentId);
        List<SpBomNode> children = spBomNodeService.list(qw);
        for (SpBomNode child : children) {
            deleteChildren(child.getId());
            spBomNodeService.removeById(child.getId());
        }
    }

    /** BOM定版(锁定) */
    @PostMapping("/lock")
    @ResponseBody
    public Result lockBom(String bomId) {
        SpBom bom = spBomService.getById(bomId);
        if (bom != null) {
            bom.setState("pass");
            spBomService.updateById(bom);
            return Result.success();
        }
        return Result.failure("BOM不存在");
    }

    /** 检查BOM是否已锁定 */
    @PostMapping("/check-locked")
    @ResponseBody
    public Result checkLocked(String bomId) {
        SpBom bom = spBomService.getById(bomId);
        if (bom != null && "pass".equals(bom.getState())) {
            return Result.success(true);
        }
        return Result.success(false);
    }

    /** 搜索物料(用于BOM节点关联) */
    @GetMapping("/search-materiel")
    @ResponseBody
    public Result searchMateriel(String keyword) {
        QueryWrapper<SpMaterile> qw = new QueryWrapper<>();
        if (StringUtils.isNotEmpty(keyword)) {
            qw.and(w -> w.like("materiel", keyword).or().like("materiel_desc", keyword));
        }
        qw.orderByAsc("materiel");
        qw.last("limit 50");
        List<SpMaterile> list = spMaterileService.list(qw);
        List<Map<String, String>> result = new ArrayList<>();
        for (SpMaterile m : list) {
            Map<String, String> map = new HashMap<>();
            map.put("code", m.getMateriel());
            map.put("name", m.getMaterielDesc());
            map.put("unit", m.getUnit() != null ? m.getUnit() : "");
            map.put("type", "物料");
            map.put("spec", m.getSize() != null ? m.getSize() : "");
            result.add(map);
        }
        return Result.success(result);
    }

    /** 搜索零部件(用于BOM节点关联) */
    @GetMapping("/search-component")
    @ResponseBody
    public Result searchComponent(String keyword) {
        QueryWrapper<SpComponent> qw = new QueryWrapper<>();
        if (StringUtils.isNotEmpty(keyword)) {
            qw.and(w -> w.like("component_code", keyword).or().like("component_name", keyword));
        }
        qw.orderByAsc("component_code");
        qw.last("limit 50");
        List<SpComponent> list = spComponentService.list(qw);
        List<Map<String, String>> result = new ArrayList<>();
        for (SpComponent c : list) {
            Map<String, String> map = new HashMap<>();
            map.put("code", c.getComponentCode());
            map.put("name", c.getComponentName());
            map.put("unit", "个");
            map.put("type", "零部件");
            map.put("spec", c.getComponentDesc() != null ? c.getComponentDesc() : "");
            result.add(map);
        }
        return Result.success(result);
    }

    /** 统一搜索: 同时查物料和零部件 */
    @GetMapping("/search-all")
    @ResponseBody
    public Result searchAll(String keyword) {
        List<Map<String, String>> result = new ArrayList<>();

        // 搜索物料
        QueryWrapper<SpMaterile> mqw = new QueryWrapper<>();
        if (StringUtils.isNotEmpty(keyword)) {
            mqw.and(w -> w.like("materiel", keyword).or().like("materiel_desc", keyword));
        }
        mqw.orderByAsc("materiel");
        mqw.last("limit 30");
        for (SpMaterile m : spMaterileService.list(mqw)) {
            Map<String, String> map = new HashMap<>();
            map.put("code", m.getMateriel());
            map.put("name", m.getMaterielDesc());
            map.put("unit", m.getUnit() != null ? m.getUnit() : "");
            map.put("type", "物料");
            map.put("spec", m.getSize() != null ? m.getSize() : "");
            result.add(map);
        }

        // 搜索零部件
        QueryWrapper<SpComponent> cqw = new QueryWrapper<>();
        if (StringUtils.isNotEmpty(keyword)) {
            cqw.and(w -> w.like("component_code", keyword).or().like("component_name", keyword));
        }
        cqw.orderByAsc("component_code");
        cqw.last("limit 30");
        for (SpComponent c : spComponentService.list(cqw)) {
            Map<String, String> map = new HashMap<>();
            map.put("code", c.getComponentCode());
            map.put("name", c.getComponentName());
            map.put("unit", "个");
            map.put("type", "零部件");
            map.put("spec", c.getComponentDesc() != null ? c.getComponentDesc() : "");
            result.add(map);
        }

        return Result.success(result);
    }

    // ========== 工艺流程管理相关接口 (4.3) ==========

    /** 获取BOM节点关联的工序信息 */
    @GetMapping("/get-flow-for-node")
    @ResponseBody
    public Result getFlowForNode(String bomNodeId) {
        // 通过bomNodeId查找sp_flow_oper_relation中关联的工序
        QueryWrapper<SpFlowOperRelation> qw = new QueryWrapper<>();
        qw.eq("flow_id", bomNodeId).orderByAsc("sort_num");
        SpFlowOperRelation relation = spFlowOperRelationService.getOne(qw, false);
        if (relation != null) {
            SpOper oper = spOperService.getById(relation.getOperId());
            if (oper != null) {
                Map<String, Object> result = new HashMap<>();
                result.put("flowRelationId", relation.getId());
                result.put("operId", oper.getId());
                result.put("oper", oper.getOper());
                result.put("operDesc", oper.getOperDesc());
                result.put("operHours", oper.getOperHours());
                result.put("manufacturingCycle", oper.getManufacturingCycle());
                result.put("processUnitName", oper.getProcessUnitName());
                result.put("processUnitType", oper.getProcessUnitType());
                result.put("sortNum", relation.getSortNum());
                result.put("remark", relation.getOperType());
                return Result.success(result);
            }
        }
        return Result.success(null);
    }

    /** 获取BOM下所有节点的工序状态 */
    @GetMapping("/flow-status")
    @ResponseBody
    public Result flowStatus(String bomId) {
        QueryWrapper<SpBomNode> qw = new QueryWrapper<>();
        qw.eq("bom_id", bomId).orderByAsc("node_level", "sort_num");
        List<SpBomNode> nodes = spBomNodeService.list(qw);
        List<Map<String, Object>> result = new ArrayList<>();
        for (SpBomNode node : nodes) {
            Map<String, Object> map = new HashMap<>();
            map.put("nodeId", node.getId());
            map.put("nodeName", node.getNodeName());
            map.put("nodeType", node.getNodeType());
            // 检查是否有关联工序
            QueryWrapper<SpFlowOperRelation> rqw = new QueryWrapper<>();
            rqw.eq("flow_id", node.getId());
            int count = spFlowOperRelationService.count(rqw);
            map.put("hasProcess", count > 0);
            map.put("processCount", count);
            map.put("processStatus", count > 0 ? "已关联" + count + "道工序" : "未关联工序");
            result.add(map);
        }
        return Result.success(result);
    }

    /** 为BOM节点绑定工序 */
    @PostMapping("/bind-flow")
    @ResponseBody
    public Result bindFlow(String bomId, String bomNodeId, String operId, Integer sortNum, String remark) {
        if (StringUtils.isEmpty(bomNodeId) || StringUtils.isEmpty(operId)) {
            return Result.failure("参数不完整");
        }
        // 获取工序信息
        SpOper oper = spOperService.getById(operId);
        if (oper == null) {
            return Result.failure("工序不存在");
        }
        // 查找是否已有绑定
        QueryWrapper<SpFlowOperRelation> eqw = new QueryWrapper<>();
        eqw.eq("flow_id", bomNodeId);
        SpFlowOperRelation existing = spFlowOperRelationService.getOne(eqw, false);
        if (existing != null) {
            // 更新已有绑定
            existing.setOperId(operId);
            existing.setOper(oper.getOper());
            existing.setSortNum(sortNum != null ? sortNum : 30);
            existing.setOperType(remark);
            spFlowOperRelationService.updateById(existing);
        } else {
            // 新增绑定
            SpFlowOperRelation relation = new SpFlowOperRelation();
            relation.setFlowId(bomNodeId);
            relation.setFlow(bomId);
            relation.setOperId(operId);
            relation.setOper(oper.getOper());
            relation.setSortNum(sortNum != null ? sortNum : 30);
            relation.setOperType(remark);
            spFlowOperRelationService.save(relation);
        }
        return Result.success();
    }

    /** 工艺流程管理页面入口 */
    @GetMapping("/flow-ui")
    public String flowUI(Model model) {
        return "technology/bom/bomFlow";
    }
}
