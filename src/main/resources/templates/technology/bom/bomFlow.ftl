<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8"><title>工艺流程管理 - BOM层级工序添加</title>
<meta name="renderer" content="webkit"><meta http-equiv="X-UA-Compatible" content="IE=edge,chrome=1">
<meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1">
<#include "${request.contextPath}/common/common.ftl">
<style>
.level-0{font-weight:bold;color:#1E9FFF}
.level-1{color:#5FB878}
.level-2{color:#FFB800}
.level-3{color:#FF5722}
.no-process{color:#999;font-style:italic}
.has-process{color:#5FB878}
</style>
</head>
<body>
<div class="splayui-container"><div class="splayui-main">
    <form id="js-search-form" class="layui-form" lay-filter="js-q-form-filter">
        <div class="layui-form-item">
            <div class="layui-inline">
                <label class="layui-form-label">物料编码</label>
                <div class="layui-input-inline"><input type="text" name="materielCodeLike" class="layui-input" placeholder="产品物料编码"></div>
            </div>
            <div class="layui-inline">
                <a class="layui-btn" lay-submit lay-filter="js-search-filter"><i class="layui-icon layui-icon-search"></i></a>
                <button type="reset" class="layui-btn layui-btn-primary" id="js-reset-btn"><i class="layui-icon layui-icon-refresh"></i>重置</button>
            </div>
        </div>
    </form>

    <!-- BOM产品列表 -->
    <table class="layui-hide" id="js-bom-product-table" lay-filter="js-bom-product-table-filter"></table>

    <!-- BOM节点工序管理（点击产品后展开） -->
    <div id="js-bom-detail" style="display:none;margin-top:15px">
        <fieldset class="layui-elem-field">
            <legend id="js-detail-title">BOM层级工序管理</legend>
            <div class="layui-field-box">
                <input type="hidden" id="js-current-bom-id">
                <input type="hidden" id="js-current-bom-state">
                <blockquote class="layui-elem-quote" style="border-left:5px solid #1E9FFF">
                    <strong id="js-detail-product-info"></strong>
                    <span id="js-lock-flow-btn" style="float:right"></span>
                </blockquote>
                <table class="layui-hide" id="js-bom-flow-table" lay-filter="js-bom-flow-table-filter"></table>
            </div>
        </fieldset>
    </div>
</div></div>

<!-- BOM产品行操作模板 -->
<script type="text/html" id="js-bom-product-toolbar-right">
    <a class="layui-btn layui-btn-xs layui-btn-normal" lay-event="manageFlow"><i class="layui-icon layui-icon-set"></i>工艺流程管理</a>
    <a class="layui-btn layui-btn-xs" lay-event="viewBom"><i class="layui-icon layui-icon-tree"></i>BOM结构</a>
</script>

<!-- BOM节点工序操作模板 -->
<script type="text/html" id="js-bom-flow-toolbar-right">
    {{# if(d.nodeType === '零部件' || d.nodeType === '半成品'){ }}
    <a class="layui-btn layui-btn-xs layui-btn-normal" lay-event="bindOper"><i class="layui-icon">&#xe608;</i>关联工序</a>
    {{# } }}
    <a class="layui-btn layui-btn-xs" lay-event="viewOper"><i class="layui-icon layui-icon-about"></i>查看工序</a>
</script>

<script>
layui.use(['form','table','spLayer','spTable','layer'],function(){
    var form=layui.form,table=layui.table,spLayer=layui.spLayer,spTable=layui.spTable,layer=layui.layer,$=layui.$;

    // ========== 第1步: 加载BOM产品列表 ==========
    var productTableIns=table.render({
        elem:'#js-bom-product-table',
        url:'${request.contextPath}/technology/bom/page',
        method:'POST',
        toolbar:false,
        where:{},
        page:true,
        limit:10,
        limits:[10,20,50],
        height:'full-80',
        request:{pageName:'current',limitName:'size'},
        parseData:function(res){
            return {"code":res.code,"msg":res.msg,"count":res.data?res.data.total:0,"data":res.data?res.data.records:[]};
        },
        cols:[[
            {field:'materielCode',title:'产品物料编码',width:160},
            {field:'materielDesc',title:'产品物料名称',width:220},
            {field:'versionNumber',title:'版本',width:80},
            {field:'state',title:'状态',width:90,templet:function(d){return '<span style="color:#5FB878">可编辑</span>';}},
            {field:'remark',title:'备注',width:180},
            {fixed:'right',field:'operate',title:'操作',toolbar:'#js-bom-product-toolbar-right',width:200}
        ]]
    });

    form.on('submit(js-search-filter)',function(data){productTableIns.reload({where:data.field,page:{curr:1}});return false;});
    $('#js-reset-btn').click(function(){$('#js-search-form')[0].reset();productTableIns.reload({where:{},page:{curr:1}});});

    // ========== 第2步: 点击产品，展开BOM节点工序管理 ==========
    table.on('tool(js-bom-product-table-filter)',function(obj){
        var data=obj.data;
        if(obj.event==='manageFlow'){loadBomFlowDetail(data);}
        if(obj.event==='viewBom'){
            // 新窗口打开BOM结构页
            spLayer.open({title:'BOM结构 - '+data.materielDesc,area:['95%','90%'],spWhere:{bomId:data.id},content:'${request.contextPath}/technology/bom-node/tree-ui'});
        }
    });

    function loadBomFlowDetail(bomData){
        $('#js-bom-detail').show();
        $('#js-current-bom-id').val(bomData.id);
        $('#js-current-bom-state').val(bomData.state||'');
        $('#js-detail-product-info').html('产品: '+bomData.materielDesc+' | 编码: '+bomData.materielCode+' | 版本: '+(bomData.versionNumber||'V1.0'));
        $('#js-detail-title').text('BOM层级工序管理 - '+bomData.materielDesc);
        $('#js-lock-flow-btn').html('<span style="color:#5FB878;font-weight:bold"><i class="layui-icon">&#xe605;</i> 可编辑</span>');

        // 加载BOM节点，合并工序状态后一次性渲染
        loadBomNodesWithFlowStatus(bomData.id);

        $('html,body').animate({scrollTop:$('#js-bom-detail').offset().top-20},300);
    }

    // ========== 核心: 合并BOM节点 + 工序状态，一次渲染 ==========
    function loadBomNodesWithFlowStatus(bomId){
        // 并行请求BOM节点和工序状态
        var nodesLoaded = false, flowLoaded = false;
        var nodesData = [], flowData = {};

        $.post('${request.contextPath}/technology/bom-node/list-by-bom',{bomId:bomId},function(r){
            if(r.code===0) nodesData = r.data || [];
            nodesLoaded = true;
            if(flowLoaded) renderFlowTable(nodesData, flowData);
        });

        $.get('${request.contextPath}/technology/bom-node/flow-status',{bomId:bomId},function(r){
            if(r.code===0 && r.data){
                $.each(r.data, function(i, item){ flowData[item.nodeId] = item; });
            }
            flowLoaded = true;
            if(nodesLoaded) renderFlowTable(nodesData, flowData);
        });
    }

    function renderFlowTable(nodesData, flowData){
        // 合并工序状态到节点数据
        var mergedData = [];
        $.each(nodesData, function(i, node){
            var item = {
                id: node.id, bomId: node.bomId, parentId: node.parentId,
                nodeName: node.nodeName, nodeCode: node.nodeCode,
                nodeLevel: node.nodeLevel, nodeType: node.nodeType,
                quantity: node.quantity, sortNum: node.sortNum,
                remark: node.remark, displayName: node.displayName
            };
            // 合并工序状态
            var fs = flowData[node.id];
            item.hasProcess = fs ? fs.hasProcess : false;
            item.processCount = fs ? (fs.processCount || 0) : 0;
            item.processStatus = item.hasProcess ? '<span class="has-process"><i class="layui-icon">&#xe605;</i> 已关联 '+item.processCount+' 道工序</span>' : '<span class="no-process">未关联工序</span>';
            mergedData.push(item);
        });

        // 使用table.render渲染（如果已存在则reload）
        var tableOptions = {
            elem:'#js-bom-flow-table',
            data: mergedData,
            page: false,
            height: 'auto',
            cols:[[
                {field:'nodeName',title:'节点名称',width:200,templet:function(d){
                    var prefix = d.nodeLevel===0?'▉ ':d.nodeLevel===1?'  ▷ ':d.nodeLevel===2?'    ● ':'      ▪ ';
                    return '<span class="level-'+d.nodeLevel+'">'+prefix+d.nodeName+'</span>';
                }},
                {field:'nodeCode',title:'节点编号',width:150},
                {field:'nodeType',title:'节点类型',width:90,align:'center'},
                {field:'nodeLevel',title:'层级',width:60,align:'center'},
                {field:'quantity',title:'数量',width:60,align:'center'},
                {field:'processStatus',title:'工序状态',width:155},
                {fixed:'right',field:'operate',title:'操作',toolbar:'#js-bom-flow-toolbar-right',width:160}
            ]]
        };

        // 销毁旧表格再重建
        if(window._flowTableIns){
            try { window._flowTableIns.reload({data: mergedData}); } catch(e) {
                table.render($.extend(tableOptions, {elem: '#js-bom-flow-table'}));
            }
        } else {
            window._flowTableIns = table.render(tableOptions);
        }

        // 事件只绑定一次
        if(!window._flowEventBound){
            window._flowEventBound = true;
            table.on('tool(js-bom-flow-table-filter)', function(obj){
                var nodeData = obj.data;
                var bomId = $('#js-current-bom-id').val();

                if(obj.event==='bindOper'){
                    showBindOperDialog(bomId, nodeData);
                }
                if(obj.event==='viewOper'){
                    showViewOperDialog(nodeData);
                }
            });
        }
    }

    // ========== 关联工序弹窗 ==========
    function showBindOperDialog(bomId, bomNode){
        var html='<div style="padding:15px">'+
            '<blockquote class="layui-elem-quote">当前节点: <strong>'+bomNode.nodeName+'</strong> (层级:'+bomNode.nodeLevel+', 类型:'+bomNode.nodeType+')</blockquote>'+
            '<form class="layui-form">'+
            '<div class="layui-form-item"><label class="layui-form-label">选择工序</label><div class="layui-input-block">'+
            '<select id="js-bind-oper-select" lay-search lay-verify="required"><option value="">请选择工序</option></select></div></div>'+
            '<div class="layui-form-item"><label class="layui-form-label">排序号</label><div class="layui-input-block"><input id="js-bind-sort" class="layui-input" type="number" value="30"></div></div>'+
            '<div class="layui-form-item"><label class="layui-form-label">备注</label><div class="layui-input-block"><textarea id="js-bind-remark" class="layui-textarea" placeholder="描述该工序步骤序号等"></textarea></div></div>'+
            '</form></div>';
        var idx=layer.open({type:1,title:'为 '+bomNode.nodeName+' 关联工序',area:['550px','400px'],content:html,
            success:function(layero){
                form.render('select',layero);
                $.get('${request.contextPath}/basedata/sp-oper/list-all',function(r){
                    if(r.code===0){
                        var sel=$('#js-bind-oper-select');
                        sel.empty().append('<option value="">请选择工序</option>');
                        $.each(r.data,function(i,op){sel.append('<option value="'+op.id+'">'+op.oper+' - '+op.operDesc+' ['+(op.processUnitName||'无单元')+']</option>');});
                        form.render('select');
                    }
                });
                $.get('${request.contextPath}/technology/bom-node/get-flow-for-node',{bomNodeId:bomNode.id},function(r){
                    if(r.code===0 && r.data){
                        $('#js-bind-oper-select').val(r.data.operId);form.render('select');
                        $('#js-bind-sort').val(r.data.sortNum||30);
                        $('#js-bind-remark').val(r.data.remark||'');
                    }
                });
            },
            btn:['保存','取消'],
            yes:function(){
                var operId=$('#js-bind-oper-select').val();
                var sortNum=$('#js-bind-sort').val();
                var remark=$('#js-bind-remark').val();
                if(!operId){layer.msg('请选择工序');return;}
                $.post('${request.contextPath}/technology/bom-node/bind-flow',{
                    bomId:bomId, bomNodeId:bomNode.id, operId:operId, sortNum:sortNum, remark:remark
                },function(r){
                    if(r.code===0){
                        layer.msg('工序关联成功');
                        layer.close(idx);
                        // 重新加载工序状态，不触发reload死循环
                        loadBomNodesWithFlowStatus(bomId);
                    }else{layer.msg(r.msg||'操作失败',{icon:2});}
                });
            }
        });
    }

    // ========== 查看工序弹窗 ==========
    function showViewOperDialog(bomNode){
        $.get('${request.contextPath}/technology/bom-node/get-flow-for-node',{bomNodeId:bomNode.id},function(r){
            if(r.code===0 && r.data && r.data.operDesc){
                var d=r.data;
                var html='<div style="padding:15px"><table class="layui-table"><tbody>'+
                    '<tr><td width="120"><strong>工序编号</strong></td><td>'+d.oper+'</td></tr>'+
                    '<tr><td><strong>工序名称</strong></td><td>'+d.operDesc+'</td></tr>'+
                    '<tr><td><strong>加工单元</strong></td><td>'+(d.processUnitName||'-')+'</td></tr>'+
                    '<tr><td><strong>加工单元类型</strong></td><td>'+(d.processUnitType||'-')+'</td></tr>'+
                    '<tr><td><strong>工时(h)</strong></td><td>'+(d.operHours||'-')+'</td></tr>'+
                    '<tr><td><strong>制造周期(h)</strong></td><td>'+(d.manufacturingCycle||'-')+'</td></tr>'+
                    '<tr><td><strong>排序号</strong></td><td>'+(d.sortNum||'-')+'</td></tr>'+
                    '</tbody></table></div>';
                layer.open({type:1,title:bomNode.nodeName+' - 关联工序',area:['500px','420px'],content:html});
            }else{
                layer.msg(bomNode.nodeName+' 暂未关联工序，请先点击"关联工序"',{icon:2});
            }
        });
    }
});
</script>
</body>
</html>
