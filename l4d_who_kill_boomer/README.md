# [L4D2] 谁打胖子炸到队友 / Who Killed The Boomer

**插件名称 / Plugin Name:** `l4d_who_kill_boomer`  
**版本 / Version:** 1.0  
**作者 / Author:** qy087  
**适用游戏 / Game:** Left 4 Dead 2

---

## 简介 / Description

**中文**  
队伍里总有人隔着老远把胖子点爆，胆汁糊队友一身，然后装没事。  
这个插件在胖子被打死、胆汁真的溅到队友时，**私聊告诉开枪的人溅到了谁、溅到几个**；被溅到的队友也会看到一条提示，写明是谁打爆的。

**English**  
Someone always snipes the Boomer from across the map, covering teammates in bile and pretending nothing happened.  
When a Boomer is killed and its bile actually hits teammates, this plugin **whispers to the shooter** who got hit (and how many), and tells each victim who caused it.

---

## 它有什么用？ / What's the benefit?

- ✅ 被溅的人知道是谁打的，减少"谁打的胖子"扯皮。 / Victims see who did it, less arguing.  
- ✅ 只在真的溅到人时才提示，没溅到不刷屏。 / Only reports when the bile actually hits someone.  
- ✅ 支持 L4D1 / L4D2。 / Works on both L4D1 and L4D2.

---

## 依赖 / Dependencies

- **[SourceMod](https://www.sourcemod.net/)** (1.11 或更高 / 1.11 or higher)  
- **[left4dhooks](https://forums.alliedmods.net/showthread.php?t=321696)**

---

## 安装 / Installation

1. 将 `l4d_who_kill_boomer.smx` 放入 `addons/sourcemod/plugins/`。  
2. 换图后生效。 / Takes effect after a map change.

---

## 控制台变量 / CVars

| CVar | 默认值 / Default | 说明 / Description |
|---|---|---|
| `l4d_who_kill_boomer_enable` | `1` | `1` = 开启 / on，`0` = 关闭 / off |
| `l4d_who_kill_boomer_version` | `1.0` | 版本号，只读 / version, read only |

---

## 命令 / Commands

**无任何玩家命令或管理员命令。** / No player or admin commands.

---

## 已知问题 / Known Issues

- 提示延迟约 1.5 秒发出，用来等这一波胆汁判定结束。 / Messages are sent ~1.5s later so the bile splash can settle.  
- 只统计被胆汁**眩晕**的生还者，已经在倒地/挂边状态的不算。 / Only staggered survivors are counted; incapped or ledge-hanging ones are ignored.

---

## 更新日志 / Changelog

### 1.0
- 初始发布。 / Initial release.

---

## 联系 / Contact

- 作者：qy087 / Author: qy087  
- 如有问题，欢迎提交 Issue 或 Pull Request。 / For issues, please submit an Issue or Pull Request.

---

**Enjoy the game!**
