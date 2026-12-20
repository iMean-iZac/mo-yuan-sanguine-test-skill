# Mo Yuan Sanguine test skill

Test tools for the [Mo Yuan Sanguine](https://github.com/iMean-iZac/mo-yuan-sanguine) UE4SS mod
for **Phantom Blade Zero**, with a Claude skill so maintainers of the mod and its forks can run
test rounds the same way.

Releases: each one carries `mys-dev-tools-vX.Y.Z.zip`. Extract it into `<PBZ>\platform\steam\ue4ss\`,
next to `UE4SS.log`; check it with `Get-FileHash` against the release's `SHA256SUMS`.

In this repository:

- [`skills/mys-test-round-page/`](skills/mys-test-round-page/SKILL.md): the Claude skill and the
  page template for an in-game test round: one card per case, Pass / To confirm / Not pass, the
  UE4SS log sent as a file, and Copy results that gives the round's results file in the mod's
  results template v1 shape. Two examples in `examples/`.

- [`tools/watch-log/`](tools/watch-log/README.md): shows `UE4SS.log` live, in colour, while you
  play, and keeps following it when the game restarts.
- [`tools/md-view/`](tools/md-view/README.md): renders any Markdown file (a stage plan, a results
  file) as a clean page for reading, with left-aligned tables that wrap and stack on phones.
- [`theme/`](theme/THEME.md): the Sanguine Dusk theme every document uses (colour roles, fonts,
  figure shapes); `scripts/sync-theme.py` copies it into the page templates.

To install the skill in Claude Code: `/plugin marketplace add iMean-iZac/mo-yuan-sanguine-test-skill`,
then `/plugin install mys-test-round-page@mo-yuan-sanguine-test-skill`.

The PowerShell tools have [Pester](https://pester.dev/) tests in `tests/`, run by CI. To run
them locally: `Invoke-Pester ./tests` (Pester 5).

How the tools fit into testing is described in the mod's
[TESTING.md](https://github.com/iMean-iZac/mo-yuan-sanguine/blob/master/docs/TESTING.md).

## Licence

[MIT](LICENSE).
