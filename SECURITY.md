# Security

## Reporting a problem

Please report a security problem privately, not in a public issue: open the repository's
**Security** tab and choose **Report a vulnerability** (GitHub private vulnerability reporting).
Include which file is affected, what you saw and how to reproduce it.

## What the files can touch

Each tool is listed here when it is added, with what it reads, what it writes and whether it uses
the network. Each release carries `mys-dev-tools-vX.Y.Z.zip` (`watch-log.ps1` only, built
reproducibly by `scripts/package-tools.sh`) and `SHA256SUMS`: check the zip's hash before you use it.

| Tool | Reads | Writes | Network |
| --- | --- | --- | --- |
| `tools/watch-log/watch-log.ps1` | `UE4SS.log` (opened read-only and shared, so the game keeps writing it), and the folder names in `Mods\` for a typo warning | Nothing | None |
| `skills/mys-test-round-page/assets/template.html` (and the examples) | What the tester types or pastes in the page | The browser's local storage (this round's marks and notes). Send to Claude posts a comment and uploads the pasted log as a file to the artifact, only when the tester presses it | Loads its fonts from Google Fonts (system fonts offline) |
| `tools/md-view/md-view.py` | The Markdown file it is given, and `template.html` | The HTML file it is told to write | None. The page it writes loads its font from Google Fonts when opened (system fonts offline), and, only when the document has a Mermaid chart, Mermaid 12.4.1 from jsDelivr. |

## Supported versions

Only the latest version gets fixes.
