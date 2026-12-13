# Mo Yuan Sanguine test skill

Test tools for the [Mo Yuan Sanguine](https://github.com/iMean-iZac/mo-yuan-sanguine) UE4SS mod
for **Phantom Blade Zero**, with a Claude skill so maintainers of the mod and its forks can run
test rounds the same way.

Work in progress: nothing is released yet. The planned tools are:

- a live log watcher for `UE4SS.log`;
- an interactive test page for each in-game test round;
- a skill that builds a round's test page from a stage plan.

Already here:

- [`tools/md-view/`](tools/md-view/README.md): renders any Markdown file (a stage plan, a results
  file) as a clean page for reading, with left-aligned tables that wrap and stack on phones.

How the tools fit into testing is described in the mod's
[TESTING.md](https://github.com/iMean-iZac/mo-yuan-sanguine/blob/master/docs/TESTING.md).

## Licence

[MIT](LICENSE).
