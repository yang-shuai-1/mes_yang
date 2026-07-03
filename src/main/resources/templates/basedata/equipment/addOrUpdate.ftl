<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8"><title>设备编辑</title>
    <meta name="renderer" content="webkit">
    <meta http-equiv="X-UA-Compatible" content="IE=edge,chrome=1">
    <meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1">
    <#include "${request.contextPath}/common/common.ftl">
</head>
<body>
<div class="splayui-container"><div class="splayui-main">
    <form id="js-form" class="layui-form" >
        <input type="hidden" name="id" value="${(result.id)!}">
        <div class="layui-form-item"><label class="layui-form-label"><span style="color:red">*</span>设备编码</label><div class="layui-input-block"><input type="text" name="equipmentCode" value="${(result.equipmentCode)!}" lay-verify="required" placeholder="如DS11-1" class="layui-input"></div></div>
        <div class="layui-form-item"><label class="layui-form-label"><span style="color:red">*</span>设备名称</label><div class="layui-input-block"><input type="text" name="equipmentName" value="${(result.equipmentName)!}" lay-verify="required" placeholder="请输入设备名称" class="layui-input"></div></div>
        <div class="layui-form-item"><label class="layui-form-label">型号/规格</label><div class="layui-input-block"><input type="text" name="equipmentModel" value="${(result.equipmentModel)!}" placeholder="如DS-11" class="layui-input"></div></div>
        <div class="layui-form-item"><label class="layui-form-label">生产工艺</label><div class="layui-input-block"><input type="text" name="productionProcess" value="${(result.productionProcess)!}" placeholder="如DS11" class="layui-input"></div></div>
        <div class="layui-form-item"><label class="layui-form-label">连接方式</label><div class="layui-input-block"><input type="text" name="connectionType" value="${(result.connectionType)!}" placeholder="如边缘智能网关/KingIOServe" class="layui-input"></div></div>
        <div class="layui-form-item"><label class="layui-form-label">备注</label><div class="layui-input-block"><input type="text" name="remark" value="${(result.remark)!}" class="layui-input"></div></div>
        <div class="layui-form-item"><div class="layui-input-block"><button class="layui-btn" type="button" onclick="doSave()" id="js-submit" >确定</button><button type="button" onclick="closeWin()" class="layui-btn layui-btn-primary">取消</button></div></div>
    </form>
</div></div>
<script>
    layui.use('form',function(){layui.form.render();});
    function getData(){var d={};$('#js-form').find('input,select,textarea').each(function(){var n=$(this).attr('name');if(n)d[n]=$(this).val();});return d;}
    function closeWin(){var i=parent.layer.getFrameIndex(window.name);if(i)parent.layer.close(i);}
    function doSave(){
        $.ajax({url:'${request.contextPath}/basedata/equipment/add-or-update',type:'POST',data:getData(),async:false,
            success:function(r){window.spChildFrameResult=r;if(r.code===0){parent.layer.msg('成功',{icon:1});parent.layui.table.reload('js-record-table');closeWin();}else{layer.msg(r.msg||'失败',{icon:2});}},
            error:function(){layer.msg('网络错误',{icon:2});}
        });
    }
</script>
</body>
</html>
