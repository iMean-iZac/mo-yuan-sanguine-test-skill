#!/usr/bin/env python3
"""Render a Markdown document into the md-view page template.

Usage: python3 md-view.py <doc.md> <out.html> [--title TEXT] [--source TEXT] [--link-base URL]

Needs the "markdown" package (pip install markdown). Tables are left-aligned, wrap long text
and stack on narrow screens; the page follows the viewer's light or dark theme.
"""
import argparse
import html
import json
import pathlib
import re

import markdown

HERE = pathlib.Path(__file__).resolve().parent

# Loaded only by pages that hold a Mermaid block; pinned version, follows the page's light or dark theme.
# Charts get the Sanguine Dusk colours and the S3 "shape by meaning" look (theme/THEME.md):
# ((text)) circle = start / done, {text} diamond = waits on iMean-iZac (Mermaid rounds its corners),
# (text) or [text] rounded box = step, ([text]) dashed pill = stop (class stop); open chevron arrows, curved links.
# The standard classDef names (THEME.md) are swapped for the dark values in dark mode, so a chart
# written once with the light values reads well in both themes.
MERMAID_SCRIPT = """<script src="https://cdn.jsdelivr.net/npm/mermaid@12.4.1/dist/mermaid.min.js"></script>
<script>{const r=document.documentElement.dataset.theme;const dark=r?r==='dark':matchMedia('(prefers-color-scheme: dark)').matches;
const P=dark?{bg:'#120c0c',surface:'#1b1212',ink:'#f1e4df',mute:'#b09a94',line:'#352424',head:'#2b1a1a',step:'#f08a5d'}
:{bg:'#f8f3ef',surface:'#fffaf7',ink:'#241414',mute:'#75605b',line:'#e6d6d0',head:'#f3dfd6',step:'#4a0d14'};
const C=%s;
const K=dark?C.dark:C.light;
for(const pre of document.querySelectorAll('pre.mermaid')){let s=pre.textContent.replace(/^[ \\t]*classDef[ \\t]+(\\w+)[ \\t].*$/gm,(l,n)=>K[n]?'':l);
const add=Object.entries(K).map(([n,v])=>'  classDef '+n+' '+v).join('\\n');pre.textContent=s.replace(/^(\\s*(?:flowchart|graph)\\b[^\\n]*)/,'$1\\n'+add)}
const css='.node rect,.node circle,.node polygon,.node path{stroke-width:1.8px}.flowchart-link{stroke-width:1.6px}.edgeLabel,.edgeLabel p{background:'+P.surface+';color:'+P.mute+'}';
if(window.mermaid){mermaid.initialize({startOnLoad:false,theme:'base',securityLevel:'strict',flowchart:{useMaxWidth:true,curve:'basis'},themeCSS:css,
themeVariables:{darkMode:dark,fontFamily:'"ZCOOL XiaoWei","Songti SC",serif',fontSize:'16px',background:P.surface,primaryColor:P.surface,primaryBorderColor:P.step,primaryTextColor:P.ink,
secondaryColor:P.head,tertiaryColor:P.bg,lineColor:P.mute,textColor:P.ink,mainBkg:P.surface,nodeBorder:P.step,clusterBkg:P.head,clusterBorder:P.line,edgeLabelBackground:P.surface,titleColor:P.ink}});
Promise.race([document.fonts.load('16px "ZCOOL XiaoWei"'),new Promise(ok=>setTimeout(ok,3000))]).catch(()=>{}).then(()=>mermaid.run({querySelector:'pre.mermaid'})).then(()=>{
for(const r of document.querySelectorAll('.mmd .node rect.label-container')){if(+(r.getAttribute('rx')||0)<10){r.setAttribute('rx',10);r.setAttribute('ry',10)}}
for(const m of document.querySelectorAll('.mmd marker')){if(!/point/i.test(m.id))continue;const q=m.querySelector('path');if(!q)continue;
q.setAttribute('d','M1,1.5L9,5L1,8.5');q.setAttribute('style','fill:none;stroke:'+P.mute+';stroke-width:1.4;stroke-linecap:round;stroke-linejoin:round;stroke-dasharray:none')}
}).catch(()=>{})}}</script>
"""

# Standard classDef lines (theme/THEME.md lists them): light values as written in a .md, dark values used by
# md-view in dark mode. Names: you (waits on iMean-iZac), step, done, stop, and the stage types.
CLASSDEFS = {
    "light": {
        "you": "fill:#f3dfd6,stroke:#a5660a,color:#241414",
        "step": "fill:#fffaf7,stroke:#4a0d14,color:#241414",
        "done": "fill:#fffaf7,stroke:#2e6e3f,color:#241414",
        "stop": "fill:#fffaf7,stroke:#b3141c,color:#241414,stroke-dasharray:6 4",
        "probe": "fill:#fffaf7,stroke:#6a5a7a,color:#241414",
        "feature": "fill:#fffaf7,stroke:#b4552b,color:#241414",
        "tooling": "fill:#fffaf7,stroke:#d9a441,color:#241414",
        "design": "fill:#fffaf7,stroke:#4a0d14,color:#241414",
        "release": "fill:#fffaf7,stroke:#2e6e3f,color:#241414",
    },
    "dark": {
        "you": "fill:#2b1a1a,stroke:#f0b65a,color:#f1e4df",
        "step": "fill:#1b1212,stroke:#f08a5d,color:#f1e4df",
        "done": "fill:#1b1212,stroke:#82cc94,color:#f1e4df",
        "stop": "fill:#1b1212,stroke:#ff7a7a,color:#f1e4df,stroke-dasharray:6 4",
        "probe": "fill:#1b1212,stroke:#b3a4c8,color:#f1e4df",
        "feature": "fill:#1b1212,stroke:#f08a5d,color:#f1e4df",
        "tooling": "fill:#1b1212,stroke:#e8c06a,color:#f1e4df",
        "design": "fill:#1b1212,stroke:#e07a86,color:#f1e4df",
        "release": "fill:#1b1212,stroke:#82cc94,color:#f1e4df",
    },
}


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
    # Figures (theme/THEME.md): Mermaid charts and pictures alone in a paragraph are framed and numbered
    # in order, with a caption "Figure N." under them. A chart's caption is its "%% caption: ..." line,
    # a picture's caption is its alt text. The source of each chart is kept under it (the .md stays unchanged).
    has_mermaid = 'class="language-mermaid"' in body
    count = [0]

    def figure(m):
        count[0] += 1
        if m.group(1) is not None:
            src = m.group(1)
            cap = re.search(r"^\s*%%\s*caption:\s*(.+)$", src, re.M)
            return ('<figure class="fig mmd"><pre class="mermaid">%s</pre><figcaption><b>Figure %d.</b> %s</figcaption>'
                    '<details><summary>Chart source</summary><pre><code>%s</code></pre></details></figure>'
                    % (src, count[0], cap.group(1).strip() if cap else "", src))
        img, alt = m.group(2), m.group(3)
        return '<figure class="fig">%s<figcaption><b>Figure %d.</b> %s</figcaption></figure>' % (img, count[0], alt)

    body = re.sub(r'<pre><code class="language-mermaid">(.*?)</code></pre>'
                  r'|<p>(<img alt="([^"]*)"[^>]*>)</p>', figure, body, flags=re.S)
    search = ("A rendered view of the Markdown document %s, for reading: headings, lists and "
              "left-aligned tables that wrap long text." % source)
    page = (HERE / "template.html").read_text(encoding="utf-8")
    for key, value in (("TITLE", title), ("SOURCE", source), ("SEARCH", search)):
        page = page.replace("{{%s}}" % key, html.escape(value, quote=True))
    page = page.replace("{{BODY}}", body)
    if has_mermaid:
        page = page.replace("</body>", MERMAID_SCRIPT % json.dumps(CLASSDEFS) + "</body>")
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
