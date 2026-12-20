# Sanguine Dusk theme

One look for every document the project makes: test round pages, md-view pages (plans, findings,
results) and their charts. Ink on warm paper, a wine-red header band, copper for emphasis, gold only
for what waits on you, red only for trouble. iMean-iZac chose it on 2026-12-20 (step 2.2.1f).

- **Source of truth:** [`sanguine-dusk.css`](sanguine-dusk.css). Pages are single files, so each one keeps a
  copy of it between `/* THEME sanguine-dusk BEGIN */` and `/* THEME END */`, first thing in its `<style>`.
- **Changing the theme:** edit `sanguine-dusk.css` only, then run `python3 scripts/sync-theme.py`. CI runs
  `scripts/sync-theme.py --check` and fails when a copy differs.
- Pages that use it: the test round page template and its examples (`skills/mys-test-round-page/`) and
  the md-view page (`tools/md-view/template.html`).

## Colour roles

Every colour has one role. A page never picks a hex value of its own: it uses the role.

| Role | CSS variable | Light | Dark | Used for |
| :--- | :--- | :--- | :--- | :--- |
| Background | `--bg` | `#f8f3ef` | `#120c0c` | The page behind the cards |
| Surface | `--surface` | `#fffaf7` | `#1b1212` | Cards, tables, charts, inputs |
| Ink | `--ink` | `#241414` | `#f1e4df` | Text |
| Mute | `--mute` | `#75605b` | `#b09a94` | Secondary text, labels, chart arrows |
| Line | `--line` | `#e6d6d0` | `#352424` | Borders and row lines |
| Header | `--header` | `#4a0d14` | `#2a080c` | Page header band, case ID badges |
| Header text | `--header-text` | `#fbeee8` | `#fbeee8` | Text on the header band |
| Header subtitle | `--header-sub` | `#e0a07a` | `#e0a07a` | Subtitle and counts on the header band |
| Card head | `--card-head` | `#f3dfd6` | `#2b1a1a` | Card headers, table headers, code spans |
| Accent | `--accent` | `#b4552b` | `#f08a5d` | Emphasis: bold words, workflow references, the main button, h2 rule |
| Link | `--link` | `#9c3b1c` | `#f2a07b` | Links only (underlined, italic) |
| Input | `--input` | `#2f4f78` | `#a4c3ea` | What the tester presses or sets, commands to copy |
| Log | `--log` | `#355e3b` | `#a6d6ad` | Log lines to find |
| Pass | `--pass` | `#2e6e3f` | `#82cc94` | Pass, done |
| Confirm | `--confirm` | `#a5660a` | `#f0b65a` | To confirm, waits on you |
| Fail | `--fail` | `#b3141c` | `#ff7a7a` | Not pass, danger, forbidden log lines, stop |
| Step stroke | `--step` | `#4a0d14` | `#f08a5d` | Border of an ordinary step in a figure |

Soft backgrounds are mixed from these: `--input-bg`, `--log-bg`, `--fail-bg`. The header band is dark
in both themes, so things drawn on it (the progress strip) use the dark values of Pass, Confirm and Fail.

**Chart colours**, in this order, for categories inside one chart (each chart names them in a legend or
caption): `--chart-1` `#4a0d14`, `--chart-2` `#b4552b`, `--chart-3` `#d9a441`, `--chart-4` `#6a5a7a`,
`--chart-5` `#2e6e3f`.

### One meaning per colour

- **Red** (Fail) means danger or Not pass, and nothing else. Never use it for decoration or emphasis.
- **Amber** (Confirm) means To confirm or waits on you (iMean-iZac), and nothing else.
- **Green** (Pass) means Pass or done.
- **Links** have their own colour (Link) and are underlined, so they never read as emphasis.
- **Emphasis** is the Accent (copper). Version tags in md-view keep their own blue badge.

## Type

| Part | Font | Variable | Size |
| :--- | :--- | :--- | :--- |
| Page title | ZCOOL XiaoWei | `--font-head` | 28 px (`--fs-title`) |
| Section and card titles | ZCOOL XiaoWei | `--font-head` | 19 px (`--fs-section`) |
| Text | Inter | `--font-text` | 15 px (`--fs-text`) |
| Tables and captions | Inter | `--font-text` | 13 px (`--fs-small`) |
| Code, commands and log lines | JetBrains Mono | `--font-code` | 13 px (`--fs-code`) |
| Chart labels | ZCOOL XiaoWei | (Mermaid setting in md-view) | 16 px |

ZCOOL XiaoWei has one weight (400): titles are never bold. The three fonts come from one Google Fonts
`@import` at the top of the theme; without the network, pages fall back to system fonts.

## Figures

Every picture and chart sits in a thin frame (1 px Line border, 8 px corners) with a caption under it
that starts with **Figure N.** (numbered in page order). In md-view a chart's caption is its
`%% caption: ...` line and a picture's caption is its alt text; on round pages it is the `FIGURES` caption.

In the dark theme a picture is dimmed (brightness 78 %) so a light picture does not glare. A page that has
a dark version of the picture shows that one instead (round pages: `srcDark` in `FIGURES`) and the dimming
is skipped (`class="dark-ready"`). md-view charts are drawn in the page's theme and need neither.

Charts use **shape by meaning** (S3). The shape tells the meaning, the colour confirms it, so a chart still
reads in black and white:

| Meaning | Shape | Mermaid | Standard class |
| :--- | :--- | :--- | :--- |
| Start or done | Circle | `A(("text"))` | `done` |
| Waits on iMean-iZac | Diamond with rounded corners | `B{"text"}` | `you` |
| Step | Rounded box | `C("text")` | `step` (the default look) |
| Stop | Dashed pill | `D(["text"])` | `stop` |

Strokes are 1.8 px, arrows are open chevrons, and links curve where they turn.

**Layout (iMean-iZac's rule, 2026-12-20):**

- Charts read **left to right**: write `flowchart LR`, never `TD` or `TB`.
- A chart made of several groups (phases, subgraphs, parallel tracks merged into one picture) is split
  into **one chart per group**, each with its own "Figure N." caption. Where one group leads to the next,
  the last node of a chart is repeated as the first node of the next one, so the reader can follow on.

### Standard classDef lines

Paste the lines a chart needs at the end of its Mermaid block (light values). md-view swaps them for
the dark values in dark mode, and adds any standard class a chart uses without defining it.

```
classDef you fill:#f3dfd6,stroke:#a5660a,color:#241414
classDef step fill:#fffaf7,stroke:#4a0d14,color:#241414
classDef done fill:#fffaf7,stroke:#2e6e3f,color:#241414
classDef stop fill:#fffaf7,stroke:#b3141c,color:#241414,stroke-dasharray:6 4
classDef probe fill:#fffaf7,stroke:#6a5a7a,color:#241414
classDef feature fill:#fffaf7,stroke:#b4552b,color:#241414
classDef tooling fill:#fffaf7,stroke:#d9a441,color:#241414
classDef design fill:#fffaf7,stroke:#4a0d14,color:#241414
classDef release fill:#fffaf7,stroke:#2e6e3f,color:#241414
```

The stage types (`probe`, `feature`, `tooling`, `design`, `release`) use the chart colours as borders;
they name a category only, so a chart that uses them says so in its caption.

## Not covered by the theme

- **watch-log**: a console shows only its 16 colours, so watch-log keeps its own colours.
- **Chat cards** (breadcrumb, status, orange callout): they follow the chat app's colours.
- Pages made for past rounds are not redone.
- The mod repository's own documents: they are the mod's to change.
