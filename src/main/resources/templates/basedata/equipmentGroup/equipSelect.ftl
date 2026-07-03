<!DOCTYPE html>
<html>
<head><meta charset="UTF-8"><title>选择设备</title><meta name="renderer" content="webkit"><meta http-equiv="X-UA-Compatible" content="IE=edge,chrome=1"><meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1"><#include "${request.contextPath}/common/common.ftl">
<style>.layui-form-item{margin-bottom:10px;}</style>
</head>
<body>
<div class="splayui-container"><div class="splayui-main">
    <input type="hidden" id="js-groupId" value="${groupId!}">
    <form class="layui-form" lay-filter="js-form-filter">
        <div class="layui-form-item">
            <label class="layui-form-label">设备编号</label>
            <div class="layui-input-inline" style="width:250px;">
                <select name="equipmentCode" id="js-equip-select" lay-verify="required" lay-search="">
                    <option value="">请选择设备</option>
                </select>
            </div>
        </div>
        <div class="layui-form-item">
            <label class="layui-form-label">备注信息</label>
            <div class="layui-input-inline" style="width:250px;">
                <input type="text" name="remark" class="layui-input" placeholder="备注">
            </div>
        </div>
        <div class="layui-form-item">
            <div class="layui-input-block">
                <button class="layui-btn" id="js-submit" lay-submit lay-filter="js-submit-filter">确定</button>
                <button type="button" class="layui-btn layui-btn-primary" onclick="var i=parent.layer.getFrameIndex(window.name);parent.layer.close(i);">取消</button>
            </div>
        </div>
    </form>
</div></div>
<script>
    layui.use(['form','layer'],function(){var form=layui.form,layer=layui.layer,$=layui.$;var groupId=$('#js-groupId').val();
    $.get('${request.contextPath}/basedata/equipment-group/available-equipment',{groupId:groupId},function(res){
        if(res.code===0){
            var sel=$('#js-equip-select');
            for(var i=0;i<res.data.length;i++){
                var e=res.data[i];
                sel.append('<option value="'+e.equipmentCode+'">'+e.equipmentCode+' - '+e.equipmentName+'</option>');
            }
            form.render('select');
        }
    });
    form.on('submit(js-submit-filter)',function(d){
        d.field.groupId=groupId;
        $.post('${request.contextPath}/basedata/equipment-group/group-item/add',d.field,function(r){
            window.spChildFrameResult=r;
            if(r.code===0){parent.layer.msg('添加成功',{icon:1});var i=parent.layer.getFrameIndex(window.name);parent.layer.close(i);}
            else{parent.layer.msg('添加失败:'+(r.msg||''),{icon:2});}
        });
        return false;
    });
    });
</script>
</body>
</html>
