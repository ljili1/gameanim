#!/system/bin/sh
# gameanim - late_start service
# debug.* 属性不持久，每次开机后重设一次

MODDIR=${0%/*}

# 等待系统启动完成，避免属性服务未就绪
until [ "$(getprop sys.boot_completed)" = "1" ]; do
    sleep 1
done
sleep 5

# 机型不支持则直接退出
if [ "$(getprop debug.game.video.support)" = "false" ]; then
    exit 0
fi

# 优先 resetprop，找不到则退回 setprop（debug.* 前缀 root 下可直接写）
set_speed_prop() {
    for RP in resetprop \
        /data/adb/magisk/resetprop \
        /data/adb/ksu/bin/resetprop \
        /data/adb/ap/bin/resetprop; do
        if command -v "$RP" >/dev/null 2>&1; then
            "$RP" debug.game.video.speed "$1" && return 0
        fi
    done
    setprop debug.game.video.speed "$1"
}

set_speed_prop true
