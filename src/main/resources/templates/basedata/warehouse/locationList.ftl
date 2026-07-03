<!DOCTYPE html>
<html>
<head><meta charset="UTF-8"><title>库位列表</title><meta name="renderer" content="webkit"><meta http-equiv="X-UA-Compatible" content="IE=edge,chrome=1"><meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1"><#include "${request.contextPath}/common/common.ftl"></head>
<body>
<div class="splayui-container"><div class="splayui-main">
    <input type="hidden" id="warehouseId" value="${warehouseId!}">
    <table class="layui-hide" id="js-location-table" lay-filter="js-location-table-filter"></table>
</div></div>
<script>
    layui.use(['form','table','spLayer','spTable'],function(){var form=layui.form,table=layui.table,spTable=layui.spTable,$=layui.$;var warehouseId=$('#warehouseId').val();
    spTable.render({elem:'#js-location-table',url:'${request.contextPath}/basedata/warehouse/location/page',where:{warehouseId:warehouseId},cols:[[{type:'checkbox'},{field:'locationCode',title:'库位编码'},{field:'warehouseCode',title:'所属库房'},{field:'status',title:'状态'},{field:'remark',title:'备注'}]]});
    });
</script>
</body>
</html>
