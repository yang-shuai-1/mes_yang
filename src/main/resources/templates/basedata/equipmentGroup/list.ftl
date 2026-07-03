<!DOCTYPE html>
<html>
<head><meta charset="UTF-8"><title>编组设备定义</title><meta name="renderer" content="webkit"><meta http-equiv="X-UA-Compatible" content="IE=edge,chrome=1"><meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1"><#include "${request.contextPath}/common/common.ftl">
<style>.section-title{font-size:14px;font-weight:bold;padding:6px 10px;background:#f2f2f2;border-left:3px solid #1e9fff;margin:15px 0 8px 0;}.section-title i{margin-right:5px;color:#1e9fff;}</style>
</head>
<body>
<div class="splayui-container"><div class="splayui-main">
    <input type="hidden" id="js-selected-group-id" value="">

    <form id="js-search-form" class="layui-form" lay-filter="js-q-form-filter"><div class="layui-form-item"><div class="layui-inline"><label class="layui-form-label">编组代码</label><div class="layui-input-inline"><input type="text" name="groupCode" class="layui-input"></div></div><div class="layui-inline"><label class="layui-form-label">编组名称</label><div class="layui-input-inline"><input type="text" name="groupName" class="layui-input"></div></div><div class="layui-inline"><a class="layui-btn" lay-submit lay-filter="js-search-filter"><i class="layui-icon layui-icon-search"></i></a><button type="reset" class="layui-btn layui-btn-primary"><i class="layui-icon layui-icon-refresh"></i>重置</button></div></div></form>
    <div class="section-title"><i class="layui-icon layui-icon-set-fill"></i>编组管理</div>
    <table class="layui-hide" id="js-group-table" lay-filter="js-group-table-filter"></table>

    <div class="section-title"><i class="layui-icon layui-icon-set"></i>设备管理 <span id="js-equip-title" style="color:#999;font-weight:normal;"></span></div>
    <table class="layui-hide" id="js-equip-table" lay-filter="js-equip-table-filter"></table>
</div></div>

<script type="text/html" id="js-group-toolbar-top"><div class="layui-btn-container"><button class="layui-btn layui-btn-sm" lay-event="add"><i class="layui-icon">&#xe61f;</i>新增编组</button></div></script>
<script type="text/html" id="js-group-toolbar-right">
    <a class="layui-btn layui-btn-xs" lay-event="edit"><i class="layui-icon layui-icon-edit"></i>编辑</a>
    <a class="layui-btn layui-btn-danger layui-btn-xs" lay-event="delete"><i class="layui-icon layui-icon-delete"></i>删除</a>
</script>
<script type="text/html" id="js-equip-toolbar-top"><div class="layui-btn-container"><button class="layui-btn layui-btn-sm" lay-event="addEquip"><i class="layui-icon">&#xe61f;</i>新增设备</button></div></script>
<script type="text/html" id="js-equip-toolbar-right">
    <a class="layui-btn layui-btn-danger layui-btn-xs" lay-event="remove"><i class="layui-icon layui-icon-delete"></i>移除</a>
</script>

<script>
    layui.use(['form','table','layer','spTable'],function(){var form=layui.form,table=layui.table,layer=layui.layer,spTable=layui.spTable,$=layui.$;

    var groupTable=spTable.render({elem:'#js-group-table',url:'${request.contextPath}/basedata/equipment-group/page',toolbar:'#js-group-toolbar-top',cols:[[{type:'radio'},{field:'groupCode',title:'编组代码',width:120},{field:'groupName',title:'编组组名称',width:150},{field:'groupDesc',title:'编组描述',width:200},{fixed:'right',field:'operate',title:'操作',toolbar:'#js-group-toolbar-right',unresize:true,width:150}]]});

    var equipTable=spTable.render({elem:'#js-equip-table',url:'',data:[],toolbar:'#js-equip-toolbar-top',cols:[[{field:'equipmentCode',title:'设备编码',width:180},{field:'remark',title:'备注信息',width:200},{fixed:'right',field:'operate',title:'操作',toolbar:'#js-equip-toolbar-right',unresize:true,width:80}]]});

    // 搜索
    form.on('submit(js-search-filter)',function(data){groupTable.reload({where:data.field,page:{curr:1}});$(':focus').blur();return false;});
    // 选编组→加载其设备
    table.on('row(js-group-table-filter)',function(obj){var d=obj.data;var cur=table.checkStatus('js-group-table').data;if(cur.length>0&&cur[0].id===d.id){obj.tr.find('.layui-table-radio i').trigger('click');$('#js-selected-group-id').val('');$('#js-equip-title').text('');equipTable.reload({url:'',data:[]});return;}$('#js-selected-group-id').val(d.id);$('#js-equip-title').text('— '+d.groupName);equipTable.reload({url:'${request.contextPath}/basedata/equipment-group/group-item/page',where:{groupId:d.id}});});

    // 编组CRUD
    table.on('toolbar(js-group-table-filter)',function(obj){if(obj.event==='add'){layer.open({type:2,title:'新增编组',area:['750px','350px'],content:'${request.contextPath}/basedata/equipment-group/add-or-update-ui',btn:['确定','取消'],yes:function(i,l){l.find('iframe')[0].contentWindow.$('#js-submit').click();},end:function(){groupTable.reload();}});}});
    table.on('tool(js-group-table-filter)',function(obj){var d=obj.data;
        if(obj.event==='edit'){layer.open({type:2,title:'编辑编组',area:['750px','350px'],content:'${request.contextPath}/basedata/equipment-group/add-or-update-ui?id='+d.id,btn:['确定','取消'],yes:function(i,l){l.find('iframe')[0].contentWindow.$('#js-submit').click();},end:function(){groupTable.reload();}});}
        if(obj.event==='delete'){layer.confirm('确认删除 '+d.groupName+'？',function(i){$.post('${request.contextPath}/basedata/equipment-group/delete',{id:d.id},function(r){if(r.code===0){groupTable.reload();}});layer.close(i);});}
    });

    // 设备CRUD
    table.on('toolbar(js-equip-table-filter)',function(obj){var gid=$('#js-selected-group-id').val();if(!gid){layer.msg('请先点击上方编组行',{icon:2});return;}
        layer.open({type:2,title:'新增设备',area:['550px','280px'],content:'${request.contextPath}/basedata/equipment-group/equip-select-ui?groupId='+gid,btn:['确定','取消'],yes:function(i,l){l.find('iframe')[0].contentWindow.$('#js-submit').click();},end:function(){equipTable.reload({url:'${request.contextPath}/basedata/equipment-group/group-item/page',where:{groupId:gid}});}});
    });
    table.on('tool(js-equip-table-filter)',function(obj){if(obj.event==='remove'){layer.confirm('确认移除？',function(i){$.post('${request.contextPath}/basedata/equipment-group/group-item/delete',{id:obj.data.id},function(r){if(r.code===0){var gid=$('#js-selected-group-id').val();equipTable.reload({url:'${request.contextPath}/basedata/equipment-group/group-item/page',where:{groupId:gid}});}});layer.close(i);});}});
    });
</script>
</body>
</html>
