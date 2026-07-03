<!DOCTYPE html>
<html>
<head><meta charset="UTF-8"><title>产品工艺查询</title><meta name="renderer" content="webkit"><meta http-equiv="X-UA-Compatible" content="IE=edge,chrome=1"><meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1"><#include "${request.contextPath}/common/common.ftl"></head>
<body>
<div class="splayui-container"><div class="splayui-main">
    <!--查询参数-->
    <form id="js-search-form" class="layui-form" lay-filter="js-q-form-filter">
        <div class="layui-form-item">
            <div class="layui-inline">
                <label class="layui-form-label">流程编码</label>
                <div class="layui-input-inline">
                    <input type="text" name="flowLike" autocomplete="off" class="layui-input">
                </div>
            </div>
            <div class="layui-inline">
                <label class="layui-form-label">流程描述</label>
                <div class="layui-input-inline">
                    <input type="text" name="flowDescLike" autocomplete="off" class="layui-input">
                </div>
            </div>
            <div class="layui-inline">
                <a class="layui-btn" lay-submit lay-filter="js-search-filter"><i class="layui-icon layui-icon-search"></i></a>
            </div>
        </div>
    </form>
    <table class="layui-hide" id="js-record-table" lay-filter="js-record-table-filter"></table>
</div></div>

<script type="text/html" id="js-record-table-toolbar-right">
    <a class="layui-btn layui-btn-xs" lay-event="detail"><i class="layui-icon layui-icon-about"></i>查看工序</a>
</script>

<script>
    layui.use(['form','table','spLayer','spTable'],function(){
        var form=layui.form,table=layui.table,spLayer=layui.spLayer,spTable=layui.spTable;
        var tableIns=spTable.render({
            url:'${request.contextPath}/basedata/flow/page',
            cols:[[
                {type:'radio'},
                {field:'flow',title:'流程编码',width:150},
                {field:'flowDesc',title:'流程描述',width:200},
                {field:'process',title:'流程时序',width:300},
                {field:'createTime',title:'创建时间',width:170},
                {fixed:'right',field:'operate',title:'操作',toolbar:'#js-record-table-toolbar-right',width:120}
            ]]
        });
        form.on('submit(js-search-filter)',function(data){
            tableIns.reload({where:data.field,page:{curr:1}});
            $(':focus').blur();
            return false;
        });
        // 监听行单击，支持toggle取消选中
        table.on('row(js-record-table-filter)',function(obj){
            var radioIcon=obj.tr.find('.layui-table-radio i');
            var cur=table.checkStatus('js-record-table').data;
            if(cur.length>0&&cur[0].id===obj.data.id){
                radioIcon.trigger('click');
            }
        });
        // 查看工序详情
        table.on('tool(js-record-table-filter)',function(obj){
            if(obj.event==='detail'){
                spLayer.open({
                    title:'流程工序详情 - '+obj.data.flowDesc,
                    area:['80%','80%'],
                    spWhere:{id:obj.data.id},
                    content:'${request.contextPath}/basedata/flow/process/list-ui'
                });
            }
        });
    });
</script>
</body>
</html>
