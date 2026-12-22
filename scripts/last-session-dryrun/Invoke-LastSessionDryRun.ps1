<#
.SYNOPSIS
  Tests what resume recovers from earlier sessions (plugins/iyu/skills/resume/scripts/last-session.sh).

.DESCRIPTION
  Each case writes a handoff with a known time and synthetic transcripts in a temp directory, runs the
  script under the same sh Claude Code uses, and checks the output, its size, and that nothing changed.

.EXAMPLE
  pwsh scripts/last-session-dryrun/Invoke-LastSessionDryRun.ps1
#>
[CmdletBinding()]
param([string]$Script = (Join-Path $PSScriptRoot '../../plugins/iyu/skills/resume/scripts/last-session.sh'))

$ErrorActionPreference = 'Stop'
$utf8 = [Text.UTF8Encoding]::new($false, $true)
[Console]::OutputEncoding = [Text.Encoding]::UTF8
$Script = (Resolve-Path $Script).Path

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

# --- transcript records, in the shape Claude Code writes them -------------------------------------
function Line($o) { ConvertTo-Json -InputObject $o -Depth 9 -Compress }
function Ask([string]$t, [string]$text, [hashtable]$more = @{}) {
    Line ([ordered]@{ isSidechain = [bool]$more.side; type = 'user'; message = [ordered]@{ role = 'user'; content = $text }; isMeta = [bool]$more.meta; isCompactSummary = [bool]$more.summary; timestamp = $t })
}
function Reply([string]$t, [string]$text, [string]$stop = 'end_turn', [switch]$ApiError) {
    $r = [ordered]@{ isSidechain = $false; message = [ordered]@{ role = 'assistant'; content = @([ordered]@{ type = 'text'; text = $text }); stop_reason = $stop }; type = 'assistant'; timestamp = $t }
    if ($ApiError) { $r.isApiErrorMessage = $true }
    Line $r
}
function Call([string]$t) {
    Line ([ordered]@{ isSidechain = $false; message = [ordered]@{ role = 'assistant'; content = @([ordered]@{ type = 'tool_use'; name = 'Bash'; input = @{ command = 'x' } }); stop_reason = 'tool_use' }; type = 'assistant'; timestamp = $t })
    Line ([ordered]@{ isSidechain = $false; type = 'user'; message = [ordered]@{ role = 'user'; content = @([ordered]@{ type = 'tool_result'; content = 'SECRET-IN-TOOL-OUTPUT' }) }; timestamp = $t })
}

$failed = 0
$sh = Get-Sh
# $sessions: id -> transcript lines, oldest first. The handoff is committed at 10:00Z.
function Test-Case([string]$name, $sessions, [string[]]$contains = @(), [string[]]$lacks = @(), [switch]$NoHandoff, [switch]$Ignored, [string]$self = 'self', [switch]$Live, [switch]$NoFolder) {
    $tmp = Join-Path ([IO.Path]::GetTempPath()) ('last-session-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
    $root = Join-Path $tmp 'root'; $dir = Join-Path $tmp 'transcripts'
    New-Item -ItemType Directory -Path $root, $dir | Out-Null
    git -C $root init -q
    if (-not $NoHandoff) {
        $file = Join-Path $root 'HANDOFF.md'
        [IO.File]::WriteAllText($file, "# HANDOFF`n", $utf8)
        if ($Ignored) {
            [IO.File]::WriteAllText((Join-Path $root '.gitignore'), "HANDOFF.md`n", $utf8)
            [IO.File]::SetLastWriteTimeUtc($file, [DateTime]::new(2026, 10, 20, 10, 0, 0, [DateTimeKind]::Utc))
        }
        git -C $root add -A
        $env:GIT_COMMITTER_DATE = '2026-10-20T19:00:00+09:00'
        git -C $root -c user.name=t -c user.email=t@example.invalid commit -q -m 'handoff'
        $env:GIT_COMMITTER_DATE = $null
    }
    $n = 0
    foreach ($id in $sessions.Keys) {
        $f = Join-Path $dir "$id.jsonl"
        [IO.File]::WriteAllText($f, (($sessions[$id] -join "`n") + "`n"), $utf8)
        if (-not $Live) { [IO.File]::SetLastWriteTimeUtc($f, [DateTime]::UtcNow.AddHours(-9).AddMinutes($n++)) }
    }
    $before = Get-ChildItem $tmp -Recurse -File | Get-FileHash | ForEach-Object { $_.Path + $_.Hash }
    $env:RESUME_SESSION_ID = $self; $env:RESUME_TRANSCRIPTS = if ($NoFolder) { Join-Path $tmp 'none' } else { $dir }
    if (-not $self) { $sid = $env:CLAUDE_CODE_SESSION_ID; $env:CLAUDE_CODE_SESSION_ID = $null }
    $out = (& $sh $Script $root 2>&1 | Out-String); $exit = $LASTEXITCODE
    if (-not $self) { $env:CLAUDE_CODE_SESSION_ID = $sid }
    $env:RESUME_SESSION_ID = $null; $env:RESUME_TRANSCRIPTS = $null
    $after = Get-ChildItem $tmp -Recurse -File | Get-FileHash | ForEach-Object { $_.Path + $_.Hash }
    $problems = @()
    if ($exit -ne 0) { $problems += "exit code $exit" }
    $bytes = $utf8.GetByteCount($out.Replace("`r`n", "`n"))
    if ($bytes -gt 3000) { $problems += "output is $bytes bytes (cap 3000)" }
    if ($out.Contains([char]0xFFFD)) { $problems += 'output holds a cut character' }
    if ($out.Contains('SECRET-IN-TOOL-OUTPUT')) { $problems += 'output holds tool output' }
    foreach ($s in $contains) { if (-not $out.Contains($s)) { $problems += "output lacks '$s'" } }
    foreach ($s in $lacks) { if ($out.Contains($s)) { $problems += "output contains '$s'" } }
    if (Compare-Object @($before) @($after)) { $problems += 'files changed' }
    if ($problems) { $script:failed++; Write-Host "[FAIL] $name"; $problems | ForEach-Object { Write-Host "    $_" }; Write-Host $out }
    else { Write-Host "[PASS] $name"; Remove-Item -LiteralPath $tmp -Recurse -Force }
}

$d = '2026-10-20T'
$covered = 'nothing after the handoff'
$worked = @((Ask "${d}09:00:00.000Z" 'build the exporter'), (Reply "${d}09:30:00.000Z" 'built'))
$closing = @((Call "${d}10:00:05.000Z")) + @(Reply "${d}10:00:20.000Z" 'All done, handoff written.')

Test-Case 'closed-with-a-handoff' ([ordered]@{ old = $worked + $closing }) -contains $covered -lacks 'exporter'
Test-Case 'a-request-after-the-handoff' ([ordered]@{ old = $worked + $closing + @((Ask "${d}11:00:00.000Z" 'approve G2'), (Reply "${d}11:05:00.000Z" 'Moved the archive to the shared disk.')) }) `
    -contains 'approve G2', 'shared disk', '1 request(s)' -lacks 'MID-TURN'
Test-Case 'handoff-written-early-then-cut-off' ([ordered]@{ old = $worked + (1..6 | ForEach-Object { Call "${d}10:1${_}:00.000Z" }) }) `
    -contains 'STOPPED MID-TURN', '6 tool call(s)', 'in hand at the handoff: build the exporter'
Test-Case 'cut-off-right-after-the-handoff' ([ordered]@{ old = $worked + @(Call "${d}10:01:00.000Z") }) -contains 'STOPPED MID-TURN'
Test-Case 'stopped-by-an-api-error' ([ordered]@{ old = $worked + @((Ask "${d}11:00:00.000Z" 'go on'), (Reply "${d}11:01:00.000Z" 'usage limit reached' 'stop_sequence' -ApiError)) }) -contains 'STOPPED MID-TURN', 'usage limit reached'
Test-Case 'interrupted-by-the-user' ([ordered]@{ old = $worked + $closing + @((Ask "${d}11:00:00.000Z" 'try the other way'), (Ask "${d}11:01:00.000Z" '[Request interrupted by user]')) }) -contains 'try the other way', 'MID-TURN' -lacks 'Request interrupted'
Test-Case 'no-handoff-at-all' ([ordered]@{ old = $worked }) -NoHandoff -contains 'no HANDOFF.md', 'build the exporter', 'built'
Test-Case 'handoff-ignored-by-git-uses-its-file-time' ([ordered]@{ old = $worked + @((Ask "${d}11:00:00.000Z" 'later request'), (Reply "${d}11:05:00.000Z" 'ok')) }) -Ignored -contains 'later request' -lacks 'asked 10-20 09:00Z'
Test-Case 'this-session-is-left-out' ([ordered]@{ old = $worked + $closing; self = @(Ask "${d}12:00:00.000Z" 'resume please') }) -contains $covered -lacks 'resume please'
Test-Case 'this-session-unknown-is-the-newest' ([ordered]@{ old = $worked + $closing; now = @(Ask "${d}12:00:00.000Z" 'resume please') }) -self '' -contains $covered -lacks 'resume please'
Test-Case 'another-session-still-running' ([ordered]@{ old = $worked + @((Ask "${d}11:00:00.000Z" 'long job'), (Call "${d}11:01:00.000Z")) }) -Live -contains 'may still be running' -lacks 'MID-TURN'
Test-Case 'records-that-are-not-the-user' ([ordered]@{ old = $worked + $closing + @((Ask "${d}11:00:00.000Z" 'skill body' @{ meta = $true }), (Ask "${d}11:00:01.000Z" 'subagent prompt' @{ side = $true }), (Ask "${d}11:00:02.000Z" '<task-notification>x</task-notification>'), 'not json', '{"type":"user"}') }) -contains $covered
Test-Case 'a-command-and-a-summary' ([ordered]@{ old = $worked + @((Ask "${d}11:00:00.000Z" "<command-message>x</command-message>`n<command-name>/iyu:ship</command-name>`n<command-args>1.2.0</command-args>"), (Ask "${d}11:01:00.000Z" 'long summary text' @{ summary = $true }), (Reply "${d}11:02:00.000Z" 'shipped')) }) -contains '/iyu:ship 1.2.0', 'a summary of the whole session is at line 4' -lacks 'long summary text'
Test-Case 'quotes-and-backslashes' ([ordered]@{ old = $worked + @((Ask "${d}11:00:00.000Z" 'say "timestamp":"x" and C:\new\temp'), (Reply "${d}11:05:00.000Z" 'ok')) }) -contains 'say "timestamp":"x" and C:\new\temp'
$long = '아주 긴 한국어 요청 — ' * 200
Test-Case 'stays-under-the-cap' ([ordered]@{ a = (1..9 | ForEach-Object { Ask "${d}11:0${_}:00.000Z" $long; Reply "${d}11:0${_}:30.000Z" $long }); b = (1..9 | ForEach-Object { Ask "${d}12:0${_}:00.000Z" $long; Reply "${d}12:0${_}:30.000Z" $long }) }) -contains '9 request(s)', 'cut at 3000 bytes'
Test-Case 'no-transcript-folder' ([ordered]@{ old = $worked }) -NoFolder -contains 'no transcript folder'

if ($failed) { Write-Host "$failed case(s) failed."; exit 1 }
Write-Host 'All cases passed.'
