# Starfield Dossier

**Starfield Dossier** is a lightweight, zero-SFSE (**Creation Kit + Papyrus + Spriggit YAML**) standalone Starfield mod that gives you a reusable **Personal Dossier Slate** in Aid inventory (bindable to Favorites `1–9`) to inspect everything vanilla Starfield hides.

## Features (v1.3)

- **Full-Screen Wide-Row Kiosk OS (7 Themes):** Instant desktop-first warm opening, **1,391 px color-coded rows**, step-by-step **`TAB` Back** navigation, and **7 selectable faction themes** (**Constellation**, **United Colonies**, **Ryujin Industries**, **Freestar Collective**, **NASA**, **Crimson Fleet**, **Slayton Aerospace**), plus Classic MessageBox fallback.
- **Core Stats & Resistances:** Level, NG+, Credits, Health, Oxygen, Carry Weight, Speed Mult, Physical/Energy/EM resistances, Thermal/Corrosive/Airborne/Radiation resistances, and Persuasion/XP/Sneak/O2 modifiers.
- **My Character Traits:** Cleanly shows *only* active character creation traits (`X / 3`) with plain-English effects.
- **Skill Magazines & Bonuses:** Exact multi-issue progress + all 16 stacking magazine series (`UNLOCKED` / `Not found`), cached to skip redundant checks when magazine totals haven't changed.
- **Faction Standing & Bounties:** Standing and live crime bounties across all major factions.
- **Companion Affinity & Live Alerts:** Exact affinity, relationship tier, mood, and toggleable native `OnAffinityEvent` HUD toasts.
- **Home Ship & Crew:** Hull, shields, reactor, grav jump range, cargo hold, fleet size, and companion crew assignments.
- **Career Totals + Cross-Mod Empire Summary:** Live `Game.QueryStat` totals plus an auto-detected **Frontier Empire & Galactic Exchange** section (reads `FrontierRestoration.esm` bases/growth and `StarfieldExchange.esm` profit/trades/contracts with zero hard dependencies).

## Build & Deploy (Windows)

From the monorepo root:
```powershell
.\build_all.ps1
```

Or per-mod:
```powershell
.\scripts\spriggit.ps1 build
.\scripts\compile_scripts.ps1
```
