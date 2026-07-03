<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>搜索面板</title>
    <meta name="renderer" content="webkit">
    <meta http-equiv="X-UA-Compatible" content="IE=edge,chrome=1">
    <meta name="viewport"
          content="width=device-width, initial-scale=1.0, minimum-scale=1.0, maximum-scale=1.0, user-scalable=0">
    <#include "${request.contextPath}/common/common.ftl">
</head>

<body>
<div class="splayui-container" style="padding: 10px 15px;">
    <div class="splayui-main">
        <!--查询参数-->
        <form id="js-search-form" class="layui-form" lay-filter="js-q-form-filter" style="margin-bottom:10px;">
            <div class="layui-form-item">
                <div class="layui-inline">
                    <label class="layui-form-label" style="width:60px;">姓名</label>
                    <div class="layui-input-inline" style="width: 140px;">
                        <input type="text" name="nameLike" autocomplete="off" class="layui-input">
                    </div>
                </div>
                <div class="layui-inline">
                    <label class="layui-form-label" style="width:70px;">用户名</label>
                    <div class="layui-input-inline" style="width: 140px;">
                        <input type="text" name="usernameLike" autocomplete="off" class="layui-input">
                    </div>
                </div>
                <div class="layui-inline">
                    <button type="button" class="layui-btn" lay-submit lay-filter="js-search-filter"><i
                                class="layui-icon layui-icon-search"></i> 搜索</button>
                </div>
            </div>
        </form>
        <!--表格-->
        <table class="layui-hide" id="js-record-table" lay-filter="js-record-table-filter"></table>

        <form class="layui-form splayui-form">
            <div class="layui-row">
                <div class="layui-form-item layui-hide">
                    <div class="layui-input-block">
                        <input id="js-id" name="id" value=""/>
                        <button id="js-submit" class="layui-btn" lay-submit lay-filter="js-submit-filter">确定</button>
                    </div>
                </div>
            </div>
        </form>
    </div>
</div>
<script>
    layui.use(['form', 'util', 'table', 'spTable'], function () {
        var form = layui.form,
            util = layui.util,
            table = layui.table,
            spTable = layui.spTable;

        // 表格及数据初始化
        var tableIns = spTable.render({
            toolbar: '',
            url: '${request.contextPath}/admin/sys/user/page',
            cols: [
                [{
                    type: 'checkbox'
                }, {
                    field: 'name', title: '姓名'
                }, {
                    field: 'username', title: '用户名'
                }]
            ],
            done: function (res, curr, count) {
            }
        });

        /**
         * 搜索按钮事件
         */
        form.on('submit(js-search-filter)', function (data) {
            tableIns.reload({
                where: data.field,
                page: {
                    // 重新从第 1 页开始
                    curr: 1
                }
            });
            $(':focus').blur();  // 移除搜索按钮焦点状态
            // 阻止表单跳转。如果需要表单跳转，去掉这段即可。
            return false;
        });

        // 监听提交
        form.on('submit(js-submit-filter)', function (data) {
            window.spChildFrameResult = {
                msg: '操作成功',
                code: 0,
                data: table.checkStatus('js-record-table').data,
                isAll: table.checkStatus('js-record-table').isAll
            };
            return false;
        });

        // 监听行单击事件，支持再次点击取消选中（toggle）
        table.on('row(js-record-table-filter)', function (obj) {
            var checkboxIcon = obj.tr.find('.layui-table-checkbox i');
            var currentCheckedData = table.checkStatus('js-record-table').data;
            var isChecked = false;
            for (var i = 0; i < currentCheckedData.length; i++) {
                if (currentCheckedData[i].id === obj.data.id) {
                    isChecked = true;
                    break;
                }
            }
            if (isChecked) {
                checkboxIcon.trigger('click');
            }
        });
    });

</script>
</body>
</html>