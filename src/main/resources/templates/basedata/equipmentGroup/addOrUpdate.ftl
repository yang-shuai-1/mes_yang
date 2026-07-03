<!DOCTYPE html>
<html>
<head><meta charset="UTF-8"><title>设备编组编辑</title><meta name="renderer" content="webkit"><meta http-equiv="X-UA-Compatible" content="IE=edge,chrome=1"><meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1"><#include "${request.contextPath}/common/common.ftl"></head>
<body>
<div class="splayui-container"><div class="splayui-main">
    <form id="js-form" class="layui-form">
        <input type="hidden" name="id" value="${(result.id)!}">
        <div class="layui-form-item"><label class="layui-form-label"><span style="color:red">*</span>编组代码</label><div class="layui-input-block"><input type="text" name="groupCode" value="${(result.groupCode)!}" lay-verify="required" placeholder="如EG-1" class="layui-input"></div></div>
        <div class="layui-form-item"><label class="layui-form-label"><span style="color:red">*</span>编组名称</label><div class="layui-input-block"><input type="text" name="groupName" value="${(result.groupName)!}" lay-verify="required" placeholder="如设备编组1" class="layui-input"></div></div>
        <div class="layui-form-item"><label class="layui-form-label">编组描述</label><div class="layui-input-block"><input type="text" name="groupDesc" value="${(result.groupDesc)!}" placeholder="如轮毂加工设备编组" class="layui-input"></div></div>
        <div class="layui-form-item"><label class="layui-form-label">备注</label><div class="layui-input-block"><input type="text" name="remark" value="${(result.remark)!}" class="layui-input"></div></div>
        <div class="layui-form-item" style="text-align:center;padding-top:15px;">
            <button type="button" class="layui-btn layui-btn-lg" id="js-submit" onclick="doSave()">确定</button>
            <button type="button" class="layui-btn layui-btn-lg layui-btn-primary" onclick="closeWin()">取消</button>
        </div>
    </form>
</div></div>
<script>
    layui.use('form',function(){layui.form.render();});
    function getData(){var d={};$('#js-form').find('input,select,textarea').each(function(){var n=$(this).attr('name');if(n)d[n]=$(this).val();});return d;}
    function closeWin(){var i=parent.layer.getFrameIndex(window.name);if(i)parent.layer.close(i);}
    function doSave(){
        $.ajax({url:'${request.contextPath}/basedata/equipment-group/add-or-update',type:'POST',data:getData(),async:false,
            success:function(r){window.spChildFrameResult=r;if(r.code===0){parent.layer.msg('成功',{icon:1});closeWin();}else{layer.msg(r.msg||'失败',{icon:2});}},
            error:function(){layer.msg('网络错误',{icon:2});}
        });
    }
</script>
</body>
</html>
