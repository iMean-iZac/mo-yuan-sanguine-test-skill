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

Describe 'Test-SaveLoad (-Probe)' {
    BeforeAll {
        $script:Loads = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'fixtures' 'save-loads-sample.log') -Encoding UTF8
    }
    It "the mod's [debug] hook ClientRestart line marks a save load" {
        Test-SaveLoad '[2026-12-14 19:18:51.0937839] [Lua] [MoYuanSanguine] [debug] hook ClientRestart · state 2823' $Mod | Should -BeTrue
    }
    It 'the start-up line "hook ClientRestart registered" does not' {
        Test-SaveLoad '[2026-12-14 19:14:02.9981442] [Lua] [MoYuanSanguine] [info] hook ClientRestart registered' $Mod | Should -BeFalse
    }
    It 'probe now, save-context and UE4SS lines do not' {
        foreach ($text in 'probe now', 'save-context #2', 'Constructed CheatManager', 'Unregistering native pre-hook') {
            Test-SaveLoad ($Loads | Where-Object { $_.Contains($text) } | Select-Object -First 1) $Mod | Should -BeFalse
        }
    }
    It 'another mod logging the same text does not' {
        Test-SaveLoad '[2026-12-14 19:18:51.0937839] [Lua] [OtherMod] [debug] hook ClientRestart · state 1' $Mod | Should -BeFalse
    }
    It 'the sample log has exactly 3 save loads, at 19:18:51, 19:20:55 and 19:29:27' {
        $hits = @($Loads | Where-Object { Test-SaveLoad $_ $Mod })
        $hits.Count | Should -Be 3
        ($hits | ForEach-Object { $_.Substring(12, 8) }) -join ',' | Should -Be '19:18:51,19:20:55,19:29:27'
    }
}

Describe 'Get-SaveLoadBar' {
    It 'centres NEW SAVE LOADED in a line as wide as the window' {
        $bar = Get-SaveLoadBar 41
        $bar.Length | Should -Be 41
        $bar.Trim() | Should -Be 'NEW SAVE LOADED'
        $bar.IndexOf('N') | Should -Be 13
    }
    It 'never cuts the text in a narrow window' {
        (Get-SaveLoadBar 5).Trim() | Should -Be 'NEW SAVE LOADED'
    }
}

Describe 'Version' {
    It 'matches the release version in marketplace.json' {
        $json = Get-Content -Raw (Join-Path $PSScriptRoot '../.claude-plugin/marketplace.json') | ConvertFrom-Json
        $WatchLogVersion | Should -Be $json.plugins[0].version
    }
}

Describe 'Domain tags and -Watch' {
    # Lines from the stage 2.1.3 run 3 UE4SS.log with the domain tags added as the mod writes them
    # from 2.2.1d on ("[info] [damage] hit ..."), install path replaced by <GAME>.
    BeforeAll {
        $script:Tagged = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'fixtures' 'tagged-sample.log') -Encoding UTF8
        function script:FindT([string]$text) { $script:Tagged | Where-Object { $_.Contains($text) } | Select-Object -First 1 }
    }
    It 'reads the domain tag after the level' {
        Get-DomainTag (FindT '[damage] hit ') | Should -Be 'damage'
        Get-DomainTag (FindT '[load] start ') | Should -Be 'load'
        Get-DomainTag (FindT '[tempering] main weapon key=') | Should -Be 'tempering'
    }
    It 'an untagged line or an engine line has no tag' {
        Get-DomainTag (Find 'probe now') | Should -Be ''
        Get-DomainTag ($Tagged | Where-Object { $_ -notmatch '\[Lua\]' } | Select-Object -First 1) | Should -Be ''
    }
    It 'splits "damage,tempering" given as one string, lower-cases and drops repeats' {
        Get-WatchList @('Damage,tempering') | Should -Be @('damage', 'tempering')
        Get-WatchList @('damage', 'DAMAGE; weapons') | Should -Be @('damage', 'weapons')
        @(Get-WatchList @()).Count | Should -Be 0
    }
    It 'the tagged start line is still the white on dark blue start line' {
        $line = FindT '[load] start '
        Get-LineKind $line $Mod | Should -Be 'start'
        Get-LineColor 'start' $line | Should -Be @('White', 'DarkBlue')
    }
    It 'the tagged hook ClientRestart line still marks a save load, the registered one does not' {
        Test-SaveLoad (FindT '[save] hook ClientRestart') $Mod | Should -BeTrue
        Test-SaveLoad (FindT '[load] hook ClientRestart registered') $Mod | Should -BeFalse
    }
    It 'without -Watch a tagged line keeps the colour it has today' {
        Get-LineColor 'info' (FindT '[damage] hit ') | Should -Be @('Cyan', $null)
        Get-LineColor 'debug' (FindT '[tempering] main weapon key=') | Should -Be @('Gray', $null)
    }
    It 'with -Watch damage: damage lines green, other feature lines white' {
        $w = @('damage')
        (Get-LineColor 'info' (FindT '[damage] hit ') $ModRules $w)[0] | Should -Be 'Green'
        (Get-LineColor 'info' (FindT '[weapons] config ') $ModRules $w)[0] | Should -Be 'White'
        (Get-LineColor 'debug' (FindT '[tempering] main weapon key=') $ModRules $w)[0] | Should -Be 'White'
        (Get-LineColor 'info' (FindT '[moyuan] character seen') $ModRules $w)[0] | Should -Be 'White'
    }
    It 'with -Watch: common domains keep their colour, [warn] and [error] keep theirs' {
        $w = @('damage')
        (Get-LineColor 'info' (FindT '[menu] events ;') $ModRules $w)[0] | Should -Be 'Cyan'
        (Get-LineColor 'debug' (FindT '[probe] save class') $ModRules $w)[0] | Should -Be 'Gray'
        (Get-LineColor 'warn' '[2026-12-19 17:00:00.0000000] [Lua] [MoYuanSanguine] [warn] [weapons] config X missing' $ModRules $w)[0] | Should -Be 'Yellow'
        (Get-LineColor 'error' '[2026-12-19 17:00:00.0000000] [Lua] [MoYuanSanguine] [error] [damage] hit failed' $ModRules $w)[0] | Should -Be 'Red'
    }
    It 'each feature domain has its own colour when watched' {
        $w = @('weapons', 'tempering', 'moyuan', 'damage')
        (Get-LineColor 'info' (FindT '[weapons] config ') $ModRules $w)[0] | Should -Be 'Blue'
        (Get-LineColor 'info' (FindT '[tempering] tempering ') $ModRules $w)[0] | Should -Be 'Magenta'
        (Get-LineColor 'info' (FindT '[moyuan] character seen') $ModRules $w)[0] | Should -Be 'DarkCyan'
        (Get-LineColor 'info' (FindT '[damage] hit ') $ModRules $w)[0] | Should -Be 'Green'
    }
    It 'a watched domain not in the table takes a spare colour, the next one the second' {
        Get-WatchColor 'sounds' @('damage', 'sounds', 'art') | Should -Be 'DarkGreen'
        Get-WatchColor 'art' @('damage', 'sounds', 'art') | Should -Be 'DarkMagenta'
        Get-WatchColor 'sounds' @('damage') | Should -Be 'White'
    }
    It 'with -Watch, an untagged mod line keeps the colour it has today' {
        (Get-LineColor 'info' (Find 'probe now') $ModRules @('damage'))[0] | Should -Be 'Cyan'
    }
}
