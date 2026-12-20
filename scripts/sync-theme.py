#!/usr/bin/env python3
"""Copy theme/sanguine-dusk.css into every page template that uses it.

Usage: python3 scripts/sync-theme.py          write the copies
       python3 scripts/sync-theme.py --check  only check them (CI); exit 1 if one differs

Each page keeps the theme between two lines, first thing in its <style>:
  /* THEME sanguine-dusk BEGIN */  ...  /* THEME END */
Pages are single files (artifacts, md-view output), so they hold a copy, not a link.
"""
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
THEME = ROOT / "theme" / "sanguine-dusk.css"
PAGES = [
    "skills/mys-test-round-page/assets/template.html",
    "skills/mys-test-round-page/examples/probe-round.html",
    "skills/mys-test-round-page/examples/damage-round.html",
    "tools/md-view/template.html",
]
BLOCK = re.compile(r"/\* THEME sanguine-dusk BEGIN \*/\n.*?/\* THEME END \*/", re.S)


def main():
    check = "--check" in sys.argv[1:]
    theme = THEME.read_text(encoding="utf-8").strip()
    wanted = "/* THEME sanguine-dusk BEGIN */\n" + theme + "\n/* THEME END */"
    bad = 0
    for rel in PAGES:
        path = ROOT / rel
        text = path.read_text(encoding="utf-8")
        found = BLOCK.findall(text)
        if len(found) != 1:
            print("%s: expected one THEME block, found %d" % (rel, len(found)))
            bad += 1
            continue
        if found[0] == wanted:
            continue
        if check:
            print("%s: theme copy differs from theme/sanguine-dusk.css (run scripts/sync-theme.py)" % rel)
            bad += 1
        else:
            path.write_text(BLOCK.sub(lambda _m: wanted, text), encoding="utf-8")
            print("updated %s" % rel)
    if bad:
        sys.exit(1)
    print("theme copies OK (%d pages)" % len(PAGES))


if __name__ == "__main__":
    main()
