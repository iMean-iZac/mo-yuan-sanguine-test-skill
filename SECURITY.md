# Security

## Reporting a problem

Please report a security problem privately, not in a public issue: open the repository's
**Security** tab and choose **Report a vulnerability** (GitHub private vulnerability reporting).
Include which file is affected, what you saw and how to reproduce it.

## What the files can touch

Nothing is released yet. Each tool is listed here when it is added, with what it reads, what it
writes and whether it uses the network.

| Tool | Reads | Writes | Network |
| --- | --- | --- | --- |
| `tools/md-view/md-view.py` | The Markdown file it is given, and `template.html` | The HTML file it is told to write | None. The page it writes loads its font from Google Fonts when opened, and falls back to system fonts offline. |

The planned log watcher only reads `UE4SS.log`.

## Supported versions

Only the latest version gets fixes.
