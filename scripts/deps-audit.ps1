# Third-party dependency governance audit (Windows PowerShell 5.1+).
# Scans the canonical manifest (default: docs/reference/third-party-licenses.md)
# and any optional lock manifests listed below, plus DEPS_AUDIT_LOCK_FILE.
#
# Structural check: only markdown tables whose header declares a component
# column are treated as inventory rows. Policy tables and prose such as
# "disallow GPL" are ignored, so policy text never causes false positives.
# Each cell is checked as a WHOLE value for banned licences (GPL / AGPL;
# LGPL is allowed), and for deprecated / departed / unknown-licence markers.
# Set DEPS_AUDIT_FILE to override the manifest (useful for testing).
# Set DEPS_AUDIT_STRICT=1 to treat unverified status as a failure (gate -Release).
# Exit code: 0 = clean, 1 = violation, 2 = usage error.
# Contract: docs/reference/scripts.md
# NOTE: intentionally ASCII-only for Windows PowerShell 5.1 without a BOM.
param(
    [switch]$Help
)
if ($Help) {
    Write-Host "Usage: powershell -NoProfile -File scripts/deps-audit.ps1"
    exit 0
}
if ($args.Count -gt 0) {
    Write-Host "[FAIL] Step failed: deps-audit usage (unexpected arguments: $($args -join ' '))"
    exit 2
}
$ErrorActionPreference = 'Stop'

$scriptDir = $PSScriptRoot
$repoRoot = Split-Path -Parent $scriptDir
if ($env:DEPS_AUDIT_FILE) {
    $manifest = $env:DEPS_AUDIT_FILE
    $manifestLabel = 'DEPS_AUDIT_FILE'
} else {
    $manifest = Join-Path $repoRoot 'docs/reference/third-party-licenses.md'
    $manifestLabel = 'docs/reference/third-party-licenses.md'
}
$strict = ($env:DEPS_AUDIT_STRICT -eq '1')

$optionalLocks = @(
    (Join-Path $repoRoot 'docs/reference/dependencies.lock'),
    (Join-Path $repoRoot 'docs/reference/dependencies.lock.md'),
    (Join-Path $repoRoot 'docs/reference/dependencies.lock.json'),
    (Join-Path $repoRoot 'livehub-core/dependency-lock.json'),
    (Join-Path $repoRoot 'livehub-harmonyos/oh-package-lock.json5')
)
if ($env:DEPS_AUDIT_LOCK_FILE) { $optionalLocks += $env:DEPS_AUDIT_LOCK_FILE }

$script:findings = New-Object System.Collections.ArrayList
function Add-Finding([string]$label, [string]$category, [int]$line, [string]$row) {
    [void]$script:findings.Add([pscustomobject]@{ Label = $label; Category = $category; LineNumber = $line; Row = $row })
}
function Write-Info([string]$m) { Write-Host "[INFO] $m" }
function Write-Warn([string]$m) { Write-Host "[WARN] $m" }
function Write-Bad([string]$m)  { Write-Host "[FAIL] $m" }

# Chinese labels built from code points so this file stays ASCII-only.
$zhComponent = -join [char[]]@(0x7EC4, 0x4EF6)                     # component
$zhModule    = -join [char[]]@(0x6A21, 0x5757)                     # module
$zhLicence   = -join [char[]]@(0x8BB8, 0x53EF, 0x8BC1)             # license
$zhUnknown   = -join [char[]]@(0x672A, 0x77E5)                     # unknown
$zhNoLicence = -join [char[]]@(0x65E0, 0x8BB8, 0x53EF, 0x8BC1)     # no license
$zhUnverified = -join [char[]]@(0x5F85, 0x6838, 0x5B9E)            # unverified
$zhTbd       = -join [char[]]@(0x5F85, 0x5B9A)                     # tbd

$headerComponentRe = "(?i)($zhComponent|component|package|dependency|library|$zhModule)"
$headerLicenceRe   = "(?i)(licen[cs]e|$zhLicence)"
$bannedRe          = '^(a)?gpl([- ]?v?[0-9]+(\.[0-9]+)*)?(\+|-only|-or-later| or later)?$'
$unknownRe         = "^(unknown|none|no licen[cs]e|noassertion|n/a|tbd|$zhUnknown|$zhNoLicence|$zhUnverified|$zhTbd)$"
$trimRe            = '^[\s*_`]+|[\s*_`]+$'
$sepRe             = '[|:\s\-]'

Write-Host "== LiveHub dependency audit =="

if (-not (Test-Path -LiteralPath $manifest -PathType Leaf)) {
    if ($env:DEPS_AUDIT_FILE) {
        Write-Bad "Manifest specified by DEPS_AUDIT_FILE not found: $manifest"
        exit 1
    }
    Write-Info "No dependency manifest found at '$manifest' (nothing to audit)."
    Write-Host "Result: OK (skipped)"
    exit 0
}
Write-Info "Auditing '$manifest'"

function Scan-Markdown([string]$path, [string]$label) {
    $lines = Get-Content -LiteralPath $path -Encoding UTF8
    $inTable = $false
    $inInv = $false
    $licCol = 0
    $count = 0
    for ($i = 0; $i -lt $lines.Count; $i++) {
        $line = [string]$lines[$i]
        if ($line -notmatch '^\s*\|') { $inTable = $false; $inInv = $false; $licCol = 0; continue }
        $stripped = $line -replace $sepRe, ''
        if ([string]::IsNullOrEmpty($stripped)) { continue }

        $rawCells = $line -split '\|'
        $cells = @()
        for ($k = 1; $k -lt $rawCells.Count - 1; $k++) {
            $cells += ($rawCells[$k] -replace $trimRe, '')
        }

        if (-not $inTable) {
            $inTable = $true
            $inInv = $false
            $licCol = 0
            for ($k = 0; $k -lt $cells.Count; $k++) {
                if ($cells[$k] -match $headerComponentRe) { $inInv = $true }
                if ($licCol -eq 0 -and $cells[$k] -match $headerLicenceRe) { $licCol = $k + 1 }
            }
            continue
        }
        if (-not $inInv) { continue }
        $count++
        for ($k = 0; $k -lt $cells.Count; $k++) {
            $cell = $cells[$k]
            if ([string]::IsNullOrEmpty($cell)) { continue }
            $low = $cell.ToLowerInvariant()
            if ($low -match $bannedRe) { Add-Finding $label 'BAN' ($i + 1) $line.Trim() }
            if ($low -match 'deprecated|departed') { Add-Finding $label 'DEPRECATED' ($i + 1) $line.Trim() }
            if (($k + 1) -eq $licCol -and $low -match $unknownRe) {
                Add-Finding $label 'UNKNOWN' ($i + 1) $line.Trim()
            }
            if ($low -match [regex]::Escape($zhUnverified) -and ($k + 1) -ne $licCol) {
                Add-Finding $label 'UNVERIFIED' ($i + 1) $line.Trim()
            }
        }
    }
    return $count
}

function Scan-LockJson([string]$path, [string]$label) {
    $lines = Get-Content -LiteralPath $path -Encoding UTF8
    for ($i = 0; $i -lt $lines.Count; $i++) {
        $line = [string]$lines[$i]
        if ($line -match '"(licen[cs]e|licen[cs]eType)"\s*:\s*"([^"]*)"') {
            $low = $Matches[2].ToLowerInvariant()
            if ($low -match $bannedRe) { Add-Finding $label 'BAN' ($i + 1) $line.Trim() }
            elseif ($low -match $unknownRe) { Add-Finding $label 'UNKNOWN' ($i + 1) $line.Trim() }
        }
        if ($line -match '^\s*"[^"]+"\s*:\s*"(\^|~|\*|latest)') {
            Add-Finding $label 'FLOATING' ($i + 1) $line.Trim()
        }
        if ($line -match '"(deprecated|departed)"\s*:\s*(true|"[^"]+")') {
            Add-Finding $label 'DEPRECATED' ($i + 1) $line.Trim()
        }
    }
}

$entryCount = 0
if ($manifest -match '\.(md|lock)$') {
    $entryCount += [int](Scan-Markdown $manifest $manifestLabel)
} else {
    Scan-LockJson $manifest $manifestLabel
}

$lockCount = 0
foreach ($lock in $optionalLocks) {
    if (-not (Test-Path -LiteralPath $lock -PathType Leaf)) { continue }
    $lockCount++
    $label = $lock
    if ($repoRoot -and $lock.StartsWith($repoRoot)) {
        $label = $lock.Substring($repoRoot.Length).TrimStart('\', '/')
    }
    if ($env:DEPS_AUDIT_LOCK_FILE -and $lock -eq $env:DEPS_AUDIT_LOCK_FILE) { $label = 'DEPS_AUDIT_LOCK_FILE' }
    if ($lock -match '\.(md|lock)$') {
        $entryCount += [int](Scan-Markdown $lock $label)
    } else {
        Scan-LockJson $lock $label
    }
}
Write-Info "Optional lock manifest(s) scanned: $lockCount"
Write-Info "Parsed $entryCount non-separator component row(s) from inventory table(s)."

$problems = 0
function Print-Category([string]$category, [string]$msg) {
    $rows = @($script:findings | Where-Object { $_.Category -eq $category })
    if ($rows.Count -gt 0) {
        Write-Bad $msg
        foreach ($r in $rows) { Write-Host ("  {0}:{1}: {2}" -f $r.Label, $r.LineNumber, $r.Row) }
        $script:problems = 1
    }
}
Print-Category 'BAN'        'Forbidden GPL/AGPL licence(s) in component rows (LGPL is allowed):'
Print-Category 'DEPRECATED' 'Deprecated/departed component marker(s):'
Print-Category 'UNKNOWN'    'Unknown or missing licence(s) in component rows:'
Print-Category 'FLOATING'   'Floating (unpinned) version specifier(s) in lockfile(s):'

$unverified = @($script:findings | Where-Object { $_.Category -eq 'UNVERIFIED' })
if ($unverified.Count -gt 0) {
    if ($strict) {
        Write-Bad 'Unverified licence status(es) (DEPS_AUDIT_STRICT=1):'
        foreach ($r in $unverified) { Write-Host ("  {0}:{1}: {2}" -f $r.Label, $r.LineNumber, $r.Row) }
        $problems = 1
    } else {
        Write-Warn 'Unverified licence status(es) in component rows (must be resolved before release):'
        foreach ($r in $unverified) { Write-Host ("  {0}:{1}: {2}" -f $r.Label, $r.LineNumber, $r.Row) }
    }
}

Write-Host ""
if ($problems -ne 0) {
    Write-Host "Result: FAILED"
    exit 1
}
Write-Host "[ OK ] No banned licences, deprecated/departed components or unknown licences in component rows."
Write-Host "Result: OK"
exit 0
