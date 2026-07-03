<!DOCTYPE html>
<html>
<head><meta charset="UTF-8"><title>员工作业派工</title><meta name="renderer" content="webkit"><meta http-equiv="X-UA-Compatible" content="IE=edge,chrome=1"><meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1"><#include "${request.contextPath}/common/common.ftl"></head>
<body>
<div class="splayui-container"><div class="splayui-main">
    <form id="js-search-form" class="layui-form" lay-filter="js-q-form-filter">
        <div class="layui-form-item">
            <div class="layui-inline"><label class="layui-form-label">任务序列号</label><div class="layui-input-inline"><input type="text" name="taskSn" class="layui-input" placeholder="如FO20240815-001"></div></div>
            <div class="layui-inline"><a class="layui-btn" lay-submit lay-filter="js-search-filter"><i class="layui-icon layui-icon-search"></i></a></div>
        </div>
    </form>
    <table class="layui-hide" id="js-record-table" lay-filter="js-record-table-filter"></table>
</div></div>
<script type="text/html" id="js-record-table-toolbar-right">
    {{# if(d.taskStatus==='已下发'){}}
    <a class="layui-btn layui-btn-xs layui-btn-normal" lay-event="assign">人员派工</a>
    {{# }}}
    {{# if(d.taskStatus==='已派工'){}}
    <a class="layui-btn layui-btn-xs layui-btn-warm" lay-event="revoke">撤销派工</a>
    {{# }}}
</script>
<script>
    layui.use(['form','table','spLayer','spTable'],function(){var form=layui.form,table=layui.table,spLayer=layui.spLayer,spTable=layui.spTable;
    var tableIns=spTable.render({url:'${request.contextPath}/order/dispatch/page',cols:[[
        {field:'dispatchCode',title:'派工单号',width:160},{field:'taskSn',title:'任务序列号',width:170},{field:'productSn',title:'产品序列号',width:160},{field:'productName',title:'产品',width:110},
        {field:'operName',title:'工序',width:120},{field:'processUnitName',title:'加工单元',width:110},{field:'planStartDate',title:'计划开工',width:100},{field:'planEndDate',title:'计划完工',width:100},
        {field:'teamName',title:'班组',width:120},{field:'workerName',title:'作业员',width:90},{field:'productionCondition',title:'生产条件',width:110,templet:function(d){return d.productionCondition==='生产条件具备'?'<span style="color:green">'+d.productionCondition+'</span>':'<span style="color:red">'+d.productionCondition+'</span>';}},
        {field:'isFirstPiece',title:'首件',width:60},{field:'taskStatus',title:'状态',width:80,templet:function(d){if(d.taskStatus==='已下发')return'<span class="layui-btn layui-btn-xs">已下发</span>';if(d.taskStatus==='已派工')return'<span class="layui-btn layui-btn-xs layui-btn-normal">已派工</span>';if(d.taskStatus==='已开工')return'<span class="layui-btn layui-btn-xs layui-btn-warm">已开工</span>';return'<span class="layui-btn layui-btn-xs">'+d.taskStatus+'</span>';}},
        {fixed:'right',field:'operate',title:'操作',toolbar:'#js-record-table-toolbar-right',width:180}
    ]]});
    form.on('submit(js-search-filter)',function(data){tableIns.reload({where:data.field,page:{curr:1}});return false;});
    table.on('tool(js-record-table-filter)',function(obj){var d=obj.data;
        if(obj.event==='assign'){
            spLayer.open({title:'人员作业派工 - '+d.taskSn,area:['500px','420px'],content:['<div style="padding:20px"><div class="layui-form-item"><label class="layui-form-label">班组</label><div class="layui-input-block"><select id="popTeam"><option value="">请选择</option></select></div></div><div class="layui-form-item"><label class="layui-form-label">作业员</label><div class="layui-input-block"><input id="popWorker" class="layui-input" placeholder="作业员姓名"></div></div><div class="layui-form-item"><label class="layui-form-label">首件标志</label><div class="layui-input-block"><select id="popFirst"><option value="否">不要求首件</option><option value="是">要求首件</option></select></div></div><div class="layui-form-item"><label class="layui-form-label">生产条件</label><div class="layui-input-block"><select id="popCond"><option value="生产条件具备">生产条件具备</option><option value="生产条件不具备">生产条件不具备</option></select></div></div><div style="text-align:center"><button class="layui-btn" onclick="doAssign(\''+d.id+'\')">确认派工</button></div></div>'].join(''),success:function(){layui.use('form',function(){var f=layui.form;f.render('select');$.post('${request.contextPath}/order/dispatch/teams',function(r){if(r.code===0&&r.data){r.data.forEach(function(t){$('#popTeam').append('<option value="'+t.teamName+'">'+t.teamName+'</option>');});f.render('select');}});});}});
        }
        if(obj.event==='revoke'){
            layer.confirm('确认撤销派工？',function(i){$.post('${request.contextPath}/order/dispatch/revoke',{id:d.id},function(r){if(r.code===0){tableIns.reload();layer.msg('已撤销');}});layer.close(i);});
        }
    });
    window.doAssign=function(id){
        var tn=$('#popTeam').val(),wn=$('#popWorker').val(),fp=$('#popFirst').val(),pc=$('#popCond').val();
        if(!tn){layer.msg('请选择班组');return;}
        if(!wn){layer.msg('请输入作业员');return;}
        $.post('${request.contextPath}/order/dispatch/assign',{id:id,teamName:tn,workerName:wn,isFirstPiece:fp,productionCondition:pc},function(r){if(r.code===0){tableIns.reload();layer.msg('派工成功');var i=parent.layer.getFrameIndex(window.name);if(i)parent.layer.close(i);}});
    };
    });
</script>
</body>
</html>
