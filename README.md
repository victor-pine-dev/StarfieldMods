# StarfieldMods

A monorepo of pure **Creation Kit + Papyrus + Spriggit YAML** mods for **Starfield** (zero SFSE / C++ required).

All three mods feature Starfield's native full-screen **Terminal OS** UI with faction color themes, instant warm opening, and plain-English Field Guides.

## Mods in This Repository

| Mod | Version | Description |
| --- | --- | --- |
| [`FrontierRestoration/`](./FrontierRestoration) | v1.8.1 | Claim cleared abandoned POIs and turn them into staffed, income-generating frontier bases with autonomous crew growth, Construction Beacons, walk-and-place modules, named international staff, map markers, and native Frontier Command OS. |
| [`StarfieldDossier/`](./StarfieldDossier) | v1.1.3 | Reusable read-only Personal Dossier OS slate showing live core stats, resistances, traits, all skill magazines, faction standings & bounties, companion affinity + live HUD toasts, ship/crew telemetry, and career totals. |
| [`StarfieldExchange/`](./StarfieldExchange) | v1.0 | Dynamic Galactic Commodity Exchange across 8 star systems with 20 goods (12 custom bulk Trade Crates + 8 vanilla resources), live supply/demand, 24h recovery, Galactic News Events, Best Route Finder, 5 Trader Ranks, Bulk Haul Contracts, and optional `FrontierRestoration.esm` Charter bonus. |

## Custom Kiosk SWF (Real HTML Colors)
To render real **green**, **red**, **amber**, **blue**, and **gray** Scaleform HTML tags (`<b>`, `<font color="#...">`) inside Kiosk terminals (zero Bethesda binaries in git, zero changes to `ButtonClips.swf` or other menus), run:

```powershell
python .\tools\build_kiosk_html_swf.py
```

This extracts `interface/genesisterminalkiosk_assetlibrary.swf` from your local `Starfield - Interface.ba2`, surgically patches `KioskBodyTextEntry.SetData` to pass `abHTMLText = true`, self-verifies every SWF tag to EOF, and deploys the ~70 KB override to `Data\Interface\GenesisTerminalKiosk_AssetLibrary.swf`.

## Build & Deploy (Windows)
Each mod includes native PowerShell scripts using **Spriggit CLI v0.41.0 (.NET 10)** and Starfield's `PapyrusCompiler.exe`:

```powershell
cd <ModName>
.\scripts\spriggit.ps1 build
.\scripts\compile_scripts.ps1
```

Make sure each plugin is enabled with a leading `*` in:
`C:\Users\Stargazer\AppData\Local\Starfield\Plugins.txt`
