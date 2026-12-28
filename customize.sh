# gameanim - 安装脚本（由模块安装器 source 执行）

ui_print "*******************************"
ui_print "  游戏启动动画三倍速 gameanim"
ui_print "*******************************"

SUPPORT=$(getprop debug.game.video.support)
if [ "$SUPPORT" = "false" ]; then
    ui_print "! 警告：debug.game.video.support=false"
    ui_print "! 当前机型可能不支持该功能，模块将自动跳过生效"
else
    ui_print "- 机型支持检测通过（debug.game.video.support=$SUPPORT）"
fi

set_perm "$MODPATH/service.sh" 0 0 0755
set_perm "$MODPATH/uninstall.sh" 0 0 0755

ui_print "- 重启后生效"
ui_print "- 若启动动画无变化，请先彻底杀掉游戏进程再启动"
ui_print "- 卸载模块后属性恢复默认（false）"
