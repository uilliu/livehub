# Print per-platform instructions for installing livehub-core build dependencies.
# This script only PRINTS commands; it never runs sudo or modifies the system.
# Exit code: 0 = printed successfully.
# Contract: docs/reference/scripts.md
$ErrorActionPreference = 'Stop'

$lines = @'
== LiveHub build dependency install guide ==

This script does not install anything. Run the commands for your platform
manually (with sudo if your environment requires it).

-- Ubuntu / Debian ------------------------------------------------
  sudo apt-get update
  sudo apt-get install -y build-essential cmake libgtest-dev

-- Fedora / RHEL --------------------------------------------------
  sudo dnf install -y gcc-c++ cmake gtest-devel

-- macOS (Homebrew) -----------------------------------------------
  brew install cmake googletest

-- Windows ---------------------------------------------------------
  Recommended: Visual Studio Build Tools with the "Desktop development
  with C++" workload (provides MSVC + cmake). Then run builds from a
  "Developer Command Prompt for VS".

  Optional package manager (vcpkg):
    git clone https://github.com/microsoft/vcpkg
    .\vcpkg\bootstrap-vcpkg.bat
    .\vcpkg\vcpkg install gtest

  Note: livehub-core uses CMake FetchContent for googletest, so a
  locally installed gtest is optional; network access is needed on the
  first configure.

After installing, verify your environment with:
  powershell -NoProfile -File scripts/env-check.ps1
'@

Write-Host $lines
