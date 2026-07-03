<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8"><title>产品BOM管理 - 层级结构搭建</title>
<meta name="renderer" content="webkit"><meta http-equiv="X-UA-Compatible" content="IE=edge,chrome=1">
<meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1">
<#include "${request.contextPath}/common/common.ftl">
<style>
.bom-legend{padding:8px 15px;background:#f6f6f6;border-radius:4px;margin-bottom:10px;font-size:13px}
.bom-legend span{margin-right:18px}
.level-0{font-weight:bold;color:#1E9FFF}
.level-1{color:#5FB878}
.level-2{color:#FFB800}
.level-3{color:#FF5722}
.locked-badge{background:#FF5722;color:#fff;padding:3px 8px;border-radius:3px;font-size:12px;margin-left:10px}
.empty-tip{text-align:center;padding:40px;color:#999;font-size:14px}
</style>
</head>
<body>
<div class="splayui-container"><div class="splayui-main">
    <input type="hidden" id="bomId" value="${bomId!}">

    <blockquote class="layui-elem-quote">
        <strong><i class="layui-icon layui-icon-template-1"></i> 产品BOM层级结构</strong> &nbsp;|&nbsp;
        产品物料: <span style="color:#1E9FFF;font-size:15px;font-weight:bold">${(bom.materielDesc)!'未知产品'}</span>
        &nbsp;|&nbsp; 物料编码: <span>${(bom.materielCode)!'-'}</span>
        &nbsp;|&nbsp; 版本: <span>${(bom.versionNumber)!'V1.0'}</span>
        <span style="float:right;color:#5FB878;font-weight:bold"><i class="layui-icon">&#xe605;</i> 可编辑</span>
    </blockquote>

    <div class="bom-legend">
        <strong>层级图例：</strong>
        <span class="level-0"><strong>▉ 第0层</strong> = 产品(成品)</span>
        <span class="level-1"><strong>▷ 第1层</strong> = 半成品</span>
        <span class="level-2"><strong>● 第2层</strong> = 零部件(组件)</span>
        <span class="level-3"><strong>▪ 第3层</strong> = 物料/零件</span>
    </div>

    <!-- BOM节点层级表格 -->
    <table class="layui-hide" id="js-bom-node-table" lay-filter="js-bom-node-table-filter"></table>

    <!-- 空数据提示 -->
    <div id="js-empty-tip" class="empty-tip" style="display:none">
        <p><i class="layui-icon" style="font-size:40px">&#xe61f;</i></p>
        <p>该BOM还没有层级节点数据</p>
        <p>请点击下方按钮添加产品节点，开始搭建BOM层级结构</p>
        <button class="layui-btn layui-btn-normal" id="js-add-first-node"><i class="layui-icon">&#xe61f;</i> 添加产品节点(第0层)</button>
    </div>
</div></div>

<!-- 工具栏 -->
<script type="text/html" id="js-bom-node-table-toolbar-top">
    <div class="layui-btn-container">
        <button class="layui-btn layui-btn-sm" lay-event="addRoot"><i class="layui-icon">&#xe61f;</i>添加产品节点(第0层)</button>
    </div>
</script>

<!-- 行操作 -->
<script type="text/html" id="js-bom-node-table-toolbar-right">
    {{# if(d.nodeLevel < 3){ }}
    <a class="layui-btn layui-btn-xs layui-btn-normal" lay-event="addChild"><i class="layui-icon">&#xe654;</i>添加下级</a>
    {{# } }}
    <a class="layui-btn layui-btn-xs" lay-event="edit"><i class="layui-icon layui-icon-edit"></i>编辑</a>
    <a class="layui-btn layui-btn-danger layui-btn-xs" lay-event="delete"><i class="layui-icon layui-icon-delete"></i>删除</a>
</script>

<script>
layui.use(['form','table','spLayer','spTable','layer'],function(){
    var form=layui.form,table=layui.table,spLayer=layui.spLayer,spTable=layui.spTable,layer=layui.layer,$=layui.$;
    var bomId=$('#bomId').val();
    if(!bomId){
        $('#js-lock-status').html('<span style="color:red">错误: 未找到BOM ID</span>');
        return;
    }

    // 加载并渲染BOM节点数据
    function loadBomNodes(){
        $.post('${request.contextPath}/technology/bom-node/list-by-bom',{bomId:bomId},function(r){
            if(r.code===0){
                var nodes = r.data || [];
                if(nodes.length === 0){
                    // 无数据：显示空提示
                    $('#js-bom-node-table').hide();
                    $('#js-empty-tip').show();
                }else{
                    $('#js-empty-tip').hide();
                    $('#js-bom-node-table').show();
                    renderTable(nodes);
                }
            }
        });
    }

    function renderTable(nodes){
        $.each(nodes, function(i, n){
            var prefix = n.nodeLevel===0?'▉ ':n.nodeLevel===1?'  ▷ ':n.nodeLevel===2?'    ● ':'      ▪ ';
            n.displayName = prefix + n.nodeName;
        });

        // 已存在表格则reload data，否则新建
        if(window._bomNodeTableIns){
            window._bomNodeTableIns.reload({data:nodes});
        }else{
            window._bomNodeTableIns=spTable.render({
                elem:'#js-bom-node-table',
                data: nodes,
                page:false,
                cols:[[
                    {field:'displayName',title:'节点名称',width:250,templet:function(d){
                        return '<span class="level-'+d.nodeLevel+'">'+d.displayName+'</span>';
                    }},
                    {field:'nodeCode',title:'节点编号',width:160},
                    {field:'nodeLevel',title:'层级',width:60,align:'center'},
                    {field:'nodeType',title:'节点类型',width:90,align:'center'},
                    {field:'quantity',title:'数量',width:60,align:'center'},
                    {field:'sortNum',title:'排序号',width:70,align:'center'},
                    {field:'remark',title:'备注',width:180},
                    {fixed:'right',field:'operate',title:'操作',toolbar:'#js-bom-node-table-toolbar-right',width:210}
                ]],
                done:function(){}
            });
        }
    }

    // 初始加载
    loadBomNodes();

    // 工具栏事件
    table.on('toolbar(js-bom-node-table-filter)',function(obj){
        if(obj.event==='addRoot'){
                        showNodeForm(null, 0, null);
        }
    });

    // 空数据页面的"添加产品节点"按钮
    $('#js-add-first-node').click(function(){
                showNodeForm(null, 0, null);
    });

    // 行操作
    table.on('tool(js-bom-node-table-filter)',function(obj){
        var data=obj.data;
                if(obj.event==='addChild'){
            showNodeForm(data.id, data.nodeLevel+1, null);
        }
        if(obj.event==='edit'){
            showNodeForm(data.parentId, data.nodeLevel, data);
        }
        if(obj.event==='delete'){
            layer.confirm('确认删除节点【'+data.nodeName+'】及其所有子节点？',{icon:3,title:'警告'},function(index){
                layer.close(index);
                $.post('${request.contextPath}/technology/bom-node/delete',{id:data.id},function(r){
                    if(r.code===0){layer.msg('删除成功',{icon:1});setTimeout(function(){location.reload();},500);}
                    else{layer.msg(r.msg||'删除失败',{icon:2});}
                }).fail(function(){layer.msg('删除请求失败',{icon:2});});
            });
        }
    });

    // 节点表单弹窗
    function showNodeForm(parentId, level, editData){
        var defaultTypes = {0:'产品', 1:'半成品', 2:'零部件', 3:'物料'};
        var defaultType = (editData && editData.nodeType) ? editData.nodeType : (defaultTypes[level] || '物料');
        var title = editData?'编辑节点':'新增节点 - 第'+level+'层 ('+defaultType+')';

        var html='<div style="padding:12px 15px"><form class="layui-form">'+
            '<input type="hidden" id="fn-id" value="'+(editData?editData.id:'')+'">'+
            '<input type="hidden" id="fn-parentId" value="'+(parentId||'')+'">'+
            '<input type="hidden" id="fn-nodeLevel" value="'+level+'">'+

            '<div class="layui-row layui-col-space10">'+
            '<div class="layui-col-xs8"><div class="layui-form-item"><label class="layui-form-label">名称</label><div class="layui-input-block"><input id="fn-nodeName" class="layui-input" value="'+(editData?editData.nodeName:'')+'" placeholder="如:CPU / 主板单元"></div></div></div>'+
            '<div class="layui-col-xs4"><div class="layui-form-item"><label class="layui-form-label">类型</label><div class="layui-input-block"><select id="fn-nodeType">'+
                '<option value="产品" '+(defaultType==='产品'?'selected':'')+'>产品</option>'+
                '<option value="半成品" '+(defaultType==='半成品'?'selected':'')+'>半成品</option>'+
                '<option value="零部件" '+(defaultType==='零部件'?'selected':'')+'>零部件</option>'+
                '<option value="物料" '+(defaultType==='物料'?'selected':'')+'>物料</option>'+
            '</select></div></div></div></div>'+

            '<div class="layui-form-item"><label class="layui-form-label">编号</label><div class="layui-input-block"><div class="layui-input-inline" style="width:280px"><input id="fn-nodeCode" class="layui-input" value="'+(editData?editData.nodeCode:'')+'" placeholder="物料编码或零部件编号"></div><button type="button" class="layui-btn layui-btn-sm layui-btn-normal" id="js-search-ref-btn"><i class="layui-icon">&#xe615;</i>关联</button></div></div>'+

            '<div class="layui-row layui-col-space10">'+
            '<div class="layui-col-xs4"><div class="layui-form-item"><label class="layui-form-label">数量</label><div class="layui-input-block"><input id="fn-quantity" class="layui-input" type="number" min="1" value="'+(editData&&editData.quantity?editData.quantity:1)+'"></div></div></div>'+
            '<div class="layui-col-xs4"><div class="layui-form-item"><label class="layui-form-label">排序</label><div class="layui-input-block"><input id="fn-sortNum" class="layui-input" type="number" value="'+(editData?editData.sortNum:30)+'"></div></div></div>'+
            '<div class="layui-col-xs4"><div class="layui-form-item"><label class="layui-form-label">层级</label><div class="layui-input-block"><input class="layui-input" value="第'+level+'层 - '+defaultType+'" readonly style="background:#f5f5f5;color:#1E9FFF;font-weight:bold"></div></div></div>'+
            '</div>'+

            '<div class="layui-form-item"><label class="layui-form-label">备注</label><div class="layui-input-block"><input id="fn-remark" class="layui-input" value="'+(editData&&editData.remark?editData.remark:'')+'" placeholder="可选备注"></div></div>'+
            '</form></div>';

        var idx=layer.open({type:1,title:title,area:['620px','310px'],content:html,btn:['保存','取消'],
            success:function(layero){form.render('select',layero);},
            yes:function(index, layero){
                var d={
                    id:$('#fn-id').val(), bomId:bomId, parentId:$('#fn-parentId').val(),
                    nodeLevel:$('#fn-nodeLevel').val(), nodeName:$('#fn-nodeName').val(),
                    nodeCode:$('#fn-nodeCode').val(), nodeType:$('#fn-nodeType').val(),
                    quantity:$('#fn-quantity').val(), sortNum:$('#fn-sortNum').val(), remark:$('#fn-remark').val()
                };
                if(!d.nodeName||!d.nodeCode){layer.msg('请填写节点名称和编号',{icon:2});return false;}
                var url=editData?'${request.contextPath}/technology/bom-node/update':'${request.contextPath}/technology/bom-node/add';
                $.post(url,d,function(r){
                    if(r.code===0){layer.close(idx);layer.msg(editData?'修改成功':'添加成功',{icon:1});setTimeout(function(){location.reload();},400);}
                    else{layer.msg(r.msg||'操作失败',{icon:2});}
                }).fail(function(){layer.msg('请求失败，请检查网络',{icon:2});});
                return false; // 阻止默认关闭，由AJAX成功后手动关闭
            }
        });

        setTimeout(function(){
            $('#js-search-ref-btn').click(function(e){e.preventDefault();showMaterielSearchDialog(idx);});
        },200);
    }

    // 物料/零部件统一搜索弹窗
    function showMaterielSearchDialog(parentIdx){
        var msIdx;
        var html='<div style="padding:8px">'+
            '<div class="layui-form"><div class="layui-form-item" style="margin-bottom:5px">'+
            '<div class="layui-input-inline" style="width:220px"><input id="ms-keyword" class="layui-input" placeholder="输入编码或名称搜索"></div>'+
            '<button class="layui-btn layui-btn-sm layui-btn-normal" id="ms-search-btn"><i class="layui-icon layui-icon-search"></i>搜索</button>'+
            '<button class="layui-btn layui-btn-sm layui-btn-primary" id="ms-all-btn">显示全部</button>'+
            '</div></div>'+
            '<table id="ms-table" lay-filter="ms-table-filter"></table>'+
            '<div style="text-align:center;padding:8px;color:#999;font-size:12px"><i class="layui-icon" style="color:#1E9FFF">&#xe606;</i> 物料与零部件统一展示 | 点击右侧「选择」关联 | 点击下方「关闭」退出</div></div>';

        msIdx=layer.open({type:1,title:'从数据库关联（物料+零部件）',area:['720px','480px'],content:html,btn:['关闭',''],
            btnAlign:'c',
            success:function(layero){
                // 初始加载全部（物料+零部件）
                var msTable=table.render({elem:'#ms-table',url:'${request.contextPath}/technology/bom-node/search-all',where:{keyword:''},
                    page:true,limit:10,height:280,
                    cols:[[{field:'code',title:'编码',width:130},{field:'name',title:'名称',width:200},{field:'type',title:'类型',width:75,templet:function(d){return d.type==='零部件'?'<span style="color:#FFB800">零部件</span>':'<span style="color:#1E9FFF">物料</span>';}},{field:'spec',title:'规格',width:130},{fixed:'right',title:'操作',width:85,templet:function(d){return '<a class="layui-btn layui-btn-xs layui-btn-normal" lay-event="pick" style="height:24px;line-height:24px">选 择</a>';}}]]
                });

                // 选择事件
                table.on('tool(ms-table-filter)',function(obj){
                    if(obj.event==='pick'){
                        $('#fn-nodeCode').val(obj.data.code);
                        $('#fn-nodeName').val(obj.data.name);
                        if(obj.data.type==='零部件'){$('#fn-nodeType').val('零部件');form.render('select');}
                        layer.close(msIdx);
                        layer.msg('已关联: '+obj.data.name,{icon:1});
                    }
                });

                function doSearch(kw){
                    msTable.reload({where:{keyword:kw||''},page:{curr:1}});
                }

                $('#ms-search-btn').click(function(){doSearch($('#ms-keyword').val());});
                $('#ms-all-btn').click(function(){$('#ms-keyword').val('');doSearch('');});
                $('#ms-keyword').on('keydown',function(e){if(e.keyCode===13){doSearch($(this).val());return false;}});
            },
            yes:function(index){layer.close(index);}
        });
    }

});
</script>
</body>
</html>
