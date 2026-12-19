# watch-log

Shows UE4SS's log, `UE4SS.log`, live and in colour while you play, so a test round shows the mod's
lines the moment they are written. It keeps following the log when the game restarts.

## Install

1. Put `watch-log.ps1` in the game's `ue4ss` folder, next to `UE4SS.log`. For Phantom Blade Zero
   on Steam: `PBZ\platform\steam\ue4ss\`. Never put it inside `Mods\`.
2. Open PowerShell in that folder. If Windows later says the script "is not digitally signed" (a
   file from a downloaded zip carries an internet mark), run once:

   ```powershell
   Unblock-File .\watch-log.ps1
   ```

## Run

```powershell
powershell -ExecutionPolicy Bypass -File .\watch-log.ps1
```

Leave the window open while you play. Press Ctrl+C to stop. It works with Windows PowerShell 5.1
and PowerShell 7.

| Option | What it does |
| --- | --- |
| `-Mod <name>` | The mod whose lines get colours, as its folder name in `Mods\`. Default `MoYuanSanguine`. A fork sets its own. A yellow warning lists the folders when the name matches none. |
| `-Path <file>` | The log to follow. Default `UE4SS.log` next to the script. |
| `-OnlyMod` | Hides UE4SS, engine and other mods' lines; keeps your mod's lines, its starting line and the Bridge lines. |
| `-Compact` | Shorter lines: only the time is kept from the date, and your mod's `[Lua] [<name>]` prefix is hidden. Without it, lines show exactly as in the file. |
| `-Probe` | For probe rounds: a dark green line across the window, with NEW SAVE LOADED centred in it, just before each save load, so each save's lines form their own section. |
| `-Watch <domains>` | For rounds on one feature: your mod's lines of the watched domains get their own colour, other feature lines turn white. For example `-Watch damage` or `-Watch damage,tempering`. See [Domains (-Watch)](#domains--watch). |
| `-Tail <n>` | How many existing lines to show first. Default 40; `0` shows only new lines. |
| `-Highlight 'a','b'` | Marks these words black on yellow. |

With `-Compact`, `[2026-12-14 16:59:39.3203719] [Lua] [MoYuanSanguine] [info] start ...` shows as
`16:59:39.320 [info] start ...`.

## Colours

| Line | Colour |
| --- | --- |
| Your mod's start line (`[info] start ...`) and UE4SS's `Mod '<name>' has enabled.txt, starting mod.` | White on dark blue |
| Mods Menu UE4SS Bridge lines (`[Lua] [PBZModsMenuBridge]` and its starting line) | White on dark magenta |
| Your mod's `[error]` lines | Red |
| Your mod's `[warn]` lines | Yellow |
| Your mod's `[info]` lines | Cyan |
| Your mod's `[debug]` lines | Gray |
| The "new log" bar after a game restart | Black on dark yellow |
| Words given with `-Highlight` | Black on yellow |
| Everything else (UE4SS, the engine, other mods) | Dark gray |
| With `-Probe`: a `NEW SAVE LOADED` line before each save load | White on dark green, across the window |

Only the level tags of your mod's own lines count: an engine line such as
`FArchiveState::ArIsError = 0x29` stays dark gray. A line with no timestamp continues the line
before it (a line break inside one log call): it is indented and keeps that line's colour.

To give some of your mod's lines their own colour, add rows to the `$ModRules` table at the top of
the script. Each row is a regex on the message (after `[level] `) and a console colour; it replaces
the colour of `[info]` and `[debug]` lines, while `[warn]` and `[error]` keep theirs.

## Domains (-Watch)

From stage 2.2.1d on, the mod writes a domain tag after the level of each line:
`[info] [damage] hit 110 ...`. A round that tests one feature names its domains with `-Watch`, so
this round's lines stand out from the lines of features tested in earlier rounds.

| Tag | Kind | Lines (examples) | Colour with `-Watch` |
| --- | --- | --- | --- |
| `load` | common | start, paths, config.json created or found, bridge folder found, hook ClientRestart registered, ... watch on, hit log on | as without `-Watch` |
| `menu` | common | events, config.json now, probe keys | as without `-Watch` |
| `save` | common | hook ClientRestart (a save load), save-context, values game instance, values backpack, main weapons | as without `-Watch` |
| `probe` | common | probe key F7, probe now, damage read, hits status, save class ... not found | as without `-Watch` |
| `weapons` | feature | config `<weapon>`, loaded configs | Blue when watched, White otherwise |
| `tempering` | feature | tempering Tang bAlreadySnapSoul, main weapon key=... | Magenta when watched, White otherwise |
| `moyuan` | feature | character seen, Mo Yuan scan | DarkCyan when watched, White otherwise |
| `damage` | feature | damage config, multipliers and power, player stats, weapon info, dummy, series start, hit | Green when watched, White otherwise |

- Common domains are shared by every round: they keep the level colours (cyan `[info]`, gray
  `[debug]`), watched or not.
- A watched domain that is not in the table (a feature added later) takes DarkGreen, then
  DarkMagenta. Add it to the `$Domains` table at the top of the script to give it a fixed colour.
- `[warn]` stays yellow and `[error]` red in every domain. Start lines, Bridge lines and the
  `-Probe` bar do not change.
- Without `-Watch`, or with a mod build that writes no tags, colours are the same as in 0.3.0.
  `$ModRules` rows still apply to lines that `-Watch` does not colour.
- The second line of the window lists the watched domains in their colours.
- `-Compact` keeps the tag, so you can still read each line's domain.

## Save loads (-Probe)

During probe stages, the mod logs `[debug] hook ClientRestart ... state <id>` each time a save is
loaded. With `-Probe`, the watcher prints a dark green `NEW SAVE LOADED` line just before that line, so the
lines of each save are easy to keep apart. The main menu, the start-up line
`hook ClientRestart registered` and a Ctrl+F7 `probe now` never get one. The markers are the
`$SaveLoadMarkers` table at the top of the script; change it if the mod logs save loads differently.

## Game restarts

UE4SS may start a new `UE4SS.log` at each game start or add to the old one. The watcher handles
both: a new or emptied file prints a "new log" bar and is followed from its first line; a file that
only grows is read on. The file is opened read-only and shared, so the game keeps writing it.

## Tests

`tests/watch-log.Tests.ps1` checks the colour rules, `-OnlyMod`, `-Compact`, `-Probe` and `-Watch` with
[Pester](https://pester.dev/) 5, on lines from real `UE4SS.log` files (the `-Watch` ones with the domain tags added) whose install path is replaced
by `<GAME>`. Run `Invoke-Pester ./tests` from the repository root.
