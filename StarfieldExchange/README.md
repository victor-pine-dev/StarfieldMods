# Starfield Exchange

**Starfield Exchange** is a standalone, zero-SFSE (**Creation Kit + Papyrus + Spriggit YAML**) dynamic commodity market and trade-route mod for *Starfield*.

## Features (v1.3)

- **Full-Screen Wide-Row Kiosk OS (7 Themes):** Reusable **Galactic Exchange Slate** in Aid inventory (Favorites `1–9`), instant desktop-first warm opening, **1,391 px color-coded table rows**, step-by-step **`TAB` Back** navigation, and **7 selectable faction themes** (Constellation, UC, Ryujin, Freestar, NASA, Crimson Fleet, Slayton Aerospace).
- **8 Star System Trade Hubs:** Alpha Centauri, Sol, Cheyenne, Volii, Valo, Porrima, Kryx, and Narion — trade directly in/out of your **Home Ship Cargo Hold** from orbit or landed.
- **20 Tradeable Commodities:** 12 custom regional bulk Trade Crates (8–25 kg) + 8 vanilla resources/components, displaying live gold `BUY`, mint `SELL`, cyan `Stk`, and `Own` directly on every clickable row.
- **Dynamic Supply, Demand & Galactic News:** 35% stock recovery every 24h; rotating Galactic News Events every 48h trigger surges (`+40%`) and gluts (`-30%`).
- **Profit-per-kg `Best Routes` Finder:** Live Top-5 ranking ordered by **`cr/kg`** alongside estimated **full-hold trip profit** for your actual Home Ship cargo capacity.
- **Toggleable Black-Market & Pirate Risk:** Lawful-hub customs fines on `Black-Market Tech` and pirate transit cuts on Kryx / high-value (`>= 8,000 cr`) runs — toggleable ON/OFF in `Guide & Theme`, and automatically negated when you control **3+ restored Frontier bases**.
- **5 Trader Ranks & Bulk Haul Contracts:** Lower brokerage fees (`6% -> 0%`) and unlock higher hub stock; 72h timed deliveries pay market value + bonus Credits.
- **Deep `FrontierRestoration.esm` Synergy (Optional, Zero Hard Dependency):**
  - **Dynamic Charter:** `+2%` sell bonus per operational restored base (up to **`+12%`**).
  - **Role Perks:** Mining (`+4%` Ore/Metals margin), Agri-Farm (`+4%` Provisions/Spirits margin), Research (`+4%` MedTech/Optics/Cybernetics/Components margin), Trade Depot (`-1%` brokerage fee).
- **Shared Empire Globals:** Publishes `SE_Global_TraderRank` (`000890`), `SE_Global_NetProfit` (`000891`), `SE_Global_TotalTrades` (`000892`), and `SE_Global_ContractsDone` (`000893`) for **Starfield Dossier**.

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
