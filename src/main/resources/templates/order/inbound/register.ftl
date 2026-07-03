<!DOCTYPE html>
<html>
<head><meta charset="UTF-8"><title>入库登账</title><meta name="renderer" content="webkit"><meta http-equiv="X-UA-Compatible" content="IE=edge,chrome=1"><meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1"><#include "${request.contextPath}/common/common.ftl"></head>
<body>
<div class="splayui-container"><div class="splayui-main">
    <form class="layui-form">
        <input type="hidden" id="rId" value="${(result.id)!}">
        <div class="layui-form-item"><label class="layui-form-label">入库单号</label><div class="layui-input-block"><input class="layui-input" value="${(result.inboundCode)!}" readonly></div></div>
        <div class="layui-form-item"><label class="layui-form-label">物料名称</label><div class="layui-input-block"><input class="layui-input" value="${(result.materielName)!}" readonly></div></div>
        <div class="layui-form-item"><label class="layui-form-label">数量</label><div class="layui-input-block"><input class="layui-input" value="${(result.qty)!}" readonly></div></div>
        <div class="layui-form-item"><label class="layui-form-label sp-required">库房</label>
            <div class="layui-input-block">
                <select id="rWarehouse" name="warehouseCode" lay-verify="required" lay-filter="js-warehouse">
                    <option value="">请选择库房</option>
                    <#list warehouses! as wh>
                    <option value="${wh.warehouseCode}">${wh.warehouseCode} ${wh.warehouseName}</option>
                    </#list>
                </select>
            </div>
        </div>
        <div class="layui-form-item"><label class="layui-form-label sp-required">库位编码</label>
            <div class="layui-input-block">
                <select id="rLocation" name="locationCode" lay-verify="required">
                    <option value="">先选择库房</option>
                </select>
            </div>
        </div>
        <div class="layui-form-item"><div class="layui-input-block"><button class="layui-btn" lay-submit lay-filter="js-submit">确认登账</button></div></div>
    </form>
</div></div>
<script>
    layui.use(['form'],function(){var form=layui.form;
    form.on('select(js-warehouse)',function(data){
        $.post('${request.contextPath}/order/inbound/locations',{warehouseCode:data.value},function(r){
            var sel=$('#rLocation');sel.empty();sel.append('<option value="">请选择库位</option>');
            if(r.code===0&&r.data){r.data.forEach(function(l){sel.append('<option value="'+l.locationCode+'">'+l.locationCode+'</option>');});}
            form.render('select');
        });
    });
    form.on('submit(js-submit)',function(d){
        $.post('${request.contextPath}/order/inbound/register',{id:$('#rId').val(),warehouseCode:$('#rWarehouse').val(),locationCode:$('#rLocation').val()},function(r){
            if(r.code===0){layer.msg('登账成功');parent.layui.table.reload('record-table');var i=parent.layer.getFrameIndex(window.name);parent.layer.close(i);}
        });
        return false;
    });
    });
</script>
</body>
</html>
