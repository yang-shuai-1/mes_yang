<!DOCTYPE html>
<html>
<head><meta charset="UTF-8"><title>库房库位定义</title><meta name="renderer" content="webkit"><meta http-equiv="X-UA-Compatible" content="IE=edge,chrome=1"><meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1"><#include "${request.contextPath}/common/common.ftl">
<style>.section-title{font-size:14px;font-weight:bold;padding:6px 10px;background:#f2f2f2;border-left:3px solid #1e9fff;margin:15px 0 8px 0;}.section-title i{margin-right:5px;color:#1e9fff;}</style>
</head>
<body>
<div class="splayui-container"><div class="splayui-main">
    <input type="hidden" id="js-selected-wh-id" value="">

    <div class="section-title"><i class="layui-icon layui-icon-home"></i>库房管理</div>
    <table class="layui-hide" id="js-wh-table" lay-filter="js-wh-table-filter"></table>

    <div class="section-title"><i class="layui-icon layui-icon-list"></i>库位管理 <span id="js-loc-title" style="color:#999;font-weight:normal;"></span></div>
    <table class="layui-hide" id="js-loc-table" lay-filter="js-loc-table-filter"></table>
</div></div>

<script type="text/html" id="js-wh-toolbar-top"><div class="layui-btn-container"><button class="layui-btn layui-btn-sm" lay-event="add"><i class="layui-icon">&#xe61f;</i>新增库房</button><button class="layui-btn layui-btn-sm layui-btn-warm" lay-event="warehouse3D"><i class="layui-icon">&#xe705;</i>3D仓库</button></div></script>
<script type="text/html" id="js-wh-toolbar-right">
    <a class="layui-btn layui-btn-xs" lay-event="edit"><i class="layui-icon layui-icon-edit"></i>编辑</a>
    <a class="layui-btn layui-btn-danger layui-btn-xs" lay-event="delete"><i class="layui-icon layui-icon-delete"></i>删除</a>
</script>
<script type="text/html" id="js-loc-toolbar-right">
    <a class="layui-btn layui-btn-xs" lay-event="editLoc"><i class="layui-icon layui-icon-edit"></i>编辑</a>
    <a class="layui-btn layui-btn-danger layui-btn-xs" lay-event="deleteLoc"><i class="layui-icon layui-icon-delete"></i>删除</a>
</script>

<script>
    layui.use(['form','table','layer','spTable'],function(){var form=layui.form,table=layui.table,layer=layui.layer,spTable=layui.spTable,$=layui.$;

    var whTable=spTable.render({elem:'#js-wh-table',url:'${request.contextPath}/basedata/warehouse/page',toolbar:'#js-wh-toolbar-top',cols:[[{type:'radio'},{field:'warehouseCode',title:'库房编码',width:120},{field:'warehouseName',title:'库房名称',width:140},{field:'warehouseType',title:'库房类型',width:100},{field:'groupCount',title:'组',width:50},{field:'rowCount',title:'排',width:50},{field:'layerCount',title:'层',width:50},{field:'colCount',title:'列',width:50},{fixed:'right',field:'operate',title:'操作',toolbar:'#js-wh-toolbar-right',unresize:true,width:150}]]});

    var locTable=spTable.render({elem:'#js-loc-table',url:'',data:[],cols:[[{field:'locationCode',title:'库位编码',width:180},{field:'status',title:'状态',width:100},{field:'remark',title:'备注',width:140},{fixed:'right',field:'operate',title:'操作',toolbar:'#js-loc-toolbar-right',width:100}]]});

    // 选库房→加载库位
    table.on('row(js-wh-table-filter)',function(obj){var d=obj.data;var cur=table.checkStatus('js-wh-table').data;if(cur.length>0&&cur[0].id===d.id){obj.tr.find('.layui-table-radio i').trigger('click');$('#js-selected-wh-id').val('');$('#js-loc-title').text('');locTable.reload({url:'',data:[]});return;}$('#js-selected-wh-id').val(d.id);$('#js-loc-title').text('— '+d.warehouseName);locTable.reload({url:'${request.contextPath}/basedata/warehouse/location/page',where:{warehouseId:d.id}});});

    // 库房CRUD
    table.on('toolbar(js-wh-table-filter)',function(obj){
        if(obj.event==='add'){layer.open({type:2,title:'新增库房',area:['700px','420px'],content:'${request.contextPath}/basedata/warehouse/add-or-update-ui',btn:['确定','取消'],yes:function(i,l){l.find('iframe')[0].contentWindow.$('#js-submit').click();},end:function(){whTable.reload();}});}
        if(obj.event==='warehouse3D'){
            var whId = $('#js-selected-wh-id').val();
            var url = '${request.contextPath}/digital/simulation/list-ui';
            if(whId){ url += '?warehouseId=' + whId; }
            window.open(url, '_blank');
        }
    });
    table.on('tool(js-wh-table-filter)',function(obj){var d=obj.data;
        if(obj.event==='edit'){layer.open({type:2,title:'编辑库房',area:['700px','420px'],content:'${request.contextPath}/basedata/warehouse/add-or-update-ui?id='+d.id,btn:['确定','取消'],yes:function(i,l){l.find('iframe')[0].contentWindow.$('#js-submit').click();},end:function(){whTable.reload();}});}
        if(obj.event==='delete'){layer.confirm('确认删除 '+d.warehouseName+'？',function(i){$.post('${request.contextPath}/basedata/warehouse/delete',{id:d.id},function(r){if(r.code===0){whTable.reload();}});layer.close(i);});}
    });
    // 库位编辑/删除
    table.on('tool(js-loc-table-filter)',function(obj){var d=obj.data;var whId=$('#js-selected-wh-id').val();
        if(obj.event==='editLoc'){
            var html='<form class="layui-form" style="padding:20px;"><div class="layui-form-item"><label class="layui-form-label">库位编码</label><div class="layui-input-block"><input class="layui-input" value="'+d.locationCode+'" readonly style="background:#f5f5f5;"></div></div><div class="layui-form-item"><label class="layui-form-label">状态</label><div class="layui-input-block"><select id="js-loc-status"><option value="正常"'+(d.status==='正常'?' selected':'')+'>正常</option><option value="占用"'+(d.status==='占用'?' selected':'')+'>占用</option><option value="锁定"'+(d.status==='锁定'?' selected':'')+'>锁定</option></select></div></div><div class="layui-form-item"><label class="layui-form-label">备注</label><div class="layui-input-block"><input id="js-loc-remark" class="layui-input" value="'+(d.remark||'')+'"></div></div></form>';
            layer.open({type:1,title:'编辑库位 - '+d.locationCode,area:['500px','320px'],content:html,btn:['保存','取消'],
                yes:function(i,l){
                    var status=l.find('#js-loc-status').val();
                    var remark=l.find('#js-loc-remark').val();
                    $.post('${request.contextPath}/basedata/warehouse/location/update',{id:d.id,status:status,remark:remark},function(r){if(r.code===0){locTable.reload({url:'${request.contextPath}/basedata/warehouse/location/page',where:{warehouseId:whId}});layer.msg('已更新',{icon:1});}});
                    layer.close(i);
                }
            });
            layui.form.render('select');
        }
        if(obj.event==='deleteLoc'){layer.confirm('确认删除库位 '+d.locationCode+'？',function(i){$.post('${request.contextPath}/basedata/warehouse/location/delete',{id:d.id},function(r){if(r.code===0){locTable.reload({url:'${request.contextPath}/basedata/warehouse/location/page',where:{warehouseId:whId}});layer.msg('已删除',{icon:1});}});layer.close(i);});}
    });
    });
</script>
</body>
</html>
