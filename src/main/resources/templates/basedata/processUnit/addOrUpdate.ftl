<!DOCTYPE html>
<html>
<head><meta charset="UTF-8"><title>加工单元编辑</title><meta name="renderer" content="webkit"><meta http-equiv="X-UA-Compatible" content="IE=edge,chrome=1"><meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1"><#include "${request.contextPath}/common/common.ftl"></head>
<body>
<div class="splayui-container"><div class="splayui-main">
    <form id="js-form" class="layui-form">
        <input type="hidden" name="id" value="${(result.id)!}">
        <div class="layui-form-item"><label class="layui-form-label"><span style="color:red">*</span>单元代码</label><div class="layui-input-block"><input type="text" name="unitCode" value="${(result.unitCode)!}" lay-verify="required" placeholder="如PU-2" class="layui-input"></div></div>
        <div class="layui-form-item"><label class="layui-form-label"><span style="color:red">*</span>单元名称</label><div class="layui-input-block"><input type="text" name="unitName" value="${(result.unitName)!}" lay-verify="required" placeholder="如电脑组装单元" class="layui-input"></div></div>
        <div class="layui-form-item"><label class="layui-form-label">标准产能(h)</label><div class="layui-input-block"><input type="number" name="standardCapacity" value="${(result.standardCapacity)!'8.0'}" placeholder="如8" class="layui-input"></div></div>
        <div class="layui-form-item"><label class="layui-form-label"><span style="color:red">*</span>单元类型</label><div class="layui-input-block"><select name="unitType" lay-verify="required"><option value="人员作业单元" <#if (result.unitType)?? && result.unitType == '人员作业单元'>selected</#if>>人员作业单元</option><option value="设备作业单元" <#if (result.unitType)?? && result.unitType == '设备作业单元'>selected</#if>>设备作业单元</option></select></div></div>
        <div class="layui-form-item"><label class="layui-form-label">线边库</label><div class="layui-input-block"><select name="hasLineWarehouse"><option value="否" <#if (result.hasLineWarehouse)?? && result.hasLineWarehouse == '否'>selected</#if>>否</option><option value="是" <#if (result.hasLineWarehouse)?? && result.hasLineWarehouse == '是'>selected</#if>>是</option></select></div></div>
        <div class="layui-form-item"><label class="layui-form-label">单元描述</label><div class="layui-input-block"><input type="text" name="unitDesc" value="${(result.unitDesc)!}" class="layui-input"></div></div>
        <div class="layui-form-item"><label class="layui-form-label">备注</label><div class="layui-input-block"><input type="text" name="remark" value="${(result.remark)!}" class="layui-input"></div></div>
        <div class="layui-form-item" style="text-align:center;padding-top:15px;">
            <button type="button" class="layui-btn layui-btn-lg" id="js-submit" onclick="doSave()">确定</button>
            <button type="button" class="layui-btn layui-btn-lg layui-btn-primary" onclick="closeWin()">取消</button>
        </div>
    </form>
</div></div>
<script>
    layui.use('form',function(){layui.form.render();});
    function getData(){var d={};$('#js-form').find('input,select,textarea').each(function(){var n=$(this).attr('name');if(!n)return;var t=$(this).attr('type');if(t==='radio'||t==='checkbox'){if($(this).is(':checked'))d[n]=$(this).val();return;}d[n]=$(this).val();});return d;}
    function closeWin(){var i=parent.layer.getFrameIndex(window.name);if(i)parent.layer.close(i);}
    function doSave(){
        $.ajax({url:'${request.contextPath}/basedata/process-unit/add-or-update',type:'POST',data:getData(),async:false,
            success:function(r){window.spChildFrameResult=r;if(r.code===0){parent.layer.msg('成功',{icon:1});closeWin();}else{layer.msg(r.msg||'失败',{icon:2});}},
            error:function(){layer.msg('网络错误',{icon:2});}
        });
    }
</script>
</body>
</html>
