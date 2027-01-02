#!/system/bin/sh
# gameanim - 在管理器里点模块的「操作」按钮即可查看当前是否生效
# 输出会直接弹在管理器界面上，效果类似 Shamiko / LSPosed 的状态提示

MODDIR=/data/adb/modules/gameanim
[ -d "$MODDIR" ] || MODDIR=${0%/*}
STATUS_DIR=/data/adb/gameanim

SUPPORT=$(getprop debug.game.video.support)
BOOT=$(getprop debug.game.video.boot)
SPEED=$(getprop debug.game.video.speed)

echo "===== 游戏启动动画三倍速 ====="
echo ""
echo "debug.game.video.support = ${SUPPORT:-(不存在)}"
echo "debug.game.video.boot    = ${BOOT:-(不存在)}"
echo "debug.game.video.speed   = ${SPEED:-(不存在)}"
echo ""

if [ "$SUPPORT" = "false" ]; then
    echo "⚠️ 未生效：机型标记为不支持（support=false）"
elif [ "$SPEED" = "true" ]; then
    echo "✅ 已生效：speed=true"
else
    echo "❌ 未生效：speed=${SPEED:-(空)}"
    echo "   可手动开启：su -c 'setprop debug.game.video.speed true'"
fi

echo ""
if [ -f "$STATUS_DIR/status.log" ]; then
    echo "----- 最近的开机记录 -----"
    tail -n 5 "$STATUS_DIR/status.log"
else
    echo "还没有开机记录：模块首次生效以重启后为准"
fi

echo ""
echo "提示：设置后若启动动画没变化，先彻底结束游戏进程再启动。"
