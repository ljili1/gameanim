#!/system/bin/sh
# gameanim check.sh —— 判断「游戏启动动画加速」在本机是否真的能生效
# 用法：sh check.sh [游戏包名]
#   adb 下：adb shell sh /data/local/tmp/check.sh com.tencent.tmgp.sgame
#   Shizuku/终端：su -c "sh /sdcard/check.sh com.tencent.tmgp.sgame"
#
# 注意：本脚本管的是「点开游戏时那段启动动画」，
# 与游戏空间 App 里自定义的开场视频无关（那个关掉也不会让游戏启动变快）。

PKG="$1"

echo "== 1. 属性层：三个属性当前值 =="
for P in debug.game.video.support debug.game.video.boot debug.game.video.speed; do
    V=$(getprop "$P")
    [ -z "$V" ] && V="(不存在)"
    echo "  $P = $V"
done

echo
echo "== 2. 版本层：安全服务版本（决定性判据）=="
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
echo "== 3. 观感层：冷启动计时（仅供参考，不能定论）=="
if [ -z "$PKG" ]; then
    echo "  未传包名，跳过。示例： sh check.sh com.tencent.tmgp.sgame"
else
    echo "  当前 speed=$(getprop debug.game.video.speed)"
    am force-stop "$PKG"
    sleep 2
    am start -W "$PKG" 2>/dev/null | grep -E "TotalTime|WaitTime"
    echo "  >> 这里只计到首个窗口帧，启动动画往往在首帧之后才播完，"
    echo "     所以差异小不能证明无效；应以录屏数帧为准（speed 开/关各录一次同一游戏）"
fi
