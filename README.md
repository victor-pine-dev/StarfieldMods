# StarfieldMods

A monorepo of pure **Creation Kit + Papyrus + Spriggit YAML** mods for **Starfield** (zero SFSE / C++ required).

All three mods feature Starfield's native full-screen **Kiosk OS** UI with **7 selectable faction color themes**, **1,391 px wide color-coded table rows**, step-by-step **`TAB` Back** navigation, instant warm desktop-first opening, and cross-mod empire synergy (zero hard dependencies).

## Mods in This Repository

| Mod | Version | Description |
| --- | --- | --- |
| [`FrontierRestoration/`](./FrontierRestoration) | v1.9 | Reclaim cleared abandoned POIs into staffed, income-generating frontier bases with autonomous crew growth, Construction Beacons, walk-and-place modules, named international staff, planet map markers, and shared Empire Globals (`ActiveSites`, `RoleMask`, `TotalGrowth`). |
| [`StarfieldDossier/`](./StarfieldDossier) | v1.3 | Reusable read-only Personal Dossier OS slate showing live core stats, resistances, active traits, all skill magazines, faction standings & bounties, companion affinity + live HUD toasts, ship/crew telemetry, career totals, and an auto-detected **Frontier Empire & Galactic Exchange** summary. |
| [`StarfieldExchange/`](./StarfieldExchange) | v1.3 | Dynamic Galactic Commodity Exchange across 8 star systems with 20 goods (12 custom bulk Trade Crates + 8 vanilla resources), live prices on wide table rows, **profit-per-kg** Best Routes + trip profit estimates, toggleable **Black-Market & Pirate Risk**, 5 Trader Ranks, Bulk Haul Contracts, and dynamic `FrontierRestoration.esm` **Charter (+2%/site up to +12%) & Role Synergy** bonuses. |

## One-Command Build & Deploy (Windows)
Builds the BA2-resilient custom Kiosk SWF, rebuilds & deploys all 3 `.esm` plugins via Spriggit v0.41.0 (.NET 10), compiles all 9 Papyrus `.pex` scripts, and checks `Plugins.txt`:

```powershell
.\build_all.ps1
```

## Custom Kiosk SWF (Real HTML Colors + Wide Table Rows)
To rebuild only `Data\Interface\GenesisTerminalKiosk_AssetLibrary.swf`:

```powershell
python .\tools\build_kiosk_html_swf.py
```

The script dynamically parses the `DoABC` constant pool and method bodies in `Starfield - Interface.ba2` (surviving minor game updates), patches `KioskBodyTextEntry.SetData`, `GenesisTerminalShared.SetAndScaleTextfieldText`, and `KioskView.SetData` (enabling real `<b>`/`<font color="#...">` HTML colors in both body text and clickable button rows + full-width **1,391 px** table rows), and self-verifies all SWF tags & patched AVM2 bytecode before writing. Zero Bethesda binaries are stored in git, and zero changes are made to `ButtonClips.swf` or other menus.

## Controls Inside Any Mod Terminal
- **Tap `TAB`** — Go back one screen
- **Hold `TAB` / `ESC`** — Close terminal completely
- **Favorites (`1–9`)** — Instant warm reopen after first use
