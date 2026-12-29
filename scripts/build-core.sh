#!/usr/bin/env bash
# Configure, build and test livehub-core (Debug + tests).
# Mirrors livehub-core/scripts/build_core.sh behavior but keeps the source untouched
# and uses the portable `cmake --build` interface.
# Exit code: 0 = built and tests passed, 1 = check failed, 2 = usage error.
# Contract: docs/reference/scripts.md
set -euo pipefail

if [ "$#" -ne 0 ]; then
  echo "[FAIL] Step failed: build-core usage (no arguments expected; got: $*)" >&2
  exit 2
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
cd "$REPO_ROOT"

fail_step() { printf '[FAIL] Step failed: %s\n' "$1" >&2; exit 1; }

if ! command -v cmake >/dev/null 2>&1; then
  echo "[FAIL] Step failed: build-core (cmake not found; run 'bash scripts/install-deps.sh' for guidance)." >&2
  exit 1
fi

BUILD_DIR="livehub-core/build"

echo "== Building livehub-core (Debug + tests) =="
cmake -S livehub-core -B "$BUILD_DIR" \
  -DCMAKE_BUILD_TYPE=Debug \
  -DLIVEHUB_ENABLE_TESTS=ON || fail_step "cmake configure"

cmake --build "$BUILD_DIR" --parallel || fail_step "build"

echo "-- running ctest --"
ctest_out="$(cd "$BUILD_DIR" && ctest -C Debug --output-on-failure 2>&1)" || {
  printf '%s\n' "$ctest_out"
  fail_step "ctest"
}
printf '%s\n' "$ctest_out"
# Multi-config generators (e.g. Visual Studio) need -C Debug; without it ctest
# reports "Total Tests: 0" and exits 0, which would be a false-green gate.
if printf '%s\n' "$ctest_out" | grep -q 'Total Tests: 0'; then
  fail_step "ctest (0 tests discovered; check -C Debug / gtest_discover_tests)"
fi

printf '[ OK ] livehub-core built and tested.\n'
