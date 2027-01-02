# gameanim · 游戏启动动画三倍速

Magisk / KernelSU / APatch 模块：开机自动设置 `debug.game.video.speed=true`，让游戏启动动画三倍速播放。

> 实测机型：REDMI K100 Pro Max / HyperOS 4.0.5.0.XGNCNXM
> 权限要求：Shizuku 终端（shell）或 Root

## 原理

不是改动画缩放，而是翻转一个厂商调试属性：

```
debug.game.video.speed: false → true
```

该系统属性只作用于游戏启动过渡动画，不改动桌面、手势、多任务的转场参数。倍率写死在系统代码里，无可调档位。

`debug.*` 属性不持久，重启即失效，因此用本模块在每次开机后重设一次。

## 怎么确认已生效（v1.1.0 新增）

模块现在有三处提示，任选一处看：

**1. 管理器模块列表**——每次开机重设后自动改写模块描述，一眼可见：

```
✅ 已生效 ｜ speed=true ｜ 开机 2027-01-02 08:31:02 自动重设
```

失败时变成 `❌ 未生效：设置失败`，机型标记不支持时是 `⚠️ 未生效：机型不支持（support=false）`。

**2. 点「操作」按钮**——在 Magisk / KernelSU / APatch 管理器里点该模块的「操作」，弹出 `action.sh` 的输出：

```
===== 游戏启动动画三倍速 =====

debug.game.video.support = true
debug.game.video.boot    = false
debug.game.video.speed   = true

✅ 已生效：speed=true

----- 最近的开机记录 -----
2027-01-02 08:31:02	已生效	speed=true	support=true
```

**3. WebUI 页面**——KernelSU / APatch 管理器点模块进入 WebUI，看到状态卡片和开机记录（只读，不会改属性）。Magisk 没有内置 WebUI，用上面两种方式。

判定只依据属性本身：`speed` 回读为 `true` 且 `support` 不为 `false`，即为已生效。

## 安装

1. 下载 Release 中的 `gameanim-vX.X.X.zip`（或自行打包，见下文）
2. 在 Magisk / KernelSU / APatch 管理器中刷入
3. 重启手机，然后按上一节任一方式确认状态

## 手动命令（Shizuku 终端 / Root）

```bash
# 查看状态
getprop debug.game.video.speed

# 开启三倍速（重启后失效）
setprop debug.game.video.speed true

# 关闭
setprop debug.game.video.speed false
```

## 同组属性

| 属性 | 含义 | 默认值 |
| --- | --- | --- |
| `debug.game.video.support` | 机型是否支持该模块 | true |
| `debug.game.video.boot` | 启动侧开关 | false |
| `debug.game.video.speed` | 倍速开关 | false |

## 验证

开一次、关一次，各启动同一游戏，对比启动动画时长。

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

## 文件说明

| 文件 | 作用 |
| --- | --- |
| `module.prop` | 模块元信息（description 会被开机状态覆盖） |
| `service.sh` | 开机重设属性、写开机记录、更新模块描述 |
| `action.sh` | 点「操作」按钮时输出的状态详情 |
| `webroot/index.html` | KernelSU / APatch 的 WebUI 状态页（只读） |
| `customize.sh` | 安装时检测 support、赋权 |
| `uninstall.sh` | 卸载时恢复默认值 |
| `META-INF/...` | Magisk 官方标准安装脚本（v20.4+） |

## 免责声明

修改系统属性存在风险，请自行评估。本模块仅翻转一个可逆的调试属性，不修改任何系统文件。
