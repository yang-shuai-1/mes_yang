<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>生产订单编辑</title>
    <meta name="renderer" content="webkit">
    <meta http-equiv="X-UA-Compatible" content="IE=edge,chrome=1">
    <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=0">
    <#include "${request.contextPath}/common/common.ftl">
</head>
<body>
<div class="splayui-container">
    <div class="splayui-main">
        <form class="layui-form" style="margin: 0 auto;max-width: 560px;padding-top: 20px;" lay-filter="js-form-filter">
            <div class="layui-form-item">
                <label class="layui-form-label sp-required">订单类型</label>
                <div class="layui-input-inline">
                    <input type="text" name="orderType" readonly class="layui-input" value="${orderType!}">
                </div>
            </div>
            <div class="layui-form-item">
                <label class="layui-form-label sp-required">产品物料</label>
                <div style="display: flex; flex-direction: row;">
                    <button type="button" id="js-search-materiel-btn" class="layui-btn" style="height:37px"><i class="layui-icon layui-icon-search"></i></button>
                    <input id="js-materiel-code" name="materiel" readonly lay-verify="required" placeholder="点击搜索选择物料" autocomplete="off" value="${result.materiel!}" class="layui-input" style="width:133px">
                </div>
            </div>
            <div class="layui-form-item">
                <label class="layui-form-label sp-required">物料名称</label>
                <div class="layui-input-inline">
                    <input id="js-materiel-name" name="materielDesc" readonly lay-verify="required" autocomplete="off" class="layui-input" value="${result.materielDesc!}">
                </div>
            </div>
            <div class="layui-form-item">
                <label class="layui-form-label sp-required">需求数量</label>
                <div class="layui-input-inline">
                    <input type="number" name="qty" lay-verify="required" autocomplete="off" class="layui-input" value="${result.qty!10}" min="1">
                </div>
            </div>
            <div class="layui-form-item">
                <label class="layui-form-label">计划开工日期</label>
                <div class="layui-input-inline">
                    <input type="text" name="planStartDate" id="js-plan-start" autocomplete="off" class="layui-input" value="${result.planStartDate!}">
                </div>
            </div>
            <div class="layui-form-item">
                <label class="layui-form-label <#if orderType=='需求订单'>sp-required</#if>">计划交付日期</label>
                <div class="layui-input-inline">
                    <input type="text" name="planDeliveryDate" id="js-plan-delivery" autocomplete="off" class="layui-input" value="${result.planDeliveryDate!}" placeholder="需求订单按此逆向排产">
                </div>
            </div>
            <div class="layui-form-item">
                <label class="layui-form-label">备注信息</label>
                <div class="layui-input-block">
                    <textarea name="remark" class="layui-textarea" placeholder="备注信息...">${result.remark!}</textarea>
                </div>
            </div>
            <div class="layui-form-item layui-hide">
                <input id="js-id" name="id" value="${result.id!}"/>
                <button id="js-submit" class="layui-btn" lay-submit lay-filter="js-submit-filter">确定</button>
            </div>
            <div class="layui-form-item" style="text-align:center">
                <button class="layui-btn" lay-submit lay-filter="js-submit-filter">提交保存</button>
                <button type="reset" class="layui-btn layui-btn-primary">重置</button>
            </div>
        </form>
    </div>
</div>
<script>
    layui.use(['form','layer','spLayer','laydate'],function(){
        var form=layui.form,layer=layui.layer,spLayer=layui.spLayer,laydate=layui.laydate;
        laydate.render({elem:'#js-plan-start',type:'date'});
        laydate.render({elem:'#js-plan-delivery',type:'date'});
        form.on('submit(js-submit-filter)',function(data){
            spUtil.submitForm({url:'${request.contextPath}/order/release/add-or-update',data:data.field});
            return false;
        });
        $('#js-search-materiel-btn').click(function(){
            spLayer.open({
                type:2,area:['800px','550px'],title:'搜索物料',reload:false,
                content:'${request.contextPath}/admin/common/ui/searchPanelMaterile',
                spCallback:function(result){
                    if(result.code===0&&result.data.length>0){
                        var row=result.data[0];
                        $('#js-materiel-code').val(row.materiel);
                        $('#js-materiel-name').val(row.materielDesc);
                        layer.msg('已选择物料：'+row.materiel,{icon:1,time:1500});
                    }
                }
            });
        });
    });
</script>
</body>
</html>
