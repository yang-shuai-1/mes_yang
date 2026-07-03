<!DOCTYPE html>
<html>
<head><meta charset="UTF-8"><title>工序编辑</title><meta name="renderer" content="webkit"><meta http-equiv="X-UA-Compatible" content="IE=edge,chrome=1"><meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1"><#include "${request.contextPath}/common/common.ftl"></head>
<body>
<div class="splayui-container"><div class="splayui-main">
    <form class="layui-form" lay-filter="js-form-filter">
        <input type="hidden" name="id" value="${(result.id)!}">
        <div class="layui-form-item"><label class="layui-form-label"><span style="color:red">*</span>工序编号</label><div class="layui-input-block"><input type="text" name="oper" value="${(result.oper)!}" lay-verify="required" placeholder="如GX000002" class="layui-input"></div></div>
        <div class="layui-form-item"><label class="layui-form-label"><span style="color:red">*</span>工序名称</label><div class="layui-input-block"><input type="text" name="operDesc" value="${(result.operDesc)!}" lay-verify="required" placeholder="如主板组装作业工序" class="layui-input"></div></div>
        <div class="layui-form-item"><label class="layui-form-label">加工单元</label><div class="layui-input-block"><input type="text" name="processUnitName" value="${(result.processUnitName)!}" placeholder="如电脑组装单元" class="layui-input"></div></div>
        <div class="layui-form-item"><label class="layui-form-label">工序工时(h)</label><div class="layui-input-block"><input type="number" name="operHours" value="${(result.operHours)!}" placeholder="如1" class="layui-input"></div></div>
        <div class="layui-form-item"><label class="layui-form-label">制造周期(h)</label><div class="layui-input-block"><input type="number" name="manufacturingCycle" value="${(result.manufacturingCycle)!}" placeholder="如2" class="layui-input"></div></div>
        <div class="layui-form-item"><label class="layui-form-label">加工单元类型</label><div class="layui-input-block"><input type="text" name="processUnitType" value="${(result.processUnitType)!}" placeholder="人员作业单元/设备作业单元" class="layui-input"></div></div>
        <div class="layui-form-item"><label class="layui-form-label">是否生成计划</label><div class="layui-input-block"><select name="generatePlan"><option value="是">是</option><option value="否">否</option></select></div></div>
        <div class="layui-form-item"><label class="layui-form-label">备注</label><div class="layui-input-block"><input type="text" name="remark" value="${(result.remark)!}" class="layui-input"></div></div>
        <div class="layui-form-item"><div class="layui-input-block"><button class="layui-btn" id="js-submit" lay-submit lay-filter="js-submit-filter">保存</button></div></div>
    </form>
</div></div>
<script>layui.use(['form'],function(){var form=layui.form;form.on('submit(js-submit-filter)',function(d){$.post('${request.contextPath}/basedata/sp-oper/add-or-update',d.field,function(r){window.spChildFrameResult=r;if(r.code===0){parent.layer.msg('保存成功',{icon:1});parent.layui.table.reload('js-record-table');var i=parent.layer.getFrameIndex(window.name);parent.layer.close(i);}else{layer.msg(r.msg||'保存失败',{icon:2});}});return false;});});</script>
</body>
</html>
