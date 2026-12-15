# Changelog

All notable changes to these tools are listed here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and versions follow
[Semantic Versioning](https://semver.org/). Nothing is released as a tag yet.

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
