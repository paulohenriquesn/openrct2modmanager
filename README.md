# OpenRCT2 Mod Manager (unofficial)

A mod manager for [OpenRCT2](https://github.com/OpenRCT2/OpenRCT2), plus its first mod, **Rides+**: profit per
hour, prices and bulk price changes right in the rides window.

> **Unofficial.** Not affiliated with or endorsed by the OpenRCT2 team. RollerCoaster Tycoon is a trademark of
> its respective owners. This project contains no game files: you still need your own copy of RollerCoaster
> Tycoon 2, exactly as with any OpenRCT2 install.

## Features

### Mods window

A new **wrench button** in the top toolbar, right after the map button, opens the Mods window:

```
 Mods                                                    [x]
 +-------------------------------------------------------+
 | Built-in mods                                         |
 |  [x] Rides+: profit per hour, price and bulk pricing  |
 | Plugins (plugin folder)                               |
 |  [x] My Plugin 1.2                                    |
 |  [ ] old-plugin.js                                    |
 +-------------------------------------------------------+
  Tick the box to turn a mod on or off. Hover over a
  mod to see what it does.
 [Open plugin folder]                  Mod Manager v1.0.0
```

- Lists the built-in mods and every `.js` plugin in your OpenRCT2 `plugin` folder.
- Tick or untick to turn them on or off. No restart needed.
- Turning a plugin off renames it to `.js.disabled` (OpenRCT2 does not load those) and unloads it at once.
  Turning it on renames it back and starts it. Plugins can't be switched during a multiplayer game.
- **Open plugin folder** opens `Documents\OpenRCT2\plugin`.

### Rides+ (the first mod)

Adds to the rides window (all three tabs: rides, shops and stalls, toilets and information kiosks):

```
 Rides                                                               [x]
  [ ] Ride name           Status          v   Profit/h      Price v
  [x] Boat Hire 1         8 people on ride    £253.60       £2.50
  [x] Spiral Slide 1      1 person on ride    -£12.30       £2.50
  [ ] Ferris Wheel 1      4 people on ride    £96.10        £1.20
  [x] Merry-Go-Round 1    Closed              -             £2.50
  [Select all]  New price: [ £2.50   - + ]  [Apply to 3]
  Number of rides: 4                            Price applied to 3
```

- **Profit/h** column (red when the ride loses money) and **Price** column. Click either header to sort.
- A **checkbox on every row** and a **Select all** button (it respects the search box).
- **New price**: the `-` and `+` buttons move one game price step, or click the value and type it.
- **Apply to N** sets that price on every ticked ride at once.
- Rides without a price of their own show `-` and are skipped: attractions when the park charges only for
  entry, cash machines and first aid. For shops and stalls the price is the one of the main item.
- Turn Rides+ off in the Mods window and the rides window goes back to the original layout immediately.

### Languages

The mod manager and Rides+ are translated to **English** and **Brazilian Portuguese**. Other languages fall
back to English, like the rest of OpenRCT2.

## Install (Windows x64)

This build is for **OpenRCT2 v0.5.7** only.

1. Download `OpenRCT2-v0.5.7-windows-portable-x64.zip` from the official
   [OpenRCT2 v0.5.7 release](https://github.com/OpenRCT2/OpenRCT2/releases/tag/v0.5.7) and extract it to a new
   folder, for example `C:\Games\OpenRCT2-modmanager`.
2. Download the zip from this project's [Releases](https://github.com/paulohenriquesn/openrct2modmanager/releases)
   and extract it **into the same folder**, replacing the files when asked. It replaces `openrct2.exe`,
   `openrct2.com` and the files in `data\language`.
3. Run `openrct2.exe`.

Using a separate folder keeps your official OpenRCT2 untouched. Saves, settings and plugins live in
`Documents\OpenRCT2` and are shared with any other OpenRCT2 v0.5.7 install. Parks saved with this build open in
the official v0.5.7 (the save format is unchanged).

The executable is not signed, so Windows SmartScreen may ask for confirmation the first time.

**Uninstall:** extract the official OpenRCT2 v0.5.7 zip over the folder again, or delete the folder.

## Build from source

Requirements: Windows, Git, PowerShell and Visual Studio 2022 with the **Desktop development with C++**
workload.

```powershell
git clone https://github.com/paulohenriquesn/openrct2modmanager
cd openrct2modmanager
.\scripts\build.ps1
```

The script clones OpenRCT2 v0.5.7, applies the files in `patches\`, downloads the prebuilt dependencies that
OpenRCT2 uses on Windows (SHA-256 checked), builds Release x64 and writes the release zip to `dist\`.

Other platforms: the patch is a plain source change, so it should apply to OpenRCT2 v0.5.7 and build with the
usual CMake setup, but only Windows has been tested.

## Making a mod

- **Plugin mods** are regular OpenRCT2 plugins (`.js`). Drop them in the plugin folder and they show up in the
  Mods window. No rebuild needed.
- **Built-in mods** are C++ changes inside OpenRCT2, for things plugins can't do, like adding columns to the
  rides window. Each one has an on/off flag in `config.ini` and reacts to it while the game runs.

See [docs/creating-mods.md](docs/creating-mods.md).

## What the patch changes

| Area | Files |
|---|---|
| Mods window | `src/openrct2-ui/windows/Mods.cpp` (new), `WindowManager.cpp`, `Windows.h`, `Theme.cpp`, `WindowClasses.h` |
| Toolbar button | `src/openrct2-ui/windows/TopToolbar.cpp` |
| Rides+ | `src/openrct2-ui/windows/RideList.cpp` |
| On/off flags | `src/openrct2/config/Config.h`, `Config.cpp` (section `[mods]` of `config.ini`) |
| Plugin rescan | `src/openrct2/scripting/ScriptEngine.cpp`, `ScriptEngine.h` |
| Console commands | `src/openrct2/interface/InteractiveConsole.cpp` (`open mods`, `open ride_list`, `screenshot`) |
| Version text | `src/openrct2/Version.h`, `Version.cpp` (" + Mod Manager v1.0.0") |
| Texts | `src/openrct2-ui/UiStringIds.h` (ids 7900-7949), `data/language/en-GB.txt`, `data/language/pt-BR.txt` |

## License and source code

OpenRCT2 is licensed under the [GNU GPL v3](LICENSE), and so is this project. The complete source code of the
binaries in Releases is OpenRCT2 v0.5.7 (commit `44472e4`) plus the patches in `patches/`;
`scripts/build.ps1` rebuilds the release zip from them.

## Credits

- [OpenRCT2](https://github.com/OpenRCT2/OpenRCT2) and all of its contributors, who made everything this
  builds on.
- Mod manager and Rides+ by [paulohenriquesn](https://github.com/paulohenriquesn).
