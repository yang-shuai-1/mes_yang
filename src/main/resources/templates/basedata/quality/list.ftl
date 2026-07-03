<!DOCTYPE html>
<html>
<head><meta charset="UTF-8"><title>质量标准管理</title><meta name="renderer" content="webkit"><meta http-equiv="X-UA-Compatible" content="IE=edge,chrome=1"><meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1"><#include "${request.contextPath}/common/common.ftl"></head>
<body>
<div class="splayui-container"><div class="splayui-main">
    <form id="js-search-form" class="layui-form" lay-filter="js-q-form-filter"><div class="layui-form-item"><div class="layui-inline"><label class="layui-form-label">标准类型</label><div class="layui-input-inline"><input type="text" name="standardType" class="layui-input"></div></div><div class="layui-inline"><label class="layui-form-label">标准名称</label><div class="layui-input-inline"><input type="text" name="standardName" class="layui-input"></div></div><div class="layui-inline"><a class="layui-btn" lay-submit lay-filter="js-search-filter"><i class="layui-icon layui-icon-search"></i></a><button type="reset" class="layui-btn layui-btn-primary"><i class="layui-icon layui-icon-refresh"></i>重置</button></div></div></form>
    <table class="layui-hide" id="js-record-table" lay-filter="js-record-table-filter"></table>
</div></div>
<script type="text/html" id="js-record-table-toolbar-top"><div class="layui-btn-container"><button class="layui-btn layui-btn-sm" lay-event="add"><i class="layui-icon">&#xe61f;</i>新增标准</button></div></script>
<script type="text/html" id="js-record-table-toolbar-right"><a class="layui-btn layui-btn-xs" lay-event="edit"><i class="layui-icon layui-icon-edit"></i>编辑</a><a class="layui-btn layui-btn-danger layui-btn-xs" lay-event="delete"><i class="layui-icon layui-icon-delete"></i>删除</a></script>
<script>
    layui.use(['form','table','spLayer','spTable'],function(){var form=layui.form,table=layui.table,spLayer=layui.spLayer,spTable=layui.spTable;
    var tableIns=spTable.render({url:'${request.contextPath}/basedata/quality/page',cols:[[{type:'checkbox'},{field:'standardCode',title:'标准编号'},{field:'standardName',title:'标准名称'},{field:'standardType',title:'标准类型'},{field:'operCode',title:'适用工序'},{field:'defectLevel',title:'缺陷级别'},{fixed:'right',field:'operate',title:'操作',toolbar:'#js-record-table-toolbar-right',width:150}]]});
    form.on('submit(js-search-filter)',function(data){tableIns.reload({where:data.field,page:{curr:1}});$(':focus').blur();return false;});
    table.on('toolbar(js-record-table-filter)',function(obj){if(obj.event==='add'){spLayer.open({title:'新增标准',area:['800px','500px'],content:'${request.contextPath}/basedata/quality/add-or-update-ui'});}});
    table.on('tool(js-record-table-filter)',function(obj){var d=obj.data;if(obj.event==='edit'){spLayer.open({title:'编辑',area:['800px','500px'],spWhere:{id:d.id},content:'${request.contextPath}/basedata/quality/add-or-update-ui'});}if(obj.event==='delete'){layer.confirm('确认删除？',function(i){$.post('/basedata/quality/delete',{id:d.id},function(r){if(r.code===0){tableIns.reload();layer.msg('已删除',{icon:1});}});layer.close(i);});}});
    });
</script>
</body>
</html>
