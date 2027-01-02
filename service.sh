#!/system/bin/sh
# gameanim - late_start service
# 1) 开机重设 debug.game.video.speed=true（debug.* 不持久）
# 2) 把结果写成可查看的状态：开机记录 + 模块描述

MODDIR=${0%/*}
STATUS_DIR=/data/adb/gameanim

# 等系统启动完成，避免属性服务未就绪
until [ "$(getprop sys.boot_completed)" = "1" ]; do
    sleep 1
done
sleep 5

mkdir -p "$STATUS_DIR"

SUPPORT=$(getprop debug.game.video.support)

if [ "$SUPPORT" = "false" ]; then
    # 机型标记为不支持，不再改写
    MARK="⚠️"
    RES="未生效：机型不支持（support=false）"
    SPEED="false"
else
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

    # 回读确认，写入成功才算生效
    SPEED=$(getprop debug.game.video.speed)
    if [ "$SPEED" = "true" ]; then
        MARK="✅"
        RES="已生效"
    else
        MARK="❌"
        RES="未生效：设置失败"
    fi
fi

TS=$(date '+%Y-%m-%d %H:%M:%S')

# 开机记录，只保留最近 20 条
echo "$TS	$RES	speed=$SPEED	support=${SUPPORT:-未定义}" >> "$STATUS_DIR/status.log"
tail -n 20 "$STATUS_DIR/status.log" > "$STATUS_DIR/.log.tmp" && mv "$STATUS_DIR/.log.tmp" "$STATUS_DIR/status.log"

# 更新模块描述：管理器模块列表里直接能看到状态
if [ -f "$MODDIR/module.prop" ]; then
    grep -v '^description=' "$MODDIR/module.prop" > "$MODDIR/.prop.tmp"
    echo "description=$MARK $RES ｜ speed=$SPEED ｜ 开机 $TS 自动重设" >> "$MODDIR/.prop.tmp"
    mv -f "$MODDIR/.prop.tmp" "$MODDIR/module.prop"
fi
