# Force Hax

Force Hax is a story-mode menu for GTA VI that runs under Vodka through ViceHook. It is a fork of
[Kerosene](https://github.com/ACDevkit/Kerosene) 0.11.1-alpha by ACDevkit and contributors (MIT licence, see `LICENSE`;
third-party parts keep their own licences, see `release/THIRD-PARTY.txt`).

## Changes from Kerosene 0.11.1-alpha

- The name is now Force Hax in the menu, notifications, logs and settings files. The data folder is `mods\ForceHax\`
  and the plugin is `ForceHax.asi`.
- The header banner (`data\banner.png`) reads "Force Hax" in Pricedown, built from Kerosene's Pricedown letters. The
  fallback wordmark reads "FORCE HAX".
- The kerosene.gg link is gone from the banner.
- The update check is off by default, because it would check Kerosene's releases.
- Locale keys for the renamed texts have been regenerated, so the translations still apply.
- The version is reset to 0.1.0-alpha.

The scripts in `release\` (`install.bat`, `update.bat`) and `release.bat` are still Kerosene's and have not been adapted.
Do not use them for Force Hax.

## Build

Double-click `build.bat`. You need Visual Studio 2022+ or the Build Tools with "Desktop development with C++". The
build writes `build\ForceHax.asi`.

## Install into Vodka

```
pwsh -ExecutionPolicy Bypass -File install-vodka.ps1
```

This copies `ForceHax.asi` and `data\` (as `mods\ForceHax\`) into the newest `I:\Apps\Vodka-v*\mods` folder.
`ViceHook.dll` must already be there, which installing Kerosene once takes care of. If `Kerosene.asi` is in that
folder, the script moves it to `mods-disabled\` so the two menus don't run at the same time.
