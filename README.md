# StarfieldMods

A monorepo of pure **Creation Kit + Papyrus + Spriggit YAML** mods for **Starfield** (zero SFSE / C++ required).

All three mods feature Starfield's native full-screen **Kiosk OS** UI with **7 selectable faction color themes**, **1,391 px wide color-coded table rows**, step-by-step **`TAB` Back** navigation, instant warm desktop-first opening, and cross-mod empire synergy (zero hard dependencies).

## Mods in This Repository

| Mod | Version | Description |
| --- | --- | --- |
| [`FrontierRestoration/`](./FrontierRestoration) | v2.0 | Reclaim cleared abandoned POIs into staffed, income-generating frontier bases with **auto-resolving Dynamic Site Events & `±15%` daily variance** (role booms, crew surges, priority orders, module-buffered faults, and defense-checked raids), autonomous crew growth, Construction Beacons, walk-and-place modules, named international staff, planet map markers, and shared Empire Globals (`ActiveSites`, `RoleMask`, `TotalGrowth`). |
| [`StarfieldDossier/`](./StarfieldDossier) | v1.4 | Reusable read-only Personal Dossier OS slate showing live **XP to next level**, **earned faction/special titles**, **live Uniform / Regalia detection** (`IN UNIFORM` / `Out of Uniform` / `DISGUISED` for Rangers, Vanguard, SysDef, Constellation, Ryujin, Fleet, Mantis, Starborn), core stats, resistances, active traits, all skill magazines, faction standings & bounties, companion affinity + live HUD toasts, ship/crew telemetry, career totals, and an auto-detected **Frontier Empire & Galactic Exchange** summary (including Trade Guild Ops `X/5`). |
| [`StarfieldExchange/`](./StarfieldExchange) | v1.6 | Dynamic Galactic Commodity Exchange across 8 star systems with 20 goods (12 custom bulk Trade Crates + 8 vanilla resources), **Unified Tactical Trade UI** (real-time hover-preview Dark Starfield HUD card in our custom Kiosk SWF with bespoke shaded 3D-style studio renders for all 20 goods, live BUY/SELL/Stock/Hold telemetry tiles, color-coded Supply/Demand price gauge bar, lore, Best Buy -> Top Sell hubs, and seamless Order Desk continuity), scannable demand-tagged rows, **profit-per-kg** Best Routes, toggleable **Black-Market & Pirate Risk**, 5 Trader Ranks, Bulk Haul Contracts, **Maren Vance (Trade Guild Broker)**, deployable **Physical Exchange Kiosk**, **5-Step Trade Guild Operations**, **Paid Market Rumor Leads**, **48h High-Stakes Rush Contracts**, **Trade Network & Charter Brief**, and dynamic `FrontierRestoration.esm` **Charter & Role Synergy** bonuses. |

## One-Command Build & Deploy (Windows)
Builds the BA2-resilient custom Kiosk SWF, rebuilds & deploys all 3 `.esm` plugins via Spriggit v0.41.0 (.NET 10), compiles all 10 Papyrus `.pex` scripts, and checks `Plugins.txt`:

```powershell
.\build_all.ps1
```

## Custom Kiosk SWF (2-Column Split-Pane + Real HTML Colors)
To rebuild only `Data\Interface\GenesisTerminalKiosk_AssetLibrary.swf`:

```powershell
python .\tools\build_kiosk_html_swf.py
```

The script dynamically parses `DoABC` in `Starfield - Interface.ba2` (surviving minor game updates) and enables an **opt-in 2-column Mission-Board split-pane layout** ONLY for menus marked with `MenuButtonStyle: [UseLongKioskEntry]` (leaving all vanilla Starfield door terminals and vanilla kiosks **100% untouched**):
- **Left column (`709 × 710 px`, `655 px` text @ `26 px`):** Details, live status, wallet, news, and feedback — plus an automatic **Dark Starfield HUD Tactical Commodity Preview Card** (`tools/as3/ExchangeTradeCard.hx`) with 20 embedded shaded studio renders (`tools/assets/exchange/g0..g19.jpg`) that updates in real time on hover/selection inside Starfield Exchange commodity lists and stays locked on the Order Desk.
- **Right column (`1,036 × 68 px` buttons @ `25 px`):** Tall scrollable list of color-coded clickable rows with symmetrical `26 px` padding and balanced outer margins.
- **Read-only full-page docs** (`Core Stats`, `Traits`, `Magazines`, `Factions`, `Career`, etc.) stay centered at full `1,390 px` width (`26 px` font).

It enables real `<b>`/`<font color="#...">` HTML colors in both body text and button rows, dynamically sets `TextField.width = PageContentMask.width`, and self-verifies all outer SWF tags, every modified `DefineSprite` inner tag stream, and all patched AVM2 bytecode/branches before writing. Zero Bethesda binaries are stored in git, and zero changes are made to `ButtonClips.swf` or other menus.

## Controls Inside Any Mod Terminal
- **Tap `TAB`** — Go back one screen
- **Hold `TAB` / `ESC`** — Close terminal completely
- **Favorites (`1–9`)** — Instant warm reopen after first use
