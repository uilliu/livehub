#!/usr/bin/env bash
# Unified gate: env-check -> deps-audit -> check-doc-sync -> build-core (ctest).
# Fails fast, naming the step that broke. Use before PR merge and for releases.
#
# Usage: bash scripts/gate.sh [--release] [--skip-deps-audit]
#   --release           require clean worktree, CHANGELOG [Unreleased], strict
#                       deps audit, commit-title check and tag check
#   --skip-deps-audit   skip the dependency audit step
# Release commit-title scope: COMMITS_BASE/..HEAD if set, else the latest
# annotated vX.Y.Z release tag..HEAD, else the most recent 20 commits.
# Exit code: 0 = passed, 1 = check failed, 2 = usage error.
# Contract: docs/reference/scripts.md
set -euo pipefail

if [ "${1:-}" = "-h" ] || [ "${1:-}" = "--help" ]; then
  sed -n '2,15p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
  exit 0
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
cd "$REPO_ROOT"

RELEASE=0
SKIP_DEPS=0
for arg in "$@"; do
  case "$arg" in
    --release)         RELEASE=1 ;;
    --skip-deps-audit) SKIP_DEPS=1 ;;
    *)
      echo "[FAIL] Unknown argument: $arg" >&2
      exit 2 ;;
  esac
done

step()      { printf '\n== %s ==\n' "$1"; }
fail_step() { printf '[FAIL] Step failed: %s\n' "$1" >&2; exit 1; }

# --- Release-only preconditions ---
if [ "$RELEASE" -eq 1 ]; then
  step "Release preconditions"
  if [ -n "$(git status --porcelain)" ]; then
    echo "[FAIL] Step failed: release preconditions (working tree is not clean). Commit or stash changes before a release." >&2
    git status --short >&2 || true
    exit 1
  fi
  if [ ! -f CHANGELOG.md ]; then
    echo "[FAIL] Step failed: release preconditions (CHANGELOG.md is missing)." >&2
    exit 1
  fi
  if ! grep -qE '^## \[Unreleased\]' CHANGELOG.md; then
    echo "[FAIL] Step failed: release preconditions (CHANGELOG.md has no '## [Unreleased]' section)." >&2
    exit 1
  fi
  # Commit titles are checked against the release scope only, so legacy history
  # cannot make the current gate fail.
  base="${COMMITS_BASE:-}"
  if [ -z "$base" ] && git describe --tags --abbrev=0 --match 'v[0-9]*' >/dev/null 2>&1; then
    base="$(git describe --tags --abbrev=0 --match 'v[0-9]*')"
  fi
  if [ -n "$base" ]; then
    echo "[INFO] Release commit-title scope: ${base}..HEAD"
    bash "${SCRIPT_DIR}/check-commits.sh" --base "$base" --check-tags || fail_step "check-commits (${base}..HEAD + tags)"
  else
    count="${GATE_RELEASE_COMMIT_COUNT:-20}"
    echo "[INFO] No annotated release tag found; checking the most recent ${count} commit title(s)."
    bash "${SCRIPT_DIR}/check-commits.sh" --count "$count" --check-tags || fail_step "check-commits (last ${count} + tags)"
  fi
  echo "[ OK ] clean worktree, CHANGELOG [Unreleased], commit titles and tags."
fi

# --- Step 1/4: environment ---
step "1/4 environment check"
bash "${SCRIPT_DIR}/env-check.sh" || fail_step "env-check"

# --- Step 2/4: dependency audit (optional) ---
if [ "$SKIP_DEPS" -eq 0 ]; then
  step "2/4 dependency audit"
  if [ "$RELEASE" -eq 1 ]; then
    DEPS_AUDIT_STRICT=1 bash "${SCRIPT_DIR}/deps-audit.sh" || fail_step "deps-audit (strict)"
  else
    bash "${SCRIPT_DIR}/deps-audit.sh" || fail_step "deps-audit"
  fi
else
  printf '\n== 2/4 dependency audit ==\n'
  echo "[INFO] skipped via --skip-deps-audit"
fi

# --- Step 3/4: doc sync ---
step "3/4 doc sync check"
bash "${SCRIPT_DIR}/check-doc-sync.sh" || fail_step "check-doc-sync"

# --- Step 4/4: configure + build core + ctest ---
step "4/4 build core (Debug + tests) & ctest"
bash "${SCRIPT_DIR}/build-core.sh" || fail_step "build-core (cmake configure / build / ctest)"

printf '\nGATE PASSED\n'
