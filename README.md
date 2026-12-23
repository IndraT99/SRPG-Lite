![Niskala: Crown of Ashes](./docs/img/banner.png)

<hr>

# Niskala: Crown of Ashes
### *Tactical Grid Chronicles*

[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](./LICENSE)
[![Godot v4.3](https://img.shields.io/badge/Godot-v4.3-blue.svg)](https://godotengine.org/)

**Niskala: Crown of Ashes** is a dark-fantasy 3D turn-based tactical RPG built on **Godot Engine 4.3** featuring a custom obsidian-and-gold UI theme, a 3-chapter campaign, unique class skills & MP economy, tactical elevation/flanking combat depth, shared War Supplies, status effects, EXP & leveling, and upgraded enemy AI.

---

## Lore & Campaign

When the Sovereign Ember shattered, the **Ashen Legion** rose from ruined citadels. Command four sworn heroes of the **Vanguard** across three atmospheric battlegrounds:

1. **Chapter I — Outpost of Whispers**: Dusk stone ridge. Defeat 3 Ashen Stalkers, 1 Cinder Warden, and 1 Void Necrolyte.
2. **Chapter II — Sunken Sanctum**: Moonlit indigo ruins. Overcome 2 Cinder Wardens, 2 Void Necrolytes, and 2 flanking Ashen Stalkers.
3. **Chapter III — Throne of Cinders**: Charred crimson citadel. Confront **Malakor, the Ashen Sovereign**, guarded by his royal retinue.

---

## Vanguard Roster & Signature Skills

| Hero | Class | HP / MP | ATK / DEF / MOV / RNG | Signature Skills |
| :--- | :--- | :---: | :---: | :--- |
| **Kaelen** | Aegis Bastion | 58 / 30 | 18 / 5 / 3 / 1 | **Crushing Aegis** (DMG + Weaken) · **Iron Bulwark** (Heal + Shield) |
| **Lyra** | Shadowbow | 38 / 35 | 15 / 2 / 5 / 5 | **Tempest Bolt** (Ignore 50% DEF, +25% Crit) · **Gale Stride** (Heal + Haste) |
| **Raka** | Pyro Alchemist | 38 / 45 | 14 / 2 / 4 / 3 | **Cinder Flask** (AoE DMG + Burn) · **Elixir Mist** (AoE Heal) |
| **Seraphina** | Astral Luminary | 36 / 55 | 13 / 2 / 4 / 3 | **Radiant Mend** (Heal + Cleanse) · **Starfall Judgment** (AoE DMG) |

**Ashen Legion Enemies**:
- **Ashen Stalker** (*Bone Skirmisher*) — Agile ranged scout
- **Cinder Warden** (*Grave Captain*) — Armored frontline sentinel
- **Void Necrolyte** (*Ash Weaver*) — Casts **Necro Bolt** (DMG + Weaken)
- **Malakor** (*Ashen Sovereign*, Chapter III Boss) — Casts **Cataclysm Cleave** (AoE DMG + Burn)

---

## Tactical Mechanics

- **High Ground**: Attacking from higher elevation (`> 0.4m`) grants **+20% damage** (lower elevation: `-10%`).
- **Flanking & Backstab**: Side attacks deal **+15% damage** (`FLANK`); rear attacks deal **+30% damage** and **+15% crit chance** (`BACKSTAB`).
- **Critical Strikes**: Based on unit `CRIT%`, dealing **1.5× damage**.
- **MP Regeneration & Status Effects**: All living units regenerate **+5 MP** each round.
  - `SHIELD`: +5 DEF · `HASTE`: +2 MOV · `BURN`: -5 HP/turn (non-lethal) · `WEAKEN`: -30% ATK
- **War Supplies** *(shared per chapter)*: **Crimson Draught** (×2, +28 HP), **Aether Vial** (×2, +25 MP), **Ironbark Tonic** (×1, +10 HP + Shield & Haste).
- **EXP & Level-Up**: Earn EXP from attacks, skills, and kills. Every **100 EXP** grants **Level Up** (+6 HP, +5 MP, +3 ATK, +1 DEF).
- **3D Combat Popups & Battle Chronicle**: Floating damage/heal/crit/status popups and a live BBCode tactical combat log.

---

## Controls

| Action | Input |
| :--- | :--- |
| Select Unit / Tile / Target | Left Click / `Enter` |
| Cancel Targeting | Right Click / `Esc` |
| Pan Camera | `W` `A` `S` `D` or screen edge |
| Rotate Camera 90° | `Q` / `E` |
| Free-Look Orbit | Hold Middle Mouse Button / Right Stick |
| Zoom In / Out | Mouse Scroll Wheel |
| Battle Speed | `1x` / `2x` toggle button in Top Bar |

---

## Architecture (Godot 4.3 Service–Resource)

- `data/models/` — Typed `Resource` configs & `RefCounted` services (`skill_res.gd`, `tactical_supply.gd`, `stats_res.gd`, camera, controls, arena, participant, pawn, combat, AI).
- `data/modules/` — Reusable scene modules (`tactics_level.gd`, `tactics_arena.gd`, `pawn.gd`, `controls.gd`, `niskala_theme.gd`, `stats.gd`).
- `assets/maps/level/` — Campaign scenes (`chapter_1_level.tscn`, `chapter_2_level.tscn`, `chapter_3_level.tscn`, `test_level.tscn`).
- `assets/textures/` — Generated **Niskala** crest icon, dreadlord boss sprite (`vframes = 2`), unit sprites, and controller hint sheets.
- **Custom Map Tutorial**: See [docs/tutorials/how-to-create-maps/README.md](./docs/tutorials/how-to-create-maps/README.md).
