# Starfield Dossier

**Starfield Dossier** is a lightweight, zero-SFSE (**Creation Kit + Papyrus + Spriggit YAML**) standalone Starfield mod that gives you a reusable **Personal Dossier Slate** in your Aid inventory (bindable to Favorites `1-9`) to inspect everything vanilla Starfield hides.

## Features (v1.1)

- **Full-Screen Native Terminal OS UI (Zero SFSE):** Opens Starfield's sleek desktop OS interface with sidebar folder navigation and **5 selectable faction color/logo themes** (**Constellation**, **United Colonies**, **Ryujin Industries**, **Freestar Collective**, **NASA**), plus an optional Classic MessageBox fallback in Settings.
- **Core Stats & Resistances:** Level, NG+ count, Credits, Health, Oxygen, Carry Weight (used / max), Speed Mult, Combat Resistances (Physical, Energy, EM), Environmental Resistances (Thermal, Corrosive, Airborne, Radiation), and Persuasion / XP / Sneak Attack / O2 modifiers.
- **Permanent Effects & Skill Magazines:** Active Traits (all 17) with exact effect summaries, plus all 51 vanilla Skill Magazine perks (5 multi-issue series + 16 single-FormID series).
- **Faction Standing & Bounties:** Membership/perk standing + live crime bounties across UC, UC Vanguard, UC SysDef, Freestar Collective & Rangers, Crimson Fleet, Ryujin Industries, Constellation, House Va'ruun, and Starborn.
- **Companion Affinity & Live Alerts:** Exact numeric affinity, relationship stage (`Neutral` / `Friendship` / `Affection` / `Commitment`), next milestone progress, and anger status for Sarah Morgan, Sam Coe, Barrett, and Andreja — plus toggleable **live HUD notifications** whenever affinity changes (zero polling, native `OnAffinityEvent`).
- **Ship & Crew Summary:** Home ship hull/shield/reactor/grav jump range, cargo used/max, crew slots, fleet size, and companion crew assignments.
- **Career & Economy Snapshot:** Live `Game.QueryStat` totals (systems visited, planets landed on, magazines found, side quests, activities, kills, locks picked, weapons improved, resources gathered).

## Quick Start (Windows / Steam)

```powershell
# 1-command YAML -> .esm + Papyrus compile + deploy
.\scripts\spriggit.ps1 deploy

# Recompile scripts only
.\scripts\compile_scripts.ps1

# Sync binary .esm back to YAML after Creation Kit edits
.\scripts\spriggit.ps1 serialize
```

Enable `*StarfieldDossier.esm` in `%LOCALAPPDATA%\Starfield\Plugins.txt` and ensure `bInvalidateOlderFiles=1` is set in `StarfieldCustom.ini`.
