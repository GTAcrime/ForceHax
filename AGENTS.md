# AGENTS.md - Force Hax

Context for coding agents working in this repository. Read this first, then `src/ENGINE.md` and `docs/DEVELOPING.md`.

## What this is

Force Hax is a **story-mode (offline, single-player) menu/trainer for GTA VI**: Xbox Series build 1.0.2.1, run on
PC under the **Vodka** runtime. It is a C++ plugin (`ForceHax.asi`) loaded by **ViceHook** (`ViceHook.dll`, the
script hook). ViceHook gives it game natives, an overlay to draw on, and hot reload.

It is a **fork of Kerosene 0.11.1-alpha** (github.com/ACDevkit/Kerosene, MIT). Most of the code is still
Kerosene's. The fork changes are listed in `README-FORCEHAX.md`.

## Hard rules

- **Story mode only.** Do not add online or multiplayer cheats, anti-cheat or "protection" bypasses, money or
  economy exploits, or anything that affects other players. Out of scope for this project.
- **Keep the MIT credit.** Do not remove `LICENSE`, `release/THIRD-PARTY.txt`, the credits in
  `src/settings.cpp` (About and Credits pages, including the "Based on Kerosene" line), or the `ACDevkit/Kerosene`
  references in them.
- **Not public yet.** Do not push this code to any remote, create a repository, or publish a release unless the owner
  asks.

## Layout

| Path | What it is |
|---|---|
| `src/` | All plugin code, about 37k lines of C++17. |
| `src/main.cpp` | Entry point. Two script fibers: UI and quick work on the first, slow work (spawning, model loading) on the second (`jobs`) so the menu never freezes. |
| `src/core.h` | Hook-free base: `util`, `jobs`, `models`, `ui`. |
| `src/engine.h` | Interface: everything features need from the game, in game terms (`engine::Handle`, `engine::Vec3`). |
| `src/engine_vicehook.cpp` | The only file where engine calls become ViceHook natives. |
| `src/builds/` | Numbers specific to one game build (`b1794606036.h` = 1.0.2.1), chosen at runtime. |
| `src/kerosene.h` | Older path: core.h + ViceHook + `game::`. Older features still include it. |
| `src/<feature>.cpp` | One file per menu area: `player`, `vehicles`, `weapons`, `teleport`, `weather`, `world`, `wardrobe`, `noclip`, `freecam`, `bodyguards`, `autodrive`, and so on. |
| `src/ui.cpp` | Menu drawing, banner and header, themes, input. |
| `src/settings.cpp` | Settings, About and Credits pages; reads and writes `settings.ini`. |
| `src/i18n.cpp` | Translations. |
| `src/version.h` | Name and version (`KEROSENE_*` macro names kept on purpose, values are Force Hax's). |
| `src/updates.cpp` | Update check. **Disabled** (`g_enabled = false`, default `update_check=0`) because it points at Kerosene's releases. |
| `sdk/vicehook/` | ViceHook SDK: `inc/natives.h` and `ViceHook.def` (MIT). |
| `include/kerosene_addon.h`, `examples/` | Addon API for other plugins. |
| `data/` | Runtime files, installed as `mods\ForceHax\`: `banner.png`, `pricedown\` (heading letters), `locales\`, `themes\`, lists (`vehicles.txt`, `weapons.txt`, `peds.txt`, `locations.txt`, ...). |
| `tools/` | Python helpers: `check_layers.py`, `validate_locales.py`, `make_pricedown_glyphs.py`, model and list generators. |
| `release/`, `release.bat` | **Still Kerosene's** (install.bat, update.bat, zips). Not adapted; do not use for Force Hax. |
| `install-vodka.ps1` | Force Hax install into Vodka (see below). |

## Architecture rule (from src/ENGINE.md)

A feature on the engine includes **only** `"core.h"` and `"engine.h"`. It must not call natives or use ViceHook
types (`Ped`, `Entity`, `Vector3`, `Hash`). New game access goes in `engine.h` (declaration, in game terms) and
`engine_vicehook.cpp` (the natives). Build-specific ids go in `src/builds/`. Check with
`python tools/check_layers.py --strict`.

## Naming and data

- Display name: `Force Hax`. Folder and file names: `ForceHax` (`mods\ForceHax\`, `ForceHax.asi`). Use
  `util::dataDir()` for the data folder.
- Internal identifiers are still `kerosene`/`KEROSENE_*` (`kerosene.h`, macros). Leave them unless doing a deliberate
  rename across the whole codebase.
- Log lines are prefixed `[Force Hax]`; the instance marker is `ForceHax-SingleInstance/1`.

## Translations

`data/locales/<lang>.ini` holds `text.<KEY>=<translation>` lines. KEY is **FNV-1a 64-bit of the exact English
source string**, uppercase hex (see `textKey()` in `src/i18n.cpp`). `en-US.ini` lists every English source.

- If you change an English string in code, its key changes. Update `en-US.ini` and re-key the other locales, or that
  text falls back to English.
- After any change, run `python tools/validate_locales.py data/locales`.

## Banner and Pricedown

- `data/banner.png` (1280x337, transparent) is the "Force Hax" header, built from the white glyphs in
  `data/pricedown/` (`w_NNN.png` = ASCII code NNN; `metrics.txt` holds advances and kerning).
- `ui.cpp` falls back to drawing the "FORCE HAX" wordmark if the banner is missing. The kerosene.gg site link in the
  banner is turned off (`if (false && g_look.site)`).

## Build

- Windows only, MSVC. Double-click `build.bat`, or run it from a Developer prompt. It finds Visual Studio 2022+ or
  the Build Tools through vswhere, makes `ViceHook.lib` from `sdk/vicehook/ViceHook.def`, and writes
  `build\ForceHax.asi`.
- MSVC is required: the code uses SEH (`__try`/`__except`) and `#pragma comment(lib, ...)`. MinGW/zig do not work.
- Flags: `/std:c++17 /O2 /EHsc /MT /LD /utf-8 /W3 /Brepro`, all `src\*.cpp` in one `cl` call.
- When handing out a build, bump `src/version.h` and add a `CHANGELOG.md` entry.

## Install and test (owner's setup)

- Vodka lives in `I:\Apps\Vodka-v<version>\` (newest folder wins). Mods go in its `mods\` folder, next to
  `ViceHook.dll` (it comes from a Kerosene install).
- `pwsh -ExecutionPolicy Bypass -File install-vodka.ps1` copies `build\ForceHax.asi` and `data\` (as
  `mods\ForceHax\`) there, and moves `Kerosene.asi` to `mods-disabled\` so the two menus don't both run.
- Start the game with `series-x.cmd` (or `play.ps1`) in the Vodka folder. Vodka's console log shows mod loading
  (`mod loaded ... ViceHook.dll`, `mod left to its plugin host ... ForceHax.asi`). The menu shows a notification
  when it's ready.
- The machines run **pwsh 7** (`powershell.exe` may be blocked). Write scripts for pwsh, and do not rely on
  `curl.exe`; use `Invoke-WebRequest`.
- Scripts shared with users get copied through Discord, which eats `_` and `*`. Avoid `$_` in such scripts (use
  `foreach ($x in ...)`), or send them as files or in a code block.

## Useful docs in the repo

`src/ENGINE.md` (layers), `docs/DEVELOPING.md`, `docs/FEATURES.md`, `docs/ADDONS.md`, `docs/TRANSLATING.md`,
`docs/KNOWN-LIMITS.md`, and the upstream `README.md` (Kerosene's).
