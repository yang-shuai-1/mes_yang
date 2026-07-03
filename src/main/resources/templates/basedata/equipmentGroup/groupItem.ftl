<!DOCTYPE html>
<html>
<head><meta charset="UTF-8"><title>编组设备管理</title><meta name="renderer" content="webkit"><meta http-equiv="X-UA-Compatible" content="IE=edge,chrome=1"><meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1"><#include "${request.contextPath}/common/common.ftl"></head>
<body>
<div class="splayui-container"><div class="splayui-main">
    <input type="hidden" id="groupId" value="${groupId!}">
    <table class="layui-hide" id="js-group-item-table" lay-filter="js-group-item-table-filter"></table>
</div></div>
<script type="text/html" id="js-group-item-table-toolbar-top"><div class="layui-btn-container"><button class="layui-btn layui-btn-sm" lay-event="addItem"><i class="layui-icon">&#xe61f;</i>添加设备</button></div></script>
<script type="text/html" id="js-group-item-table-toolbar-right"><a class="layui-btn layui-btn-danger layui-btn-xs" lay-event="delete"><i class="layui-icon layui-icon-delete"></i>移除</a></script>
<script>
    layui.use(['form','table','spLayer','spTable'],function(){var form=layui.form,table=layui.table,spLayer=layui.spLayer,spTable=layui.spTable,$=layui.$;var groupId=$('#groupId').val();
    var tableIns=spTable.render({elem:'#js-group-item-table',url:'${request.contextPath}/basedata/equipment-group/group-item/page',where:{groupId:groupId},cols:[[{type:'checkbox'},{field:'equipmentCode',title:'设备编码'},{field:'remark',title:'备注'},{fixed:'right',field:'operate',title:'操作',toolbar:'#js-group-item-table-toolbar-right',unresize:true,width:100}]]});
    table.on('toolbar(js-group-item-table-filter)',function(obj){if(obj.event==='addItem'){layer.prompt({title:'输入设备编码'},function(value,index){$.ajax({url:'${request.contextPath}/basedata/equipment-group/group-item/add',type:'POST',data:{groupId:groupId,equipmentCode:value},success:function(res){if(res.code===0){tableIns.reload();layer.msg('添加成功',{icon:1});}}});layer.close(index);});}});
    table.on('tool(js-group-item-table-filter)',function(obj){if(obj.event==='delete'){layer.confirm('确认要移除吗？',function(index){$.ajax({url:'${request.contextPath}/basedata/equipment-group/group-item/delete',type:'POST',data:{id:obj.data.id},success:function(res){if(res.code===0){tableIns.reload();layer.msg('移除成功',{icon:1});}}});layer.close(index);});}});
    });
</script>
</body>
</html>
