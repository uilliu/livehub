# Verify AGENTS.md and CONTRIBUTING.md are byte-identical (after CRLF->LF
# normalization) across three locations and contain no host absolute paths:
#   livehub/                 (canonical, source repo root)
#   livehub/livehub-harmonyos/
#   livehub-docs/            (sibling user docs repo)
# Overrides (for testing / custom checkouts):
#   DOCSYNC_REPO_ROOT  default: parent of scripts/
#   DOCSYNC_DOCS_ROOT  default: <DOCSYNC_REPO_ROOT>/../livehub-docs
# Exit code: 0 = all copies synced and clean, 1 = mismatch or path violation,
#            2 = usage error.
# Contract: docs/reference/scripts.md
# NOTE: intentionally ASCII-only for Windows PowerShell 5.1 without a BOM.
param(
    [switch]$Help
)
if ($Help) {
    Write-Host "Usage: powershell -NoProfile -File scripts/check-doc-sync.ps1"
    exit 0
}
if ($args.Count -gt 0) {
    Write-Host "[FAIL] Step failed: check-doc-sync usage (unexpected arguments: $($args -join ' '))"
    exit 2
}
$ErrorActionPreference = 'Stop'

$scriptDir = $PSScriptRoot
if ($env:DOCSYNC_REPO_ROOT) {
    $repoRoot = $env:DOCSYNC_REPO_ROOT
} else {
    $repoRoot = Split-Path -Parent $scriptDir
}
if ($env:DOCSYNC_DOCS_ROOT) {
    $docsRoot = $env:DOCSYNC_DOCS_ROOT
} else {
    $docsRoot = Join-Path (Split-Path -Parent $repoRoot) 'livehub-docs'
}

$docNames = @('AGENTS.md', 'CONTRIBUTING.md')
$locations = @(
    [pscustomobject]@{ Dir = $repoRoot; Label = 'livehub/' },
    [pscustomobject]@{ Dir = (Join-Path $repoRoot 'livehub-harmonyos'); Label = 'livehub/livehub-harmonyos/' },
    [pscustomobject]@{ Dir = $docsRoot; Label = 'livehub-docs/' }
)

$issues = 0
function Write-Info([string]$m) { Write-Host "[INFO] $m" }
function Write-Bad([string]$m)  { Write-Host "[FAIL] $m"; $script:issues++ }
function Read-Normalized([string]$path) {
    $text = [System.IO.File]::ReadAllText($path, [System.Text.Encoding]::UTF8)
    return $text.Replace("`r`n", "`n").Replace("`r", "`n")
}

Write-Host "== LiveHub doc sync check =="

foreach ($name in $docNames) {
    $canonical = Join-Path $repoRoot $name
    if (-not (Test-Path -LiteralPath $canonical -PathType Leaf)) {
        Write-Bad "Missing canonical '$name' at livehub/"
        continue
    }
    $baseText = Read-Normalized $canonical
    Write-Info "Canonical: livehub/$name"

    foreach ($loc in $locations) {
        $candidate = Join-Path $loc.Dir $name
        if (-not (Test-Path -LiteralPath $candidate -PathType Leaf)) {
            Write-Bad "'$name' missing in $($loc.Label) ($candidate)"
            continue
        }
        $copyText = Read-Normalized $candidate
        if ($baseText -cne $copyText) {
            Write-Bad "'$name' differs between livehub/ and $($loc.Label)"
            $baseLines = $baseText -split "`n"
            $copyLines = $copyText -split "`n"
            $max = [Math]::Max($baseLines.Count, $copyLines.Count)
            $shown = 0
            for ($i = 0; $i -lt $max -and $shown -lt 5; $i++) {
                $a = if ($i -lt $baseLines.Count) { $baseLines[$i] } else { '<missing>' }
                $b = if ($i -lt $copyLines.Count) { $copyLines[$i] } else { '<missing>' }
                if ($a -cne $b) {
                    Write-Host ("       line {0}: livehub/=[{1}] vs {2}=[{3}]" -f ($i + 1), $a, $loc.Label, $b)
                    $shown++
                }
            }
        }
    }
}

Write-Host "-- host absolute path scan --"
# Generic pattern: drive-letter paths and Unix home paths, without embedding
# any host-specific path literal in this script.
$absPathRe = '(^|[^A-Za-z0-9])[A-Za-z]:[\\/]|/(Users|home)/'
foreach ($loc in $locations) {
    foreach ($name in $docNames) {
        $file = Join-Path $loc.Dir $name
        if (-not (Test-Path -LiteralPath $file -PathType Leaf)) { continue }
        $lines = Get-Content -LiteralPath $file -Encoding UTF8
        for ($i = 0; $i -lt $lines.Count; $i++) {
            if ([string]$lines[$i] -match $absPathRe) {
                Write-Bad "Host absolute path in $($loc.Label)$name line $($i + 1):"
                Write-Host ("       {0}" -f $lines[$i].Trim())
            }
        }
    }
}

Write-Host ""
if ($issues -ne 0) {
    Write-Host "[FAIL] Step failed: check-doc-sync ($issues issue(s))"
    exit 1
}
Write-Host "[ OK ] Three-location doc copies are identical and free of host absolute paths."
exit 0
