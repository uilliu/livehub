# Environment check for building livehub-core (Windows PowerShell 5.1+).
# Hard requirements: git, cmake >= 3.10, a C++ compiler (g++, clang++ or MSVC).
# Optional tools (jq, yq) only print [INFO] when missing.
# Exit code: 0 = all hard requirements met, 1 = check failed, 2 = usage error.
# Contract: docs/reference/scripts.md
param(
    [switch]$Help
)
if ($Help) {
    Write-Host "Usage: powershell -NoProfile -File scripts/env-check.ps1"
    exit 0
}
if ($args.Count -gt 0) {
    Write-Host "[FAIL] Step failed: env-check usage (unexpected arguments: $($args -join ' '))"
    exit 2
}
$ErrorActionPreference = 'Stop'

$script:Failed = $false
function Write-Ok([string]$m)   { Write-Host "[ OK ] $m" }
function Write-Info([string]$m) { Write-Host "[INFO] $m" }
function Write-Bad([string]$m)  { Write-Host "[FAIL] $m"; $script:Failed = $true }

Write-Host "== LiveHub environment check =="

# Visual Studio detection is a hint only; it never satisfies a missing cmake on PATH.
$vswhere = $null
if (${env:ProgramFiles(x86)}) {
    $vswhere = Join-Path ${env:ProgramFiles(x86)} 'Microsoft Visual Studio\Installer\vswhere.exe'
}
$vsPath = $null
if ($vswhere -and (Test-Path -LiteralPath $vswhere -PathType Leaf)) {
    $vsPath = (& $vswhere -latest -products * `
        -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 `
        -property installationPath 2>$null)
}

# --- git (hard requirement) ---
$git = Get-Command git -ErrorAction SilentlyContinue
if ($git) {
    $gitVer = (& git --version 2>$null)
    Write-Ok $gitVer
} else {
    Write-Bad "git not found. Install Git: https://git-scm.com/downloads"
}

# --- cmake >= 3.10 (hard requirement, must be on PATH) ---
$cmake = Get-Command cmake -ErrorAction SilentlyContinue
if ($cmake) {
    $cmakeLine = (& cmake --version 2>$null | Select-Object -First 1)
    if ($cmakeLine -match 'version\s+([0-9]+)\.([0-9]+)') {
        $maj = [int]$Matches[1]
        $min = [int]$Matches[2]
        if (($maj -gt 3) -or (($maj -eq 3) -and ($min -ge 10))) {
            Write-Ok "cmake $maj.$min (>= 3.10)"
        } else {
            Write-Bad "cmake $maj.$min is older than required 3.10. Install CMake >= 3.10: https://cmake.org/download/"
        }
    } else {
        Write-Bad "cmake present but version could not be parsed: $cmakeLine (requires >= 3.10)"
    }
} else {
    Write-Bad "cmake not found on PATH. Install CMake >= 3.10: https://cmake.org/download/ or run 'powershell -NoProfile -File scripts/install-deps.ps1' for per-platform guidance."
    if ($vsPath) {
        Write-Info "Visual Studio detected, but its bundled cmake is NOT on PATH; add its CMake/bin directory to PATH or open a Developer Command Prompt, then verify with 'cmake --version'."
    }
}

# --- C++ compiler (hard requirement) ---
$gpp = Get-Command g++ -ErrorAction SilentlyContinue
$clang = Get-Command clang++ -ErrorAction SilentlyContinue
$cl = Get-Command cl -ErrorAction SilentlyContinue
if ($gpp) {
    Write-Ok "C++ compiler: g++ ($gpp.Source)"
} elseif ($clang) {
    Write-Ok "C++ compiler: clang++ ($clang.Source)"
} elseif ($cl) {
    Write-Ok "C++ compiler: MSVC cl.exe ($cl.Source)"
} elseif ($vsPath) {
    Write-Ok "MSVC toolset detected via Visual Studio; open a Developer Command Prompt so cl.exe is on PATH for builds"
} else {
    Write-Bad "No C++ compiler found. Install Visual Studio Build Tools (MSVC) or MinGW g++, or use WSL/clang++."
}

# --- optional tools ---
foreach ($tool in @('jq', 'yq')) {
    $cmd = Get-Command $tool -ErrorAction SilentlyContinue
    if ($cmd) {
        Write-Ok "optional tool present: $tool"
    } else {
        Write-Info "optional tool not found: $tool (not required)"
    }
}

Write-Host ""
if ($script:Failed) {
    Write-Host "Result: FAILED (missing hard requirement)"
    exit 1
}
Write-Host "Result: OK"
exit 0
