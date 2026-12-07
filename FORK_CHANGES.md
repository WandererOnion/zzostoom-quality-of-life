# Changes in this fork

Based on zzostoom Quality of Life **1.2.0** (commit `609c5b9`) by zzostoom:
https://github.com/EneSuckSoi/zzostoom-quality-of-life

This fork is unofficial. All credit for the mod goes to the original author; the original
`LICENSE` and `THIRD_PARTY_NOTICES.txt` are unchanged.

## Added

- **Hide the buff list while a menu is open** (Combat HUD tab, Buffs; `[hud] buffs_hide_in_menus`,
  default on). The buff list is not drawn while the start menu, equipment, inventory, grace menu,
  NPC dialogue, shop or the full map is open, so it no longer covers them.
- **Write detailed run log** (Settings tab, Menu; `[hud] log_menu_state`, default off). Writes every
  change of the menu-open state to `zzostoom_qol.log`. Only needed to report a menu that does not
  hide the buff list.
- **Window transparency** slider (Settings tab, Menu; `[menu] window_transparency`, 0-100 %, default
  50). Makes the menu window background see-through; text and widgets stay opaque.
- **Combat HUD is now the first tab**, before Camera.
- **One config file.** The menu window's position and size are saved in `zzostoom_qol.ini`
  (`[window] x, y, w, h`) instead of the separate `zzostoom_qol_layout.ini`, which is no longer
  created or read. If an old `zzostoom_qol_layout.ini` exists and `zzostoom_qol.ini` has no
  `[window]` section yet, the old position is imported once; the old file can then be deleted.
- Menu texts for the new options in all 10 languages.

## How the menu state is detected

`game::MenuOpen()` reads two bytes of the game's `CSMenuManImp` object: `+0x1C` (menus) and
`+0x1D` (full map, quit dialog). Any non-zero value counts as "a menu is open". Observed on
eldenring.exe 2.7.2.0:

| State | +0x1C | +0x1D |
|---|---|---|
| no menu | 00 | 00 |
| start menu | 10 | 00 |
| equipment | 11 | 00 |
| inventory | 50 | 00 |
| full map | 00 | 01 |

These offsets were found by watching the object in-game and may change with a game update.

## Not covered

Death screen, item pickup prompts and loading screens are not detected; the buff list stays
visible there. Enemy bars, focus bar and your own poise bar are not hidden in menus.

## Building

- **GitHub Actions** (`.github/workflows/build.yml`): every push to `hide-buff-in-menus` or `main`, or a
  manual run (Actions tab -> Build DLL -> Run workflow), builds the DLL with `tools/build_linux.sh`
  (mingw-w64 GCC). The zip with the DLL, LICENSE, THIRD_PARTY_NOTICES.txt and a NOTICE is an
  artifact at the bottom of the run page.
- The original `build.py` (llvm-mingw, Windows) is unchanged but was not run for this fork.
