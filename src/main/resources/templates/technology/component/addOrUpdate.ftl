<!DOCTYPE html>
<html>
<head><meta charset="UTF-8"><title>零部件编辑</title><meta name="renderer" content="webkit"><meta http-equiv="X-UA-Compatible" content="IE=edge,chrome=1"><meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1"><#include "${request.contextPath}/common/common.ftl"></head>
<body>
<div class="splayui-container"><div class="splayui-main">
    <form class="layui-form" lay-filter="js-form-filter">
        <input type="hidden" name="id" value="${(result.id)!}">
        <div class="layui-form-item"><label class="layui-form-label"><span style="color:red">*</span>零部件编号</label><div class="layui-input-block"><input type="text" name="componentCode" value="${(result.componentCode)!}" lay-verify="required" placeholder="如 COM-001" class="layui-input"></div></div>
        <div class="layui-form-item"><label class="layui-form-label"><span style="color:red">*</span>零部件名称</label><div class="layui-input-block"><input type="text" name="componentName" value="${(result.componentName)!}" lay-verify="required" placeholder="如主板单元、机箱单元" class="layui-input"></div></div>
        <div class="layui-form-item"><label class="layui-form-label">零部件描述</label><div class="layui-input-block"><input type="text" name="componentDesc" value="${(result.componentDesc)!}" class="layui-input"></div></div>
        <div class="layui-form-item"><label class="layui-form-label">备注</label><div class="layui-input-block"><input type="text" name="remark" value="${(result.remark)!}" class="layui-input"></div></div>
        <div class="layui-form-item"><div class="layui-input-block"><button class="layui-btn" id="js-submit" lay-submit lay-filter="js-submit-filter">保存</button></div></div>
    </form>
</div></div>
<script>layui.use(['form','layer'],function(){var form=layui.form,layer=layui.layer;form.on('submit(js-submit-filter)',function(data){$.ajax({url:'${request.contextPath}/technology/component/add-or-update',type:'POST',data:data.field,success:function(res){window.spChildFrameResult=res;if(res.code===0){parent.layer.msg('保存成功',{icon:1});parent.layui.table.reload('js-record-table');var i=parent.layer.getFrameIndex(window.name);if(i)parent.layer.close(i);}else{layer.msg(res.msg||'保存失败',{icon:2});}},error:function(){layer.msg('网络错误',{icon:2});}});return false;});});</script>
</body>
</html>
