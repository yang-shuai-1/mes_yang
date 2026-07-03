<!DOCTYPE html>
<html>
<head><meta charset="UTF-8"><title>选择员工</title><meta name="renderer" content="webkit"><meta http-equiv="X-UA-Compatible" content="IE=edge,chrome=1"><meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1"><#include "${request.contextPath}/common/common.ftl">
<style>.layui-tree-txt{font-size:14px;}.sel-box{padding:10px;min-height:40px;border:1px solid #e6e6e6;margin-bottom:10px;background:#f9f9f9;}.sel-box .tag{display:inline-block;background:#1e9fff;color:#fff;padding:2px 10px;margin:3px 5px;border-radius:3px;font-size:13px;cursor:pointer;}</style>
</head>
<body>
<div class="splayui-container"><div class="splayui-main">
    <input type="hidden" id="js-teamId" value="${teamId!}">
    <div class="layui-row">
        <div class="layui-col-md7">
            <div style="border:1px solid #e6e6e6;padding:8px;max-height:340px;overflow-y:auto;" id="js-dept-tree"></div>
        </div>
        <div class="layui-col-md5" style="padding-left:10px;">
            <div style="font-weight:bold;margin-bottom:5px;">已选员工：</div>
            <div class="sel-box" id="js-selected"><span style="color:#999;">请从左侧勾选员工</span></div>
        </div>
    </div>
    <div style="text-align:center;padding-top:15px;">
        <button type="button" class="layui-btn layui-btn-lg" onclick="doSave()">保存</button>
        <button type="button" class="layui-btn layui-btn-lg layui-btn-primary" onclick="closeWin()">取消</button>
    </div>
</div></div>

<script>
    var selected=[];
    var teamId=$('#js-teamId').val();

    layui.use(['tree','form','layer'],function(){var tree=layui.tree,form=layui.form,layer=layui.layer,$=layui.$;

    $.get('${request.contextPath}/basedata/team/dept-user-tree',{teamId:teamId},function(res){
        if(res.code===0){
            tree.render({elem:'#js-dept-tree',id:'deptTree',data:res.data,showCheckbox:true,onlyIconControl:true,
                oncheck:function(obj){
                    var d=obj.data;
                    if(d.type==='user'){
                        if(obj.checked){
                            if(!selected.find(function(u){return u.userId===d.userId;})){selected.push({userId:d.userId,username:d.username,title:d.title});}
                        }else{selected=selected.filter(function(u){return u.userId!==d.userId;});}
                        refreshSel();
                    }
                }
            });
        }
    });

    function refreshSel(){
        var h='';
        for(var i=0;i<selected.length;i++){h+='<span class="tag" onclick="removeSel(\''+selected[i].userId+'\')">'+selected[i].title+' ✕</span>';}
        if(!h)h='<span style="color:#999;">请从左侧勾选员工</span>';
        $('#js-selected').html(h);
    }
    });

    // 放在 layui.use 外面，让 onclick 能调用
    window.removeSel = function(userId){
        selected=selected.filter(function(u){return u.userId!==userId;});
        var tree=layui.tree;
        var inst=tree.getInst('deptTree');
        if(inst)inst.setChecked(userId,false);
        var h='';
        for(var i=0;i<selected.length;i++){h+='<span class="tag" onclick="removeSel(\''+selected[i].userId+'\')">'+selected[i].title+' ✕</span>';}
        if(!h)h='<span style="color:#999;">请从左侧勾选员工</span>';
        $('#js-selected').html(h);
    };

    function closeWin(){var i=parent.layer.getFrameIndex(window.name);if(i)parent.layer.close(i);}

    function doSave(){
        if(selected.length===0){layer.msg('请先在左侧勾选员工',{icon:2});return;}
        var ok=0;
        for(var i=0;i<selected.length;i++){
            $.ajax({url:'${request.contextPath}/basedata/team/team-user/add',type:'POST',async:false,data:{teamId:teamId,userId:selected[i].userId,userCode:selected[i].username,status:'正常'},success:function(r){if(r.code===0)ok++;}});
        }
        window.spChildFrameResult={code:0,msg:'成功添加'+ok+'/'+selected.length+'名员工'};
        parent.layer.msg('成功添加'+ok+'名员工',{icon:1});
        parent.layui.table.reload('js-record-table');
        closeWin();
    }
</script>
</body>
</html>
