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
- Menu texts for both options in all 10 languages.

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

The tested binary for this change was cross-compiled with mingw-w64 (GCC). The original
`build.py` (llvm-mingw) should work too but was not run for this fork.
