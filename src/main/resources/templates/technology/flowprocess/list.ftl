<!DOCTYPE html>
<html>
<head><meta charset="UTF-8"><title>工艺流程管理</title><meta name="renderer" content="webkit"><meta http-equiv="X-UA-Compatible" content="IE=edge,chrome=1"><meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1"><#include "${request.contextPath}/common/common.ftl"></head>
<body>
<div class="splayui-container"><div class="splayui-main">
    <blockquote class="layui-elem-quote layui-quote-nm" style="margin-top:20px;border-left:5px solid #1E9FFF">
        <h3 style="margin:0"><i class="layui-icon layui-icon-set" style="font-size:20px;color:#1E9FFF"></i> 工艺流程管理</h3>
        <p style="margin:10px 0;color:#666">现在工艺流程管理已整合到BOM层级中，为每个BOM节点设置关联工序。</p>
        <button class="layui-btn layui-btn-lg layui-btn-normal" onclick="location.href='${request.contextPath}/technology/bom-node/flow-ui'">
            <i class="layui-icon">&#xe608;</i> 进入BOM工艺流程管理
        </button>
        <p style="margin-top:10px;font-size:12px;color:#999">— 基于BOM层级为零部件/半成品节点绑定工序 —</p>
    </blockquote>
</div></div>
</body>
</html>
