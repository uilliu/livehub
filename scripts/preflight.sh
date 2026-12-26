#!/usr/bin/env bash
# Pre-commit preflight checks.
# 1. Refuse to run on the long-lived branches main / develop.
# 2. Run the dependency audit (propagates failures).
# 3. Run the three-location doc sync check (propagates failures).
# 4. Validate that livehub-core at least configures (tests OFF to stay offline;
#    [WARN] and non-blocking when cmake is absent or configure fails).
# Exit code: 0 = passed, 1 = blocked, 2 = usage error.
# Contract: docs/reference/scripts.md
set -euo pipefail

if [ "$#" -ne 0 ]; then
  echo "[FAIL] Step failed: preflight usage (no arguments expected; got: $*)" >&2
  exit 2
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
cd "$REPO_ROOT"

echo "== LiveHub preflight =="

# --- 1. Branch guard ---
branch="$(git rev-parse --abbrev-ref HEAD 2>/dev/null || echo unknown)"
case "$branch" in
  main|develop)
    echo "[FAIL] Step failed: preflight branch guard (refusing on long-lived branch '$branch')."
    echo "       Create a worktree/feature branch first, e.g.:"
    echo "       git worktree add .worktrees/feat-my-change -b feat/my-change"
    exit 1
    ;;
  *)
    printf '[ OK ] branch: %s\n' "$branch"
    ;;
esac

# --- 2. Dependency audit ---
if [ -f "${SCRIPT_DIR}/deps-audit.sh" ]; then
  echo "-- dependency audit --"
  if ! bash "${SCRIPT_DIR}/deps-audit.sh"; then
    echo "[FAIL] Step failed: preflight / deps-audit reported issues."
    exit 1
  fi
else
  echo "[WARN] deps-audit.sh not found; skipping dependency audit."
fi

# --- 3. Doc sync check ---
if [ -f "${SCRIPT_DIR}/check-doc-sync.sh" ]; then
  echo "-- doc sync check --"
  if ! bash "${SCRIPT_DIR}/check-doc-sync.sh"; then
    echo "[FAIL] Step failed: preflight / check-doc-sync reported issues."
    exit 1
  fi
else
  echo "[WARN] check-doc-sync.sh not found; skipping doc sync check."
fi

# --- 4. Quick configure validation (tests OFF to stay offline and fast) ---
if command -v cmake >/dev/null 2>&1; then
  tmp_base="$(printf '%s' "${TMPDIR:-/tmp}" | tr '\\' '/')"
  if printf '%s' "$tmp_base" | grep -qE '^[A-Za-z]:/'; then
    tmp_drive="$(printf '%s' "$tmp_base" | cut -c1 | tr 'A-Z' 'a-z')"
    tmp_base="/${tmp_drive}$(printf '%s' "$tmp_base" | cut -c3-)"
  fi
  tmp_build="$(mktemp -d "${tmp_base%/}/livehub-preflight.XXXXXX")"
  trap 'rm -rf "$tmp_build"' EXIT
  echo "-- cmake configure check (LIVEHUB_ENABLE_TESTS=OFF) --"
  if cmake -S livehub-core -B "$tmp_build" -DLIVEHUB_ENABLE_TESTS=OFF >/dev/null 2>"$tmp_build/configure.err"; then
    echo "[ OK ] livehub-core configures cleanly."
  else
    echo "[WARN] cmake configure failed; not blocking preflight (see below)."
    sed 's/^/       /' "$tmp_build/configure.err" 2>/dev/null || true
  fi
else
  echo "[WARN] cmake not found; skipping configure check."
fi

echo "Preflight passed."
exit 0
