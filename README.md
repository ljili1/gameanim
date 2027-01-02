# gameanim · 游戏启动动画三倍速

Magisk / KernelSU / APatch 模块：开机自动设置 `debug.game.video.speed=true`，将 HyperOS 在启动游戏时播放的**启动动画**提速三倍。

> ⚠️ **重要：该功能已于 2026 年 6 月起被系统移除。** 据小米社区反馈，应腾讯要求，全机型自「安全服务」`12.6.8-260612.0.1` 版本起不再支持游戏启动时的动画加速。在此之后的安全服务上，属性可以写入成功，但**不会产生任何效果**。判断方法见下文「生效判断」。

## 容易混淆：这个属性管的是哪个动画

系统里有两个都叫「游戏启动动画」的东西，别搞混：

| 名称 | 是什么 | 由谁播放 | 是否受本模块影响 |
| --- | --- | --- | --- |
| 游戏启动动画 | 点开一个游戏时，系统/游戏在启动阶段播放的那段开场动画 | 游戏启动流程（系统侧与游戏侧） | ✅ `debug.game.video.speed` 就是给它提速的 |
| 游戏空间的启动动画 | 游戏空间 App 内自定义的开场视频 | 游戏空间自己，只在从游戏空间启动时才播 | ❌ 完全无关 |

所以在游戏空间里关掉或自定义那段视频，**不会**让游戏的启动动画变快。

## 原理

不是改动画缩放，而是翻转一个厂商调试属性：

```
debug.game.video.speed: false → true
```

该系统属性只作用于游戏启动时的那段动画，不改动桌面、手势、多任务的转场参数。倍率写死在系统代码里，无可调档位。

`debug.*` 属性不持久，重启即失效，因此用本模块在每次开机后（late_start service 阶段）重设一次。

## 生效判断（三层，缺一不可）

### 1. 属性层：属性是否写进去了

```bash
getprop debug.game.video.support   # true/false，属性不存在则为空
setprop debug.game.video.speed true
getprop debug.game.video.speed     # 应为 true
```

属性层通过只说明「值写进了 property service」，**不代表功能有效**。

### 2. 版本层：这套系统还保不保留该功能（决定性）

加速逻辑随安全服务（`com.miui.securitycenter`）下发，所以用它的版本判断功能是否还在：

```bash
dumpsys package com.miui.securitycenter | grep versionName
```

- 版本号形如 `12.6.8-260612.0.1`，横线后的 6 位是日期（YYMMDD）
- **日期 ≥ 260612（2026-06-12）→ 功能已被移除，属性怎么设都不会生效，直接放弃这条路**
- 日期 < 260612 → 功能可能还在，继续做第 3 步实测

### 3. 观感层：实测有没有变快

**以录屏数帧为准**，人眼和命令行计时都会被加载耗时噪声干扰：

```bash
# 先开录屏，再冷启动游戏，事后逐帧看动画持续了多久
am force-stop com.tencent.tmgp.sgame        # 换成你的游戏包名
```

`speed=true` 与 `speed=false` 各录一遍同一游戏，对比从点击图标到动画结束的帧数。

注意：`am start -W` 只计到首个窗口帧，而启动动画往往在首帧之后才播完，所以它只能当粗参考，不能拿来下结论。

### 一键检测

```bash
sh check.sh com.tencent.tmgp.sgame
```

`check.sh` 会依次输出属性值、安全服务版本及其判定结论；第三步的计时结果仅供参考。

## 功能被移除后，还剩什么手段

没有官方开关能“只针对游戏启动动画”调速。剩下的都是近似替代，各有代价：

| 手段 | 效果 | 代价 |
| --- | --- | --- |
| 调小 `window_animation_scale` | 窗口打开/切换的缩放动效变短，启动游戏时的过渡观感变快 | 全局生效，所有应用开/关窗口都受影响，需要改回 1 恢复 |
| 游戏自身的跳过开屏设置 | 部分游戏提供“跳过启动动画/关闭开场视频” | 游戏侧控制，与系统无关，多数大厂游戏不提供 |
| 游戏空间关启动动画 | 只去掉游戏空间自己那段开场视频 | 对游戏自身启动动画无效 |

`animator_duration_scale` 和 `transition_animation_scale` 不要动，会连着手势和多任务动画一起变快，观感很怪。

## 安装

1. 下载 Release 中的 `gameanim-vX.X.X.zip`（或自行打包，见下文）
2. 在 Magisk / KernelSU / APatch 管理器中刷入该 zip
3. 重启手机

安装脚本会检测 `debug.game.video.support`，若为 `false` 会提示机型可能不支持。

## 手动命令（adb / Shizuku 终端，临时生效）

```bash
# 查看状态
getprop debug.game.video.speed

# 开启三倍速（重启后失效，且受安全服务版本限制）
setprop debug.game.video.speed true

# 关闭
setprop debug.game.video.speed false
```

用 adb 时前面加 `adb shell`。在 user 版本上，shell 身份可能没有写 `debug.` 属性的权限，需 Root 或 Shizuku（adb 权限）。

## 同组属性

| 属性 | 含义 | 默认值 |
| --- | --- | --- |
| `debug.game.video.support` | 机型是否支持该模块 | true |
| `debug.game.video.boot` | 启动侧开关 | false |
| `debug.game.video.speed` | 倍速开关 | false |

## 注意

- 只动这一个属性，可逆，影响面小
- 不要改全局动画缩放（`animator_duration_scale`、`transition_animation_scale`），会波及手势与多任务动画
- 设置后若没变化，先彻底杀掉游戏进程再启动
- 卸载模块时会自动把属性恢复为 `false`

## 自行打包

```bash
git clone https://github.com/ljili1/gameanim.git
cd gameanim
zip -r gameanim.zip . -x "*.git*"
```

将 `gameanim.zip` 刷入管理器即可。

## 文件说明

| 文件 | 作用 |
| --- | --- |
| `module.prop` | 模块元信息 |
| `service.sh` | 开机后重设属性（核心逻辑） |
| `customize.sh` | 安装时检测机型支持、赋权 |
| `uninstall.sh` | 卸载时恢复默认值 |
| `check.sh` | 检测本机是否能生效（属性 + 版本 + 计时） |
| `META-INF/...` | Magisk 官方标准安装脚本（v20.4+） |

## 免责声明

修改系统属性存在风险，请自行评估。本模块仅翻转一个可逆的调试属性，不修改任何系统文件。
