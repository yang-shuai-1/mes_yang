<!DOCTYPE html>
<html>
<head><meta charset="UTF-8"><title>加工单元定义</title><meta name="renderer" content="webkit"><meta http-equiv="X-UA-Compatible" content="IE=edge,chrome=1"><meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1"><#include "${request.contextPath}/common/common.ftl">
<style>.section-title{font-size:14px;font-weight:bold;padding:6px 10px;background:#f2f2f2;border-left:3px solid #1e9fff;margin:15px 0 8px 0;}.section-title i{margin-right:5px;color:#1e9fff;}</style>
</head>
<body>
<div class="splayui-container"><div class="splayui-main">
    <input type="hidden" id="js-selected-unit-id" value="">

    <form id="js-search-form" class="layui-form" lay-filter="js-q-form-filter"><div class="layui-form-item"><div class="layui-inline"><label class="layui-form-label">单元代码</label><div class="layui-input-inline"><input type="text" name="unitCode" class="layui-input"></div></div><div class="layui-inline"><label class="layui-form-label">单元名称</label><div class="layui-input-inline"><input type="text" name="unitName" class="layui-input"></div></div><div class="layui-inline"><a class="layui-btn" lay-submit lay-filter="js-search-filter"><i class="layui-icon layui-icon-search"></i></a><button type="reset" class="layui-btn layui-btn-primary"><i class="layui-icon layui-icon-refresh"></i>重置</button></div></div></form>
    <div class="section-title"><i class="layui-icon layui-icon-component"></i>加工单元管理</div>
    <table class="layui-hide" id="js-unit-table" lay-filter="js-unit-table-filter"></table>

    <div class="section-title"><i class="layui-icon layui-icon-user"></i>加工单元班组管理 <span id="js-team-title" style="color:#999;font-weight:normal;"></span></div>
    <table class="layui-hide" id="js-team-table" lay-filter="js-team-table-filter"></table>
</div></div>

<script type="text/html" id="js-unit-toolbar-top"><div class="layui-btn-container"><button class="layui-btn layui-btn-sm" lay-event="add"><i class="layui-icon">&#xe61f;</i>新增加工单元</button></div></script>
<script type="text/html" id="js-unit-toolbar-right">
    <a class="layui-btn layui-btn-xs" lay-event="edit"><i class="layui-icon layui-icon-edit"></i>编辑</a>
    <a class="layui-btn layui-btn-danger layui-btn-xs" lay-event="delete"><i class="layui-icon layui-icon-delete"></i>删除</a>
</script>
<script type="text/html" id="js-team-toolbar-top"><div class="layui-btn-container"><button class="layui-btn layui-btn-sm" lay-event="addTeam"><i class="layui-icon">&#xe61f;</i>绑定班组</button></div></script>
<script type="text/html" id="js-team-toolbar-right">
    <a class="layui-btn layui-btn-danger layui-btn-xs" lay-event="unbind"><i class="layui-icon layui-icon-delete"></i>解绑</a>
</script>

<script>
    layui.use(['form','table','layer','spTable','spLayer'],function(){var form=layui.form,table=layui.table,layer=layui.layer,spTable=layui.spTable,spLayer=layui.spLayer,$=layui.$;

    var unitTable=spTable.render({elem:'#js-unit-table',id:'js-unit-table',url:'${request.contextPath}/basedata/process-unit/page',toolbar:'#js-unit-toolbar-top',cols:[[{type:'radio'},{field:'unitCode',title:'加工单元代码',width:130},{field:'unitName',title:'加工单元名称',width:150},{field:'unitType',title:'单元类型',width:120},{field:'standardCapacity',title:'标准产能(h)',width:100},{field:'hasLineWarehouse',title:'线边库',width:80},{fixed:'right',field:'operate',title:'操作',toolbar:'#js-unit-toolbar-right',unresize:true,width:150}]]});

    // team table: empty initially, uses POST with parseData for reloads
    var teamTable=table.render({elem:'#js-team-table',id:'js-team-table',method:'POST',url:'',data:[],page:false,toolbar:'#js-team-toolbar-top',parseData:function(res){return{"code":res.code,"msg":res.msg,"count":res.data?res.data.total:0,"data":res.data?res.data.records:[]};},cols:[[{field:'teamCode',title:'班组代码',width:150},{field:'teamName',title:'班组名称',width:150},{field:'remark',title:'备注',width:150},{fixed:'right',field:'operate',title:'操作',toolbar:'#js-team-toolbar-right',unresize:true,width:80}]]});

    // 搜索
    form.on('submit(js-search-filter)',function(data){unitTable.reload({where:data.field,page:{curr:1}});$(':focus').blur();return false;});
    // 选加工单元→加载班组
    table.on('row(js-unit-table-filter)',function(obj){var d=obj.data;var cur=table.checkStatus('js-unit-table').data;if(cur.length>0&&cur[0].id===d.id){obj.tr.find('.layui-table-radio i').trigger('click');$('#js-selected-unit-id').val('');$('#js-team-title').text('');teamTable.reload({url:'',data:[]});return;}$('#js-selected-unit-id').val(d.id);$('#js-team-title').text('— '+d.unitName);teamTable.reload({url:'${request.contextPath}/basedata/process-unit/unit-team/page',where:{unitId:d.id}});});

    // 加工单元 CRUD
    table.on('toolbar(js-unit-table-filter)',function(obj){
        if(obj.event==='add'){
            spLayer.open({type:2,title:'新增加工单元',area:['700px','450px'],content:'${request.contextPath}/basedata/process-unit/add-or-update-ui',
                yes:function(i,l){l.find('iframe')[0].contentWindow.doSave();},
                end:function(){unitTable.reload();}
            });
        }
    });
    table.on('tool(js-unit-table-filter)',function(obj){var d=obj.data;
        if(obj.event==='edit'){
            spLayer.open({type:2,title:'编辑加工单元',area:['700px','450px'],spWhere:{id:d.id},content:'${request.contextPath}/basedata/process-unit/add-or-update-ui',
                yes:function(i,l){l.find('iframe')[0].contentWindow.doSave();},
                end:function(){unitTable.reload();}
            });
        }
        if(obj.event==='delete'){layer.confirm('确认删除 '+d.unitName+'？',function(i){$.post('${request.contextPath}/basedata/process-unit/delete',{id:d.id},function(r){if(r.code===0){unitTable.reload();}});layer.close(i);});}
    });

    // 班组绑定 - 弹出班组选择表
    table.on('toolbar(js-team-table-filter)',function(obj){
        var uid=$('#js-selected-unit-id').val();
        if(!uid){layer.msg('请先点击上方加工单元行',{icon:2});return;}
        // 打开班组选择弹窗
        $.get('${request.contextPath}/basedata/team/list-all',function(res){
            if(res.code!==0||!res.data){layer.msg('获取班组列表失败',{icon:2});return;}
            var rows='';
            for(var i=0;i<res.data.length;i++){
                rows+='<tr><td><input type="radio" name="teamRadio" value="'+res.data[i].id+'" data-code="'+res.data[i].teamCode+'" data-name="'+res.data[i].teamName+'"></td><td>'+res.data[i].teamCode+'</td><td>'+res.data[i].teamName+'</td></tr>';
            }
            var html='<table class="layui-table"><thead><tr><th style="width:40px;">选</th><th>班组代码</th><th>班组名称</th></tr></thead><tbody>'+rows+'</tbody></table>';
            layer.open({type:1,title:'选择班组',area:['500px','420px'],content:html,btn:['确定绑定','取消'],
                yes:function(i,l){
                    var sel=l.find('input[name=teamRadio]:checked');
                    if(sel.length===0){layer.msg('请选择一个班组');return;}
                    $.post('${request.contextPath}/basedata/process-unit/unit-team/add',{unitId:uid,teamCode:sel.attr('data-code'),teamName:sel.attr('data-name')},function(r){
                        if(r.code===0){teamTable.reload({url:'${request.contextPath}/basedata/process-unit/unit-team/page',where:{unitId:uid}});layer.msg('绑定成功',{icon:1});}
                    });
                    layer.close(i);
                }
            });
        });
    });
    // 班组解绑
    table.on('tool(js-team-table-filter)',function(obj){if(obj.event==='unbind'){layer.confirm('确认解绑？',function(i){$.post('${request.contextPath}/basedata/process-unit/unit-team/delete',{id:obj.data.id},function(r){if(r.code===0){var uid=$('#js-selected-unit-id').val();teamTable.reload({url:'${request.contextPath}/basedata/process-unit/unit-team/page',where:{unitId:uid}});layer.msg('已解绑',{icon:1});}});layer.close(i);});}});
    });
</script>
</body>
</html>
