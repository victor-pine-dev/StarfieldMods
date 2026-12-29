param(
    [string]$StarfieldPath = "D:\SteamLibrary\steamapps\common\Starfield",
    [string]$PluginsTxt = "C:\Users\Stargazer\AppData\Local\Starfield\Plugins.txt"
)

$ErrorActionPreference = "Stop"
$RepoRoot = $PSScriptRoot

Write-Host "=== StarfieldMods: Full Build & Deploy ===" -ForegroundColor Cyan

# 1. Safety check: ensure Starfield is not running
$sfProc = Get-Process Starfield -ErrorAction SilentlyContinue
if ($sfProc) {
    Write-Error "Starfield is currently running (PID $($sfProc.Id)). Close the game before deploying."
    exit 1
}

# 2. Build custom Kiosk SWF (HTML colors + 1,391 px wide rows)
Write-Host "`n[1/3] Building custom GenesisTerminalKiosk_AssetLibrary.swf..." -ForegroundColor Yellow
python "$RepoRoot\tools\build_kiosk_html_swf.py"
if ($LASTEXITCODE -ne 0) {
    Write-Error "SWF build failed with exit code $LASTEXITCODE"
    exit $LASTEXITCODE
}

# 3. Build all 3 .esm plugins and compile all 9 Papyrus .pex scripts
$mods = @("FrontierRestoration", "StarfieldDossier", "StarfieldExchange")
Write-Host "`n[2/3] Building ESM plugins and compiling Papyrus scripts..." -ForegroundColor Yellow
foreach ($mod in $mods) {
    Write-Host "`n--- $mod ---" -ForegroundColor Green
    Push-Location "$RepoRoot\$mod"
    try {
        & .\scripts\spriggit.ps1 build -StarfieldPath $StarfieldPath
        if ($LASTEXITCODE -ne 0) {
            throw "Spriggit build failed for $mod (exit $LASTEXITCODE)"
        }
        & .\scripts\compile_scripts.ps1
        if ($LASTEXITCODE -ne 0) {
            throw "Papyrus compile failed for $mod (exit $LASTEXITCODE)"
        }
    } finally {
        Pop-Location
    }
}

# 4. Validate Plugins.txt load order
Write-Host "`n[3/3] Checking Plugins.txt..." -ForegroundColor Yellow
if (Test-Path $PluginsTxt) {
    $lines = Get-Content $PluginsTxt
    foreach ($mod in $mods) {
        $entry = "*$mod.esm"
        if ($lines -contains $entry) {
            Write-Host "  [OK] $entry enabled" -ForegroundColor Green
        } else {
            Write-Host "  [WARN] $entry NOT enabled in $PluginsTxt" -ForegroundColor Red
        }
    }
} else {
    Write-Host "  [WARN] Plugins.txt not found at $PluginsTxt" -ForegroundColor Red
}

# 5. Summary of deployed artifacts
Write-Host "`n=== Deployed Artifacts ===" -ForegroundColor Cyan
Get-Item "$StarfieldPath\Data\Interface\GenesisTerminalKiosk_AssetLibrary.swf",
         "$StarfieldPath\Data\FrontierRestoration.esm",
         "$StarfieldPath\Data\StarfieldDossier.esm",
         "$StarfieldPath\Data\StarfieldExchange.esm" |
    Select-Object Name, Length, LastWriteTime | Format-Table -AutoSize

$pex = Get-ChildItem "$StarfieldPath\Data\Scripts\FR_*.pex",
                     "$StarfieldPath\Data\Scripts\SD_*.pex",
                     "$StarfieldPath\Data\Scripts\SE_*.pex"
Write-Host ("Compiled Papyrus scripts deployed: {0}" -f $pex.Count) -ForegroundColor Green
Write-Host "`nDone! All 3 mods and the custom Kiosk SWF are deployed." -ForegroundColor Cyan
