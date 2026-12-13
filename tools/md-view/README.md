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
