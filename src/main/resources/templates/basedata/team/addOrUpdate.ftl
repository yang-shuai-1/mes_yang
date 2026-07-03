<!DOCTYPE html>
<html>
<head><meta charset="UTF-8"><title>班组编辑</title><meta name="renderer" content="webkit"><meta http-equiv="X-UA-Compatible" content="IE=edge,chrome=1"><meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1"><#include "${request.contextPath}/common/common.ftl"></head>
<body>
<div class="splayui-container"><div class="splayui-main">
    <form id="js-form" class="layui-form">
        <input type="hidden" name="id" value="${(result.id)!}">
        <div class="layui-form-item"><label class="layui-form-label"><span style="color:red">*</span>班组代码</label><div class="layui-input-block"><input type="text" name="teamCode" value="${(result.teamCode)!}" lay-verify="required" class="layui-input"></div></div>
        <div class="layui-form-item"><label class="layui-form-label"><span style="color:red">*</span>班组名称</label><div class="layui-input-block"><input type="text" name="teamName" value="${(result.teamName)!}" lay-verify="required" class="layui-input"></div></div>
        <div class="layui-form-item"><label class="layui-form-label">班组描述</label><div class="layui-input-block"><input type="text" name="teamDesc" value="${(result.teamDesc)!}" class="layui-input"></div></div>
        <div class="layui-form-item"><label class="layui-form-label">备注</label><div class="layui-input-block"><input type="text" name="remark" value="${(result.remark)!}" class="layui-input"></div></div>
        <div class="layui-form-item"><label class="layui-form-label">状态</label><div class="layui-input-block"><input type="radio" name="deleted" value="0" title="正常" <#if !(result??)||result.deleted=="0">checked</#if>><input type="radio" name="deleted" value="2" title="禁用" <#if result.deleted=="2">checked</#if>></div></div>
        <div class="layui-form-item" style="text-align:center;padding-top:15px;">
            <button type="button" class="layui-btn layui-btn-lg" id="js-submit" onclick="doSave()">保存</button>
            <button type="button" class="layui-btn layui-btn-lg layui-btn-primary" onclick="closeWin()">取消</button>
        </div>
    </form>
</div></div>
<script>
    layui.use('form',function(){layui.form.render();});
    function getData(){var d={};$('#js-form').find('input,select,textarea').each(function(){var n=$(this).attr('name');if(n)d[n]=$(this).val();});return d;}
    function closeWin(){var i=parent.layer.getFrameIndex(window.name);if(i)parent.layer.close(i);}
    function doSave(){
        $.ajax({url:'${request.contextPath}/basedata/team/add-or-update',type:'POST',data:getData(),async:false,
            success:function(r){window.spChildFrameResult=r;if(r.code===0){parent.layer.msg('成功',{icon:1});parent.layui.table.reload('js-record-table');closeWin();}else{layer.msg(r.msg||'失败',{icon:2});}},
            error:function(){layer.msg('网络错误',{icon:2});}
        });
    }
</script>
</body>
</html>
