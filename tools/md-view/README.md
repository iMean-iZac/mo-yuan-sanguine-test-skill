# md-view

Renders a Markdown document (a stage plan, FEATURES.md, a results file) as a clean HTML page for
reading: left-aligned tables that wrap long text and stack on phones, light and dark themes. The
Markdown file itself is not changed.

```
pip install markdown
python3 tools/md-view/md-view.py docs/FEATURES.md features.html --source "docs/FEATURES.md" \
  --link-base https://github.com/<owner>/<repo>/blob/master/docs
```

- `template.html` is the page: `{{TITLE}}`, `{{SOURCE}}`, `{{SEARCH}}` and `{{BODY}}` are filled in by the script.
- The output can be opened in any browser, or published as a Claude artifact page.
- A ` ```mermaid ` block is drawn as a chart, with its source under it in a "Chart source" box. Only
  those pages load Mermaid (pinned, from jsDelivr); the chart follows the page's light or dark theme.

## How the page styles the Markdown

| Markdown | Shown as |
| --- | --- |
| `**bold**` | Ember bold outside tables; normal text colour inside table cells |
| `***bold italic***` | Ember bold (not italic), also inside tables, for the few words that must stand out |
| `[link](...)` | Amber, underlined and italic |
| Theme 1, Subject 1.2, Step 1.2.3 | Ember, not underlined |
| `v1.2.0` (in text) | A blue tag badge, like GitHub's; a full stop right after it is not shown |
| Empty cell, `none`, `n/a`, `-` | A greyed italic "none" |
| A table whose first header is short (ID, #, Type) | That first column is bold and never wraps |

**Writing bold phrases.** Colour carries meaning, so only the key words get it: in a bold phrase,
write the key words as `***key words***` (Ember) and leave connectors and filler (and, as, or, the,
between...) as `**bold**`. For example: `**The** ***switch*** **between the two** ***movesets***`.

The colours are named in `template.html`: `--ember` (light `#c2381a`, dark `#ff7a57`),
`--amber` (light `#b45309`, dark `#f59e0b`) and `--tag` (light `#0969da`, dark `#4493f8`). Nothing inside code spans, code blocks or Mermaid
sources is restyled.
