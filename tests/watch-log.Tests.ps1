# Pester 5 tests for tools/watch-log/watch-log.ps1: which lines get which colour, what -OnlyMod
# hides and what -Compact shows. The sample lines come from a real UE4SS.log (stage 2.1.1, round 1),
# with the game's install path replaced by <GAME>.
# Run from the repository root:  Invoke-Pester ./tests

BeforeAll {
    . (Join-Path $PSScriptRoot '..' 'tools' 'watch-log' 'watch-log.ps1')
    $script:Sample = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'fixtures' 'round1-sample.log') -Encoding UTF8
    function script:Find([string]$text) { $script:Sample | Where-Object { $_.Contains($text) } | Select-Object -First 1 }
    $script:Mod = 'MoYuanSanguine'
}

Describe 'Get-LineKind and Get-LineColor' {
    It 'the mod start line is white on dark blue' {
        $line = Find '[info] start 1.0.0'
        Get-LineKind $line $Mod | Should -Be 'start'
        Get-LineColor 'start' $line | Should -Be @('White', 'DarkBlue')
    }
    It "UE4SS's starting line for the mod is white on dark blue" {
        Get-LineKind (Find "Mod 'MoYuanSanguine' has enabled.txt") $Mod | Should -Be 'start'
    }
    It 'Bridge lines and the Bridge starting line are white on dark magenta' {
        Get-LineKind (Find '[PBZModsMenuBridge] 0.3.1') $Mod | Should -Be 'bridge'
        Get-LineKind (Find "Mod 'PBZModsMenuBridge' has enabled.txt") $Mod | Should -Be 'bridge'
        Get-LineColor 'bridge' | Should -Be @('White', 'DarkMagenta')
    }
    It 'a Bridge line that names the mod is still a Bridge line' {
        Get-LineKind (Find 'indexed 1 mods with enabled.txt: MoYuanSanguine') $Mod | Should -Be 'bridge'
    }
    It 'an [info] mod line is cyan' {
        $line = Find 'require game.probe ok'
        Get-LineKind $line $Mod | Should -Be 'info'
        (Get-LineColor 'info' $line)[0] | Should -Be 'Cyan'
    }
    It '[warn], [error] and [debug] mod lines are yellow, red and gray' {
        $t = '[2026-12-14 16:59:39.3203719] [Lua] [MoYuanSanguine] '
        Get-LineKind ($t + '[warn] something odd') $Mod | Should -Be 'warn'
        Get-LineKind ($t + '[error] hook failed') $Mod | Should -Be 'error'
        Get-LineKind ($t + '[debug] tick') $Mod | Should -Be 'debug'
        (Get-LineColor 'warn')[0] | Should -Be 'Yellow'
        (Get-LineColor 'error')[0] | Should -Be 'Red'
        (Get-LineColor 'debug' ($t + '[debug] tick'))[0] | Should -Be 'Gray'
    }
    It 'an engine line with "Error" in it is not an error' {
        $line = Find 'ArIsError = 0x29'
        Get-LineKind $line $Mod | Should -Be 'other'
        (Get-LineColor 'other')[0] | Should -Be 'DarkGray'
    }
    It "another mod's lines are other" {
        Get-LineKind (Find '[ConsoleEnabler] ConsoleKey[2]') $Mod | Should -Be 'other'
        Get-LineKind (Find '[BPModLoaderMod]') $Mod | Should -Be 'other'
    }
    It 'a line without a timestamp is a continuation' {
        $i = [array]::IndexOf($Sample, (Find 'line-break first'))
        Get-LineKind $Sample[$i + 1] $Mod | Should -Be 'continuation'
    }
    It 'a $ModRules row recolours a matching [info] line' {
        $rules = @(@{ Match = '^hook '; Color = 'Green' })
        (Get-LineColor 'info' (Find 'hook ClientRestart registered') $rules)[0] | Should -Be 'Green'
        (Get-LineColor 'info' (Find 'require game.probe ok') $rules)[0] | Should -Be 'Cyan'
    }
    It 'with no mod name, mod lines are other' {
        Get-LineKind (Find 'require game.probe ok') '' | Should -Be 'other'
    }
}

Describe 'Test-Shown (-OnlyMod)' {
    It 'hides other lines only when -OnlyMod is on' {
        Test-Shown 'other' $true | Should -BeFalse
        Test-Shown 'other' $false | Should -BeTrue
        foreach ($kind in 'start', 'bridge', 'error', 'warn', 'info', 'debug') { Test-Shown $kind $true | Should -BeTrue }
    }
}

Describe 'Format-Line' {
    It 'shows a line unchanged by default' {
        $line = Find '[info] start 1.0.0'
        Format-Line $line 'start' $false $Mod | Should -Be $line
    }
    It '-Compact keeps the time and drops the date and the mod prefix' {
        Format-Line (Find '[info] start 1.0.0') 'start' $true $Mod |
            Should -Be '16:59:39.320 [info] start 1.0.0+stage-2.1.1 · UE4SS 4.0.0 · Lua 5.4 · state 5cff'
    }
    It "-Compact keeps other mods' prefixes" {
        Format-Line (Find '[ConsoleEnabler] ConsoleKey[1]') 'other' $true $Mod |
            Should -Be '16:59:54.467 [Lua] [ConsoleEnabler] ConsoleKey[1]: Tilde'
    }
    It 'indents a continuation line' {
        Format-Line 'second' 'continuation' $false $Mod | Should -Be '    second'
    }
    It 'keeps a 1,274-character line whole' {
        $line = Find 'long-line 0100'
        $line.Length | Should -BeGreaterThan 1200
        (Format-Line $line 'info' $false $Mod).Length | Should -Be $line.Length
        Format-Line $line 'info' $true $Mod | Should -Match ' end$'
    }
    It 'reads non-ASCII characters as UTF-8' {
        (Find 'ConsoleKey[2]') | Should -Match '²$'
        (Find '[info] start 1.0.0') | Should -Match '·'
    }
}

Describe 'Get-CleanModName' {
    It 'removes stray quotes, dots and spaces' {
        Get-CleanModName " 'MoYuanSanguine'. " | Should -Be 'MoYuanSanguine'
    }
}
