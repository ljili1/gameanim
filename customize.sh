# gameanim - 安装脚本（由模块安装器 source 执行）

ui_print "*******************************"
ui_print "  游戏启动动画三倍速 gameanim"
ui_print "*******************************"

SUPPORT=$(getprop debug.game.video.support)
if [ "$SUPPORT" = "false" ]; then
    ui_print "! 警告：debug.game.video.support=false"
    ui_print "! 当前机型标记为不支持，模块将不做改动"
else
    ui_print "- 机型支持检测通过（support=${SUPPORT:-未定义}）"
fi

set_perm "$MODPATH/service.sh" 0 0 0755
set_perm "$MODPATH/action.sh" 0 0 0755
set_perm "$MODPATH/uninstall.sh" 0 0 0755

ui_print "- 重启后生效，并在模块列表显示状态"
ui_print "- 查看方式：点模块的「操作」按钮，或打开 WebUI"
ui_print "- 卸载模块后属性恢复默认（false）"
