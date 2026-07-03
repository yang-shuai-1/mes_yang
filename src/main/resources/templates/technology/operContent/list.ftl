<!DOCTYPE html>
<html>
<head><meta charset="UTF-8"><title>工艺内容编制</title><meta name="renderer" content="webkit"><meta http-equiv="X-UA-Compatible" content="IE=edge,chrome=1"><meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1"><#include "${request.contextPath}/common/common.ftl">
<style>
.level-0{font-weight:bold;color:#1E9FFF}
.level-1{color:#5FB878}
.level-2{color:#FFB800}
.level-3{color:#FF5722}
</style>
</head>
<body>
<div class="splayui-container"><div class="splayui-main">
    <form id="js-search-form" class="layui-form" lay-filter="js-q-form-filter">
        <div class="layui-form-item">
            <div class="layui-inline">
                <label class="layui-form-label">物料编码</label><div class="layui-input-inline"><input type="text" name="materielCodeLike" class="layui-input" placeholder="产品物料编码"></div>
            </div>
            <div class="layui-inline">
                <a class="layui-btn" lay-submit lay-filter="js-search-filter"><i class="layui-icon layui-icon-search"></i></a>
                <button type="reset" class="layui-btn layui-btn-primary" id="js-reset-btn"><i class="layui-icon layui-icon-refresh"></i>重置</button>
            </div>
        </div>
    </form>

    <!-- BOM产品列表 -->
    <table class="layui-hide" id="js-product-table" lay-filter="js-product-table-filter"></table>

    <!-- 展开BOM节点 -->
    <div id="js-bom-detail" style="display:none;margin-top:15px">
        <fieldset class="layui-elem-field">
            <legend>BOM层级节点 - 工艺内容编制</legend>
            <div class="layui-field-box">
                <blockquote class="layui-elem-quote" style="border-left:5px solid #1E9FFF">
                    <strong id="js-detail-product-name"></strong>
                </blockquote>
                <div id="js-node-list-container"></div>
            </div>
        </fieldset>
    </div>
</div></div>

<script type="text/html" id="js-product-toolbar-right">
    <a class="layui-btn layui-btn-xs layui-btn-normal" lay-event="expandNodes"><i class="layui-icon layui-icon-list"></i>展开BOM节点</a>
</script>

<script>
layui.use(['form','table','spLayer','spTable','layer'],function(){
    var form=layui.form,table=layui.table,spLayer=layui.spLayer,spTable=layui.spTable,layer=layui.layer,$=layui.$;

    var productTableIns=spTable.render({
        elem:'#js-product-table',
        url:'${request.contextPath}/technology/oper-content/bom-page',
        cols:[[
            {field:'materielCode',title:'产品物料编码',width:160},
            {field:'materielDesc',title:'产品物料名称',width:220},
            {field:'versionNumber',title:'版本',width:70},
            {field:'state',title:'BOM状态',width:90,templet:function(d){return '<span style="color:#5FB878">可编辑</span>';}},
            {field:'totalNodes',title:'需编制节点',width:100},
            {field:'completedNodes',title:'已完成',width:80},
            {field:'progress',title:'编制进度',width:100,templet:function(d){return '<span style="color:'+(parseInt(d.progress)>80?'#5FB878':'#FF5722')+'">'+d.progress+'</span>';}},
            {fixed:'right',field:'operate',title:'操作',toolbar:'#js-product-toolbar-right',width:150}
        ]]
    });

    form.on('submit(js-search-filter)',function(data){productTableIns.reload({where:data.field,page:{curr:1}});return false;});
    $('#js-reset-btn').click(function(){$('#js-search-form')[0].reset();productTableIns.reload({where:{},page:{curr:1}});});

    // 展开BOM节点
    table.on('tool(js-product-table-filter)',function(obj){
        if(obj.event==='expandNodes'){
            var data=obj.data;
            $('#js-bom-detail').show();
            $('#js-detail-product-name').html('产品: '+data.materielDesc+' | 编码: '+data.materielCode+' | 编制进度: '+data.progress);

            $.get('${request.contextPath}/technology/oper-content/bom-nodes-with-status',{bomId:data.id},function(r){
                if(r.code===0){
                    var html='<table class="layui-table" lay-skin="line"><thead><tr><th>节点名称</th><th>节点编号</th><th>层级</th><th>类型</th><th>关联工序</th><th>编制状态</th><th>操作</th></tr></thead><tbody>';
                    if(!r.data||r.data.length===0)html+='<tr><td colspan="7" style="text-align:center">暂无BOM节点数据</td></tr>';
                    else{
                        $.each(r.data,function(i,node){
                            var cls='level-'+node.nodeLevel;
                            var prefix=node.nodeLevel===0?'▉ ':node.nodeLevel===1?'  ▷ ':node.nodeLevel===2?'    ● ':'      ▪ ';
                            var statusHtml,actionHtml='';
                            if(node.nodeType==='产品'){statusHtml='<span style="color:#999">— 成品</span>';}
                            else if(node.nodeType==='物料'){statusHtml='<span style="color:#999">— 物料</span>';}
                            else if(node.isCompleted){statusHtml='<span style="color:#5FB878;font-weight:bold"><i class="layui-icon">&#xe605;</i> 已完成编制</span>';}
                            else if(node.hasContent){statusHtml='<span style="color:#FFB800">编辑中（未完成）</span>';}
                            else{statusHtml='<span style="color:#FF5722"><i class="layui-icon">&#x1007;</i> 未编制</span>';}
                            if(node.nodeType==='零部件'||node.nodeType==='半成品'){
                                actionHtml='<a class="layui-btn layui-btn-xs layui-btn-normal" onclick="startEdit(\''+node.id+'\')"><i class="layui-icon layui-icon-edit"></i>'+(node.hasContent?'继续编制':'开始编制')+'</a>';
                            }
                            // 查工序
                            var operHtml='<span style="color:#999">—</span>';
                            html+='<tr id="node-row-'+node.id+'"><td><span class="'+cls+'">'+prefix+node.nodeName+'</span></td><td>'+node.nodeCode+'</td><td>第'+node.nodeLevel+'层</td><td>'+node.nodeType+'</td><td class="oper-cell">'+operHtml+'</td><td>'+statusHtml+'</td><td>'+actionHtml+'</td></tr>';
                            // 异步加载工序名
                            if(node.nodeType==='零部件'||node.nodeType==='半成品'){
                                setTimeout(function(nid){$.get('${request.contextPath}/technology/bom-node/get-flow-for-node',{bomNodeId:nid},function(rr){if(rr.code===0&&rr.data){$('#node-row-'+nid+' .oper-cell').html('<span style="color:#1E9FFF">'+rr.data.operDesc+'</span>');}});},i*100,node.id);
                            }
                        });
                    }
                    html+='</tbody></table>';
                    $('#js-node-list-container').html(html);
                }
            });
            $('html,body').animate({scrollTop:$('#js-bom-detail').offset().top-20},300);
        }
    });

    window.startEdit=function(bomNodeId){
        spLayer.open({title:'工艺内容编制',area:['95%','90%'],spWhere:{bomNodeId:bomNodeId},content:'${request.contextPath}/technology/oper-content/edit-ui'});
    };
});
</script>
</body>
</html>
