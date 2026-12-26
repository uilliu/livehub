# Unified gate (Windows PowerShell 5.1+).
# env-check -> deps-audit -> check-doc-sync -> build-core (ctest).
# Fails fast, naming the step that broke. Use before PR merge and for releases.
#
# Usage: powershell -NoProfile -File scripts/gate.ps1 [-Release] [-SkipDepsAudit]
#   -Release         require clean worktree, CHANGELOG [Unreleased], strict
#                    deps audit, commit-title check and tag check
#   -SkipDepsAudit   skip the dependency audit step
# Release commit-title scope: COMMITS_BASE/..HEAD if set, else the latest
# annotated vX.Y.Z release tag..HEAD, else the most recent 20 commits.
# Exit code: 0 = passed, 1 = check failed, 2 = usage error.
# Contract: docs/reference/scripts.md
param(
    [switch]$Release,
    [switch]$SkipDepsAudit,
    [switch]$Help
)
if ($Help) {
    Write-Host "Usage: powershell -NoProfile -File scripts/gate.ps1 [-Release] [-SkipDepsAudit]"
    exit 0
}
if ($args.Count -gt 0) {
    Write-Host "[FAIL] Step failed: gate usage (unexpected arguments: $($args -join ' '))"
    exit 2
}
$ErrorActionPreference = 'Stop'

$scriptDir = $PSScriptRoot
$repoRoot = Split-Path -Parent $scriptDir
Set-Location -LiteralPath $repoRoot

function Fail-Step([string]$name) {
    Write-Host "[FAIL] Step failed: $name"
    exit 1
}

# --- Release-only preconditions ---
if ($Release) {
    Write-Host "`n== Release preconditions =="
    $porcelain = (& git status --porcelain 2>$null)
    if ($LASTEXITCODE -ne 0) { Fail-Step "release preconditions (git status)" }
    if ($porcelain) {
        Write-Host "[FAIL] Step failed: release preconditions (working tree is not clean). Commit or stash changes before a release."
        & git status --short
        exit 1
    }
    if (-not (Test-Path -LiteralPath 'CHANGELOG.md' -PathType Leaf)) {
        Fail-Step "release preconditions (CHANGELOG.md is missing)"
    }
    $unreleased = Select-String -LiteralPath 'CHANGELOG.md' -Pattern '^## \[Unreleased\]' -ErrorAction SilentlyContinue
    if (-not $unreleased) {
        Fail-Step "release preconditions (CHANGELOG.md has no '## [Unreleased]' section)"
    }
    # Commit titles are checked against the release scope only, so legacy history
    # cannot make the current gate fail.
    $base = $env:COMMITS_BASE
    if (-not $base) {
        $tag = (& git describe --tags --abbrev=0 --match 'v[0-9]*' 2>$null)
        if ($LASTEXITCODE -eq 0 -and $tag) { $base = [string]$tag }
    }
    $checkCommits = Join-Path $scriptDir 'check-commits.ps1'
    if ($base) {
        Write-Host "[INFO] Release commit-title scope: $base..HEAD"
        & $checkCommits -Base $base -CheckTags
        if ($LASTEXITCODE -ne 0) { Fail-Step "check-commits ($base..HEAD + tags)" }
    } else {
        $count = 20
        if ($env:GATE_RELEASE_COMMIT_COUNT) { $count = [int]$env:GATE_RELEASE_COMMIT_COUNT }
        Write-Host "[INFO] No annotated release tag found; checking the most recent $count commit title(s)."
        & $checkCommits -Count $count -CheckTags
        if ($LASTEXITCODE -ne 0) { Fail-Step "check-commits (last $count + tags)" }
    }
    Write-Host "[ OK ] clean worktree, CHANGELOG [Unreleased], commit titles and tags."
}

# --- Step 1/4: environment ---
Write-Host "`n== 1/4 environment check =="
& (Join-Path $scriptDir 'env-check.ps1')
if ($LASTEXITCODE -ne 0) { Fail-Step "env-check" }

# --- Step 2/4: dependency audit (optional) ---
if (-not $SkipDepsAudit) {
    Write-Host "`n== 2/4 dependency audit =="
    if ($Release) {
        $env:DEPS_AUDIT_STRICT = '1'
        & (Join-Path $scriptDir 'deps-audit.ps1')
        $auditCode = $LASTEXITCODE
        Remove-Item Env:\DEPS_AUDIT_STRICT -ErrorAction SilentlyContinue
        if ($auditCode -ne 0) { Fail-Step "deps-audit (strict)" }
    } else {
        & (Join-Path $scriptDir 'deps-audit.ps1')
        if ($LASTEXITCODE -ne 0) { Fail-Step "deps-audit" }
    }
} else {
    Write-Host "`n== 2/4 dependency audit =="
    Write-Host "[INFO] skipped via -SkipDepsAudit"
}

# --- Step 3/4: doc sync ---
Write-Host "`n== 3/4 doc sync check =="
& (Join-Path $scriptDir 'check-doc-sync.ps1')
if ($LASTEXITCODE -ne 0) { Fail-Step "check-doc-sync" }

# --- Step 4/4: configure + build core + ctest ---
Write-Host "`n== 4/4 build core (Debug + tests) & ctest =="
& (Join-Path $scriptDir 'build-core.ps1')
if ($LASTEXITCODE -ne 0) { Fail-Step "build-core (cmake configure / build / ctest)" }

Write-Host "`nGATE PASSED"
