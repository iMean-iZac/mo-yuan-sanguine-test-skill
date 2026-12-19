<#
.SYNOPSIS
    Shows UE4SS.log live, in colour, while you play. Follows the file through game restarts.

.DESCRIPTION
    Put this file in the game's ue4ss folder, next to UE4SS.log (for Phantom Blade Zero on Steam:
    PBZ\platform\steam\ue4ss\), never inside Mods\. Then run, from that folder:

        powershell -ExecutionPolicy Bypass -File .\watch-log.ps1

    If Windows refuses to run it because it "is not digitally signed" (a file extracted from a
    downloaded zip carries an internet mark), run this once in the same folder:
        Unblock-File .\watch-log.ps1

    Leave the window open while you play. New lines appear within half a second. When the game
    starts again and UE4SS starts a new log, a "new log" bar is printed and the new file is followed;
    if UE4SS adds to the old file instead, the watcher simply keeps going. The file is opened
    read-only and shared, so UE4SS can keep writing it. Press Ctrl+C to stop.

    Colours (loading checks have a background, mod lines a text colour):
      white on dark blue     your mod starting: its "start ..." line, and UE4SS's "starting mod" line
      white on dark magenta  Mods Menu UE4SS Bridge lines ([Lua] [PBZModsMenuBridge] and its starting line)
      red                    your mod's [error] lines
      yellow                 your mod's [warn] lines
      cyan                   your mod's [info] lines (unless a $ModRules row matches first)
      gray                   your mod's [debug] lines
      black on dark yellow   the "new log" bar after a game restart
      black on yellow        words given with -Highlight
      dark gray              everything else: UE4SS, the engine and other mods (hidden with -OnlyMod)
      white on dark green    with -Probe: a NEW SAVE LOADED line across the window before each save load

    A line without a timestamp continues the line before it (a line break inside one log call):
    it takes that line's colour, indented.

.PARAMETER Mod
    Your mod's folder name under ue4ss\Mods\, as it appears in its lines ("[Lua] [<name>] [info] ...").
    Default: MoYuanSanguine. Stray quotes, dots or spaces around the name are removed. If no folder of
    that name exists in Mods\, a yellow warning lists the folders that do.

.PARAMETER Path
    The log to follow. Default: UE4SS.log next to this script.

.PARAMETER OnlyMod
    Show only your mod's lines, UE4SS's "starting mod" line for it, Bridge lines and other coloured lines.

.PARAMETER Compact
    Shorter lines: the date is hidden (only the time is kept, to the millisecond) and your mod's
    "[Lua] [<name>]" prefix is removed. Without it, lines show exactly as in the file.

.PARAMETER Probe
    For probe rounds: prints a dark green line across the window, with NEW SAVE LOADED centred in it,
    just before each save load,
    so every save's lines form their own section. A save load is the mod's probe line
    "[debug] hook ClientRestart" (see $SaveLoadMarkers).

.PARAMETER Tail
    How many existing lines to show at the start. Default 40. Use 0 to show only new lines.

.PARAMETER Highlight
    Words to mark with a black-on-yellow background, for example -Highlight 'state','hook'.

.LINK
    https://github.com/iMean-iZac/mo-yuan-sanguine-test-skill
#>
param(
    [string]$Mod = 'MoYuanSanguine',
    [string]$Path = (Join-Path $PSScriptRoot 'UE4SS.log'),
    [switch]$OnlyMod,
    [switch]$Compact,
    [switch]$Probe,
    [int]$Tail = 40,
    [string[]]$Highlight = @()
)

# This script's version: the same as the repository release it comes from (.claude-plugin/marketplace.json).
$WatchLogVersion = '0.3.0'

# Your mod's own line categories: a regex on the message (after "[level] ") and a console colour.
# The first match wins and replaces the level colour of [info] and [debug] lines; [warn] and
# [error] keep theirs. Stages that add log lines add their rows here. Example:
#     @{ Match = '^moveset ->'; Color = 'Green' }
# Colour names: Black DarkBlue DarkGreen DarkCyan DarkRed DarkMagenta DarkYellow Gray
#               DarkGray Blue Green Cyan Red Magenta Yellow White
$ModRules = @()

# With -Probe: lines that mark a save load, as regexes on your mod's message (after "[level] ").
# Each one gets a NEW SAVE LOADED line just before it. The mod's probe builds log
# "[debug] hook ClientRestart ... state <id>" at each save load ("hook ClientRestart registered"
# at start-up is not one). Keep this file ASCII: Windows PowerShell 5.1 reads it as ANSI.
$SaveLoadMarkers = @('^hook ClientRestart (?!registered)')

$TimeRx = '^\[(\d{4}-\d{2}-\d{2}) (\d{2}:\d{2}:\d{2}\.\d{3})\d*\] '

function Get-CleanModName([string]$name) {
    # A name copied from a sentence can carry quotes, a dot or spaces: keep the folder name only.
    return $name.Trim().Trim([char[]]'.,;:''"`/\ ')
}

function Test-HasTimestamp([string]$line) {
    return $line -match $TimeRx
}

function Get-LineKind([string]$line, [string]$modName) {
    # What a line is: start, bridge, error, warn, info, debug or other. A line without a
    # timestamp is 'continuation'; the caller gives it the kind of the line before it.
    if (-not (Test-HasTimestamp $line)) { return 'continuation' }
    $rest = $line -replace $TimeRx, ''
    if ($modName) {
        $m = [regex]::Match($rest, '^\[Lua\] \[' + [regex]::Escape($modName) + '\] \[(debug|info|warn|error)\] ?(.*)$')
        if ($m.Success) {
            if ($m.Groups[1].Value -eq 'info' -and $m.Groups[2].Value -match '^start ') { return 'start' }
            return $m.Groups[1].Value
        }
        if ($rest -eq "Mod '$modName' has enabled.txt, starting mod.") { return 'start' }
    }
    if ($rest -match '^\[Lua\] \[PBZModsMenuBridge\]' -or $rest -eq "Mod 'PBZModsMenuBridge' has enabled.txt, starting mod.") { return 'bridge' }
    return 'other'
}

function Get-LineColor([string]$kind, [string]$line = '', [array]$rules = $ModRules) {
    # Returns the text colour and the background ($null keeps the console's own background).
    switch ($kind) {
        'start'  { return 'White', 'DarkBlue' }
        'bridge' { return 'White', 'DarkMagenta' }
        'error'  { return 'Red', $null }
        'warn'   { return 'Yellow', $null }
        { $_ -in 'info', 'debug' } {
            $message = ($line -replace $TimeRx, '') -replace '^\[Lua\] \[[^\]]+\] \[\w+\] ?', ''
            foreach ($rule in $rules) { if ($message -match $rule.Match) { return $rule.Color, $null } }
            if ($kind -eq 'info') { return 'Cyan', $null }
            return 'Gray', $null
        }
        default  { return 'DarkGray', $null }
    }
}

function Test-SaveLoad([string]$line, [string]$modName, [array]$markers = $SaveLoadMarkers) {
    # True when the line is one of your mod's lines that marks a save load.
    if (-not $modName) { return $false }
    $m = [regex]::Match($line, $TimeRx.TrimEnd(' ') + ' \[Lua\] \[' + [regex]::Escape($modName) + '\] \[\w+\] ?(.*)$')
    if (-not $m.Success) { return $false }
    foreach ($marker in $markers) { if ($m.Groups[3].Value -match $marker) { return $true } }
    return $false
}

function Get-SaveLoadBar([int]$width) {
    # The text centred in a line of spaces, as wide as the window.
    $text = 'NEW SAVE LOADED'
    $width = [Math]::Max($width, $text.Length + 2)
    $left = [Math]::Floor(($width - $text.Length) / 2)
    return (' ' * $left) + $text + (' ' * ($width - $left - $text.Length))
}

function Write-SaveLoadLine {
    $width = 80
    try { $width = [Math]::Max(20, $Host.UI.RawUI.WindowSize.Width - 1) } catch { }
    Write-Host (Get-SaveLoadBar $width) -ForegroundColor White -BackgroundColor DarkGreen
}

function Test-Shown([string]$kind, [bool]$onlyMod) {
    return (-not $onlyMod) -or ($kind -ne 'other')
}

function Format-Line([string]$line, [string]$kind, [bool]$compact, [string]$modName) {
    if ($kind -eq 'continuation') { return '    ' + $line }
    if (-not $compact) { return $line }
    $m = [regex]::Match($line, $TimeRx)
    if (-not $m.Success) { return $line }
    $rest = $line.Substring($m.Length)
    if ($modName) { $rest = $rest -replace ('^\[Lua\] \[' + [regex]::Escape($modName) + '\] '), '' }
    return $m.Groups[2].Value + ' ' + $rest
}

$script:Last = @{ Kind = 'other'; Color = 'DarkGray'; Back = $null }

function Write-LogLine([string]$line) {
    if ($line.Length -eq 0) { return }
    $kind = Get-LineKind $line $Mod
    $shown = Format-Line $line $kind $Compact $Mod
    if ($kind -eq 'continuation') {
        # Same colour and visibility as the line it continues.
        $kind = $script:Last.Kind
        $color = $script:Last.Color
        $back = $script:Last.Back
    } else {
        $color, $back = Get-LineColor $kind $line
        $script:Last = @{ Kind = $kind; Color = $color; Back = $back }
    }
    if (-not (Test-Shown $kind $OnlyMod)) { return }
    if ($Probe -and (Test-SaveLoad $line $Mod)) { Write-SaveLoadLine }
    $style = @{ ForegroundColor = $color }
    if ($back) { $style.BackgroundColor = $back }
    $words = @($Highlight | Where-Object { $_ -and $shown.Contains($_) })
    if ($words.Count -eq 0) {
        Write-Host $shown @style
        return
    }
    # Mark each highlighted word inside the coloured line.
    $pattern = ($words | ForEach-Object { [regex]::Escape($_) }) -join '|'
    $rest = $shown
    while ($rest.Length -gt 0) {
        $m = [regex]::Match($rest, $pattern)
        if (-not $m.Success) { Write-Host $rest @style -NoNewline; break }
        if ($m.Index -gt 0) { Write-Host $rest.Substring(0, $m.Index) @style -NoNewline }
        Write-Host $m.Value -ForegroundColor Black -BackgroundColor Yellow -NoNewline
        $rest = $rest.Substring($m.Index + $m.Length)
    }
    Write-Host ''
}

function Get-LogHead {
    # The first bytes of the log (its first timestamp): they change when UE4SS starts a new file.
    # Safer than the file's creation time, which Windows can carry over to a file re-created
    # under the same name a few seconds later.
    try {
        $share = [IO.FileShare]::ReadWrite -bor [IO.FileShare]::Delete
        $stream = New-Object IO.FileStream($Path, [IO.FileMode]::Open, [IO.FileAccess]::Read, $share)
        try {
            $buffer = New-Object byte[] 64
            $count = $stream.Read($buffer, 0, 64)
            return [Text.Encoding]::UTF8.GetString($buffer, 0, $count)
        } finally { $stream.Dispose() }
    } catch { return $null }
}

function Open-Log {
    $share = [IO.FileShare]::ReadWrite -bor [IO.FileShare]::Delete
    $stream = New-Object IO.FileStream($Path, [IO.FileMode]::Open, [IO.FileAccess]::Read, $share)
    return New-Object IO.StreamReader($stream, [Text.Encoding]::UTF8, $true)
}

function Watch-Log {
    try { [Console]::OutputEncoding = [Text.Encoding]::UTF8 } catch { }
    $script:Mod = Get-CleanModName $Mod
    if ($Mod) {
        # Warn when no mod folder has that name: no line would get the mod colours.
        $modsDir = Join-Path (Split-Path -Parent $Path) 'Mods'
        if ((Test-Path -LiteralPath $modsDir) -and -not (Test-Path -LiteralPath (Join-Path $modsDir $Mod))) {
            $names = @(Get-ChildItem -LiteralPath $modsDir -Directory -ErrorAction SilentlyContinue | ForEach-Object { $_.Name })
            Write-Host "No folder named '$Mod' in $modsDir, so no line will get your mod's colours." -ForegroundColor Black -BackgroundColor Yellow
            if ($names.Count) { Write-Host ("Mod folders there: " + ($names -join ', ')) -ForegroundColor Yellow }
        }
    }

    Write-Host "watch-log $WatchLogVersion - following $Path (Ctrl+C to stop)" -ForegroundColor DarkCyan
    $reader = $null
    $head = $null
    $pending = ''
    $first = $true

    while ($true) {
        try {
            if ($null -eq $reader) {
                if (-not (Test-Path -LiteralPath $Path)) { Start-Sleep -Milliseconds 500; continue }
                $reader = Open-Log
                $head = Get-LogHead
                if (-not $first) {
                    Write-Host ''
                    Write-Host ('=' * 20 + ' new log (game started again) ' + '=' * 20) -ForegroundColor Black -BackgroundColor DarkYellow
                }
                if ($first -and $Tail -ge 0) {
                    $old = $reader.ReadToEnd() -split "`r?`n"
                    # The last piece may be a line UE4SS is still writing: keep it for the next read.
                    $pending = $old[-1]
                    if ($Tail -gt 0 -and $old.Count -gt 1) { $old[0..($old.Count - 2)] | Select-Object -Last $Tail | ForEach-Object { Write-LogLine $_ } }
                    $first = $false
                    continue
                }
                $first = $false
            }

            # Checked before reading, so a new file is never read from the old file's position.
            # A new log at game start: reopen when the file is gone, shorter than what was read,
            # or starts differently. A file that only grows (UE4SS adding to the old log) is read on.
            $item = Get-Item -LiteralPath $Path -ErrorAction SilentlyContinue
            $nowHead = if ($item) { Get-LogHead } else { $null }
            $replaced = $null -eq $item -or $item.Length -lt $reader.BaseStream.Position -or
                ($nowHead -and $head -and -not ($nowHead.StartsWith($head) -or $head.StartsWith($nowHead)))
            if ($replaced) {
                if ($pending) { Write-LogLine $pending; $pending = '' }
                $reader.Dispose()
                $reader = $null
                continue
            }
            if (-not $head) { $head = $nowHead }   # the file was still empty when opened
            $text = $reader.ReadToEnd()
            if ($text.Length -gt 0) {
                $parts = ($pending + $text) -split "`r?`n"
                $pending = $parts[-1]
                if ($parts.Count -gt 1) { $parts[0..($parts.Count - 2)] | ForEach-Object { Write-LogLine $_ } }
            }
            Start-Sleep -Milliseconds 500
        } catch {
            if ($reader) { $reader.Dispose(); $reader = $null }
            Start-Sleep -Milliseconds 500
        }
    }
}

# Dot-sourcing the script (as the tests do) loads the functions without following the log.
if ($MyInvocation.InvocationName -ne '.') { Watch-Log }
