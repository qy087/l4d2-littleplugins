# [L4D2] 管理员扩展菜单 / Admin Extra Menu

**插件名称 / Plugin Name:** `admin_extra_menu`  
**版本 / Version:** 1.2  
**作者 / Author:** Hitomi  
**适用游戏 / Game:** Left 4 Dead 2 (Only)
**语言 / Language:** 仅支持中文 / Chinese only

---

## 简介 / Description

**中文**  
把服主/管理员平时手打的一堆指令，整理进 SourceMod 的 `sm_admin` 菜单里，省得每次查指令名。  
装好后 `sm_admin` 里会多出导演、武器、物品、传送、特感、其他等分类，还有单独的近战范围调整命令。

**English**  
Collects the console commands admins type every day into SourceMod's `sm_admin` top menu: director controls, weapon/item spawning, teleport, infected spawning, god mode and more, plus a melee range command.

---

## 说明 / Notes

- 仅支持中文：菜单名、提示信息都是硬编码中文，没有英文版本。 / Chinese only: menus and messages are hardcoded in Chinese, no English version.
- 入口在 `sm_admin`，不额外注册命令。 / Entry is `sm_admin`, no extra commands.

---

## 菜单内容 / Menus

| 菜单 / Menu | 内容 / Content |
|---|---|
| 导演指令 / Director | 强制恐慌事件、开始/结束无限尸潮、本轮坦克开关、本轮女巫开关、尸潮追加更多僵尸 |
| 生成武器 / Weapons | Tier1、Tier2、近战武器 |
| 生成物品 / Items | 医疗包、电击器、肾上腺、弹药、子弹堆 |
| 生命值 / Health | 给指定玩家 / 全队加血 |
| 传送 / Teleport | 把玩家传送到指定位置 |
| 特感 / Infected | 生成玩家特感、AI 特感、普通感染者 |
| 其他 / Other | 上帝模式、换队、复活、友伤开关等 |
| 武器处理 / Weapon Handling | 武器强化、属性调整等子菜单 |

另外注册 `sm_meleerange`，用于临时修改某个玩家的近战攻击范围，并挂进 adminmenu 的玩家指令分类。

---

## 安装 / Installation

1. 将 `admin_extra_menu.smx` 放入 `addons/sourcemod/plugins/`。  
2. 将 `admin_extra_menu.txt` 放入 `addons/sourcemod/gamedata/`。  
3. 换图或重启后，`sm_admin` 里即可看到新增分类。

---

## 权限 / Permissions

| 项目 / Item | 权限 / Flag |
|---|---|
| 菜单分类 / menu categories | `ADMFLAG_CHEATS`(`sm_admin` 里默认只有 root 能看到，需自行给组) |
| `sm_meleerange` | `ADMFLAG_SLAY` |

---

## 控制台变量 / CVars

**本插件无任何 CVar。** / This plugin has no CVars.

---

## 命令 / Commands

| 命令 / Command | 权限 / Flag | 说明 / Description |
|---|---|---|
| `sm_admin` | 按 SourceMod 配置 / per SM config | 打开主菜单，从这里进入各分类 / open the menu |
| `sm_meleerange <#userid\|name> [range]` | `ADMFLAG_SLAY` | 调整近战范围 / set melee range |

---

## 已知问题 / Known Issues

- 菜单项较多，`sm_admin` 里第一次打开可能需要翻一下分类。 / There are many entries; the sub-menus are grouped by category.  
- 与其他改写 adminmenu 的插件同时使用时要留意分类重复。 / May conflict with other plugins that add adminmenu categories.

---

## 更新日志 / Changelog

### 1.2
- 本仓库整理版本。 / Repo-maintained copy.

---

## 联系 / Contact

- 原作者：Hitomi / Original author: Hitomi  
- 原仓库：[cy115/L4d2-Public-plugins](https://github.com/cy115/L4d2-Public-plugins/tree/master)  
- 本仓库做整理与适配。 / This repo mirrors and adapts it.

---

**Enjoy the game!**
