/**
 * 组件：扩展layui弹出框
 */
layui.define(['layer'], function (exports) {
    var $ = layui.jquery,
        layer = layui.layer;

    var spLayer = {
        // 渲染弹出框
        open: function (param) {
            // 默认配置
            var defaultConfig = {
                type: 2,
                fixed: false,
                maxmin: true,
                btn: ['确定', '取消'],
                yes: function (index, layero) {
                    try {
                        var win = layero.find('iframe')[0].contentWindow;
                        // 优先调用 doSave (同步+关闭弹窗)
                        if (win.doSave && typeof win.doSave === 'function') {
                            win.doSave();
                            var r = win.spChildFrameResult;
                            if (r && r.code === 0) {
                                // 调用 spCallback 回调（如果有）
                                if (param.spCallback && typeof param.spCallback === 'function') {
                                    param.spCallback(r);
                                }
                                if (param.close !== false) layer.close(index);
                                if (param.reload !== false) location.reload();
                            }
                            return;
                        }
                        // 回退: 点击 #js-submit 按钮
                        var btn = win.document.getElementById('js-submit');
                        if (btn) {
                            btn.click();
                            var tries = 0, check = setInterval(function(){
                                tries++;
                                try {
                                    var fr = layero.find('iframe')[0];
                                    if (!fr) { clearInterval(check); return; }
                                    var sp = fr.contentWindow.spChildFrameResult;
                                    if (sp && sp.code === 0) {
                                        clearInterval(check);
                                        // 调用 spCallback 回调（如果有）
                                        if (param.spCallback && typeof param.spCallback === 'function') {
                                            param.spCallback(sp);
                                        }
                                        if (param.close !== false) layer.close(index);
                                        if (param.reload !== false) location.reload();
                                    }
                                } catch(e) {}
                                if (tries > 25) clearInterval(check);
                            }, 200);
                        }
                    } catch(e) {}
                },
                btn2: function (index, layero) {
                    //按钮【按钮二】的回调

                    //return false 开启该代码可禁止点击该按钮关闭
                },
                cancel: function (index, layero) {
                    //右上角关闭回调

                    //return false 开启该代码可禁止点击该按钮关闭
                },
                success: function(layero, index){
                    $(':focus').blur();
                },
                full: function(layero){
                }
            };

            var extraParams = spUtil.parseParam(param.spWhere);
            var contentUrl = param.content;
            if (extraParams) {
                contentUrl += (contentUrl.indexOf('?') >= 0 ? '&' : '?') + extraParams;
            }
            var config = $.extend({}, defaultConfig, param, {
                content: contentUrl
            });

            return layer.open(config);
        },
        checkStatus: {}
    };

    exports('spLayer', spLayer);
});
