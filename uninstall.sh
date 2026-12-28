#!/system/bin/sh
# gameanim - 卸载时恢复默认值

for RP in resetprop \
    /data/adb/magisk/resetprop \
    /data/adb/ksu/bin/resetprop \
    /data/adb/ap/bin/resetprop; do
    if command -v "$RP" >/dev/null 2>&1; then
        "$RP" debug.game.video.speed false
        exit 0
    fi
done
setprop debug.game.video.speed false
