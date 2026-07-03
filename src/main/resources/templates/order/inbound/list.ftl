<!DOCTYPE html>
<html>
<head><meta charset="UTF-8"><title>计划入库确认</title><meta name="renderer" content="webkit"><meta http-equiv="X-UA-Compatible" content="IE=edge,chrome=1"><meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1"><#include "${request.contextPath}/common/common.ftl"></head>
<body>
<div class="splayui-container"><div class="splayui-main">
    <form id="js-search-form" class="layui-form" lay-filter="js-q-form-filter">
        <div class="layui-form-item">
            <div class="layui-inline"><label class="layui-form-label">状态</label><div class="layui-input-inline"><select name="status"><option value="">全部</option><option value="待确认">待确认</option><option value="已登账">已登账</option></select></div></div>
            <div class="layui-inline"><a class="layui-btn" lay-submit lay-filter="js-search-filter"><i class="layui-icon layui-icon-search"></i></a></div>
        </div>
    </form>
    <table class="layui-hide" id="js-record-table" lay-filter="js-record-table-filter"></table>
</div></div>
<script type="text/html" id="js-record-table-toolbar-right">
    {{# if(d.status==='待确认'){}}
    <a class="layui-btn layui-btn-xs layui-btn-normal" lay-event="register">入库登账</a>
    {{# }}}
</script>
<script>
    layui.use(['form','table','spLayer','spTable'],function(){var form=layui.form,table=layui.table,spLayer=layui.spLayer,spTable=layui.spTable;
    var tableIns=spTable.render({url:'${request.contextPath}/order/inbound/page',cols:[[
        {field:'inboundCode',title:'入库单号',width:160},{field:'orderCode',title:'订单编号',width:150},{field:'materielCode',title:'物料编码',width:100},{field:'materielName',title:'物料名称',width:100},
        {field:'unit',title:'单位',width:60},{field:'qty',title:'数量',width:70},{field:'batchNo',title:'批次号',width:110},{field:'warehouseCode',title:'库房',width:100},{field:'locationCode',title:'库位',width:150},
        {field:'status',title:'状态',width:90,templet:function(d){return d.status==='已登账'?'<span class="layui-btn layui-btn-xs layui-btn-normal">'+d.status+'</span>':'<span class="layui-btn layui-btn-xs layui-btn-warm">'+d.status+'</span>';}},
        {fixed:'right',field:'operate',title:'操作',toolbar:'#js-record-table-toolbar-right',width:120}
    ]]});
    form.on('submit(js-search-filter)',function(data){tableIns.reload({where:data.field,page:{curr:1}});return false;});
    table.on('tool(js-record-table-filter)',function(obj){if(obj.event==='register'){spLayer.open({title:'入库登账',area:['650px','380px'],content:'${request.contextPath}/order/inbound/register-ui?id='+obj.data.id});}});
    });
</script>
</body>
</html>
