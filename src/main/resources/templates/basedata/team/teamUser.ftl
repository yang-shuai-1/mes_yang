<!DOCTYPE html>
<html>
<head><meta charset="UTF-8"><title>班组员工管理</title><meta name="renderer" content="webkit"><meta http-equiv="X-UA-Compatible" content="IE=edge,chrome=1"><meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1"><#include "${request.contextPath}/common/common.ftl">
<style>.section-title{font-size:14px;font-weight:bold;padding:6px 10px;background:#f2f2f2;border-left:3px solid #1e9fff;margin:15px 0 8px 0;}.section-title i{margin-right:5px;color:#1e9fff;}</style>
</head>
<body>
<div class="splayui-container"><div class="splayui-main">
    <input type="hidden" id="js-teamId" value="${teamId!}">
    <div class="section-title"><i class="layui-icon layui-icon-user"></i>班组员工</div>
    <table class="layui-hide" id="js-record-table" lay-filter="js-record-table-filter"></table>
</div></div>
<script type="text/html" id="js-toolbar-top"><div class="layui-btn-container"><button class="layui-btn layui-btn-sm" lay-event="add"><i class="layui-icon">&#xe61f;</i>添加员工</button></div></script>
<script type="text/html" id="js-toolbar-right"><a class="layui-btn layui-btn-danger layui-btn-xs" lay-event="delete"><i class="layui-icon layui-icon-delete"></i>移除</a></script>
<script>
    layui.use(['form','table','layer','spTable'],function(){var form=layui.form,table=layui.table,layer=layui.layer,spTable=layui.spTable,$=layui.$;var teamId=$('#js-teamId').val();
    var tableIns=spTable.render({url:'${request.contextPath}/basedata/team/team-user/page',where:{teamId:teamId},toolbar:'#js-toolbar-top',cols:[[{type:'checkbox'},{field:'userCode',title:'员工(账号|姓名)',width:250},{field:'status',title:'状态',width:100},{fixed:'right',field:'operate',title:'操作',toolbar:'#js-toolbar-right',unresize:true,width:80}]]});
    table.on('toolbar(js-record-table-filter)',function(obj){
        if(obj.event==='add'){layer.open({type:2,title:'选择员工',area:['750px','480px'],content:'${request.contextPath}/basedata/team/user-select-ui?teamId='+teamId,btn:[],end:function(){tableIns.reload();}});}
    });
    table.on('tool(js-record-table-filter)',function(obj){
        if(obj.event==='delete'){layer.confirm('确认移除？',function(i){$.post('${request.contextPath}/basedata/team/team-user/delete',{id:obj.data.id},function(r){if(r.code===0){tableIns.reload();layer.msg('已移除',{icon:1});}});layer.close(i);});}
    });
    });
</script>
</body>
</html>
