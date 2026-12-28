# Agent Instructions (StarfieldMods Monorepo)

## Git Workflow
- Auto-commit and `git push origin main` after every verified change.
- Always use repo-local git identity (NEVER modify `--global`):
  - `user.name = victor-pine-dev`
  - `user.email = 232471725+victor-pine-dev@users.noreply.github.com`

## Mod Engineering Rules
- **Zero SFSE / C++:** Pure Creation Kit + Papyrus + Spriggit YAML (`Spriggit.Yaml.Starfield` `0.41`).
- **Plain ASCII only** in all `Message` / `TerminalMenu` / `MiscItem` YAMLs and Papyrus `Debug.Notification` strings (em-dashes and curly quotes break Starfield HUD fonts).
- **Existing-save compatibility:** Preserve existing FormKeys and script variable names/types; mark new script properties `Auto Const`.
- **Papyrus array limit:** Never exceed 128 elements in any single Papyrus array.
- **Native Terminal OS UI:** Use `Style: Windows`, `UseTemplatedText: False`, no `MenuButtonStyle` key, no `======` header bars, no redundant `Return to Desktop` buttons, and keep hidden terminals warm (`0.001` scale, `-0.4m` below player, immediate `0ms` open during gameplay / `0.01s` timer from menus, desktop tokens before `Activate`, subpage tokens after `Utility.WaitMenuPause(0.05)`).

## Local Windows Starfield Paths
- Starfield root: `D:\SteamLibrary\steamapps\common\Starfield`
- Papyrus compiler: `D:\SteamLibrary\steamapps\common\Starfield\Tools\Papyrus Compiler\PapyrusCompiler.exe`
- Base + user `.psc` sources: `D:\SteamLibrary\steamapps\common\Starfield\Data\Scripts\Source\`
- Compiled `.pex` output: `D:\SteamLibrary\steamapps\common\Starfield\Data\Scripts\`
- Plugins load order: `C:\Users\Stargazer\AppData\Local\Starfield\Plugins.txt`
- Shared Spriggit / .NET 10 tools: `FrontierRestoration\.tools\` (also reused by sibling mods' `scripts\spriggit.ps1`).
