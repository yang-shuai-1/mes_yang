package com.wangziyang.mes.technology.controller;

import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.wangziyang.mes.basedata.entity.SpMaterile;
import com.wangziyang.mes.basedata.service.ISpMaterileService;
import com.wangziyang.mes.common.BaseController;
import com.wangziyang.mes.common.BasePageReq;
import com.wangziyang.mes.common.Result;
import com.wangziyang.mes.technology.entity.*;
import com.wangziyang.mes.technology.service.*;
import org.apache.commons.lang3.StringUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;

import java.util.*;

/**
 * 工艺内容编制(SOP)控制器 - 4.3 工艺设计管理
 * 支持完整的SOP编制流程：工序主信息、工序内容、工序要求、注意事项、工装设备、技术文档、备料清单
 */
@Controller
@RequestMapping("/technology/oper-content")
public class SpOperContentController extends BaseController {

    @Autowired
    private ISpOperService spOperService;

    @Autowired
    private ISpOperContentService spOperContentService;

    @Autowired
    private ISpBomNodeService spBomNodeService;

    @Autowired
    private ISpBomService spBomService;

    @Autowired
    private ISpFlowOperRelationService spFlowOperRelationService;

    @Autowired
    private ISpMaterileService spMaterileService;

    /** 工艺内容编制列表页 - 显示BOM产品及其工序编制状态 */
    @GetMapping("/list-ui")
    public String listUI() {
        return "technology/operContent/list";
    }

    /** 获取BOM产品列表(含编制进度) */
    @PostMapping("/bom-page")
    @ResponseBody
    public Result bomPage(BasePageReq req, String materielCodeLike) {
        QueryWrapper<SpBom> qw = new QueryWrapper<>();
        if (StringUtils.isNotEmpty(materielCodeLike)) {
            qw.likeRight("materiel_code", materielCodeLike);
        }
        qw.orderByDesc("create_time");
        IPage<SpBom> page = spBomService.page(req, qw);

        List<Map<String, Object>> records = new ArrayList<>();
        for (SpBom bom : page.getRecords()) {
            Map<String, Object> map = new HashMap<>();
            map.put("id", bom.getId());
            map.put("bomCode", bom.getBomCode());
            map.put("materielCode", bom.getMaterielCode());
            map.put("materielDesc", bom.getMaterielDesc());
            map.put("versionNumber", bom.getVersionNumber());
            map.put("state", bom.getState());

            // 统计编制进度
            QueryWrapper<SpBomNode> nqw = new QueryWrapper<>();
            nqw.eq("bom_id", bom.getId());
            nqw.in("node_type", "零部件", "半成品");
            int totalNodes = spBomNodeService.count(nqw);

            int completedNodes = 0;
            List<SpBomNode> nodes = spBomNodeService.list(nqw);
            for (SpBomNode node : nodes) {
                QueryWrapper<SpOperContent> cqw = new QueryWrapper<>();
                cqw.eq("flow_oper_id", node.getId());
                SpOperContent content = spOperContentService.getOne(cqw, false);
                if (content != null && "是".equals(content.getIsCompleted())) {
                    completedNodes++;
                }
            }
            map.put("totalNodes", totalNodes);
            map.put("completedNodes", completedNodes);
            map.put("progress", totalNodes > 0 ? (completedNodes * 100 / totalNodes) + "%" : "0%");
            records.add(map);
        }
        Map<String, Object> result = new HashMap<>();
        result.put("records", records);
        result.put("total", page.getTotal());
        result.put("size", page.getSize());
        result.put("current", page.getCurrent());
        return Result.success(result);
    }

    /** 获取BOM下各节点的编制状态(展开BOM) */
    @GetMapping("/bom-nodes-with-status")
    @ResponseBody
    public Result bomNodesWithStatus(String bomId) {
        SpBom bom = spBomService.getById(bomId);
        QueryWrapper<SpBomNode> qw = new QueryWrapper<>();
        qw.eq("bom_id", bomId).orderByAsc("node_level", "sort_num");
        List<SpBomNode> nodes = spBomNodeService.list(qw);

        List<Map<String, Object>> result = new ArrayList<>();
        for (SpBomNode node : nodes) {
            Map<String, Object> map = new HashMap<>();
            map.put("id", node.getId());
            map.put("nodeName", node.getNodeName());
            map.put("nodeCode", node.getNodeCode());
            map.put("nodeLevel", node.getNodeLevel());
            map.put("nodeType", node.getNodeType());

            // 检查SOP编制状态
            QueryWrapper<SpOperContent> cqw = new QueryWrapper<>();
            cqw.eq("flow_oper_id", node.getId());
            SpOperContent content = spOperContentService.getOne(cqw, false);
            map.put("isCompleted", content != null && "是".equals(content.getIsCompleted()));
            map.put("hasContent", content != null);
            map.put("contentId", content != null ? content.getId() : null);
            result.add(map);
        }
        return Result.success(bom != null ? result : Collections.emptyList());
    }

    /** 工艺内容编制编辑页 */
    @GetMapping("/edit-ui")
    public String editUI(Model model, String bomNodeId) {
        if (StringUtils.isNotEmpty(bomNodeId)) {
            SpBomNode node = spBomNodeService.getById(bomNodeId);
            model.addAttribute("bomNode", node);

            // 获取关联工序
            QueryWrapper<SpFlowOperRelation> fqw = new QueryWrapper<>();
            fqw.eq("flow_id", bomNodeId);
            SpFlowOperRelation flowRel = spFlowOperRelationService.getOne(fqw, false);

            if (flowRel != null) {
                SpOper oper = spOperService.getById(flowRel.getOperId());
                model.addAttribute("oper", oper);

                // 获取已有SOP内容
                QueryWrapper<SpOperContent> cqw = new QueryWrapper<>();
                cqw.eq("flow_oper_id", bomNodeId);
                SpOperContent content = spOperContentService.getOne(cqw, false);
                model.addAttribute("content", content);
            }
        }
        return "technology/operContent/edit";
    }

    /** 保存SOP内容 */
    @PostMapping("/save-sop")
    @ResponseBody
    public Result saveSop(@RequestBody Map<String, String> params) {
        String bomNodeId = params.get("bomNodeId");
        if (StringUtils.isEmpty(bomNodeId)) {
            return Result.failure("BOM节点ID不能为空");
        }

        // 查找或创建SOP内容记录
        QueryWrapper<SpOperContent> cqw = new QueryWrapper<>();
        cqw.eq("flow_oper_id", bomNodeId);
        SpOperContent content = spOperContentService.getOne(cqw, false);

        boolean isNew = (content == null);
        if (isNew) {
            content = new SpOperContent();
            content.setFlowOperId(bomNodeId);
        }

        // 获取关联工序信息
        QueryWrapper<SpFlowOperRelation> fqw = new QueryWrapper<>();
        fqw.eq("flow_id", bomNodeId);
        SpFlowOperRelation flowRel = spFlowOperRelationService.getOne(fqw, false);
        if (flowRel != null) {
            content.setOperCode(flowRel.getOper());
        }

        content.setMainInfo(params.get("mainInfo"));
        content.setOperContent(params.get("operContent"));
        content.setOperRequirement(params.get("operRequirement"));
        content.setPrecautions(params.get("precautions"));
        content.setEquipment(params.get("equipment"));
        content.setTechDocUrl(params.get("techDocUrl"));
        content.setMaterialList(params.get("materialList"));
        content.setIsCompleted(StringUtils.isNotEmpty(params.get("isCompleted")) ? params.get("isCompleted") : "否");

        spOperContentService.saveOrUpdate(content);
        return Result.success(content.getId());
    }

    /** 获取SOP内容 */
    @GetMapping("/get-sop")
    @ResponseBody
    public Result getSop(String bomNodeId) {
        QueryWrapper<SpOperContent> cqw = new QueryWrapper<>();
        cqw.eq("flow_oper_id", bomNodeId);
        SpOperContent content = spOperContentService.getOne(cqw, false);
        if (content != null) {
            Map<String, Object> result = new HashMap<>();
            result.put("id", content.getId());
            result.put("flowOperId", content.getFlowOperId());
            result.put("operCode", content.getOperCode());
            result.put("mainInfo", content.getMainInfo());
            result.put("operContent", content.getOperContent());
            result.put("operRequirement", content.getOperRequirement());
            result.put("precautions", content.getPrecautions());
            result.put("equipment", content.getEquipment());
            result.put("techDocUrl", content.getTechDocUrl());
            result.put("materialList", content.getMaterialList());
            result.put("isCompleted", content.getIsCompleted() != null ? content.getIsCompleted() : "否");
            return Result.success(result);
        }
        return Result.success(null);
    }

    /** 完成编制 */
    @PostMapping("/complete")
    @ResponseBody
    public Result completeSop(String bomNodeId) {
        QueryWrapper<SpOperContent> cqw = new QueryWrapper<>();
        cqw.eq("flow_oper_id", bomNodeId);
        SpOperContent content = spOperContentService.getOne(cqw, false);
        if (content != null) {
            content.setIsCompleted("是");
            spOperContentService.updateById(content);
            return Result.success();
        }
        return Result.failure("未找到SOP记录");
    }

    /** 获取BOM节点的物料清单(用于备料清单) */
    @GetMapping("/bom-node-materials")
    @ResponseBody
    public Result bomNodeMaterials(String bomNodeId) {
        // 获取该节点下的所有物料子节点
        List<SpBomNode> allMaterials = new ArrayList<>();
        collectMaterialChildren(bomNodeId, allMaterials);
        List<Map<String, String>> result = new ArrayList<>();
        for (SpBomNode node : allMaterials) {
            Map<String, String> map = new HashMap<>();
            map.put("nodeCode", node.getNodeCode());
            map.put("nodeName", node.getNodeName());
            map.put("quantity", String.valueOf(node.getQuantity() != null ? node.getQuantity() : 1));
            // 查询物料详细规格
            SpMaterile materile = spMaterileService.getOne(
                new QueryWrapper<SpMaterile>().eq("materiel", node.getNodeCode()), false);
            if (materile != null) {
                map.put("spec", materile.getSize() != null ? materile.getSize() : "");
                map.put("unit", materile.getUnit() != null ? materile.getUnit() : "个");
            }
            result.add(map);
        }
        return Result.success(result);
    }

    private void collectMaterialChildren(String parentId, List<SpBomNode> collector) {
        QueryWrapper<SpBomNode> qw = new QueryWrapper<>();
        qw.eq("parent_id", parentId).orderByAsc("sort_num");
        List<SpBomNode> children = spBomNodeService.list(qw);
        for (SpBomNode child : children) {
            if ("物料".equals(child.getNodeType())) {
                collector.add(child);
            } else {
                collectMaterialChildren(child.getId(), collector);
            }
        }
    }
}
