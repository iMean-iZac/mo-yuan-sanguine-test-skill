---
name: mys-test-round-page
description: Build and publish the interactive in-game test page for a Mo Yuan Sanguine (UE4SS Lua mod for Phantom Blade Zero) test round, then record the results. Use whenever a dev build of the mod needs an in-game round.
license: MIT
---

# Mo Yuan Sanguine test round page

Each in-game test round of the Mo Yuan Sanguine mod is one interactive page: one card per test case, with steps, pass criteria and a verdict, then a Send section that gives the results as a Markdown file in the shape of the mod's results template v1 (`docs/testing/results/TEMPLATE.md`). Read the mod's `docs/TESTING.md` first: its Lexicon (Reload, Relaunch, tempered, Milestones) is the vocabulary of every page.

For a PBZModLoader (TypeScript) mod, use `pbz-test-round-page` instead: paths, log and rules differ.

## 1. Copy the template

Start from [assets/template.html](assets/template.html): one self-contained HTML file, no build step. Copy it to the round's own file, for example `stage-<ID>/run<N>-test-page.html`, in the working folder. The page's colours and fonts come from the Sanguine Dusk theme (`theme/THEME.md`): the block between `/* THEME sanguine-dusk BEGIN */` and `/* THEME END */` is a copy of `theme/sanguine-dusk.css`; never edit it by hand. Change only what is marked `EDIT`:

- The `<title>` and the `claude:search` meta in `<head>`.
- The lexicon rows of the rules table (`<tr><th>term</th><td>definition</td></tr>`): keep **Reload**, **Relaunch** and **Live log** as they are; keep **Probe key** for probe builds, drop it otherwise, and add a term only when the round uses it. The round's own rules are not written here: they come from `RULES` below.
- The round data block in the script:
  - `STAGE`: `{id, name, type}`. `type` is `Probe`, `Feature` or `Tooling`; `Probe` adds `-Probe` to the watch-log command shown in the rules.
  - `RUN`: the run number. The log goes up as `stage-<id>-<name>-run<N>-UE4SS.log`, the results file is `<date>-<id>-run<N>.md`, and the page keeps its ticks under its own key, so an old run never leaks into a new one.
  - `BUILD`: the dev build tag, for example `1.0.0+stage-2.1.2.r3`.
  - `SUB`: one or two sentences under the title: what changed since the last run, what the round checks.
  - `TESTED` and `LOOKING`: the results file's **Tested** and **Looking for** lines.
  - `SETUP`: the versions the tester confirms or corrects (game build, UE4SS, Mods Menu, Bridge). Fill in what you know from the last run.
  - `SAVE_TYPES`: the known save types, shown as badges on the right of the Round setup box (default `['NG', 'NG+', 'Untempered', 'Tempered', 'Upgrades unlocked', 'Any save']`, taken from the save words in the mod's `docs/TESTING.md` and the saves used in past rounds). Every badge starts off; the tester clicks the ones that fit, and several can be on. The results write the badges that are on, in list order (`NG, Untempered`), or `not given` when none is on. Details of the save go in Save context.
  - `TOGGLE`: the `SETUP` fields that carry an enabled / disabled toggle (enabled by default), for example `['Damage Lab']`. The results read `1.0.1, enabled` or `1.0.1, disabled`.
  - `WATCH`: the feature domains the round watches, for example `['damage']`. It adds `-Watch damage` to the watch-log command (watch-log 0.4.0 or later) and a legend to the Live log entry: each watched domain in its colour, other feature lines white. Domains: `weapons`, `tempering`, `moyuan`, `damage`; `load`, `menu`, `save` and `probe` are common to every round and are never watched. Keep `WATCH = []` for a mod build that writes no domain tags, or when no feature is under test.
  - `RULES`: the round's rules, `[label, text]` rows shown under the lexicon in the same two-column table (on phones each label sits above its text). Same inline markup as `CASES`. Keep `['Never save the game', ...]` first, then **Setup**, and when useful **Goal**, **If the game crashes**, **Not in this round** and **Assumed, not checked yet**; add any row the round needs (for example **Loads**, **How it is read**). One row per idea: a row that grows past two or three lines is two rules.
  - `CASES`: `{id, t, steps:[...], pass:[...], dmg?:[keys]}`. Inline markup: `{i:...}` an input (blue key-cap), `{c:...}` a command to copy (its own wrapping block with a copy button), `{l:...}` a log line to find (green mono), `{n:...}` a line that must not appear (red, struck through), `{b:...}` bold. Put a command meant to be copied last in its step, in its own `{c:...}`, with no full stop after it. The last case tells the tester to paste `UE4SS.log` into the log box, mark the cases, and press Send to Claude: a case checked only after sending (such as Clear this round) is left for the tester to report in the thread.
  - `SHEET`: keep `SHEET = []`. Damage is read from the mod's `hit` lines in `UE4SS.log` (the mod's `docs/TESTING.md`, Damage bench). The hand-written sheet (`[key, caseId, label, scale]`, line format `[X] Dmg Instances ([Y] Hits) = [Z] dmg`) is the TypeScript version's and stays only until the hit-line sheet is decided.
  - `FIGURES`: pictures shown above a case, `{before, title, src, alt, caption, srcDark}`, for example the damage bench inputs above the bench case. Each picture is framed and numbered in page order, with the caption under it as **Figure N.** (theme/THEME.md). `srcDark` is an optional dark version of the picture, shown in the dark theme; without it the picture is dimmed there so it does not glare. Publish the pictures with the page.
  - `FILE_HINT`: an optional line shown above the Files box, saying which files the round wants and where to find them, for example `'Add a screenshot of anything odd on screen. If the game crashes, attach its crash dump (.dmp) in the thread.'`. Keep `''` for no line.

Everything else stays as it is: the "Rules and words used" card (open by default, a collapse arrow like the cases), collapsible cards with a status icon, Pass / To confirm / Not pass, per-line ticks, notes, Round setup (the version fields on the left, the Save type badges on the right after a line; on phones the badges sit below the fields), Save context (two columns split by a line: As in run and Slot, then NG+ level and Bell point | Tempering, then Weapons equipped Slot 1 and Slot 2; the results file still names the slot row "Name / slot"; an empty field reads "not given"), Round notes, the UE4SS log box, the Files box (see below), and the buttons Send to Claude (a send icon followed by "To Claude"), Copy results and Copy log (a copy icon followed by "Results" or "Log"; every button label starts with a capital letter), Next case (a right arrow after the words), and Clear this round (a bin icon alone on a filled red button, at the right end of the row).

[examples/](examples/) has a probe round (no damage) and a damage round.

## 2. Check it before publishing

Open the page headless (for example with Playwright): no page errors; mark a case Pass and another To confirm with a note, tick a line, fold a card, fill the Round setup, press Copy results and read the Markdown it gives; reload and check the marks are kept. Take screenshots in light, dark and at phone width, and look at them.

## 3. Publish

1. Publish the file as an artifact (`index.html`, plus any `FIGURES` picture) titled like the page, with the icon `checklist`.
2. Declare the capabilities `{"comments": {}, "assets": {}}` on it. Send to Claude needs comments; the log file needs assets (without it the page still sends and says the log was not attached).
3. Post one message with the dev zip, the page link, and the watch-log command, and ask the tester to run the round.

Without artifacts, give the tester the HTML file: Copy results still works, and they paste the Markdown back.

## 4. When results arrive

Send to Claude posts the results as a comment, which wakes the session that owns the page. A comment holds at most 4 KiB: the pasted log always goes up as a text asset named in the comment (`UE4SS log file: <name> (asset <id>)`), and results too long for a comment go up as `<date>-<id>-run<N>.md` the same way. Read them with `read_asset`.

Then, in the mod repository:

1. Save the results as `docs/testing/results/<date>-<id>-run<N>.md`. Never edit an old results file.
2. Fill the **Evidence (log lines)** column from the log, case by case: the page leaves it empty.
3. Turn the "Not ticked" notes and the round notes into **Hypotheses** rows when they raise a doubt.
4. Leave out anything private: the tester's name and their install path (write `<GAME>`).

Answer the comment briefly, then carry on in the conversation.

## Live log

The page's rules tell the tester to run `watch-log.ps1` in `PBZ\platform\steam\ue4ss\`. It comes from this repository's releases: `mys-dev-tools-vX.Y.Z.zip`, extracted into that folder, next to `UE4SS.log` (check it against the release's `SHA256SUMS`). Its first line names its version; when a round needs a newer one, say so in the Live log entry. It shows the mod's lines in colour and follows the new `UE4SS.log` that UE4SS starts at each launch. With `-Probe`, each save load starts with a `NEW SAVE LOADED` line. With `-Watch <domains>` (0.4.0 or later), the round's feature lines get their own colour and lines of other features turn white, so this round's lines stand out from earlier rounds' (the mod writes a domain tag after the level: `[info] [damage] hit ...`).

## Files box

The Files box sits after the UE4SS log box. The tester adds files with **Add files** or by dropping them on the box. Each row shows the name, the size, one status (**Ready**, **Sent**, **Failed**, **Send in the thread**, **Too big: send in the thread**) and a remove button.

- **Send to Claude** uploads the Ready files through the page's `assets` capability, then posts the results. The results gain a `## Files` part: each sent file with its asset id, then the files to attach in the thread. Copy results writes the same part.
- The page stores only pictures, videos, PDF and text files, up to 32 MiB each (the platform's limit). `.log`, `.txt`, `.ini`, `.xml`, `.json`, `.csv` and `.md` go up as plain text. Crash dumps (`.dmp`), `.zip`, save files and anything over 32 MiB are never uploaded: they are listed under **Attach in the thread**, and the tester attaches them in the project thread.
- Picked files live in the open page only: a reload empties the list of files not sent yet. Sent files are kept with the round (name, size, asset id). Removing a sent file from the list does not delete it from the page's storage. **Clear this round** empties the list.
- Uploads need the `assets` capability, which only the page owner and editors get. Without it the Files box is hidden.
- The page never opens or shows an uploaded file: only its name and size.
