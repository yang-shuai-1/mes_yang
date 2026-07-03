<!DOCTYPE html>
<html>
<head><meta charset="UTF-8"><title>设备作业派工</title><meta name="renderer" content="webkit"><meta http-equiv="X-UA-Compatible" content="IE=edge,chrome=1"><meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1"><#include "${request.contextPath}/common/common.ftl"></head>
<body>
<div class="splayui-container"><div class="splayui-main">
    <table class="layui-hide" id="js-record-table" lay-filter="js-record-table-filter"></table>
</div></div>
<script type="text/html" id="js-record-table-toolbar-right">
    {{# if(d.taskStatus==='已下发'){}}
    <a class="layui-btn layui-btn-xs layui-btn-normal" lay-event="assign">设备派工</a>
    {{# }}}
    {{# if(d.taskStatus==='已派工'){}}
    <a class="layui-btn layui-btn-xs layui-btn-warm" lay-event="revoke">撤销派工</a>
    {{# }}}
</script>
<script>
    layui.use(['form','table','spLayer','spTable'],function(){var form=layui.form,table=layui.table,spLayer=layui.spLayer,spTable=layui.spTable;
    var tableIns=spTable.render({url:'${request.contextPath}/order/dispatch/equip-page',cols:[[
        {field:'dispatchCode',title:'派工单号',width:160},{field:'taskSn',title:'任务序列号',width:170},{field:'productName',title:'产品',width:110},{field:'operName',title:'工序',width:120},
        {field:'processUnitName',title:'加工单元',width:110},{field:'planStartDate',title:'计划开工',width:100},{field:'planEndDate',title:'计划完工',width:100},
        {field:'taskStatus',title:'状态',width:80,templet:function(d){if(d.taskStatus==='已下发')return'<span class="layui-btn layui-btn-xs">已下发</span>';if(d.taskStatus==='已派工')return'<span class="layui-btn layui-btn-xs layui-btn-normal">已派工</span>';return'<span class="layui-btn layui-btn-xs">'+d.taskStatus+'</span>';}},
        {fixed:'right',field:'operate',title:'操作',toolbar:'#js-record-table-toolbar-right',width:180}
    ]]});
    table.on('tool(js-record-table-filter)',function(obj){var d=obj.data;
        if(obj.event==='assign'){
            layer.prompt({title:'设备名称/编号'},function(equip,i1){
                layer.prompt({title:'首件标志(是/否)'},function(fp,i2){
                    $.post('${request.contextPath}/order/dispatch/assign',{id:d.id,teamName:equip,workerName:equip,isFirstPiece:fp,productionCondition:'生产条件具备'},function(r){if(r.code===0){tableIns.reload();layer.msg('设备派工成功');}});
                    layer.close(i2);
                });
                layer.close(i1);
            });
        }
        if(obj.event==='revoke'){
            layer.confirm('确认撤销派工？',function(i){$.post('${request.contextPath}/order/dispatch/revoke',{id:d.id},function(r){if(r.code===0){tableIns.reload();layer.msg('已撤销');}});layer.close(i);});
        }
    });
    });
</script>
</body>
</html>
