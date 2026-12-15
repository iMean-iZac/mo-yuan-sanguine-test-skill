# Changelog

All notable changes to these tools are listed here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and versions follow
[Semantic Versioning](https://semver.org/). Nothing is released as a tag yet.

## [0.3.0] - unreleased

### Added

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

## [0.2.0] - unreleased

### Added

- `watch-log.ps1 -Probe`: a dark green `NEW SAVE LOADED` line across the window before each save load (the
  mod's `[debug] hook ClientRestart` probe line), so each save's lines form their own section.

## [0.1.0] - unreleased

### Added

- `tools/watch-log/watch-log.ps1`: shows `UE4SS.log` live, in colour, and keeps following it when
  the game restarts. Options `-Mod`, `-Path`, `-OnlyMod`, `-Compact`, `-Tail` and `-Highlight`.
- Pester tests for the watcher's colour rules, run by CI.
- `tools/md-view/`: renders a Markdown file as a page for reading (pull requests 2 and 3).
