# [L4D2] 疯狂女巫 / Psychotic Witch

**插件名称 / Plugin Name:** `l4d2_Psychotic_Witch`  
**版本 / Version:** 1.3  
**作者 / Author:** Mortiegama  
**适用游戏 / Game:** Left 4 Dead 2 (Only)

---

## 简介 / Description

**中文**  
给女巫加一整套强化能力(同化、钢盔、吸血爪、情绪波动、噩梦爪、暴走击飞、隐身、裂空冲击波等)，每项能力都能用 ConVar 单独开关和调数值。  
**能力明细、演示和作者说明请看原发布页**：[AlliedMods 发布帖](https://forums.alliedmods.net/showthread.php?p=2107926#post2107926)。

**English**  
Adds a full set of abilities to the Witch (assimilation, death helmet, leeching claw, mood swing, nightmare claw, psychotic charge, cloak, slashing wind and more), each toggleable and tunable through its own ConVar.  
**See the original release thread for the full ability list and showcase:** [AlliedMods](https://forums.alliedmods.net/showthread.php?p=2107926#post2107926).

---

## 控制台变量 / CVars

| CVar | 默认值 / Default | 说明 / Description |
|---|---|---|
| `l4d_pwm_assimilation` | `1` | 同化：女巫杀死生还者后，把对方变成新的女巫 / killed survivors rise as Witches |
| `l4d_pwm_deathhelmet` | `1` | 钢盔：女巫头上套一个钢盔，减少头部受到的伤害 / head protection |
| `l4d_pwm_deathhelmetamount` | `0.3` | 头部伤害减免比例 / head damage reduction |
| `l4d_pwm_leechingclaw` | `1` | 吸血爪：女巫抓倒生还者时吸取对方生命回复自己 / heal on incap |
| `l4d_pwm_leechingclawamount` | `500` | 吸血回复的血量 / heal amount |
| `l4d_pwm_moodswing` | `1` | 情绪波动：女巫出现时血量与速度倍率随机 / random HP and speed |
| `l4d_pwm_moodswinghpmin` | `1000` | 血量下限 / min HP |
| `l4d_pwm_moodswinghpmax` | `2000` | 血量上限 / max HP |
| `l4d_pwm_moodswingspeedmin` | `0.8` | 速度倍率下限 / min speed factor |
| `l4d_pwm_moodswingspeedmax` | `1.6` | 速度倍率上限 / max speed factor |
| `l4d_pwm_nightmareclaw` | `1` | 噩梦爪：被激怒的女巫抓倒后，生还者变黑白或死亡 / incap effect |
| `l4d_pwm_nightmareclawtype` | `1` | `1` = 变黑白，`2` = 直接死亡 / `1` = B&W, `2` = kill |
| `l4d_pwm_psychoticcharge` | `1` | 暴走击飞：女巫追击目标时撞飞路上的生还者 / knockback while chasing |
| `l4d_pwm_psychoticchargedamage` | `10` | 撞到生还者时造成的伤害 / hit damage |
| `l4d_pwm_psychoticchargepower` | `300` | 撞飞生还者的力度 / knockback power |
| `l4d_pwm_psychoticchargerange` | `200` | 触发撞飞的距离 / trigger distance |
| `l4d_pwm_shamefulcloak` | `1` | 羞隐身：女巫出现时隐身 / spawn cloaked |
| `l4d_pwm_shamefulcloakchance` | `20` | 出现时隐身的概率(百分比) / cloak chance (%) |
| `l4d_pwm_shamefulcloakvisibility` | `0` | 隐身时的可见度(0-255) / visibility (0-255) |
| `l4d_pwm_slashingwind` | `1` | 裂空冲击波：女巫抓倒生还者时放出冲击波 / shockwave on incap |
| `l4d_pwm_slashingwinddamage` | `5` | 冲击波造成的伤害 / wave damage |
| `l4d_pwm_slashingwindrange` | `500` | 冲击波的作用范围 / wave range |
| `l4d_pwm_sorrowfulremorse` | `0` | 悔恨：女巫死亡后留下医疗包和电击器 / drop medkit + defib |
| `l4d_pwm_supportgroup` | `1` | 支援群：女巫被激怒时的尖啸会触发恐慌事件 / panic on shriek |
| `l4d_pwm_unrelentingspirit` | `1` | 不屈之魂：女巫受到的部分伤害被减免 / damage reduction |
| `l4d_pwm_unrelentingspiritamount` | `0.7` | 伤害减免比例 / damage reduction ratio |

---

## 依赖 / Dependencies

- **[SourceMod](https://www.sourcemod.net/)** (1.11 或更高 / 1.11 or higher)  
- 无需 gamedata。 / No gamedata needed.

---

## 安装 / Installation

1. 将 `l4d2_Psychotic_Witch.smx` 放入 `addons/sourcemod/plugins/`。  
2. 换图后生效。 / Takes effect after a map change.

---

## 命令 / Commands

**无任何玩家命令或管理员命令。** / No player or admin commands.

---

## 已知问题 / Known Issues

- `l4d_pwm_shamefulcloakvisibility` 设为 0 时几乎完全看不见，属于设计行为。 / With visibility 0 she is nearly invisible, by design.

---

## 更新日志 / Changelog

### 1.3
- 原版发布(作者 Mortiegama)。 / Original release by Mortiegama.

---

## 联系 / Contact

- 原作者：Mortiegama / Original author: Mortiegama  
- 原发布页：[AlliedMods](https://forums.alliedmods.net/showthread.php?p=2107926#post2107926)  
- 本仓库仅做整理与镜像。 / This repo only mirrors it.

---

**Enjoy the game!**
