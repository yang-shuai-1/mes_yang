<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>添加用户</title>
    <meta name="renderer" content="webkit">
    <meta http-equiv="X-UA-Compatible" content="IE=edge,chrome=1">
    <meta name="viewport"
          content="width=device-width, initial-scale=1.0, minimum-scale=1.0, maximum-scale=1.0, user-scalable=0">
    <#include "${request.contextPath}/common/common.ftl">
    <link href="${request.contextPath}/css/effect.css" rel="stylesheet" type="text/css"/>
    <style>
        .flowProcss {
            font-size: 25px;
            margin-left: 310PX;
            display: flex;
            justify-content: flex-start;
            flex-direction: row;
        }

    </style>

</head>
<body>
<div class="splayui-container">
    <div class="splayui-main">
        <form class="layui-form splayui-form" >
            <div class="layui-row">
                <div class="layui-col-xs6 layui-col-sm6 layui-col-md10">
                    <div class="layui-form-item">
                        <label for="js-materiel" class="layui-form-label sp-required">物料编号
                        </label>
                        <div class="layui-input-inline">
                            <input type="text" id="js-materiel" name="materiel" lay-verify="required" autocomplete="off"
                                   class="layui-input" value="${result.materiel}">
                        </div>
                    </div>
                    <div class="layui-form-item">
                        <label for="js-materielDesc" class="layui-form-label sp-required">物料描述
                        </label>
                        <div class="layui-input-inline">
                            <input type="text" id="js-materielDesc" name="materielDesc" lay-verify="required"
                                   autocomplete="off" class="layui-input" value="${result.materielDesc}">
                        </div>
                    </div>
                    <div class="layui-form-item">
                        <label for="js-unit" class="layui-form-label sp-required">单位
                        </label>
                        <div class="layui-input-inline">
                            <input type="text" id="js-unit" name="unit" lay-verify="required" autocomplete="off"
                                   class="layui-input" value="${result.unit}">
                        </div>
                    </div>
                    <div class="layui-form-item">
                        <label for="js-productGroup" class="layui-form-label sp-required">产品组
                        </label>
                        <div class="layui-input-inline">
                            <input type="text" id="js-productGroup" name="productGroup" lay-verify="required"
                                   autocomplete="off"
                                   class="layui-input" value="${result.productGroup}">
                        </div>
                    </div>
                    <div class="layui-form-item">
                        <label for="js-model" class="layui-form-label sp-required">规格型号
                        </label>
                        <div class="layui-input-inline">
                            <input type="text" id="js-model" name="model" lay-verify="required"
                                   autocomplete="off"
                                   class="layui-input" value="${result.model}">
                        </div>
                    </div>
                    <div class="layui-form-item">
                        <label for="js-matType" class="layui-form-label sp-required">物料类型
                        </label>
                        <div class="layui-input-inline">
                            <select id="js-matType" name="matType"  lay-verify="required">
                            </select>
                        </div>
                    </div>
                    <div class="layui-form-item">
                        <label for="js-size" class="layui-form-label ">尺寸
                        </label>
                        <div class="layui-input-inline">
                            <input type="text" id="js-size" name="size" autocomplete="off"
                                   class="layui-input" value="${result.size}">
                        </div>
                    </div>
                    <div class="layui-form-item">
                        <label for="js-flowId" class="layui-form-label ">工艺流程
                        </label>
                        <div class="layui-input-inline">
                            <select id="js-flowId" name="flowId" >
                            </select>
                        </div>
                        <div class=" text-effect flowProcss  " id="js-flowProcess" name="flowProcss">
                        </div>
                    </div>

                    <div class="layui-form-item">
                        <label for="js-is-deleted" class="layui-form-label sp-required">状态
                        </label>
                        <div class="layui-input-block" id="js-is-deleted" style="width: 310px;">
                            <input type="radio" name="deleted" value="0" title="正常"
                                   <#if result.deleted == "0" || !(result??)>checked</#if>>
                            <input type="radio" name="deleted" value="1" title="已删除"
                                   <#if result.deleted == "1">checked</#if>>
                            <input type="radio" name="deleted" value="2" title="已禁用"
                                   <#if result.deleted == "2">checked</#if>>
                        </div>
                    </div>
                </div>
                <div class="layui-form-item layui-hide">
                    <div class="layui-input-block">
                        <input id="js-id" name="id" value="${result.id}"/>
                        <button id="js-submit" class="layui-btn" type="button" onclick="doSave()" id="js-submit" >确定
                        </button>
                    </div>
                </div>
            </div>

        </form>
    </div>
</div>
<script>
    layui.use(['form', 'layer'], function () {
        var form = layui.form,
            layer = layui.layer;

        // 加载物料类型下拉框数据
        $.get('${request.contextPath}/basedata/dict/list/matType', function (res) {
            if (res.code === 0 && res.data && res.data.length > 0) {
                var options = '<option value="">请选择</option>';
                $.each(res.data, function (i, item) {
                    var selected = '${result.matType}' === item.value ? ' selected' : '';
                    options += '<option value="' + item.value + '"' + selected + '>' + (item.descr || item.name) + '</option>';
                });
                $('#js-matType').html(options);
            } else {
                // dict中没有数据时，使用默认选项
                var defaultTypes = ['成品', '半成品', '原材料', '辅料', '包材'];
                var options = '<option value="">请选择</option>';
                $.each(defaultTypes, function (i, v) {
                    var selected = '${result.matType}' === v ? ' selected' : '';
                    options += '<option value="' + v + '"' + selected + '>' + v + '</option>';
                });
                $('#js-matType').html(options);
            }
            form.render('select');
        }).fail(function () {
            // 接口失败时使用默认选项
            var defaultTypes = ['成品', '半成品', '原材料', '辅料', '包材'];
            var options = '<option value="">请选择</option>';
            $.each(defaultTypes, function (i, v) {
                var selected = '${result.matType}' === v ? ' selected' : '';
                options += '<option value="' + v + '"' + selected + '>' + v + '</option>';
            });
            $('#js-matType').html(options);
            form.render('select');
        });

        // 加载工艺流程下拉框数据
        $.get('${request.contextPath}/basedata/flow/list', function (res) {
            if (res.code === 0 && res.data && res.data.length > 0) {
                var options = '<option value="">请选择</option>';
                $.each(res.data, function (i, item) {
                    var selected = '${result.flowId}' === item.id ? ' selected' : '';
                    options += '<option value="' + item.id + '"' + selected + '>' + item.flowDesc + '</option>';
                });
                $('#js-flowId').html(options);
            }
            form.render('select');
        }).fail(function () {
            form.render('select');
        });

        // 工艺流程下拉框change事件，显示流程时序
        form.on('select(js-flowId)', function (data) {
            var flowId = data.value;
            if (flowId) {
                $.get('${request.contextPath}/basedata/flow/list', function (res) {
                    if (res.code === 0 && res.data) {
                        $.each(res.data, function (i, item) {
                            if (item.id === flowId && item.process) {
                                $('#js-flowProcess').text(item.process);
                                return false;
                            }
                        });
                    }
                });
            } else {
                $('#js-flowProcess').text('');
            }
        });

        // 编辑时如果有flowId，初始化显示流程时序
        var initialFlowId = '${result.flowId}';
        if (initialFlowId) {
            $.get('${request.contextPath}/basedata/flow/list', function (res) {
                if (res.code === 0 && res.data) {
                    $.each(res.data, function (i, item) {
                        if (item.id === initialFlowId && item.process) {
                            $('#js-flowProcess').text(item.process);
                            return false;
                        }
                    });
                }
            });
        }
    });

    function getData() {
        var d = {};
        $('form').find('input,select,textarea').each(function () {
            var n = $(this).attr('name');
            if (!n) return;
            var t = $(this).attr('type');
            // 单选/复选框：只取被选中的
            if (t === 'radio' || t === 'checkbox') {
                if ($(this).is(':checked')) d[n] = $(this).val();
                return;
            }
            d[n] = $(this).val();
        });
        return d;
    }

    function closeWin() {
        var i = parent.layer.getFrameIndex(window.name);
        if (i) parent.layer.close(i);
    }

    function doSave() {
        $.ajax({
            url: '${request.contextPath}/basedata/materile/add-or-update', type: 'POST', data: getData(), async: false,
            success: function (r) {
                window.spChildFrameResult = r;
                if (r.code === 0) {
                    parent.layer.msg('成功', {icon: 1});
                    parent.layui.table.reload('js-record-table');
                    closeWin();
                } else {
                    layer.msg(r.msg || '失败', {icon: 2});
                }
            },
            error: function () { layer.msg('网络错误', {icon: 2}); }
        });
    }
</script>
</body>
</html>