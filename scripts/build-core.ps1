# Configure, build and test livehub-core (Debug + tests) (Windows PowerShell 5.1+).
# Mirrors livehub-core/scripts/build_core.sh behavior but keeps the source untouched
# and uses the portable `cmake --build` interface (works with MSVC / MinGW).
# Exit code: 0 = built and tests passed, 1 = check failed, 2 = usage error.
# Contract: docs/reference/scripts.md
param(
    [switch]$Help
)
if ($Help) {
    Write-Host "Usage: powershell -NoProfile -File scripts/build-core.ps1"
    exit 0
}
if ($args.Count -gt 0) {
    Write-Host "[FAIL] Step failed: build-core usage (unexpected arguments: $($args -join ' '))"
    exit 2
}
$ErrorActionPreference = 'Stop'

function Fail-Step([string]$name) {
    Write-Host "[FAIL] Step failed: $name"
    exit 1
}

$scriptDir = $PSScriptRoot
$repoRoot = Split-Path -Parent $scriptDir
Set-Location -LiteralPath $repoRoot

$cmake = Get-Command cmake -ErrorAction SilentlyContinue
if (-not $cmake) {
    Write-Host "[FAIL] Step failed: build-core (cmake not found; run 'powershell -NoProfile -File scripts/install-deps.ps1' for guidance)."
    exit 1
}

$buildDir = 'livehub-core/build'

Write-Host "== Building livehub-core (Debug + tests) =="

& cmake -S livehub-core -B $buildDir -DCMAKE_BUILD_TYPE=Debug -DLIVEHUB_ENABLE_TESTS=ON
if ($LASTEXITCODE -ne 0) { Fail-Step "cmake configure" }

& cmake --build $buildDir --config Debug
if ($LASTEXITCODE -ne 0) { Fail-Step "build" }

Write-Host "-- running ctest --"
Push-Location -LiteralPath $buildDir
try {
    $ctestOut = & ctest --output-on-failure -C Debug 2>&1
    $testCode = $LASTEXITCODE
} finally {
    Pop-Location
}
$ctestOut | ForEach-Object { Write-Host $_ }
if ($testCode -ne 0) { Fail-Step "ctest" }
if (($ctestOut -join "`n") -match 'Total Tests:\s*0') {
    Fail-Step "ctest (0 tests discovered; check -C Debug / gtest_discover_tests)"
}

Write-Host "[ OK ] livehub-core built and tested."
