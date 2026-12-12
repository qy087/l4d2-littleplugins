# [L4D2] 地图表面材质修复 / Map Surface Props Fix

**插件名称 / Plugin Name:** `l4d2_map_surface_props`  
**版本 / Version:** 2026/12/13  
**作者 / Author:** qy087  
**适用游戏 / Game:** Left 4 Dead 2 (Linux 专服 / Linux dedicated server)

## 致谢 / Credits

- **`GameDataWrapper` / `CreateConVarHook`：[Forgetest (Target5150)](https://github.com/Target5150)**，取自 [MoYu_Server_Stupid_Plugins](https://github.com/Target5150/MoYu_Server_Stupid_Plugins) 的 `include/@Forgetest/gamedatawrapper.inc`。
- **VMT patch 处理思路参考：[l4d_fix_linux_surface](https://github.com/Target5150/MoYu_Server_Stupid_Plugins/blob/master/The%20Last%20Stand/l4d_fix_linux_surface/scripting/l4d_fix_linux_surface.sp)**。

---

## 简介 / Description

**中文**  
Linux 专服上有个老问题：地图加载时读不到材质信息，导致**地面判定退化成默认材质**。最直观的表现就是坦克在草地、泥地这类地形上**永远只扔混凝土块，不扔木桩**；同一个原因下，冰面也不再打滑。

这个插件在每张图开始时，按 BSP 文件和 VMT 把每个表面本该有的材质重新算出来写回去：

- **地形面（displacement）**：草地、泥地、山坡 —— 修好后坦克会正常扔木桩；
- **普通地面（brush surface）**：冰面、水泥、木地板等 —— 摩擦力、脚步声恢复正常。

两项可以分开开关（见下面的 CVar），默认全开。

**English**  
On Linux dedicated servers the engine often fails to read material info while loading a map, so **every ground surface falls back to the default material**. The most visible symptom: the tank **only throws the concrete rock on terrain like grass or mud, and never the wooden one**; the same cause also makes ice stop being slippery.

This plugin rebuilds the surface props of every surface at map start, using the BSP file and the VMTs:

- **Displacements** (grass / mud / slopes) — the tank throws wooden rocks again;
- **Brush surfaces** (ice, concrete, wooden floors) — friction and footstep sounds are correct again.

Both parts can be toggled independently (see CVars below); both are enabled by default.

---

## 与 [l4d_fix_linux_surface](https://github.com/Target5150/MoYu_Server_Stupid_Plugins/blob/master/The%20Last%20Stand/l4d_fix_linux_surface/scripting/l4d_fix_linux_surface.sp) 的关系 / Relation to it

[l4d_fix_linux_surface](https://github.com/Target5150/MoYu_Server_Stupid_Plugins/blob/master/The%20Last%20Stand/l4d_fix_linux_surface/scripting/l4d_fix_linux_surface.sp) 修的是普通地面（冰面、摩擦力）；本插件在此基础上多修了地形面，也就是坦克不扔木桩的问题。

如果已经装了 [l4d_fix_linux_surface](https://github.com/Target5150/MoYu_Server_Stupid_Plugins/blob/master/The%20Last%20Stand/l4d_fix_linux_surface/scripting/l4d_fix_linux_surface.sp)，且只关心冰面、不打算修坦克丢木桩，那不用再装本插件；想专门修木桩，装本插件并把 `surfaceprops_fix` 设为 `2` 即可。两个插件可以同时存在。

**English**  
[l4d_fix_linux_surface](https://github.com/Target5150/MoYu_Server_Stupid_Plugins/blob/master/The%20Last%20Stand/l4d_fix_linux_surface/scripting/l4d_fix_linux_surface.sp) fixes brush surfaces (ice, friction). This plugin also fixes displacements, which is what brings the tank's wooden rock back.

If you already run [l4d_fix_linux_surface](https://github.com/Target5150/MoYu_Server_Stupid_Plugins/blob/master/The%20Last%20Stand/l4d_fix_linux_surface/scripting/l4d_fix_linux_surface.sp) and only care about ice, you do not need this plugin. If you only want the wooden rock back, install this plugin and set `surfaceprops_fix` to `2`. Both plugins can coexist.

---

## 它有什么用？ / What's the benefit?

- ✅ 坦克在地形上会扔木桩，而不是永远混凝土。 / The tank throws wooden rocks on terrain again.  
- ✅ 冰面恢复打滑，地面摩擦力与其他平台一致。 / Ice is slippery again and ground friction matches other platforms.  

---

## 依赖 / Dependencies

- **[SourceMod](https://www.sourcemod.net/)** (1.11 或更高 / 1.11 or higher)  

---

## 安装 / Installation

1. 将编译好的 `.smx` 放入 `addons/sourcemod/plugins/`。  
2. 随包带上本仓库的 `gamedata/l4d2_map_surface_props.txt`（默认不自动生成）。  
   想让插件启动时自动写 gamedata：把源码里的 `#define GAMEDATA_AUTOGEN` 改成 `1` 重新编译。 / Autogen is off by default: ship the gamedata file. To generate it at startup, set `#define GAMEDATA_AUTOGEN` to `1` and recompile.  
3. 换图后生效。 / Takes effect after a map change.

---

## 控制台变量 / CVars

| CVar | 默认值 / Default | 说明 / Description |
|---|---|---|
| `surfaceprops_fix` | `3` | `0` = 关闭 / off；`1` = 修冰面不滑（普通地面）/ fix ice（brush surfaces）；`2` = 修坦克不丢木桩（地形面）/ fix wooden rocks（displacements）；`3` = 都修 / both |

数字相加选择：`1 + 2 = 3`。修改后立即生效，不用换图。

---

## 命令 / Commands

**无任何玩家命令或管理员命令。** / No player or admin commands.

---

## 已知问题 / Known Issues

- 少数三方图里，某些材质解析不到 `$surfaceprop`，这部分表面会被跳过，日志里体现为 `no_material` 数值。 / On some third-party maps some materials have no `$surfaceprop`; those surfaces are skipped and counted as `no_material` in the log.
- 需要能读到地图的 `.bsp`；常规图和三方图理论上都支持，包含 BSP v20 老图。 / The map `.bsp` must be readable; normal maps and third-party maps should both work in theory, including old BSP v20 maps.

---

## 文件 / Files

| 路径 / Path | 说明 / Description |
|---|---|
| `scripting/l4d2_map_surface_props.sp` | 源码 / Source |
| `scripting/include/l4d2_map_surface_props_gamedata.sp` | 可选的 gamedata 自动生成代码（默认关闭）/ Optional gamedata autogen, off by default |
| `plugins/l4d2_map_surface_props.smx` | 编译产物 / Compiled plugin |
| `gamedata/l4d2_map_surface_props.txt` | 签名与偏移 / Signatures and offsets |

---

## 更新日志 / Changelog

### 2026/12/13
- 初始发布。 / Initial release.

---

## 联系 / Contact

- 作者：qy087 / Author: qy087  
- 如有问题，欢迎提交 Issue 或 Pull Request。 / For issues, please submit an Issue or Pull Request.

---

**Enjoy the game!**
