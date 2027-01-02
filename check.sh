#!/system/bin/sh
# gameanim check.sh —— 判断「游戏启动动画加速」在本机是否真的能生效
# 用法：sh check.sh [游戏包名]
#   adb 下：adb shell sh /data/local/tmp/check.sh com.tencent.tmgp.sgame
#   Shizuku/终端：su -c "sh /sdcard/check.sh com.tencent.tmgp.sgame"

PKG="$1"

echo "== 1. 属性层：三个属性当前值 =="
for P in debug.game.video.support debug.game.video.boot debug.game.video.speed; do
    V=$(getprop "$P")
    [ -z "$V" ] && V="(不存在)"
    echo "  $P = $V"
done

echo
echo "== 2. 服务层：安全服务版本（决定性判据）=="
VER=$(dumpsys package com.miui.securitycenter 2>/dev/null | grep -m1 versionName | sed 's/.*versionName=//')
[ -z "$VER" ] && VER=$(dumpsys package com.miui.securitycenter 2>/dev/null | grep -m1 versionName | sed 's/.*=//')
echo "  com.miui.securitycenter = ${VER:-(读取失败，请手动核对)}"

BUILD=$(echo "$VER" | sed -n 's/.*-\([0-9][0-9][0-9][0-9][0-9][0-9]\).*/\1/p')
if [ -n "$BUILD" ]; then
    if [ "$BUILD" -ge 260612 ]; then
        echo "  >> 判定：版本日期 $BUILD >= 260612，该功能已被移除，属性写入也不会有效果"
    else
        echo "  >> 判定：版本日期 $BUILD < 260612，功能可能仍在，可以往下实测"
    fi
else
    echo "  >> 判定：版本号中未解析到日期段，请人工对照 12.6.8-260612.0.1"
fi

echo
echo "== 3. 观感层：冷启动计时（可选，需传游戏包名）=="
if [ -z "$PKG" ]; then
    echo "  未传包名，跳过。示例： sh check.sh com.tencent.tmgp.sgame"
else
    echo "  当前 speed=$(getprop debug.game.video.speed)"
    am force-stop "$PKG"
    sleep 2
    am start -W "$PKG" 2>/dev/null | grep -E "TotalTime|WaitTime"
    echo "  >> 建议：speed 设 true / false 各跑 3 次，比较 TotalTime 均值；"
    echo "     若两者差异在几十毫秒内、肉眼看动画时长无变化，即未生效"
fi
