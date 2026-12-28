# StarfieldDossier Agent Rules

- **Auto-commit & push:** After every verified change in this repository (clean Spriggit build + 0-error Papyrus compile), commit with a clear message and run `git push origin main` automatically.
- **Repo-local git identity:** Always keep repo-local `user.name = victor-pine-dev` and `user.email = 232471725+victor-pine-dev@users.noreply.github.com` (never modify `--global`).
- **Build & deploy (Windows):** Run `.\scripts\spriggit.ps1 deploy` to deserialize `plugin/StarfieldDossier.esm/`, deploy to `D:\SteamLibrary\steamapps\common\Starfield\Data\`, and compile all `SD_*.psc` scripts into `Data\Scripts\SD_*.pex`.
- **Starfield / CE2 rules:**
  - Use plain ASCII only in Message YAMLs and Papyrus notification strings (no em-dashes or curly quotes - they break Starfield HUD fonts).
  - Preserve existing FormKeys and script variable names/types (`Auto Const` for new properties) for existing-save compatibility.
  - Keep this mod read-only on player stats/factions/companions/ships (zero gameplay balance changes, zero SFSE).
