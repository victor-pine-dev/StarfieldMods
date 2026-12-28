# Starfield Exchange

**Starfield Exchange** is a standalone, zero-SFSE (**Creation Kit + Papyrus + Spriggit YAML**) dynamic commodity market and trade-route mod for *Starfield*.

## Features (v1.0)
- **Full-Screen Native Terminal OS (Instant Warm Open):** Reusable **Galactic Exchange Slate** in Aid inventory (bindable to Favorites `1-9`) with **5 selectable faction themes** (Constellation, UC, Ryujin, Freestar, NASA) and Classic MessageBox fallback.
- **8 Star System Trade Hubs:** Alpha Centauri (New Atlantis), Sol (Cydonia), Cheyenne (Akila City), Volii (Neon), Valo (Hopetown), Porrima (Paradiso/Red Mile), Kryx (The Key), and Narion (Stroud-Eklund Staryard). Fly into orbit or land in a hub system to buy/sell directly in/out of your **Home Ship Cargo Hold**.
- **20 Tradeable Commodities:**
  - **12 custom regional bulk Trade Crates** with real freight weight (8-25 kg) and crate models.
  - **8 vanilla resources & components** (Iron, Aluminum, Titanium, Uranium, Helium-3, Zero Wire, Tau Grade Rheostat, Vytinium Fuel Rod).
- **Dynamic Supply, Demand & Galactic News Events:**
  - Buying lowers local supply and pushes prices up; selling floods supply and drops prices.
  - Supply recovers **35% toward target every 24 in-game hours**.
  - Rotating **Galactic News Events** every 48h trigger surges (`+40%`) and gluts (`-30%`).
- **Auto Best Route Finder:** Live top-5 profitable `(Good: Buy Hub -> Sell Hub, +cr/unit)` scan across all 8 hubs.
- **5 Trader Ranks:** Lower brokerage fees (`6% -> 4% -> 2% -> 1% -> 0%`) and boost hub inventory as lifetime profit grows.
- **Bulk Haul Contracts:** Time-bonus cargo delivery missions (72h window) paying full market value + contract bonus.
- **Frontier Charter Synergy (Optional):** If `FrontierRestoration.esm` is installed, gain a permanent **+5% sell bonus** at every exchange hub.

## Build & Deploy (Windows)
```powershell
.\scripts\spriggit.ps1 build
.\scripts\compile_scripts.ps1
```
Enable `*StarfieldExchange.esm` in `C:\Users\Stargazer\AppData\Local\Starfield\Plugins.txt`.
