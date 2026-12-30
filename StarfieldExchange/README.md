# Starfield Exchange

**Starfield Exchange** is a standalone, zero-SFSE (**Creation Kit + Papyrus + Spriggit YAML**) dynamic commodity market and trade-route mod for *Starfield*.

## Features (v1.5)

- **3D Visual Commodity Catalog:** Open Starfield's native 3D item catalog (`ShowCraftingMenu()`) directly from the Exchange Home, Trade Desk, or Broker Desk — browse all 20 goods with **3D rotating models**, full item descriptions, Mass, Value, filterable `TRADE CRATES` & `RESOURCES & PARTS` categories, and **4 live dynamic regional Credit tiers** (`Cheap Export`, `Fair Market`, `High Demand`, `News Surge`). Purchased heavy Trade Crates automatically transfer into your **Home Ship Cargo Hold** when you close the viewer.

- **Trade Guild Broker (`Maren Vance`) & Deployable Physical Kiosk:** Deploy, rotate (90° increments), relocate, or pack up a freestanding Mission Board **Galactic Exchange Kiosk** + Essential Broker NPC **Maren Vance** anywhere (Ship, Outpost, Dream Home, or Restored Frontier Base) with a 1-click **Broker NPC ON/OFF** toggle. Activating either the kiosk or Maren opens the **2-Column Broker Desk OS** in your chosen faction theme (also accessible from the Exchange Slate under **Broker Desk & Kiosk**).
- **5-Step Trade Guild Operations (Native Missions Journal):** Progress through 5 Trade Guild ops with native Starfield Missions objectives, credit payouts, and permanent perks:
  1. **Maiden Freight Run** (2 profitable trades `>= 2,000 cr`) -> Insider Tips (`+1,500 cr`)
  2. **Emergency Relief Convoy** (Sell `4x` MedTech/Provisions at a high-demand hub) -> **VIP Broker Fee Cut (`-1%` fee)** (`+3,500 cr`)
  3. **Industrial Supply Line** (2 Bulk Haul Contracts) -> **High-Stakes Rush Contracts** (`+6,000 cr`)
  4. **Shadow Manifest** (Sell `2+` Black-Market Tech in a lawful hub) -> **Smuggler's Bypass (`35% -> 17%` customs risk)** (`+10,000 cr`)
  5. **Galactic Charter Mogul** (`100,000 cr` profit, or `2+` Frontier bases & `50,000 cr`) -> **Guild Master Dividend (`+3%` sell margin & contract bonus)** (`+20,000 cr`)
- **Paid Market Rumor Leads (`500 cr`, `12h` cooldown):** Force a fresh `+40%` Galactic News surge in `Best Routes`.
- **High-Stakes Rush Contracts (Op 3+):** Timed `48h` rush deliveries paying **2x bonus credits** + a rare resource crate (`Titanium`, `Zero Wire`, or `Vytinium Fuel Rod`).
- **Trade Network & Charter Brief:** Full-width strategic briefing showing live Frontier Restoration synergies, security escort status, broker services, and Trade Guild Charter progress.
- **Full-Screen Wide-Row Kiosk OS (7 Themes):** Reusable **Galactic Exchange Slate** in Aid inventory (Favorites `1–9`), instant desktop-first warm opening, **2-column split-pane layout**, step-by-step **`TAB` Back** navigation, and **7 selectable faction themes** (Constellation, UC, Ryujin, Freestar, NASA, Crimson Fleet, Slayton Aerospace).
- **8 Star System Trade Hubs:** Alpha Centauri, Sol, Cheyenne, Volii, Valo, Porrima, Kryx, and Narion — trade directly in/out of your **Home Ship Cargo Hold** from orbit or landed.
- **20 Tradeable Commodities:** 12 custom regional bulk Trade Crates (8–25 kg) + 8 vanilla resources/components, displaying live gold `BUY`, mint `SELL`, cyan `Stk`, and `Own` directly on every clickable row.
- **Dynamic Supply, Demand & Galactic News:** 35% stock recovery every 24h; rotating Galactic News Events every 48h trigger surges (`+40%`) and gluts (`-30%`).
- **Profit-per-kg `Best Routes` Finder:** Live Top-5 ranking ordered by **`cr/kg`** alongside estimated **full-hold trip profit** for your actual Home Ship cargo capacity.
- **Toggleable Black-Market & Pirate Risk:** Lawful-hub customs fines on `Black-Market Tech` and pirate transit cuts on Kryx / high-value (`>= 8,000 cr`) runs — toggleable ON/OFF in `Guide & Theme`, and automatically negated when you control **3+ restored Frontier bases**.
- **5 Trader Ranks & Bulk Haul Contracts:** Lower brokerage fees (`6% -> 0%`) and unlock higher hub stock; 72h timed deliveries pay market value + bonus Credits.
- **Deep `FrontierRestoration.esm` Synergy (Optional, Zero Hard Dependency):**
  - **Dynamic Charter:** `+2%` sell bonus per operational restored base (up to **`+12%`**).
  - **Role Perks:** Mining (`+4%` Ore/Metals margin), Agri-Farm (`+4%` Provisions/Spirits margin), Research (`+4%` MedTech/Optics/Cybernetics/Components margin), Trade Depot (`-1%` brokerage fee).
- **Shared Empire Globals:** Publishes `SE_Global_TraderRank` (`000890`), `SE_Global_NetProfit` (`000891`), `SE_Global_TotalTrades` (`000892`), `SE_Global_ContractsDone` (`000893`), and `SE_Global_GuildStage` (`0008A5`) for **Starfield Dossier**.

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
