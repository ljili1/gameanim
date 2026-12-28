# gameanim · 游戏启动动画三倍速

Magisk / KernelSU / APatch 模块：开机自动设置 `debug.game.video.speed=true`，将 HyperOS 游戏启动过渡动画提速三倍。

> 实测机型：REDMI K100 Pro Max / HyperOS 4.0.5.0.XGNCNXM
> 其他机型 / 系统不保证存在该属性，安装时会自动检测 `debug.game.video.support`。

## 原理

不是改动画缩放，而是翻转一个厂商调试属性：

```
debug.game.video.speed: false → true
```

该系统属性只作用于游戏启动过渡动画，不改动桌面、手势、多任务的转场参数。倍率写死在系统代码里，无可调档位。

`debug.*` 属性不持久，重启即失效，因此用本模块在每次开机后（late_start service 阶段）重设一次。

## 安装

1. 下载 Release 中的 `gameanim-vX.X.X.zip`（或自行打包，见下文）
2. 在 Magisk / KernelSU / APatch 管理器中刷入该 zip
3. 重启手机

安装脚本会检测 `debug.game.video.support`，若为 `false` 会提示机型可能不支持。

## 手动命令（Shizuku 终端 / Root，无需模块）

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

将 `gameanim.zip` 刷入管理器即可。

## 文件说明

| 文件 | 作用 |
| --- | --- |
| `module.prop` | 模块元信息 |
| `service.sh` | 开机后重设属性（核心逻辑） |
| `customize.sh` | 安装时检测机型支持、赋权 |
| `uninstall.sh` | 卸载时恢复默认值 |
| `META-INF/...` | Magisk 官方标准安装脚本（v20.4+） |

## 免责声明

修改系统属性存在风险，请自行评估。本模块仅翻转一个可逆的调试属性，不修改任何系统文件。
