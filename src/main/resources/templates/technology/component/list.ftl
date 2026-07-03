<!DOCTYPE html>
<html>
<head><meta charset="UTF-8"><title>零部件定义</title><meta name="renderer" content="webkit"><meta http-equiv="X-UA-Compatible" content="IE=edge,chrome=1"><meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1"><#include "${request.contextPath}/common/common.ftl"></head>
<body>
<div class="splayui-container"><div class="splayui-main">
    <form id="js-search-form" class="layui-form" lay-filter="js-q-form-filter">
        <div class="layui-form-item">
            <div class="layui-inline"><label class="layui-form-label">零部件名称</label><div class="layui-input-inline"><input type="text" name="componentName" class="layui-input"></div></div>
            <div class="layui-inline"><a class="layui-btn" lay-submit lay-filter="js-search-filter"><i class="layui-icon layui-icon-search layuiadmin-button-btn"></i></a><button type="reset" class="layui-btn layui-btn-primary"><i class="layui-icon layui-icon-refresh"></i>重置</button></div>
        </div>
    </form>
    <table class="layui-hide" id="js-record-table" lay-filter="js-record-table-filter"></table>
</div></div>
<script type="text/html" id="js-record-table-toolbar-top"><div class="layui-btn-container"><button class="layui-btn layui-btn-sm" lay-event="add"><i class="layui-icon">&#xe61f;</i>新增零部件</button></div></script>
<script type="text/html" id="js-record-table-toolbar-right"><a class="layui-btn layui-btn-xs" lay-event="edit"><i class="layui-icon layui-icon-edit"></i>编辑</a><a class="layui-btn layui-btn-danger layui-btn-xs" lay-event="delete"><i class="layui-icon layui-icon-delete"></i>删除</a></script>
<script>
    layui.use(['form','table','spLayer','spTable'],function(){var form=layui.form,table=layui.table,spLayer=layui.spLayer,spTable=layui.spTable;
    var tableIns=spTable.render({url:'${request.contextPath}/technology/component/page',cols:[[{type:'checkbox'},{field:'componentCode',title:'零部件编号'},{field:'componentName',title:'零部件名称'},{field:'componentDesc',title:'描述'},{fixed:'right',field:'operate',title:'操作',toolbar:'#js-record-table-toolbar-right',unresize:true,width:150}]]});
    form.on('submit(js-search-filter)',function(data){tableIns.reload({where:data.field,page:{curr:1}});$(':focus').blur();return false;});
    table.on('toolbar(js-record-table-filter)',function(obj){if(obj.event==='add'){spLayer.open({title:'新增零部件',area:['800px','400px'],content:'${request.contextPath}/technology/component/add-or-update-ui'});}});
    table.on('tool(js-record-table-filter)',function(obj){var data=obj.data;if(obj.event==='edit'){spLayer.open({title:'编辑',area:['800px','400px'],spWhere:{id:data.id},content:'${request.contextPath}/technology/component/add-or-update-ui'});}if(obj.event==='delete'){layer.confirm('确认要删除吗？',function(index){$.post('${request.contextPath}/technology/component/delete',{id:data.id},function(r){if(r.code===0){tableIns.reload();layer.msg('删除成功',{icon:1});}});layer.close(index);});}});
    });
</script>
</body>
</html>
