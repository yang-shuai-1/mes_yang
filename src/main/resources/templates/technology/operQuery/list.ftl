<!DOCTYPE html>
<html>
<head><meta charset="UTF-8"><title>产品工艺查询 - BOM编制进度查看</title><meta name="renderer" content="webkit"><meta http-equiv="X-UA-Compatible" content="IE=edge,chrome=1"><meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1"><#include "${request.contextPath}/common/common.ftl">
<style>
.node-complete{color:#5FB878;font-weight:bold}
.node-pending{color:#FF5722}
.node-na{color:#999}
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
                <a class="layui-btn" lay-submit lay-filter="js-search-filter"><i class="layui-icon layui-icon-search"></i> 搜索</a>
                <button type="reset" class="layui-btn layui-btn-primary" id="js-reset-btn"><i class="layui-icon layui-icon-refresh"></i> 重置</button>
            </div>
        </div>
    </form>

    <!-- BOM产品编制进度列表 -->
    <table class="layui-hide" id="js-product-table" lay-filter="js-product-table-filter"></table>

    <!-- 展开的BOM节点编制状态 -->
    <div id="js-bom-detail" style="display:none;margin-top:15px">
        <fieldset class="layui-elem-field">
            <legend id="js-detail-title">产品BOM编制详情</legend>
            <div class="layui-field-box">
                <blockquote class="layui-elem-quote">
                    <strong id="js-detail-product-info"></strong>
                    <span id="js-detail-progress" style="float:right;font-weight:bold"></span>
                </blockquote>
                <div id="js-node-status-list"></div>
            </div>
        </fieldset>
    </div>
</div></div>

<script type="text/html" id="js-product-toolbar-right">
    <a class="layui-btn layui-btn-xs layui-btn-normal" lay-event="checkProgress"><i class="layui-icon layui-icon-about"></i>查看编制进度</a>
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
            {field:'totalNodes',title:'需编制节点数',width:110},
            {field:'completedNodes',title:'已完成编制',width:100},
            {field:'progress',title:'编制完成率',width:110,templet:function(d){return '<span style="color:'+(parseInt(d.progress)>90?'#5FB878':'#FF5722')+';font-weight:bold">'+d.progress+'</span>';}},
            {fixed:'right',field:'operate',title:'操作',toolbar:'#js-product-toolbar-right',width:150}
        ]]
    });

    form.on('submit(js-search-filter)',function(data){productTableIns.reload({where:data.field,page:{curr:1}});return false;});
    $('#js-reset-btn').click(function(){$('#js-search-form')[0].reset();productTableIns.reload({where:{},page:{curr:1}});});

    table.on('tool(js-product-table-filter)',function(obj){
        if(obj.event==='checkProgress'){
            var data=obj.data;
            $('#js-bom-detail').show();
            $('#js-detail-product-info').html('产品: <span style="color:red">'+data.materielDesc+'</span> | 编码: '+data.materielCode+' | 版本: '+data.versionNumber);
            $('#js-detail-progress').html('完成率: '+data.completedNodes+'/'+data.totalNodes+' ('+data.progress+')');
            $('#js-detail-title').text('产品BOM编制详情 - '+data.materielDesc);

            $.get('${request.contextPath}/technology/oper-content/bom-nodes-with-status',{bomId:data.id},function(r){
                if(r.code===0){
                    var html='<table class="layui-table" lay-skin="line"><thead><tr><th>节点名称</th><th>节点编号</th><th>层级</th><th>类型</th><th>编制状态</th><th>操作</th></tr></thead><tbody>';
                    if(!r.data||r.data.length===0){
                        html+='<tr><td colspan="6" style="text-align:center">暂无BOM节点数据</td></tr>';
                    }else{
                        $.each(r.data,function(i,node){
                            var levelCls='level-'+node.nodeLevel;
                            var prefix=node.nodeLevel===0?'▉ ':node.nodeLevel===1?'  ▷ ':node.nodeLevel===2?'    ● ':'      ▪ ';

                            var statusHtml;
                            if(node.nodeType==='产品')statusHtml='<span class="node-na">—（成品无需编制）</span>';
                            else if(node.nodeType==='物料')statusHtml='<span class="node-na">—（物料无需编制）</span>';
                            else if(node.isCompleted)statusHtml='<span class="node-complete"><i class="layui-icon">&#xe605;</i> 已完成编制 ✓</span>';
                            else if(node.hasContent)statusHtml='<span class="node-pending">编辑中（未完成）</span>';
                            else statusHtml='<span class="node-pending"><i class="layui-icon">&#x1007;</i> 未编制</span>';

                            var actionHtml='';
                            if(node.nodeType==='零部件'||node.nodeType==='半成品'){
                                actionHtml='<a class="layui-btn layui-btn-xs layui-btn-normal" onclick="editSop(\''+node.id+'\')"><i class="layui-icon layui-icon-edit"></i>'+(node.hasContent?'继续编制':'开始编制')+'</a>';
                            }
                            html+='<tr><td><span class="'+levelCls+'">'+prefix+node.nodeName+'</span></td><td>'+node.nodeCode+'</td><td>第'+node.nodeLevel+'层</td><td>'+node.nodeType+'</td><td>'+statusHtml+'</td><td>'+actionHtml+'</td></tr>';
                        });
                    }
                    html+='</tbody></table>';
                    $('#js-node-status-list').html(html);
                }
            });
            $('html,body').animate({scrollTop:$('#js-bom-detail').offset().top-20},300);
        }
    });

    window.editSop=function(bomNodeId){
        spLayer.open({title:'工艺内容编制',area:['95%','90%'],spWhere:{bomNodeId:bomNodeId},content:'${request.contextPath}/technology/oper-content/edit-ui'});
    };
});
</script>
</body>
</html>
