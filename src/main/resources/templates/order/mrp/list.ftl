<!DOCTYPE html>
<html>
<head><meta charset="UTF-8"><title>物料需求计划(明细)</title><meta name="renderer" content="webkit"><meta http-equiv="X-UA-Compatible" content="IE=edge,chrome=1"><meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1"><#include "${request.contextPath}/common/common.ftl"></head>
<body>
<div class="splayui-container"><div class="splayui-main">
    <form id="js-search-form" class="layui-form" lay-filter="js-q-form-filter">
        <div class="layui-form-item">
            <div class="layui-inline">
                <label class="layui-form-label">订单编号</label>
                <div class="layui-input-inline"><input type="text" name="orderCode" class="layui-input" placeholder="如MO20240815-001"></div>
            </div>
            <div class="layui-inline">
                <label class="layui-form-label">任务序列号</label>
                <div class="layui-input-inline"><input type="text" name="taskSn" class="layui-input"></div>
            </div>
            <div class="layui-inline"><a class="layui-btn" lay-submit lay-filter="js-search-filter"><i class="layui-icon layui-icon-search"></i></a></div>
        </div>
    </form>
    <table class="layui-hide" id="js-record-table" lay-filter="js-record-table-filter"></table>
</div></div>
<script type="text/html" id="js-record-table-toolbar-top">
    <button class="layui-btn layui-btn-sm" lay-event="generate"><i class="layui-icon">&#xe61f;</i>生成入库单</button>
</script>
<script>
    layui.use(['form','table','spLayer','spTable'],function(){var form=layui.form,table=layui.table,spLayer=layui.spLayer,spTable=layui.spTable;
    var tableIns=spTable.render({toolbar:'#js-record-table-toolbar-top',url:'${request.contextPath}/order/mrp/page',cols:[[
        {type:'checkbox'},{field:'orderCode',title:'订单编号',width:150},{field:'productSn',title:'产品序列号',width:160},{field:'taskSn',title:'任务序列号',width:170},
        {field:'productName',title:'产品名称',width:120},{field:'processUnitName',title:'加工单元',width:110},
        {field:'materielCode',title:'物料编码',width:100},{field:'materielName',title:'物料名称',width:100},{field:'demandQty',title:'需求数量',width:80},
        {field:'unit',title:'单位',width:60},{field:'netDemandQty',title:'净需求',width:80},{field:'demandDate',title:'需求日期',width:100},
        {field:'deliveryStatus',title:'配送状态',width:90,templet:function(d){return d.deliveryStatus==='已下发'?'<span class="layui-btn layui-btn-xs layui-btn-normal">'+d.deliveryStatus+'</span>':'<span class="layui-btn layui-btn-xs">'+d.deliveryStatus+'</span>';}},
        {field:'outQty',title:'出库数量',width:80},{field:'inboundStatus',title:'入库单状态',width:100,templet:function(d){return d.inboundStatus==='已生成'?'<span class="layui-btn layui-btn-xs layui-btn-warm">'+d.inboundStatus+'</span>':'<span class="layui-btn layui-btn-xs">'+d.inboundStatus+'</span>';}}
    ]]});
    form.on('submit(js-search-filter)',function(data){tableIns.reload({where:data.field,page:{curr:1}});return false;});
    table.on('toolbar(js-record-table-filter)',function(obj){
        if(obj.event==='generate'){
            var check=table.checkStatus('record-table'),data=check.data;
            if(data.length===0){layer.msg('请先勾选数据');return;}
            var orderCode=data[0].orderCode;
            layer.confirm('确认生成入库单？将根据订单 '+orderCode+' 的所有MRP明细生成入库单',function(i){
                $.post('${request.contextPath}/order/mrp/generate-inbound',{orderCode:orderCode},function(r){
                    if(r.code===0){tableIns.reload();layer.msg(r.msg||'入库单已生成');}else{layer.msg(r.msg||'操作失败');}
                });
                layer.close(i);
            });
        }
    });
    });
</script>
</body>
</html>
