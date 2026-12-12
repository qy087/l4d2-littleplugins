# [L4D2] 榴弹穿透队友 / Grenade Launcher Passes Through Teammates

**插件名称 / Plugin Name:** `l4d2_genade_launcher_no_team_collision`  
**版本 / Version:** 1.4  
**作者 / Author:** qy087, blueblur, 洛神  
**适用游戏 / Game:** Left 4 Dead 2 (Only)

---

## 简介 / Description

**中文**  
让榴弹发射器的弹体不与队友发生碰撞：弹体生成时先关掉与生还者的碰撞，飞出去之后每帧检测前方，命中敌方单位时再恢复碰撞并正常爆炸。

**English**  
Removes teammate collision from the grenade launcher projectile: collision with survivors is disabled on spawn, and a per-frame hull trace re-enables it once the projectile reaches an enemy.

---

## 说明 / Notes

- 不修改伤害、弹道和爆炸范围，只处理碰撞。 / Damage, trajectory and blast radius are untouched; only collision changes.  
- 引擎自身的判定仍可能在某些情况下炸到队友。 / The engine can still splash teammates in some situations; this is a known limitation.  

---

## 依赖 / Dependencies

- **[SourceMod](https://www.sourcemod.net/)** (1.11 或更高 / 1.11 or higher)  
- 无需额外扩展或 gamedata。 / No extra extensions or gamedata.

---

## 安装 / Installation

1. 将 `l4d2_genade_launcher_no_team_collision.smx` 放入 `addons/sourcemod/plugins/`。  
2. 换图后生效。 / Takes effect after a map change.

---

## 控制台变量 / CVars

| CVar | 默认值 / Default | 说明 / Description |
|---|---|---|
| `l4d2_genade_launcher_no_team_collision_enable` | `1` | `1` = 开启 / on，`0` = 关闭 / off |
| `l4d2_genade_launcher_no_team_collision_version` | `1.4` | 版本号，只读 / version, read only |

---

## 命令 / Commands

**无任何玩家命令或管理员命令。** / No player or admin commands.

---

## 已知问题 / Known Issues

- 弹体生成后靠每帧 trace 恢复碰撞；如果服务器上还有别的插件改写弹体碰撞组，可能互相影响。 / Collision is restored by a per-frame trace; other plugins that rewrite collision groups may interfere.

---

## 更新日志 / Changelog

### 1.4
- 本仓库版本。 / Repo version.

---

## 联系 / Contact

- 作者：qy087 / Author: qy087  
- 如有问题，欢迎提交 Issue 或 Pull Request。 / For issues, please submit an Issue or Pull Request.

---

**Enjoy the game!**
