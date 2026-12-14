# Force Hax - copy the build into Vodka's mods folder (run after build.bat).
#   pwsh -ExecutionPolicy Bypass -File install-vodka.ps1
param([string]$AppsDir = "I:\Apps")

$asi = Join-Path $PSScriptRoot "build\ForceHax.asi"
if (-not (Test-Path -LiteralPath $asi)) { Write-Host "build\ForceHax.asi not found - run build.bat first." -ForegroundColor Red; return }

$vodka = Get-ChildItem -LiteralPath $AppsDir -Directory -Filter "Vodka-v*" | Sort-Object CreationTime -Descending | Select-Object -First 1
if (-not $vodka) { Write-Host "No Vodka-v* folder in $AppsDir" -ForegroundColor Red; return }
$mods = Join-Path $vodka.FullName "mods"
if (-not (Test-Path -LiteralPath (Join-Path $mods "ViceHook.dll"))) { Write-Host "ViceHook.dll is not in $mods - install Kerosene once first (it brings ViceHook)." -ForegroundColor Red; return }

# Kerosene and Force Hax would both draw a menu: move Kerosene out of the way (not deleted).
$kero = Join-Path $mods "Kerosene.asi"
if (Test-Path -LiteralPath $kero) {
  $off = Join-Path $vodka.FullName "mods-disabled"
  New-Item -ItemType Directory -Path $off -Force | Out-Null
  Move-Item -LiteralPath $kero -Destination (Join-Path $off "Kerosene.asi") -Force
  Write-Host "Kerosene.asi moved to $off (move it back to use Kerosene again)"
}

Copy-Item -LiteralPath $asi -Destination $mods -Force
$data = Join-Path $mods "ForceHax"
New-Item -ItemType Directory -Path $data -Force | Out-Null
Copy-Item -Path (Join-Path $PSScriptRoot "data\*") -Destination $data -Recurse -Force   # settings.ini etc. are not in data\, so yours stay
Write-Host "Force Hax installed in $mods" -ForegroundColor Green
