<!DOCTYPE html>
<html>
<head><meta charset="UTF-8"><title>生产计划下发</title><meta name="renderer" content="webkit"><meta http-equiv="X-UA-Compatible" content="IE=edge,chrome=1"><meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1"><#include "${request.contextPath}/common/common.ftl"></head>
<body>
<div class="splayui-container"><div class="splayui-main">
    <form id="js-search-form" class="layui-form" lay-filter="js-q-form-filter">
        <div class="layui-form-item">
            <div class="layui-inline"><label class="layui-form-label">订单编号</label><div class="layui-input-inline"><input type="text" name="orderCode" class="layui-input" placeholder="如MO20240815-001"></div></div>
            <div class="layui-inline"><a class="layui-btn" lay-submit lay-filter="js-search-filter"><i class="layui-icon layui-icon-search"></i></a></div>
        </div>
    </form>
    <table class="layui-hide" id="js-record-table" lay-filter="js-record-table-filter"></table>
</div></div>
<script type="text/html" id="js-record-table-toolbar-right">
    {{# if(d.planStatus==='未下发'){}}
    <a class="layui-btn layui-btn-xs layui-btn-normal" lay-event="issue">计划下发</a>
    {{# }}}
    {{# if(d.planStatus==='已下发'){}}
    <a class="layui-btn layui-btn-xs layui-btn-warm" lay-event="revoke">撤销下发</a>
    {{# }}}
</script>
<script>
    layui.use(['form','table','spLayer','spTable'],function(){var form=layui.form,table=layui.table,spLayer=layui.spLayer,spTable=layui.spTable;
    var tableIns=spTable.render({url:'${request.contextPath}/order/plan/page',cols:[[
        {type:'checkbox'},{field:'orderCode',title:'订单编号',width:150},{field:'productSn',title:'产品序列号',width:160},{field:'taskSn',title:'任务序列号',width:170},
        {field:'productName',title:'产品名称',width:120},{field:'operName',title:'工序名称',width:130},{field:'processUnitName',title:'加工单元',width:120},
        {field:'processUnitType',title:'单元类型',width:100},{field:'planStartDate',title:'计划开工',width:100},{field:'planEndDate',title:'计划完工',width:100},
        {field:'manufacturingCycle',title:'制造周期(h)',width:100},{field:'operHours',title:'工时(h)',width:80},{field:'demandQty',title:'需求数量',width:80},
        {field:'planStatus',title:'计划状态',width:90,templet:function(d){if(d.planStatus==='未下发')return '<span class="layui-btn layui-btn-xs layui-btn-danger">'+d.planStatus+'</span>';if(d.planStatus==='已下发')return '<span class="layui-btn layui-btn-xs layui-btn-normal">'+d.planStatus+'</span>';return '<span class="layui-btn layui-btn-xs">'+d.planStatus+'</span>';}},
        {field:'needInspection',title:'需检验',width:80},{fixed:'right',field:'operate',title:'操作',toolbar:'#js-record-table-toolbar-right',width:160}
    ]]});
    form.on('submit(js-search-filter)',function(data){tableIns.reload({where:data.field,page:{curr:1}});return false;});
    table.on('tool(js-record-table-filter)',function(obj){var d=obj.data;if(obj.event==='issue'){layer.confirm('确认下发该生产计划？将同时创建派工任务',function(i){$.post('${request.contextPath}/order/plan/issue',{id:d.id},function(r){if(r.code===0){tableIns.reload();layer.msg('计划已下发，派工任务已创建');}});layer.close(i);});}if(obj.event==='revoke'){layer.confirm('确认撤销下发？将同时删除对应派工任务',function(i){$.post('${request.contextPath}/order/plan/revoke',{id:d.id},function(r){if(r.code===0){tableIns.reload();layer.msg('已撤销');}});layer.close(i);});}});
    });
</script>
</body>
</html>
