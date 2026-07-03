<!DOCTYPE html>
<html>
<head><meta charset="UTF-8"><title>工序信息定义</title><meta name="renderer" content="webkit"><meta http-equiv="X-UA-Compatible" content="IE=edge,chrome=1"><meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1"><#include "${request.contextPath}/common/common.ftl"></head>
<body>
<div class="splayui-container"><div class="splayui-main">
    <!--查询参数-->
    <form id="js-search-form" class="layui-form" lay-filter="js-q-form-filter">
        <div class="layui-form-item">
            <div class="layui-inline">
                <label class="layui-form-label">工序编号</label>
                <div class="layui-input-inline">
                    <input type="text" name="operLike" autocomplete="off" class="layui-input">
                </div>
            </div>
            <div class="layui-inline">
                <label class="layui-form-label">工序名称</label>
                <div class="layui-input-inline">
                    <input type="text" name="operDescLike" autocomplete="off" class="layui-input">
                </div>
            </div>
            <div class="layui-inline">
                <a class="layui-btn" lay-submit lay-filter="js-search-filter"><i class="layui-icon layui-icon-search"></i></a>
                <button type="reset" class="layui-btn layui-btn-primary"><i class="layui-icon layui-icon-refresh"></i>重置</button>
            </div>
        </div>
    </form>
    <table class="layui-hide" id="js-record-table" lay-filter="js-record-table-filter"></table>
</div></div>

<script type="text/html" id="js-record-table-toolbar-top">
    <div class="layui-btn-container">
        <button class="layui-btn layui-btn-sm" lay-event="add"><i class="layui-icon">&#xe61f;</i>添加</button>
    </div>
</script>
<script type="text/html" id="js-record-table-toolbar-right">
    <a class="layui-btn layui-btn-xs" lay-event="edit"><i class="layui-icon layui-icon-edit"></i>编辑</a>
    <a class="layui-btn layui-btn-danger layui-btn-xs" lay-event="delete"><i class="layui-icon layui-icon-delete"></i>删除</a>
</script>

<script>
    layui.use(['form','table','spLayer','spTable'],function(){
        var form=layui.form,table=layui.table,spLayer=layui.spLayer,spTable=layui.spTable;
        var tableIns=spTable.render({
            url:'${request.contextPath}/basedata/sp-oper/page',
            cols:[[
                {type:'checkbox'},
                {field:'oper',title:'工序编号',width:130},
                {field:'operDesc',title:'工序名称',width:160},
                {field:'processUnitName',title:'加工单元',width:150},
                {field:'processUnitType',title:'加工单元类型',width:140},
                {field:'operHours',title:'工时(h)',width:100},
                {field:'manufacturingCycle',title:'制造周期(h)',width:120},
                {field:'generatePlan',title:'生成计划',width:100},
                {field:'remark',title:'备注',width:150},
                {fixed:'right',field:'operate',title:'操作',toolbar:'#js-record-table-toolbar-right',width:150}
            ]]
        });
        form.on('submit(js-search-filter)',function(data){
            tableIns.reload({where:data.field,page:{curr:1}});
            $(':focus').blur();
            return false;
        });
        table.on('toolbar(js-record-table-filter)',function(obj){
            if(obj.event==='add'){
                spLayer.open({title:'添加工序',area:['750px','500px'],content:'${request.contextPath}/basedata/sp-oper/add-or-update-ui'});
            }
        });
        table.on('tool(js-record-table-filter)',function(obj){
            var data=obj.data;
            if(obj.event==='edit'){
                spLayer.open({title:'编辑工序',area:['750px','500px'],spWhere:{id:data.id},content:'${request.contextPath}/basedata/sp-oper/add-or-update-ui'});
            }
            if(obj.event==='delete'){
                layer.confirm('确认删除工序 '+data.operDesc+' 吗？',function(index){
                    $.post('${request.contextPath}/basedata/sp-oper/delete',{id:data.id},function(r){
                        if(r.code===0){tableIns.reload();layer.msg('删除成功',{icon:1});}else{layer.msg('删除失败',{icon:2});}
                    });
                    layer.close(index);
                });
            }
        });
    });
</script>
</body>
</html>
