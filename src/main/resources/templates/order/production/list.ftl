<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>生产订单管理</title>
    <meta name="renderer" content="webkit">
    <meta http-equiv="X-UA-Compatible" content="IE=edge,chrome=1">
    <meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1">
    <#include "${request.contextPath}/common/common.ftl">
</head>
<body>
<div class="splayui-container">
    <div class="splayui-main">
        <form id="js-search-form" class="layui-form" lay-filter="js-q-form-filter">
            <div class="layui-form-item">
                <div class="layui-inline">
                    <a class="layui-btn layui-btn-normal" lay-event="add-demand" id="js-add-demand"><i class="layui-icon">&#xe608;</i>新增需求订单</a>
                    <a class="layui-btn layui-btn-warm" lay-event="add-forecast" id="js-add-forecast"><i class="layui-icon">&#xe608;</i>新增预测订单</a>
                </div>
                <div class="layui-inline">
                    <label class="layui-form-label">物料编码</label>
                    <div class="layui-input-inline">
                        <input type="text" name="materielLike" class="layui-input">
                    </div>
                </div>
                <div class="layui-inline">
                    <label class="layui-form-label">物料名称</label>
                    <div class="layui-input-inline">
                        <input type="text" name="materielDescLike" class="layui-input">
                    </div>
                </div>
                <div class="layui-inline">
                    <a class="layui-btn" lay-submit lay-filter="js-search-filter"><i class="layui-icon layui-icon-search"></i></a>
                </div>
            </div>
        </form>
        <table class="layui-hide" id="js-record-table" lay-filter="js-record-table-filter"></table>
    </div>
</div>
<script type="text/html" id="js-record-table-toolbar-right">
    {{# if(d.auditStatus === '审核中'){}}
    <a class="layui-btn layui-btn-xs layui-btn-normal" lay-event="approve">审批</a>
    {{# }}}
    {{# if(d.calcStatus === '待运算'){}}
    <a class="layui-btn layui-btn-xs layui-btn-warm" lay-event="calc">运算</a>
    {{# }}}
    <a class="layui-btn layui-btn-xs layui-btn-danger" lay-event="del">删除</a>
</script>
<script>
    layui.use(['form','table','spLayer','spTable'],function(){
        var form=layui.form,table=layui.table,spLayer=layui.spLayer,spTable=layui.spTable;
        var tableIns=spTable.render({url:'${request.contextPath}/order/release/page',cols:[[
            {field:'orderCode',title:'订单编号',width:160},
            {field:'orderType',title:'订单类型',width:100},
            {field:'materiel',title:'产品物料',width:120},
            {field:'materielDesc',title:'产品名称',width:140},
            {field:'workNo',title:'工作号',width:120},
            {field:'qty',title:'数量',width:80},
            {field:'planStartDate',title:'计划开工',width:110},
            {field:'planDeliveryDate',title:'计划交付',width:110},
            {field:'auditStatus',title:'审核状态',width:100},
            {field:'calcStatus',title:'运算状态',width:100},
            {field:'remark',title:'备注',width:120},
            {fixed:'right',field:'operate',title:'操作',toolbar:'#js-record-table-toolbar-right',width:160}
        ]]});
        form.on('submit(js-search-filter)',function(data){tableIns.reload({where:data.field,page:{curr:1}});return false;});
        // 新增需求订单
        $('#js-add-demand').click(function(){
            spLayer.open({title:'新增需求订单',area:['700px','520px'],content:'${request.contextPath}/order/release/add-demand-ui'});
        });
        // 新增预测订单
        $('#js-add-forecast').click(function(){
            spLayer.open({title:'新增预测订单',area:['700px','520px'],content:'${request.contextPath}/order/release/add-forecast-ui'});
        });
        table.on('tool(js-record-table-filter)',function(obj){
            var d=obj.data;
            if(obj.event==='approve'){
                layer.confirm('确认审批通过该订单？',function(i){
                    $.post('${request.contextPath}/order/release/approve',{id:d.id},function(r){if(r.code===0){tableIns.reload();layer.msg('审批通过');}});
                    layer.close(i);
                });
            }
            if(obj.event==='calc'){
                layer.confirm('确认执行MRP运算？将生成生产计划和物料需求计划',function(i){
                    var idx=layer.load(1);
                    $.post('${request.contextPath}/order/release/mrp-calc',{id:d.id},function(r){
                        layer.close(idx);
                        if(r.code===0){tableIns.reload();layer.msg('运算完成: 生成'+r.data.planCount+'个工单,'+r.data.mrpCount+'条MRP明细');}
                        else{layer.msg(r.msg||'运算失败');}
                    });
                    layer.close(i);
                });
            }
            if(obj.event==='del'){
                layer.confirm('确认删除？',function(i){
                    $.post('${request.contextPath}/order/release/delete',{id:d.id},function(r){if(r.code===0){tableIns.reload();layer.msg('已删除');}});
                    layer.close(i);
                });
            }
        });
    });
</script>
</body>
</html>
