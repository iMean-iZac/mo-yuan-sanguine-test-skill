# Changelog

All notable changes to these tools are listed here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and versions follow
[Semantic Versioning](https://semver.org/). Each release on GitHub carries `mys-dev-tools-vX.Y.Z.zip` and its
`SHA256SUMS`.

## [Unreleased]

### Added

- Round page: a Files box after the UE4SS log box (Add files or drop, one status per file, remove button). Send to Claude uploads pictures, videos, PDF and text files up to 32 MiB each and lists their asset ids; crash dumps (.dmp), .zip, save files and bigger files are listed under "Attach in the thread". Copy results adds a `## Files` part. New optional `FILE_HINT` line in the EDIT block.

### Changed

- Round page: the Save type box is now a row of badges (`SAVE_TYPES` in the EDIT block), all off at first, on the right of the Round setup box; the tester clicks the ones that fit.
- Test round page template: the rules band is one two-column table (bold label, text, thin row lines).
  The lexicon (Reload, Relaunch, Live log, Probe key) is its first rows; the round's own rules follow
  from a new `RULES` list in the EDIT block (`[label, text]` rows, same markup as `CASES`), replacing
  the single dense paragraph. On phones each label sits above its text. The table sits in a "Rules and words used"
  card with a collapse arrow, like a case card; open or closed is kept with the round.
- Every card header (rules and cases) uses the light green of the page subtitle, with dark green text
  (replaced by the Sanguine Dusk card head below).
- Sanguine Dusk theme for every document (`theme/sanguine-dusk.css`, roles and rules in `theme/THEME.md`):
  warm paper, wine header band, copper accent, one meaning per colour (red = danger or Not pass only,
  amber = waits on you or To confirm only). Headings in ZCOOL XiaoWei, text in Inter, code and log lines
  in JetBrains Mono. The test round page template, its examples and md-view use it; each page keeps a copy
  that `scripts/sync-theme.py` writes and CI checks.
- md-view: Ember (bold) becomes the theme accent and Amber (links) the theme link colour; version tags
  keep their blue. Charts get the theme colours, ZCOOL XiaoWei labels and shapes by meaning (circle = start
  or done, diamond = waits on you, rounded box = step, dashed pill = stop), open chevron arrows and curved
  links; standard `classDef` lines switch to dark values in dark mode. Charts and pictures are framed and
  numbered ("Figure N.", caption from `%% caption:` or the alt text).
- Test round page: `FIGURES` pictures are framed and numbered ("Figure N.").

No change to watch-log, so no release.

## [0.4.0] - 2026-12-19

### Added

- `watch-log.ps1 -Watch <domains>`: colours your mod's lines by the domain tag the mod writes after the
  level (`[info] [damage] hit ...`). Watched feature domains get their own colour (weapons Blue,
  tempering Magenta, moyuan DarkCyan, damage Green; others DarkGreen, then DarkMagenta); other feature
  lines turn white; the common domains (load, menu, save, probe), `[warn]`, `[error]`, start and Bridge
  lines keep their colours. A legend line lists the watched domains. Without `-Watch`, or on an
  untagged build, nothing changes.
- Test round page template: `WATCH` in the EDIT block; the Live log command adds `-Watch` and the
  lexicon shows the colour of each watched domain.
- Test round page template: `{c:...}` marks a command to copy. It shows in its own block, wraps between
  words only, and has a copy button; the Live log command gets one too.

### Changed

- Start, `-Probe` save-load and `$ModRules` matching read the message after the domain tag, so they
  work on tagged and untagged builds.

## [0.3.0] - 2026-12-19

The first release, with everything from 0.1.0 and 0.2.0.

### Added

- The release: `mys-dev-tools-v0.3.0.zip`, laid out to be extracted into `<PBZ>\platform\steam\ue4ss\`
  (`watch-log.ps1` only, so nothing else lands in that folder), and `SHA256SUMS`. The zip is reproducible: the same files always give
  the same hash (checked in CI).
- `watch-log.ps1` prints its version on its first line.
- `skills/mys-test-round-page/`: the Claude skill (`SKILL.md`) and the test round page template for the mod's
  in-game rounds, from the 2.1.2 round 3 page. Round data in one EDIT block (`STAGE`, `RUN`, `BUILD`, `SUB`,
  `TESTED`, `LOOKING`, `SETUP`, `CASES`, `SHEET`); Round setup and Save context boxes; Copy results gives
  Markdown in the results template v1 shape. From the 2.1.3 pages: the rules as a two-column lexicon, Save context
  as fields (As in run, Name / slot, NG+ level, Tempering, Bell point, Weapons equipped), a wide Save type box,
  enabled / disabled toggles on setup fields (`TOGGLE`), pictures above a case (`FIGURES`). Examples: a probe
  round and a damage round (damage line format not final: damage is read from the mod's hit lines).
- `.claude-plugin/marketplace.json`, so the skill installs from this repository.

### Fixed

- The UE4SS log file name now comes from the round data (the round 3 page sent `...-r2-UE4SS.log`).
- The watch-log command in the rules wraps on narrow screens.

## [0.2.0] - not released on its own

### Added

- `watch-log.ps1 -Probe`: a dark green `NEW SAVE LOADED` line across the window before each save load (the
  mod's `[debug] hook ClientRestart` probe line), so each save's lines form their own section.

## [0.1.0] - not released on its own

### Added

- `tools/watch-log/watch-log.ps1`: shows `UE4SS.log` live, in colour, and keeps following it when
  the game restarts. Options `-Mod`, `-Path`, `-OnlyMod`, `-Compact`, `-Tail` and `-Highlight`.
- Pester tests for the watcher's colour rules, run by CI.
- `tools/md-view/`: renders a Markdown file as a page for reading (pull requests 2 and 3).
