<!DOCTYPE html>
<html>
<head><meta charset="UTF-8"><title>库房编辑</title><meta name="renderer" content="webkit"><meta http-equiv="X-UA-Compatible" content="IE=edge,chrome=1"><meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1"><#include "${request.contextPath}/common/common.ftl"></head>
<body>
<div class="splayui-container"><div class="splayui-main">
    <form id="js-form" class="layui-form">
        <input type="hidden" name="id" value="${(result.id)!}">
        <div class="layui-form-item"><label class="layui-form-label"><span style="color:red">*</span>库房编码</label><div class="layui-input-block"><input type="text" name="warehouseCode" value="${(result.warehouseCode)!}" lay-verify="required" placeholder="如KF001" class="layui-input"></div></div>
        <div class="layui-form-item"><label class="layui-form-label"><span style="color:red">*</span>库房名称</label><div class="layui-input-block"><input type="text" name="warehouseName" value="${(result.warehouseName)!}" lay-verify="required" placeholder="如电脑配件库" class="layui-input"></div></div>
        <div class="layui-form-item"><label class="layui-form-label"><span style="color:red">*</span>库房类型</label><div class="layui-input-block"><select name="warehouseType" lay-verify="required"><option value="零件库" <#if (result.warehouseType)?? && result.warehouseType == '零件库'>selected</#if>>零件库</option><option value="产品库" <#if (result.warehouseType)?? && result.warehouseType == '产品库'>selected</#if>>产品库</option><option value="原材料库" <#if (result.warehouseType)?? && result.warehouseType == '原材料库'>selected</#if>>原材料库</option><option value="半成品库" <#if (result.warehouseType)?? && result.warehouseType == '半成品库'>selected</#if>>半成品库</option></select></div></div>
        <div class="layui-form-item"><label class="layui-form-label">库房描述</label><div class="layui-input-block"><input type="text" name="warehouseDesc" value="${(result.warehouseDesc)!}" class="layui-input"></div></div>
        <fieldset class="layui-elem-field"><legend>库房规格（用于自动生成库位）</legend>
        <div class="layui-form-item">
            <div class="layui-inline"><label class="layui-form-label"><span style="color:red">*</span>组</label><div class="layui-input-inline"><input type="number" name="groupCount" value="${(result.groupCount)!'1'}" lay-verify="required" class="layui-input" style="width:80px"></div></div>
            <div class="layui-inline"><label class="layui-form-label"><span style="color:red">*</span>排</label><div class="layui-input-inline"><input type="number" name="rowCount" value="${(result.rowCount)!'2'}" lay-verify="required" class="layui-input" style="width:80px"></div></div>
            <div class="layui-inline"><label class="layui-form-label"><span style="color:red">*</span>层</label><div class="layui-input-inline"><input type="number" name="layerCount" value="${(result.layerCount)!'3'}" lay-verify="required" class="layui-input" style="width:80px"></div></div>
            <div class="layui-inline"><label class="layui-form-label"><span style="color:red">*</span>列</label><div class="layui-input-inline"><input type="number" name="colCount" value="${(result.colCount)!'4'}" lay-verify="required" class="layui-input" style="width:80px"></div></div>
        </div></fieldset>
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
        $.ajax({url:'${request.contextPath}/basedata/warehouse/add-or-update',type:'POST',data:getData(),async:false,
            success:function(r){window.spChildFrameResult=r;if(r.code===0){parent.layer.msg('成功',{icon:1});closeWin();}else{layer.msg(r.msg||'失败',{icon:2});}},
            error:function(){layer.msg('网络错误',{icon:2});}
        });
    }
</script>
</body>
</html>
