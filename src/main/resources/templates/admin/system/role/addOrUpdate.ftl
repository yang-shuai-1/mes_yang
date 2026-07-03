<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title><#if result??>编辑角色<#else>添加角色</#if></title>
    <meta name="renderer" content="webkit">
    <meta http-equiv="X-UA-Compatible" content="IE=edge,chrome=1">
    <meta name="viewport" content="width=device-width, initial-scale=1.0, minimum-scale=1.0, maximum-scale=1.0, user-scalable=0">
    <#include "${request.contextPath}/common/common.ftl">
</head>
<body>
<div class="splayui-container">
    <div class="splayui-main">
        <form class="layui-form splayui-form">
            <input type="hidden" id="js-id" name="id" value="${(result.id)!}"/>

            <div class="layui-form-item">
                <label for="js-name" class="layui-form-label sp-required">角色名称</label>
                <div class="layui-input-inline">
                    <input type="text" id="js-name" name="name" lay-verify="required" autocomplete="off" class="layui-input" value="${(result.name)!}">
                </div>
            </div>

            <div class="layui-form-item">
                <label for="js-code" class="layui-form-label sp-required">角色编码</label>
                <div class="layui-input-inline">
                    <input type="text" id="js-code" name="code" lay-verify="required" autocomplete="off" class="layui-input" value="${(result.code)!}">
                </div>
            </div>

            <div class="layui-form-item">
                <label for="js-descr" class="layui-form-label">描述</label>
                <div class="layui-input-inline">
                    <input type="text" id="js-descr" name="descr" autocomplete="off" class="layui-input" value="${(result.descr)!}">
                </div>
            </div>

            <div class="layui-form-item">
                <label class="layui-form-label sp-required">系统管理员</label>
                <div class="layui-input-block">
                    <input type="radio" name="isAdmin" value="1" title="是" <#if result?? && result.code == 'admin'>checked</#if>>
                    <input type="radio" name="isAdmin" value="0" title="否" <#if !(result??) || result.code != 'admin'>checked</#if>>
                </div>
            </div>

            <div class="layui-form-item" id="js-menu-select-item">
                <label class="layui-form-label sp-required">菜单权限</label>
                <div class="layui-input-inline" style="width: 250px;">
                    <select id="js-menu-select" name="menuName" lay-verify="required">
                        <option value="">请选择</option>
                        <#assign menuNames = ["基础数据中心", "产品数据中心", "生产计划中心", "生产执行中心", "数字化平台", "在制品管理", "黑科数字孪生"]>
                        <#list menuNames as m>
                        <option value="${m}"<#if selectedMenuName?? && selectedMenuName == m> selected</#if>>${m}</option>
                        </#list>
                    </select>
                </div>
            </div>

            <div class="layui-form-item">
                <label class="layui-form-label sp-required">状态</label>
                <div class="layui-input-block">
                    <input type="radio" name="deleted" value="01" title="正常" <#if !(result??) || result.deleted == "01" || result.deleted == "0">checked</#if>>
                    <input type="radio" name="deleted" value="02" title="已禁用" <#if result.deleted == "02" || result.deleted == "2">checked</#if>>
                </div>
            </div>

            <div class="layui-form-item">
                <div class="layui-input-block">
                    <button id="js-submit" class="layui-btn" lay-submit lay-filter="js-submit-filter">确定</button>
                </div>
            </div>
        </form>
    </div>
</div>
<script>
    layui.use(['form'], function () {
        var form = layui.form,
            $ = layui.$;

        function toggleMenuSelect() {
            var isAdmin = $('input[name="isAdmin"]:checked').val();
            if (isAdmin === '1') {
                $('#js-menu-select-item').hide();
                $('#js-menu-select').removeAttr('lay-verify');
            } else {
                $('#js-menu-select-item').show();
                $('#js-menu-select').attr('lay-verify', 'required');
            }
        }

        form.on('radio', function () {
            toggleMenuSelect();
        });

        toggleMenuSelect();

        form.on('submit(js-submit-filter)', function (data) {
            var isAdmin = data.field.isAdmin;
            if (isAdmin === '1') {
                data.field.menuName = '';
            }
            spUtil.submitForm({
                url: "${request.contextPath}/admin/sys/role/add-or-update",
                data: data.field
            });
            return false;
        });
    });
</script>
</body>
</html>