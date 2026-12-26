# Pre-commit preflight checks (Windows PowerShell 5.1+).
# 1. Refuse to run on the long-lived branches main / develop.
# 2. Run the dependency audit (propagates failures).
# 3. Run the three-location doc sync check (propagates failures).
# 4. Validate that livehub-core at least configures (tests OFF to stay offline;
#    [WARN] and non-blocking when cmake is absent or configure fails).
# Exit code: 0 = passed, 1 = blocked, 2 = usage error.
# Contract: docs/reference/scripts.md
param(
    [switch]$Help
)
if ($Help) {
    Write-Host "Usage: powershell -NoProfile -File scripts/preflight.ps1"
    exit 0
}
if ($args.Count -gt 0) {
    Write-Host "[FAIL] Step failed: preflight usage (unexpected arguments: $($args -join ' '))"
    exit 2
}
$ErrorActionPreference = 'Stop'

$scriptDir = $PSScriptRoot
$repoRoot = Split-Path -Parent $scriptDir
Set-Location -LiteralPath $repoRoot

Write-Host "== LiveHub preflight =="

# --- 1. Branch guard ---
$branch = (& git rev-parse --abbrev-ref HEAD 2>$null)
if ($LASTEXITCODE -ne 0 -or -not $branch) { $branch = 'unknown' }
if (($branch -eq 'main') -or ($branch -eq 'develop')) {
    Write-Host "[FAIL] Step failed: preflight branch guard (refusing on long-lived branch '$branch')."
    Write-Host "       Create a worktree/feature branch first, e.g.:"
    Write-Host "       git worktree add .worktrees/feat-my-change -b feat/my-change"
    exit 1
} else {
    Write-Host "[ OK ] branch: $branch"
}

# --- 2. Dependency audit ---
$depsAudit = Join-Path $scriptDir 'deps-audit.ps1'
if (Test-Path -LiteralPath $depsAudit -PathType Leaf) {
    Write-Host "-- dependency audit --"
    & $depsAudit
    if ($LASTEXITCODE -ne 0) {
        Write-Host "[FAIL] Step failed: preflight / deps-audit reported issues."
        exit 1
    }
} else {
    Write-Host "[WARN] deps-audit.ps1 not found; skipping dependency audit."
}

# --- 3. Doc sync check ---
$docSync = Join-Path $scriptDir 'check-doc-sync.ps1'
if (Test-Path -LiteralPath $docSync -PathType Leaf) {
    Write-Host "-- doc sync check --"
    & $docSync
    if ($LASTEXITCODE -ne 0) {
        Write-Host "[FAIL] Step failed: preflight / check-doc-sync reported issues."
        exit 1
    }
} else {
    Write-Host "[WARN] check-doc-sync.ps1 not found; skipping doc sync check."
}

# --- 4. Quick configure validation (tests OFF to stay offline and fast) ---
$cmake = Get-Command cmake -ErrorAction SilentlyContinue
if ($cmake) {
    $tmpBuild = Join-Path $env:TEMP ("livehub-preflight-" + [guid]::NewGuid().ToString('N'))
    try {
        Write-Host "-- cmake configure check (LIVEHUB_ENABLE_TESTS=OFF) --"
        & cmake -S livehub-core -B $tmpBuild -DLIVEHUB_ENABLE_TESTS=OFF 2>$null | Out-Null
        if ($LASTEXITCODE -eq 0) {
            Write-Host "[ OK ] livehub-core configures cleanly."
        } else {
            Write-Host "[WARN] cmake configure failed; not blocking preflight."
        }
    } finally {
        if (Test-Path -LiteralPath $tmpBuild) {
            Remove-Item -LiteralPath $tmpBuild -Recurse -Force -ErrorAction SilentlyContinue
        }
    }
} else {
    Write-Host "[WARN] cmake not found; skipping configure check."
}

Write-Host "Preflight passed."
exit 0
