<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>班组管理</title>
    <meta name="renderer" content="webkit">
    <meta http-equiv="X-UA-Compatible" content="IE=edge,chrome=1">
    <meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1">
    <#include "${request.contextPath}/common/common.ftl">
</head>
<body>
<div class="splayui-container">
    <div class="splayui-main">
        <form id="js-search-form" class="layui-form" lay-filter="js-q-form-filter">
            <div class="layui-form-item">
                <div class="layui-inline">
                    <label class="layui-form-label">班组代码</label>
                    <div class="layui-input-inline">
                        <input type="text" name="teamCode" autocomplete="off" class="layui-input">
                    </div>
                </div>
                <div class="layui-inline">
                    <label class="layui-form-label">班组名称</label>
                    <div class="layui-input-inline">
                        <input type="text" name="teamName" autocomplete="off" class="layui-input">
                    </div>
                </div>
                <div class="layui-inline">
                    <a class="layui-btn" lay-submit lay-filter="js-search-filter"><i class="layui-icon layui-icon-search layuiadmin-button-btn"></i></a>
                    <button type="reset" class="layui-btn layui-btn-primary"><i class="layui-icon layui-icon-refresh"></i>重置</button>
                </div>
            </div>
        </form>

        <table class="layui-hide" id="js-record-table" lay-filter="js-record-table-filter"></table>
    </div>
</div>

<script type="text/html" id="js-record-table-toolbar-top">
    <div class="layui-btn-container">
        <button class="layui-btn layui-btn-sm" lay-event="add"><i class="layui-icon">&#xe61f;</i>新增班组</button>
    </div>
</script>

<script type="text/html" id="js-record-table-toolbar-right">
    <a class="layui-btn layui-btn-xs" lay-event="edit"><i class="layui-icon layui-icon-edit"></i>编辑</a>
    <a class="layui-btn layui-btn-xs layui-btn-normal" lay-event="teamUser"><i class="layui-icon layui-icon-user"></i>班组员工</a>
    <a class="layui-btn layui-btn-danger layui-btn-xs" lay-event="delete"><i class="layui-icon layui-icon-delete"></i>删除</a>
</script>

<script>
    layui.use(['form', 'table', 'spLayer', 'spTable'], function () {
        var form = layui.form,
            table = layui.table,
            spLayer = layui.spLayer,
            spTable = layui.spTable;

        var tableIns = spTable.render({
            url: '${request.contextPath}/basedata/team/page',
            cols: [[
                {type: 'checkbox'},
                {field: 'teamCode', title: '班组代码'},
                {field: 'teamName', title: '班组名称'},
                {field: 'teamDesc', title: '班组描述'},
                {field: 'remark', title: '备注信息'},
                {field: 'deleted', title: '状态', templet: function(d) { return spConfig.isDeletedDict[d.deleted]; }},
                {fixed: 'right', field: 'operate', title: '操作', toolbar: '#js-record-table-toolbar-right', unresize: true, width: 220}
            ]]
        });

        form.on('submit(js-search-filter)', function (data) {
            tableIns.reload({ where: data.field, page: { curr: 1 } });
            return false;
        });

        table.on('toolbar(js-record-table-filter)', function (obj) {
            if (obj.event === 'add') {
                spLayer.open({ title: '新增班组', area: ['800px', '400px'], content: '${request.contextPath}/basedata/team/add-or-update-ui' });
            }
        });

        table.on('tool(js-record-table-filter)', function (obj) {
            var data = obj.data;
            if (obj.event === 'edit') {
                spLayer.open({ title: '编辑班组', area: ['800px', '400px'], spWhere: {id: data.id}, content: '${request.contextPath}/basedata/team/add-or-update-ui' });
            }
            if (obj.event === 'teamUser') {
                spLayer.open({ title: '班组员工管理 - ' + data.teamName, area: ['900px', '550px'], spWhere: {teamId: data.id}, content: '${request.contextPath}/basedata/team/team-user-ui', btn: ['关闭'], yes: function(index, layero){ layer.close(index); } });
            }
            if (obj.event === 'delete') {
                layer.confirm('确认要删除吗？', function (index) {
                    $.post('/basedata/team/delete',{id:data.id},function(r){if(r.code===0){tableIns.reload();layer.msg('已删除',{icon:1});}});
                    layer.close(index);
                });
            }
        });
    });
</script>
</body>
</html>
