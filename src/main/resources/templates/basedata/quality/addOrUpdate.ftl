<!DOCTYPE html>
<html>
<head><meta charset="UTF-8"><title>质量标准编辑</title><meta name="renderer" content="webkit"><meta http-equiv="X-UA-Compatible" content="IE=edge,chrome=1"><meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1"><#include "${request.contextPath}/common/common.ftl"></head>
<body>
<div class="splayui-container"><div class="splayui-main">
    <form id="js-form" class="layui-form">
        <input type="hidden" name="id" value="${(result.id)!}">
        <div class="layui-form-item"><label class="layui-form-label"><span style="color:red">*</span>标准编号</label><div class="layui-input-block"><input name="standardCode" value="${(result.standardCode)!}" lay-verify="required" class="layui-input"></div></div>
        <div class="layui-form-item"><label class="layui-form-label"><span style="color:red">*</span>标准名称</label><div class="layui-input-block"><input name="standardName" value="${(result.standardName)!}" lay-verify="required" class="layui-input"></div></div>
        <div class="layui-form-item"><label class="layui-form-label">标准类型</label><div class="layui-input-block"><select name="standardType"><option value="检验方法">检验方法</option><option value="检验标准">检验标准</option><option value="检验规则">检验规则</option><option value="质量问题类型">质量问题类型</option></select></div></div>
        <div class="layui-form-item"><label class="layui-form-label">适用工序</label><div class="layui-input-block"><input name="operCode" value="${(result.operCode)!}" class="layui-input"></div></div>
        <div class="layui-form-item"><label class="layui-form-label">缺陷级别</label><div class="layui-input-block"><select name="defectLevel"><option value="">不限</option><option value="A">A-致命</option><option value="B">B-严重</option><option value="C">C-一般</option><option value="D">D-轻微</option></select></div></div>
        <div class="layui-form-item"><label class="layui-form-label">标准内容</label><div class="layui-input-block"><textarea name="content" class="layui-textarea">${(result.content)!}</textarea></div></div>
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
        $.ajax({url:'${request.contextPath}/basedata/quality/add-or-update',type:'POST',data:getData(),async:false,
            success:function(r){window.spChildFrameResult=r;if(r.code===0){parent.layer.msg('成功',{icon:1});parent.layui.table.reload('js-record-table');closeWin();}else{layer.msg(r.msg||'失败',{icon:2});}},
            error:function(){layer.msg('网络错误',{icon:2});}
        });
    }
</script>
</body>
</html>
