# Creating a mod

There are two kinds of mods. Pick the simplest one that can do the job.

## Plugin mods (no rebuild)

Any OpenRCT2 plugin (`.js` file) in `Documents\OpenRCT2\plugin` shows up in the Mods window, with the name and
version from its `registerPlugin` call. Unticking it renames the file to `.js.disabled` and unloads it;
ticking it renames it back and starts it.

The plugin API is the regular OpenRCT2 one (API version 124 in v0.5.7). Its reference is `openrct2.d.ts`, in
the OpenRCT2 folder. Plugins can open their own windows, add items to the map menu, read and change the park
through game actions, and much more. They can't add toolbar buttons or change the built-in windows: that is
what built-in mods are for.

## Built-in mods (C++)

A built-in mod is a change inside OpenRCT2 with an on/off flag that the Mods window controls. Rides+ is the
reference implementation (`src/openrct2-ui/windows/RideList.cpp`, everything marked `Mod Manager`).

1. **Flag.** Add a `bool` to `Config::Mods` in `src/openrct2/config/Config.h`, then read and write it in
   `ReadMods` and `WriteMods` in `src/openrct2/config/Config.cpp` (one key in the `[mods]` section of
   `config.ini`; default on).
2. **Registration.** Add a line to `kBuiltinMods` in `src/openrct2-ui/windows/Mods.cpp` with the name string,
   the description string and a pointer to the flag.
3. **Texts.** Add string ids to `src/openrct2-ui/UiStringIds.h` (range 7900-7949 is reserved for the mod
   manager; the next free id is 7928) and the texts to `data/language/en-GB.txt` (English, also the fallback of
   every other language) and `data/language/pt-BR.txt`.
4. **Behaviour.** Read `Config::Get().mods.<flag>` where the mod acts, every frame, so it can be switched on
   and off while the game runs. Rides+ does this in `RideListWindow::ModSyncEnabledState()`, resizes the window
   when the flag changes and hides its widgets when it is off.
5. **Build and test.** Run `.\scripts\build.ps1`. The in-game console (the `~` key) has `open mods`,
   `open ride_list` and `screenshot`, handy for checking windows quickly.

### Updating the patch

`scripts\build.ps1` leaves a patched OpenRCT2 checkout in `build\OpenRCT2-v0.5.7`. Change the code there, rebuild
with `.\scripts\build.ps1` (it reuses the checkout) and, when you are done, write the patch again:

```powershell
git -C build\OpenRCT2-v0.5.7 add -A
git -C build\OpenRCT2-v0.5.7 diff --cached > patches\0001-Add-an-unofficial-mod-manager-and-the-Rides-mod.patch
```

### Moving to a newer OpenRCT2

```powershell
.\scripts\build.ps1 -OpenRCT2Tag v0.5.8 -Clean
```

If the patch no longer applies, apply it by hand with `git apply --3way` in the new checkout, solve the
conflicts and write the patch again as above. Remember to point the install instructions to the matching
official release, since the game data must come from the same OpenRCT2 version.
