# Frontier Restoration (Starfield Mod)

**Frontier Restoration** is a pure **Creation Kit + Papyrus + Spriggit YAML** mod for *Starfield* (PC / Steam) that lets you reclaim abandoned mines, surface outposts, and space stations—restoring order, flipping turrets/robots to your side, installing pre-furnished facility modules, and staffing operations that generate credits, supplies, and galactic trade perks.

Zero SFSE / C++ dependencies.

---

## Core Features (v1.9)

- **Native Wide-Row Kiosk OS (7 Faction Themes):** Both the pocket **Command Slate** and every physical **Restoration Console** open Starfield's full-screen Kiosk OS with 7 selectable themes (**Constellation**, **United Colonies**, **Ryujin Industries**, **Freestar Collective**, **NASA**, **Crimson Fleet**, **Slayton Aerospace**), optional auto-matching per hired crew faction, **1,391 px color-coded rows**, step-by-step **`TAB` Back** navigation, and Classic MessageBox fallback.
- **Works Anywhere (Mines, Outposts & Space Stations):** Clear out hostiles within 60 m and deploy a **Restoration Relay** from Aid inventory (interiors and exteriors).
- **3-Stage Restoration Loop:**
  1. **Stage 1 — Clean & Secure:** Clears corpses and flips surviving turrets/robots friendly.
  2. **Stage 2 — Facility Role & Yield Locker:** Specialize as **Mining Operation** (`1,200 cr/day` + Ore), **Salvage & Trade Depot** (`1,800 cr/day` + Meds/Ammo), **Research Outpost** (`1,400 cr/day` + Components), or **Agri-Farm** (`1,300 cr/day` + Organics/Food).
  3. **Stage 3 — Staff & Autonomous Crew Growth:** Hire **Independent Colonists**, **UC Security**, **Freestar Deputies**, or **Homestead Farmers (L.I.S.T.)** with 64 international override names, daily 24h yields, autonomous growth levels (`Lv 0 -> 3`), and 48h **Construction Beacons**.
- **Walk-and-Place Module Bundles:** Pre-furnished **Workshop Bay**, **Trade & Yield Hub**, **Crew Quarters**, **Research & Med Bay**, **Hydroponics Bay (Indoor)**, and **Outdoor Farm Plots & Greenhouse** — free pack-up & reposition forever.
- **3D Console Positioning & Planet Map Markers:** Sneak + Activate any console for 3D height tuning, plus toggleable galaxy & planet POI map beacons.
- **Cross-Mod Empire Globals (Zero Hard Dependency):** Publishes `FR_Global_ActiveSites` (`000906`), `FR_Global_RoleMask` (`000907`), and `FR_Global_TotalGrowth` (`000908`) automatically read by **Starfield Exchange** (dynamic Charter + Role Synergy trade bonuses) and **Starfield Dossier** (Empire Summary).

---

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

## Roadmap (v2)
- **Room-by-Room Home Contractor:** KCD2-style whole-room furnishing inside the Nesoi Dream Home and player outpost habs.
- **Flagship Handcrafted Restoration Site:** Dedicated multi-room mine/station with physical visual repairs per stage.
