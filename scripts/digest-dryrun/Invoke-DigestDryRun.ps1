<#
.SYNOPSIS
  Tests the resume start digest (plugins/iyu/skills/resume/scripts/digest.sh).

.DESCRIPTION
  Each case builds a continuity root in a temp directory, runs the script under the same sh Claude
  Code uses, and checks the output, its size, and that nothing in the tree changed. The script prints
  the Check commands a handoff names and must never run one, so the cases plant a command that would
  leave a file behind.

.EXAMPLE
  pwsh scripts/digest-dryrun/Invoke-DigestDryRun.ps1
#>
[CmdletBinding()]
param([string]$Script = (Join-Path $PSScriptRoot '../../plugins/iyu/skills/resume/scripts/digest.sh'))

$ErrorActionPreference = 'Stop'
$utf8 = [Text.UTF8Encoding]::new($false, $true)
[Console]::OutputEncoding = [Text.Encoding]::UTF8

function Get-Sh {
    if (-not $IsWindows) { return (Get-Command sh).Source }
    $candidates = @($env:CLAUDE_CODE_GIT_BASH_PATH)
    $git = Get-Command git -ErrorAction SilentlyContinue
    if ($git) { $candidates += Join-Path (Split-Path (Split-Path $git.Source)) 'bin/bash.exe' }
    $candidates += Join-Path $env:ProgramFiles 'Git/bin/bash.exe'
    $found = $candidates | Where-Object { $_ -and (Test-Path -LiteralPath $_) } | Select-Object -First 1
    if (-not $found) { throw 'Git Bash not found; set CLAUDE_CODE_GIT_BASH_PATH.' }
    return $found
}

function New-Root([hashtable]$files, [switch]$Git) {
    $root = Join-Path ([IO.Path]::GetTempPath()) ('digest-dryrun-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
    New-Item -ItemType Directory -Path $root | Out-Null
    foreach ($name in $files.Keys) { [IO.File]::WriteAllText((Join-Path $root $name), $files[$name], $utf8) }
    if ($Git) {
        git -C $root init -q
        git -C $root add -A
        git -C $root -c user.name=t -c user.email=t@example.invalid commit -q -m 'handoff'
        [IO.File]::WriteAllText((Join-Path $root 'later.txt'), 'x', $utf8)
        git -C $root add -A
        git -C $root -c user.name=t -c user.email=t@example.invalid commit -q -m 'a change after the handoff'
    }
    return $root
}

function Get-TreeHashes([string]$root) {
    $h = @{}
    Get-ChildItem -LiteralPath $root -Recurse -File -Force | ForEach-Object {
        $h[$_.FullName.Substring($root.Length)] = (Get-FileHash -LiteralPath $_.FullName -Algorithm SHA256).Hash
    }
    return $h
}

$failed = 0
function Test-Case([string]$name, [string]$root, [string]$today, [string[]]$contains = @(), [string[]]$lacks = @()) {
    $before = Get-TreeHashes $root
    $env:RESUME_DIGEST_TODAY = $today
    $out = (& $sh $Script $root 2>&1 | Out-String)
    $exit = $LASTEXITCODE
    $env:RESUME_DIGEST_TODAY = $null
    $problems = @()
    if ($exit -ne 0) { $problems += "exit code $exit" }
    $bytes = $utf8.GetByteCount($out.Replace("`r`n", "`n"))
    if ($bytes -gt 3000) { $problems += "output is $bytes bytes (cap 3000)" }
    if ($out.Contains([char]0xFFFD)) { $problems += 'output holds a cut character' }
    foreach ($s in $contains) { if (-not $out.Contains($s)) { $problems += "output lacks '$s'" } }
    foreach ($s in $lacks) { if ($out.Contains($s)) { $problems += "output contains '$s'" } }
    $after = Get-TreeHashes $root
    $changed = @($before.Keys | Where-Object { $after[$_] -ne $before[$_] }) + @($after.Keys | Where-Object { -not $before.ContainsKey($_) })
    if ($changed) { $problems += "tree changed: $($changed -join ', ')" }
    if ($problems) {
        $script:failed++
        Write-Host "[FAIL] $name"; $problems | ForEach-Object { Write-Host "    $_" }; Write-Host $out
    } else {
        Write-Host "[PASS] $name"
        Remove-Item -LiteralPath $root -Recurse -Force
    }
}

$sh = Get-Sh

$handoff = @'
# HANDOFF

**Updated**: 2026-10-20

Backlog source: the issue tracker, label ready

## In flight
None

## Next
- Column type inference

## Waiting on you
### HD-1 Registry token
- **Registered**: 2026-09-01 · **Blocks**: publishing
### HD-2 A name
- **Registered**: 2026-10-19 · **Blocks**: nothing

## Watching
### W-1 Upstream fix
- **Registered**: 2026-10-01 · **Blocks**: nothing
- **Check**: `touch SHOULD-NOT-EXIST` · **Next check**: 2026-10-18 · **Last seen**: 10-11 open
### W-2 Review reply
- **Check**: `later-command` · **Next check**: 10-30 · **Last seen**: 10-11 open
### W-3 Next release
- **Check**: `release-command` · **Next check**: when the next tag appears
'@

Test-Case 'due-watching-and-git' (New-Root @{ 'HANDOFF.md' = $handoff } -Git) '2026-10-20' `
    -contains @('W-1 Upstream fix (line 20,', 'touch SHOULD-NOT-EXIST', 'watching: 3 entries · 1 due · 1 wait on an event', 'next dated check 10-30',
        'waiting on you: 2 entries · oldest registered 2026-09-01 · 1 older than 14 days', 'declared Backlog source: the issue tracker',
        'a change after the handoff', '1 commit(s)', 'ROADMAP.md none') `
    -lacks @('later-command', 'release-command')

$history = "# HISTORY`n`n- **2026-10-20** d - x (cycle-04)`n- **2026-10-19** c - x (cycle-03)`n  a wrapped line`n- **2026-10-18** b - x (cycle-02)`n- **2026-10-17** a - x (cycle-01)`n"
$strands = "# STRANDS`n`n## 진행 중`n- running`n`n## 중단됨 (복귀 검토 후보)`n- parked - 마지막: 2026-10-01`n`n## 완료·졸업`n- done`n"
$fenced = "# HANDOFF`n`n## Next`n``````text`n## not a section`n```````n- x`n`n## Watching`n- None"
Test-Case 'line-ranges-to-read' (New-Root @{ 'HANDOFF.md' = $fenced; 'HISTORY.md' = $history; 'STRANDS.md' = $strands }) '2026-10-20' `
    -contains @('read HANDOFF.md by lines: top 1-2 · "Next" 3-8 · "Watching" 9-10', 'HISTORY.md newest entries: lines 3-6', 'STRANDS.md 중단됨: 1 entry, lines 6-8') `
    -lacks @('not a section')
Test-Case 'ranges-it-cannot-give-are-said' (New-Root @{ 'HANDOFF.md' = "# HANDOFF`n"; 'HISTORY.md' = "# HISTORY`n"; 'STRANDS.md' = "# STRANDS`n" }) '2026-10-20' `
    -contains @('top 1-1', 'HISTORY.md: no list entry found', 'STRANDS.md: no 중단됨 section')

Test-Case 'a-declared-source-is-not-shown-beside-a-roadmap' (New-Root @{ 'HANDOFF.md' = $handoff; 'ROADMAP.md' = "# ROADMAP`n" }) '2026-10-20' `
    -contains @('git: not a repository') -lacks @('declared Backlog source')

$wrap = "# HANDOFF`n`n## Watching`n### W-1 Year end`n- **Check**: ``old-year`` · **Next check**: 12-30`n### W-2 New year`n- **Check**: ``new-year`` · **Next check**: 01-05`n"
Test-Case 'month-day-just-after-new-year' (New-Root @{ 'HANDOFF.md' = $wrap }) '2027-01-02' -contains @('old-year', '1 due') -lacks @('new-year')
Test-Case 'month-day-just-before-new-year' (New-Root @{ 'HANDOFF.md' = $wrap }) '2026-12-31' -contains @('old-year', '1 due') -lacks @('new-year')

$many = "# HANDOFF`n`n## Watching`n" + ((1..60 | ForEach-Object { "### W-$_ 상대의 답을 기다리는 항목 — 설명이 긴 제목`n- **Check**: ``확인 명령 $_`` · **Next check**: 2026-10-01`n" }) -join '')
Test-Case 'cut-at-the-cap-on-a-line-boundary' (New-Root @{ 'HANDOFF.md' = $many }) '2026-10-20' -contains @('60 due', 'digest cut at 3000 bytes')

$listed = @'
# HANDOFF

## Waiting on you
- **H1** type the stage command. **Registered** 2026-10-01
- **G1** publish. **Registered** 2026-10-02

## Watching
> Things that wait on time.
- **Weekday run**: Check `tail -3 a.log` · `tail -3 b.log` · Next check 10-18 · Last seen 10-17 ok
- **Key expiry** — Check: `expiry-command` · Next check 11-08 (expires 2026-10-01) · Last seen 10-11
- **Review**: **Check** tracker tail · **Next check** every resume · **Last seen** 2026-10-01 · nothing
1. **Signing note**: 확인 `korean-command` · 다음 확인: 다음 resume
2. **Registry**: Check `registry-command`
   - **Next check**: 2026-10-19
'@

Test-Case 'watching-written-as-a-list' (New-Root @{ 'HANDOFF.md' = $listed }) '2026-10-20' `
    -contains @('watching: 5 entries · 2 due · 1 wait on an event, not a date · 1 with no readable Next check', 'next dated check 11-08',
        'Weekday run', 'tail -3 a.log` · `tail -3 b.log', 'registry-command', 'waiting on you: no ### entry · 2 list item(s) in the section — read it') `
    -lacks @('expiry-command', 'korean-command')

Test-Case 'sections-that-say-none' (New-Root @{ 'HANDOFF.md' = "# HANDOFF`n`n## Waiting on you`nNone`n`n## Watching`n- None`n" }) '2026-10-20' `
    -contains @('waiting on you: 0 entries', 'watching: 0 entries · 0 due') -lacks @('list item')

Test-Case 'no-continuity-documents' (New-Root @{ 'notes.md' = 'x' }) '2026-10-20' -contains @('handoff: none', 'HANDOFF.md none')

if ($failed) { Write-Host "$failed case(s) failed."; exit 1 }
Write-Host 'All cases passed.'
