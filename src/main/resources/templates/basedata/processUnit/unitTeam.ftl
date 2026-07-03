<!DOCTYPE html>
<html>
<head><meta charset="UTF-8"><title>加工单元班组绑定</title><meta name="renderer" content="webkit"><meta http-equiv="X-UA-Compatible" content="IE=edge,chrome=1"><meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1"><#include "${request.contextPath}/common/common.ftl"></head>
<body>
<div class="splayui-container"><div class="splayui-main">
    <input type="hidden" id="unitId" value="${unitId!}">
    <table class="layui-hide" id="js-unit-team-table" lay-filter="js-unit-team-table-filter"></table>
</div></div>
<script type="text/html" id="js-unit-team-table-toolbar-top"><div class="layui-btn-container"><button class="layui-btn layui-btn-sm" lay-event="add"><i class="layui-icon">&#xe61f;</i>绑定班组</button></div></script>
<script type="text/html" id="js-unit-team-table-toolbar-right"><a class="layui-btn layui-btn-danger layui-btn-xs" lay-event="delete"><i class="layui-icon layui-icon-delete"></i>解绑</a></script>
<script>
    layui.use(['form','table','spLayer','spTable'],function(){var form=layui.form,table=layui.table,spLayer=layui.spLayer,spTable=layui.spTable,$=layui.$;var unitId=$('#unitId').val();
    var tableIns=spTable.render({elem:'#js-unit-team-table',url:'${request.contextPath}/basedata/process-unit/unit-team/page',where:{unitId:unitId},cols:[[{type:'checkbox'},{field:'teamCode',title:'班组代码'},{field:'teamName',title:'班组名称'},{field:'remark',title:'备注'},{fixed:'right',field:'operate',title:'操作',toolbar:'#js-unit-team-table-toolbar-right',unresize:true,width:100}]]});
    table.on('toolbar(js-unit-team-table-filter)',function(obj){if(obj.event==='add'){layer.prompt({title:'输入班组代码'},function(code,index1){layer.prompt({title:'输入班组名称'},function(name,index2){$.ajax({url:'${request.contextPath}/basedata/process-unit/unit-team/add',type:'POST',data:{unitId:unitId,teamCode:code,teamName:name},success:function(res){if(res.code===0){tableIns.reload();layer.msg('绑定成功',{icon:1});}}});layer.close(index2);});layer.close(index1);});}});
    table.on('tool(js-unit-team-table-filter)',function(obj){if(obj.event==='delete'){layer.confirm('确认要解绑吗？',function(index){$.ajax({url:'${request.contextPath}/basedata/process-unit/unit-team/delete',type:'POST',data:{id:obj.data.id},success:function(res){if(res.code===0){tableIns.reload();layer.msg('解绑成功',{icon:1});}}});layer.close(index);});}});
    });
</script>
</body>
</html>
