# Validate commit titles against docs/reference/commit-conventions.md and
# (optionally) validate tags against docs/reference/versioning-and-release.md.
# Read-only: never creates, moves or deletes commits or tags.
#
# Usage:
#   powershell -NoProfile -File scripts/check-commits.ps1 [-Count N] [-Base REF] [-Range A..B] [-CheckTags]
#   powershell -NoProfile -File scripts/check-commits.ps1 -Subject "feat(core): add ..." [-CheckTags]
#
# Default range: most recent 1 commit (-Count 1). With -Base REF or
# COMMITS_BASE env var: `git log <base>..HEAD`.
# -CheckTags permits only annotated vX.Y.Z / vX.Y.Z-rc.N release tags;
# process tags (merged/*, build/*, ...) and lightweight tags are rejected.
# Exit code: 0 = clean, 1 = violation, 2 = usage error.
# Contract: docs/reference/scripts.md
# NOTE: intentionally ASCII-only for Windows PowerShell 5.1 without a BOM.
param(
    [int]$Count = 1,
    [string]$Base = '',
    [string]$Range = '',
    [string]$Subject = '',
    [switch]$CheckTags,
    [switch]$Help
)
if ($Help) {
    Write-Host "Usage: powershell -NoProfile -File scripts/check-commits.ps1 [-Count N] [-Base REF] [-Range A..B] [-CheckTags] [-Subject TEXT]"
    exit 0
}
if ($args.Count -gt 0) {
    Write-Host "[FAIL] Step failed: check-commits usage (unexpected arguments: $($args -join ' '))"
    exit 2
}
$ErrorActionPreference = 'Stop'

if ($env:COMMITS_BASE -and -not $Base) { $Base = $env:COMMITS_BASE }
if ($Count -lt 1) {
    Write-Host "[FAIL] Step failed: check-commits usage (-Count must be a positive integer)"
    exit 2
}
if ($Subject -and ($Base -or $Range -or $Count -ne 1)) {
    Write-Host "[FAIL] Step failed: check-commits usage (-Subject cannot be combined with -Count/-Base/-Range)"
    exit 2
}

$formatRe = '^(feat|fix|docs|test|refactor|perf|build|ci|chore|revert)(\([a-z0-9]+(-[a-z0-9]+)*\))?!?: [a-z]'
$cjkRe = '[\u3400-\u4DBF\u4E00-\u9FFF\uF900-\uFAFF\u3000-\u303F\uFF00-\uFFEF]'
$idRe = '\b(T[0-9]{2,}|PHASE[0-9]+|R[0-9]{2})\b'
$severityRe = '\b(P[0-9]|S[0-9])\b'
$dateRe = '(19|20)[0-9]{2}-[0-9]{2}-[0-9]{2}'
$tagRe = '^v(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)(-rc\.[1-9][0-9]*)?$'

$script:issues = 0
function Write-Info([string]$m) { Write-Host "[INFO] $m" }
function Write-Bad([string]$m)  { Write-Host "[FAIL] $m"; $script:issues++ }
function Test-Subject([string]$label, [string]$s) {
    $reasons = @()
    # commit-conventions.md limits the <subject> part to 72 characters.
    $subj = $s -replace '^[a-z]+(\([a-z0-9-]+\))?!?: ', ''
    if ($subj.Length -gt 72) { $reasons += "subject length=$($subj.Length) (>72)" }
    if ($s -cnotmatch $formatRe) { $reasons += 'not Conventional Commits (type/scope/lowercase subject)' }
    if ($s -match $cjkRe) { $reasons += 'Chinese/CJK or full-width characters' }
    if ($s -match $idRe) { $reasons += 'requirement/plan ID (T014/PHASE1/R02)' }
    if ($s -match $severityRe) { $reasons += 'review severity (P0/S1)' }
    if ($s -match $dateRe) { $reasons += 'date/timestamp' }
    if ($s -match '\.$') { $reasons += 'trailing period' }
    if ($reasons.Count -gt 0) {
        Write-Bad "Invalid commit title [$label]: $s"
        Write-Host ("       reasons: {0}" -f ($reasons -join '; '))
    }
}

Write-Host "== LiveHub commit & tag check =="
$inside = (& git rev-parse --is-inside-work-tree 2>$null)
if ($LASTEXITCODE -ne 0 -or $inside -ne 'true') {
    Write-Host "[FAIL] Step failed: check-commits (current directory is not a git repository)"
    exit 1
}

if ($Subject) {
    Write-Info "Checking provided subject (no git history read)."
    Test-Subject 'provided-subject' $Subject
} elseif ($Base) {
    & git rev-parse --verify "${Base}^{commit}" 2>$null | Out-Null
    if ($LASTEXITCODE -ne 0) {
        Write-Host "[FAIL] Step failed: check-commits (invalid base ref '$Base')"
        exit 1
    }
    Write-Info "Checking commit titles in range '$Base..HEAD'."
    $rows = @(& git log "$Base..HEAD" --format='%h%x09%s')
    foreach ($row in $rows) {
        $parts = ([string]$row).Split("`t", 2)
        if ($parts.Count -eq 2 -and $parts[0]) { Test-Subject $parts[0] $parts[1] }
    }
} elseif ($Range) {
    Write-Info "Checking commit titles in range '$Range'."
    $rows = @(& git log $Range --format='%h%x09%s')
    if ($LASTEXITCODE -ne 0) {
        Write-Host "[FAIL] Step failed: check-commits (invalid range '$Range')"
        exit 1
    }
    foreach ($row in $rows) {
        $parts = ([string]$row).Split("`t", 2)
        if ($parts.Count -eq 2 -and $parts[0]) { Test-Subject $parts[0] $parts[1] }
    }
} else {
    Write-Info "Checking the most recent $Count commit title(s)."
    $rows = @(& git log -n $Count --format='%h%x09%s')
    foreach ($row in $rows) {
        $parts = ([string]$row).Split("`t", 2)
        if ($parts.Count -eq 2 -and $parts[0]) { Test-Subject $parts[0] $parts[1] }
    }
}

if ($CheckTags) {
    Write-Host "-- tag check (annotated vX.Y.Z / vX.Y.Z-rc.N only) --"
    $tagRows = @(& git for-each-ref --format='%(refname:short)%09%(objecttype)%09%(subject)' refs/tags)
    $tagCount = 0
    foreach ($row in $tagRows) {
        $parts = ([string]$row).Split("`t", 3)
        if ($parts.Count -lt 2 -or -not $parts[0]) { continue }
        $tagCount++
        if ($parts[1] -ne 'tag') {
            Write-Bad "Lightweight tag '$($parts[0])' is forbidden; use 'git tag -a $($parts[0]) -m ""Release $($parts[0])""'."
        } elseif ($parts[0] -cnotmatch $tagRe) {
            Write-Bad "Process/invalid tag '$($parts[0])' is forbidden; only vX.Y.Z or vX.Y.Z-rc.N release tags are allowed."
        }
    }
    Write-Info "Inspected $tagCount tag(s)."
}

Write-Host ""
if ($issues -ne 0) {
    Write-Host "[FAIL] Step failed: check-commits ($issues issue(s))"
    exit 1
}
Write-Host "[ OK ] Commit titles (and tags, if checked) comply with the SSOT conventions."
exit 0
