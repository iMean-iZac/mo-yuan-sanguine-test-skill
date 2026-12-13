#!/usr/bin/env python3
"""Render a Markdown document into the md-view page template.

Usage: python3 md-view.py <doc.md> <out.html> [--title TEXT] [--source TEXT] [--link-base URL]

Needs the "markdown" package (pip install markdown). Tables are left-aligned, wrap long text
and stack on narrow screens; the page follows the viewer's light or dark theme.
"""
import argparse
import html
import pathlib
import re

import markdown

HERE = pathlib.Path(__file__).resolve().parent

# Loaded only by pages that hold a Mermaid block; pinned version, follows the page's theme.
MERMAID_SCRIPT = """<script src="https://cdn.jsdelivr.net/npm/mermaid@12.4.1/dist/mermaid.min.js"></script>
<script>{const r=document.documentElement.dataset.theme;const dark=r?r==='dark':matchMedia('(prefers-color-scheme: dark)').matches;
if(window.mermaid){mermaid.initialize({startOnLoad:false,theme:dark?'dark':'neutral',securityLevel:'strict',flowchart:{useMaxWidth:true}});mermaid.run({querySelector:'pre.mermaid'}).then(()=>{for(const r of document.querySelectorAll('.mmd .node rect')){r.setAttribute('rx',6);r.setAttribute('ry',6)}}).catch(()=>{})}}</script>
"""


def render(md_text, title, source, link_base=None):
    body = markdown.markdown(md_text, extensions=["tables", "fenced_code"])
    body = body.replace(' style="text-align: left;"', "")
    body = body.replace("<table>", '<table class="stack">')
    # a short first header (ID, #) marks an ID column: bold, never wrapped; other tables stay plain
    body = re.sub(r'<table class="stack">(\s*<thead>\s*<tr>\s*<th[^>]*>)([^<]{1,4})</th>',
                  r'<table class="stack idcol">\1\2</th>', body)
    # cells that say nothing (none, n/a, a dash) are greyed so the real values stand out
    body = re.sub(r'<td>(none|None|n/a|N/A|-|\u2014)</td>', r'<td class="empty">\1</td>', body)
    # a cell with no value at all shows a greyed "none", so no column looks broken
    body = re.sub(r'<td>\s*</td>', '<td class="empty">none</td>', body)
    # workflow references (Theme 1, Subject 1.2, Step 1.2.3) are coloured, never underlined,
    # and versions become tag badges;
    # text inside <pre> and <code> is left alone, so code and Mermaid sources stay exact
    parts, in_code = [], 0
    for part in re.split(r"(<[^>]+>)", body):
        if part.startswith("<"):
            if re.match(r"<(pre|code)\b", part):
                in_code += 1
            elif re.match(r"</(pre|code)>", part):
                in_code = max(0, in_code - 1)
        elif not in_code:
            part = re.sub(r"\b((?:Theme|Subject|Step|theme|subject|step) \d+(?:\.\d+)*)",
                          r'<span class="wf">\1</span>', part)
            # versions (v1.0.0) show as a tag badge, like GitHub's tag label; the tag acts as
            # punctuation, so a full stop right after it is dropped
            part = re.sub(r"(?<![\w./-])(v\d+(?:\.\d+){1,2})(?![\w-]|\.\d)(?:\.(?=\s|$))?",
                          r'<span class="tag">\1</span>', part)
        parts.append(part)
    body = "".join(parts)
    if link_base:
        # relative links (other .md files, LICENSE, scripts...) point at the repository copy
        body = re.sub(r'href="(?![a-z][a-z0-9+.-]*:|#|/)([^"]+)"',
                      lambda m: 'href="%s/%s"' % (link_base.rstrip("/"), m.group(1)), body)
    # Mermaid blocks: drawn as a chart, with the source kept under it (the .md stays unchanged)
    has_mermaid = 'class="language-mermaid"' in body
    body = re.sub(r'<pre><code class="language-mermaid">(.*?)</code></pre>',
                  r'<figure class="mmd"><pre class="mermaid">\1</pre>'
                  r'<details><summary>Chart source</summary><pre><code>\1</code></pre></details></figure>',
                  body, flags=re.S)
    search = ("A rendered view of the Markdown document %s, for reading: headings, lists and "
              "left-aligned tables that wrap long text." % source)
    page = (HERE / "template.html").read_text(encoding="utf-8")
    for key, value in (("TITLE", title), ("SOURCE", source), ("SEARCH", search)):
        page = page.replace("{{%s}}" % key, html.escape(value, quote=True))
    page = page.replace("{{BODY}}", body)
    if has_mermaid:
        page = page.replace("</body>", MERMAID_SCRIPT + "</body>")
    return page


def main():
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("doc")
    ap.add_argument("out")
    ap.add_argument("--title")
    ap.add_argument("--source")
    ap.add_argument("--link-base", help="URL that relative links resolve against")
    a = ap.parse_args()
    md_text = pathlib.Path(a.doc).read_text(encoding="utf-8")
    first = next((l[2:].strip() for l in md_text.splitlines() if l.startswith("# ")), pathlib.Path(a.doc).stem)
    page = render(md_text, a.title or first, a.source or a.doc, a.link_base)
    pathlib.Path(a.out).write_text(page, encoding="utf-8")


if __name__ == "__main__":
    main()
