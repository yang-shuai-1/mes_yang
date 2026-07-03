<!DOCTYPE html>
<html>
<head><meta charset="UTF-8"><title>工艺内容编制</title><meta name="renderer" content="webkit"><meta http-equiv="X-UA-Compatible" content="IE=edge,chrome=1"><meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=0"><#include "${request.contextPath}/common/common.ftl">
<style>
.sop-tabs{margin-top:10px}
.sop-section{padding:15px}
.step-row{margin-bottom:10px;padding:10px;background:#f9f9f9;border-radius:4px;border-left:3px solid #1E9FFF}
.step-row .layui-inline{margin-right:0}
.step-num{display:inline-block;width:28px;height:28px;line-height:28px;text-align:center;background:#1E9FFF;color:#fff;border-radius:50%;margin-right:8px;font-size:12px}
.btn-add-step{margin-top:10px}
.material-item{padding:6px 10px;margin:3px 0;background:#fff;border:1px solid #eee;border-radius:3px}
</style>
</head>
<body>
<div class="splayui-container"><div class="splayui-main">
    <input type="hidden" id="js-bom-node-id" value="${(bomNode.id)!}">

    <!-- 顶部信息 -->
    <blockquote class="layui-elem-quote">
        <strong>工艺内容编制</strong> &nbsp;|&nbsp;
        节点: <span style="color:#1E9FFF">${(bomNode.nodeName)!'选择节点'}</span>
        &nbsp;|&nbsp; 编号: ${(bomNode.nodeCode)!'-'}
        &nbsp;|&nbsp; 层级: 第${(bomNode.nodeLevel)!'?'}层
        &nbsp;|&nbsp; 工序: <span style="color:#5FB878">${(oper.operDesc)!'未关联'}</span>
        <span id="js-complete-status" style="float:right">
            <#if content?? && content.isCompleted?? && content.isCompleted == '是'>
                <span style="color:green;font-weight:bold"><i class="layui-icon">&#xe605;</i> 已完成编制</span>
            <#else>
                <span style="color:orange">待编制</span>
            </#if>
        </span>
    </blockquote>

    <div class="layui-tab layui-tab-brief sop-tabs" lay-filter="js-sop-tab">
        <ul class="layui-tab-title">
            <li class="layui-this">工序主信息</li>
            <li>工序内容</li>
            <li>工序要求</li>
            <li>注意事项</li>
            <li>工装设备</li>
            <li>技术文档</li>
            <li>备料清单</li>
        </ul>
        <div class="layui-tab-content">
            <!-- Tab1: 工序主信息 -->
            <div class="layui-tab-item layui-show">
                <div class="sop-section">
                    <form class="layui-form">
                        <div class="layui-form-item">
                            <label class="layui-form-label">工序编号</label>
                            <div class="layui-input-block"><div class="layui-input-inline" style="width:300px"><input class="layui-input" value="${(oper.oper)!'-'}" readonly></div></div>
                        </div>
                        <div class="layui-form-item">
                            <label class="layui-form-label">工序名称</label>
                            <div class="layui-input-block"><div class="layui-input-inline" style="width:400px"><input class="layui-input" value="${(oper.operDesc)!'-'}" readonly></div></div>
                        </div>
                        <div class="layui-form-item">
                            <label class="layui-form-label">加工单元</label>
                            <div class="layui-input-block"><div class="layui-input-inline" style="width:400px"><input class="layui-input" value="${(oper.processUnitName)!'-'}" readonly></div></div>
                        </div>
                        <div class="layui-form-item">
                            <div class="layui-inline"><label class="layui-form-label">工时(h)</label><div class="layui-input-inline"><input class="layui-input" style="width:120px" value="${(oper.operHours)!'-'}" readonly></div></div>
                            <div class="layui-inline"><label class="layui-form-label">制造周期(h)</label><div class="layui-input-inline"><input class="layui-input" style="width:120px" value="${(oper.manufacturingCycle)!'-'}" readonly></div></div>
                        </div>
                        <div class="layui-form-item">
                            <label class="layui-form-label">加工单元类型</label>
                            <div class="layui-input-block"><div class="layui-input-inline"><input class="layui-input" value="${(oper.processUnitType)!'-'}" readonly></div></div>
                        </div>
                        <div class="layui-form-item">
                            <label class="layui-form-label">备注</label>
                            <div class="layui-input-block"><div class="layui-input-inline" style="width:500px"><textarea id="js-main-remark" class="layui-textarea" placeholder="工序主信息备注"></textarea></div></div>
                        </div>
                    </form>
                </div>
            </div>

            <!-- Tab2: 工序内容(操作步骤) -->
            <div class="layui-tab-item">
                <div class="sop-section">
                    <blockquote class="layui-elem-quote layui-quote-nm">填写工序的操作步骤及对应技术要求，每步对应一行</blockquote>
                    <div id="js-step-container"></div>
                    <button class="layui-btn layui-btn-sm layui-btn-primary btn-add-step" id="js-add-step"><i class="layui-icon">&#xe61f;</i> 添加操作步骤</button>
                </div>
            </div>

            <!-- Tab3: 工序要求 -->
            <div class="layui-tab-item">
                <div class="sop-section">
                    <form class="layui-form">
                        <div class="layui-form-item">
                            <label class="layui-form-label">技术要求</label>
                            <div class="layui-input-block"><textarea id="js-requirement" class="layui-textarea" style="min-height:200px" placeholder="填写工序的技术要求，每行一条">${(content.operRequirement)!}</textarea></div>
                        </div>
                        <div class="layui-form-item">
                            <label class="layui-form-label">是否需要检验</label>
                            <div class="layui-input-block">
                                <select id="js-need-inspection">
                                    <option value="是" <#if content?? && content.operRequirement?? && content.operRequirement?contains('检验:是')>selected</#if>>是</option>
                                    <option value="否">否</option>
                                </select>
                            </div>
                        </div>
                        <div class="layui-form-item">
                            <label class="layui-form-label">检验标准</label>
                            <div class="layui-input-block"><textarea id="js-inspection-standard" class="layui-textarea" placeholder="填写检验标准描述"></textarea></div>
                        </div>
                    </form>
                </div>
            </div>

            <!-- Tab4: 注意事项 -->
            <div class="layui-tab-item">
                <div class="sop-section">
                    <div class="layui-form-item">
                        <label class="layui-form-label">注意事项</label>
                        <div class="layui-input-block"><textarea id="js-precautions" class="layui-textarea" style="min-height:200px" placeholder="每行一条注意事项">${(content.precautions)!}</textarea></div>
                    </div>
                </div>
            </div>

            <!-- Tab5: 工装设备 -->
            <div class="layui-tab-item">
                <div class="sop-section">
                    <div id="js-equipment-container">
                        <table class="layui-hide" id="js-equipment-table" lay-filter="js-equipment-table-filter"></table>
                    </div>
                </div>
            </div>

            <!-- Tab6: 技术文档 -->
            <div class="layui-tab-item">
                <div class="sop-section">
                    <div class="layui-form-item">
                        <label class="layui-form-label">技术文档URL</label>
                        <div class="layui-input-block"><input id="js-tech-doc-url" class="layui-input" value="${(content.techDocUrl)!}" placeholder="上传技术文档地址(如作业指导书PDF)"></div>
                    </div>
                    <div class="layui-form-item layui-form-text">
                        <label class="layui-form-label">文档说明</label>
                        <div class="layui-input-block"><textarea id="js-tech-doc-desc" class="layui-textarea" placeholder="技术文档说明"></textarea></div>
                    </div>
                </div>
            </div>

            <!-- Tab7: 备料清单 -->
            <div class="layui-tab-item">
                <div class="sop-section">
                    <blockquote class="layui-elem-quote layui-quote-nm">依据BOM自动生成该工序装配所需的物料清单，供操作人员核对</blockquote>
                    <div id="js-material-list"></div>
                    <button class="layui-btn layui-btn-sm" id="js-load-materials"><i class="layui-icon">&#xe614;</i> 从BOM加载物料清单</button>
                </div>
            </div>
        </div>
    </div>

    <!-- 底部操作按钮 -->
    <div style="text-align:center;padding:20px">
        <button class="layui-btn layui-btn-sm layui-btn-primary" id="js-save-btn"><i class="layui-icon">&#xe605;</i> 保存</button>
        <button class="layui-btn layui-btn-sm" id="js-save-complete-btn"><i class="layui-icon">&#xe605;</i> 保存并完成编制</button>
    </div>
</div></div>

<!-- 工装设备行模板 -->
<script type="text/html" id="js-equipment-toolbar-top">
    <button class="layui-btn layui-btn-sm" lay-event="addEquip"><i class="layui-icon">&#xe61f;</i>添加工装设备</button>
</script>
<script type="text/html" id="js-equipment-toolbar-right">
    <a class="layui-btn layui-btn-danger layui-btn-xs" lay-event="deleteEquip"><i class="layui-icon layui-icon-delete"></i>删除</a>
</script>

<script>
layui.use(['form','table','layer','element'],function(){
    var form=layui.form,table=layui.table,layer=layui.layer,$=layui.$,element=layui.element;
    var bomNodeId=$('#js-bom-node-id').val();
    if(!bomNodeId){layer.msg('请从工艺内容编制列表选择节点进入',{icon:2});return;}

    // 加载已有SOP数据
    var sopData={};
    $.get('${request.contextPath}/technology/oper-content/get-sop',{bomNodeId:bomNodeId},function(r){
        if(r.code===0 && r.data){sopData=r.data;loadSopData(sopData);}
    });

    function loadSopData(d){
        if(d.mainInfo){
            try{var mi=JSON.parse(d.mainInfo);$('#js-main-remark').val(mi.remark||'');}catch(e){}
        }
        if(d.operContent){
            try{var steps=JSON.parse(d.operContent);renderSteps(steps);}catch(e){renderSteps([]);}
        }else{renderSteps([]);}
        if(d.operRequirement){
            var req=d.operRequirement;
            if(req.indexOf('检验:是')>=0)$('#js-need-inspection').val('是');else $('#js-need-inspection').val('否');
            form.render('select');
            $('#js-inspection-standard').val(req.replace('检验:是','').replace('检验:否','').trim());
        }
        if(d.equipment){
            try{var equip=JSON.parse(d.equipment);renderEquipment(equip);}catch(e){renderEquipment([]);}
        }else{renderEquipment([]);}
        if(d.materialList){
            try{var mats=JSON.parse(d.materialList);renderMaterials(mats);}catch(e){renderMaterials([]);}
        }else{renderMaterials([]);}
    }

    // ===== Tab2: 操作步骤管理 =====
    function renderSteps(steps){
        var html='';
        if(steps.length===0){steps=[{desc:'',tech:''}];}
        $.each(steps,function(i,s){
            html+='<div class="step-row"><span class="step-num">'+(i+1)+'</span>'+
                '<div class="layui-inline" style="width:45%"><input class="layui-input step-desc" placeholder="操作说明" value="'+(s.desc||'')+'"></div>'+
                '<span style="margin:0 8px;color:#999">→</span>'+
                '<div class="layui-inline" style="width:35%"><input class="layui-input step-tech" placeholder="技术要求" value="'+(s.tech||'')+'"></div>'+
                '<button class="layui-btn layui-btn-xs layui-btn-danger step-del" style="margin-left:8px"><i class="layui-icon">&#xe640;</i></button>'+
                '</div>';
        });
        $('#js-step-container').html(html);
        bindStepEvents();
    }

    function bindStepEvents(){
        $('.step-del').off('click').click(function(){$(this).closest('.step-row').remove();if($('.step-row').length===0)renderSteps([]);});
    }

    $('#js-add-step').click(function(){
        var rows=$('.step-row');
        if(rows.length===0){renderSteps([]);return;}
        var html='<div class="step-row"><span class="step-num">'+(rows.length+1)+'</span>'+
            '<div class="layui-inline" style="width:45%"><input class="layui-input step-desc" placeholder="操作说明"></div>'+
            '<span style="margin:0 8px;color:#999">→</span>'+
            '<div class="layui-inline" style="width:35%"><input class="layui-input step-tech" placeholder="技术要求"></div>'+
            '<button class="layui-btn layui-btn-xs layui-btn-danger step-del"><i class="layui-icon">&#xe640;</i></button></div>';
        $('#js-step-container').append(html);
        bindStepEvents();
        renumberSteps();
    });

    function renumberSteps(){$('.step-num').each(function(i){$(this).text(i+1);});}
    function collectSteps(){
        var steps=[];
        $('.step-row').each(function(){var $r=$(this);steps.push({desc:$r.find('.step-desc').val()||'',tech:$r.find('.step-tech').val()||''});});
        return steps;
    }

    // ===== Tab5: 工装设备管理 =====
    var equipTableIns;
    var equipData=[];
    function renderEquipment(equip){
        equipData=equip||[];
        equipTableIns=table.render({
            elem:'#js-equipment-table',
            data:equipData,
            cols:[[
                {field:'code',title:'设备编码',width:140},
                {field:'name',title:'设备名称',width:180},
                {field:'spec',title:'规格/型号',width:150},
                {field:'purpose',title:'用途',width:200},
                {field:'qty',title:'需求数量',width:80},
                {fixed:'right',field:'operate',title:'操作',toolbar:'#js-equipment-toolbar-right',width:80}
            ]]
        });
        table.on('toolbar(js-equipment-table-filter)',function(obj){
            if(obj.event==='addEquip'){
                layer.prompt({title:'设备编码'},function(val,idx1){
                    layer.prompt({title:'设备名称'},function(name,idx2){
                        layer.prompt({title:'规格/型号'},function(spec,idx3){
                            layer.prompt({title:'用途'},function(purpose,idx4){
                                layer.prompt({title:'需求数量',value:'1'},function(qty,idx5){
                                    equipData.push({code:val,name:name,spec:spec,purpose:purpose,qty:qty});
                                    equipTableIns.reload({data:equipData});
                                    layer.close(idx5);layer.close(idx4);layer.close(idx3);layer.close(idx2);layer.close(idx1);
                                });
                            });
                        });
                    });
                });
            }
        });
        table.on('tool(js-equipment-table-filter)',function(obj){
            if(obj.event==='deleteEquip'){equipData.splice(obj.data.LAY_INDEX,1);equipTableIns.reload({data:equipData});}
        });
    }

    // ===== Tab7: 备料清单 =====
    function renderMaterials(mats){
        var html='';
        if(mats.length===0){html='<div class="no-process">暂无备料清单，请点击下方按钮从BOM加载</div>';}
        else{
            $.each(mats,function(i,m){
                html+='<div class="material-item"><strong>'+(i+1)+'.</strong> '+m.code+' - '+m.name+' ('+m.spec+') ×'+m.qty+' '+((m.unit)||'个')+'</div>';
            });
        }
        $('#js-material-list').html(html);
    }

    $('#js-load-materials').click(function(){
        $.get('${request.contextPath}/technology/oper-content/bom-node-materials',{bomNodeId:bomNodeId},function(r){
            if(r.code===0){
                var mats=[];
                $.each(r.data,function(i,m){mats.push({code:m.nodeCode,name:m.nodeName,spec:m.spec||'',qty:m.quantity||'1',unit:m.unit||'个'});});
                renderMaterials(mats);
                layer.msg('已从BOM加载 '+mats.length+' 种物料');
            }
        });
    });

    // ===== 保存 =====
    function collectAllData(isComplete){
        var steps=collectSteps();
        var requirement=$('#js-requirement').val()||'';
        var inspection=$('#js-need-inspection').val();
        requirement+='\n检验:'+inspection;
        if($('#js-inspection-standard').val())requirement+='\n检验标准:'+$('#js-inspection-standard').val();

        var mats=[];
        $('#js-material-list .material-item').each(function(){
            var t=$(this).text().trim();
            mats.push(t);
        });

        var data={
            bomNodeId:bomNodeId,
            mainInfo:JSON.stringify({remark:$('#js-main-remark').val()||''}),
            operContent:JSON.stringify(steps),
            operRequirement:requirement,
            precautions:$('#js-precautions').val()||'',
            equipment:JSON.stringify(equipData),
            techDocUrl:$('#js-tech-doc-url').val()||'',
            materialList:JSON.stringify(mats),
            isCompleted:isComplete?'是':'否'
        };
        return data;
    }

    function saveSop(isComplete){
        var data=collectAllData(isComplete);
        $.ajax({
            url:'${request.contextPath}/technology/oper-content/save-sop',
            type:'POST',
            contentType:'application/json',
            data:JSON.stringify(data),
            success:function(r){
                if(r.code===0){
                    if(isComplete)$('#js-complete-status').html('<span style="color:green;font-weight:bold"><i class="layui-icon">&#xe605;</i> 已完成编制</span>');
                    layer.msg(isComplete?'保存并完成编制!':'保存成功',{icon:1});
                    // 标记结果并刷新父页面
                    window.spChildFrameResult = r;
                    setTimeout(function(){
                        try{parent.location.reload();}catch(e){}
                    },600);
                }else{layer.msg(r.msg||'保存失败',{icon:2});}
            }
        });
    }

    $('#js-save-btn').click(function(){saveSop(false);});
    $('#js-save-complete-btn').click(function(){saveSop(true);});
});
</script>
</body>
</html>
