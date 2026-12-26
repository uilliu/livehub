#!/usr/bin/env bash
# Environment check for building livehub-core (classic Unix / Git Bash).
# Hard requirements: git, cmake >= 3.10, a C++ compiler (g++, clang++ or MSVC).
# Optional tools (jq, yq) only print [INFO] when missing.
# Exit code: 0 = all hard requirements met, 1 = check failed, 2 = usage error.
# Contract: docs/reference/scripts.md
set -euo pipefail

if [ "$#" -ne 0 ]; then
  echo "[FAIL] Step failed: env-check usage (no arguments expected; got: $*)" >&2
  exit 2
fi

failed=0
ok()   { printf '[ OK ] %s\n' "$1"; }
info() { printf '[INFO] %s\n' "$1"; }
bad()  { printf '[FAIL] %s\n' "$1"; failed=1; }

echo "== LiveHub environment check =="

# Windows hint only: Visual Studio presence never satisfies a missing cmake on PATH.
vs_install=""
case "$(uname -s 2>/dev/null || true)" in
  MINGW*|MSYS*|CYGWIN*)
    pf_x86="$(printenv 'PROGRAMFILES(X86)' 2>/dev/null || true)"
    if [ -n "$pf_x86" ]; then
      vswhere="${pf_x86//\\//}/Microsoft Visual Studio/Installer/vswhere.exe"
      if [ -f "$vswhere" ]; then
        vs_install="$("$vswhere" -latest -products '*' \
          -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 \
          -property installationPath 2>/dev/null || true)"
      fi
    fi
    ;;
esac

# --- git (hard requirement) ---
if command -v git >/dev/null 2>&1; then
  ok "git $(git --version 2>/dev/null | awk '{print $3}')"
else
  bad "git not found. Install Git: https://git-scm.com/downloads"
fi

# --- cmake >= 3.10 (hard requirement, must be on PATH) ---
if command -v cmake >/dev/null 2>&1; then
  cmake_ver="$(cmake --version 2>/dev/null | head -n1 | sed -n 's/.*version \([0-9][0-9.]*\).*/\1/p')"
  if [ -n "$cmake_ver" ] && awk -v v="$cmake_ver" 'BEGIN {
      split(v, a, "."); maj = a[1] + 0; min = a[2] + 0
      exit !((maj > 3) || (maj == 3 && min >= 10))
    }'; then
    ok "cmake ${cmake_ver} (>= 3.10)"
  else
    bad "cmake ${cmake_ver:-unknown version} is older than required 3.10. Install CMake >= 3.10: https://cmake.org/download/"
  fi
else
  bad "cmake not found on PATH. Install CMake >= 3.10: https://cmake.org/download/ or run 'bash scripts/install-deps.sh' for per-platform guidance."
  if [ -n "$vs_install" ]; then
    info "Visual Studio detected, but its bundled cmake is NOT on PATH; add its CMake/bin directory to PATH or open a Developer Command Prompt, then verify with 'cmake --version'."
  fi
fi

# --- C++ compiler (hard requirement) ---
if command -v g++ >/dev/null 2>&1; then
  ok "C++ compiler: g++ ($(g++ --version 2>/dev/null | head -n1))"
elif command -v clang++ >/dev/null 2>&1; then
  ok "C++ compiler: clang++ ($(clang++ --version 2>/dev/null | head -n1))"
elif command -v cl >/dev/null 2>&1; then
  ok "C++ compiler: MSVC cl.exe (on PATH)"
elif [ -n "$vs_install" ]; then
  ok "MSVC toolset detected via Visual Studio; open a Developer Command Prompt so cl.exe is on PATH for builds"
else
  case "$(uname -s 2>/dev/null || true)" in
    MINGW*|MSYS*|CYGWIN*)
      bad "No C++ compiler found. Windows: install Visual Studio Build Tools (MSVC) and run from a Developer Command Prompt, or install MinGW g++." ;;
    *)
      bad "No C++ compiler found. Install g++ (build-essential) or clang++." ;;
  esac
fi

# --- optional tools ---
for tool in jq yq; do
  if command -v "$tool" >/dev/null 2>&1; then
    ok "optional tool present: $tool"
  else
    info "optional tool not found: $tool (not required)"
  fi
done

echo
if [ "$failed" -ne 0 ]; then
  echo "Result: FAILED (missing hard requirement)"
  exit 1
fi
echo "Result: OK"
exit 0
