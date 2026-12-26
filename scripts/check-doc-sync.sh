#!/usr/bin/env bash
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
set -euo pipefail

if [ "$#" -ne 0 ]; then
  echo "[FAIL] Step failed: check-doc-sync usage (no arguments expected; got: $*)" >&2
  exit 2
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="${DOCSYNC_REPO_ROOT:-$(cd "${SCRIPT_DIR}/.." && pwd)}"
DOCS_ROOT="${DOCSYNC_DOCS_ROOT:-$(cd "${REPO_ROOT}/.." && pwd)/livehub-docs}"

DOCS=(AGENTS.md CONTRIBUTING.md)
LOCATIONS=(
  "${REPO_ROOT}|livehub/"
  "${REPO_ROOT}/livehub-harmonyos|livehub/livehub-harmonyos/"
  "${DOCS_ROOT}|livehub-docs/"
)

# Generic pattern: drive-letter paths and Unix home paths, without embedding
# any host-specific path literal in this script.
ABS_PATH_RE='(^|[^A-Za-z0-9])[A-Za-z]:[\\/]|/(Users|home)/'

# Normalize TMPDIR to a POSIX path so cleanup works on Git Bash/Windows hosts.
tmp_base="$(printf '%s' "${TMPDIR:-/tmp}" | tr '\\' '/')"
if printf '%s' "$tmp_base" | grep -qE '^[A-Za-z]:/'; then
  tmp_drive="$(printf '%s' "$tmp_base" | cut -c1 | tr 'A-Z' 'a-z')"
  tmp_base="/${tmp_drive}$(printf '%s' "$tmp_base" | cut -c3-)"
fi
tmp_dir="$(mktemp -d "${tmp_base%/}/livehub-doc-sync.XXXXXX")"
trap 'rm -rf "$tmp_dir"' EXIT

echo "== LiveHub doc sync check =="
issues=0
info() { printf '[INFO] %s\n' "$1"; }
bad()  { printf '[FAIL] %s\n' "$1"; issues=$((issues + 1)); }

norm_file() { # $1=source $2=dest
  if [ ! -f "$1" ]; then return 1; fi
  tr -d '\r' < "$1" > "$2"
}

for name in "${DOCS[@]}"; do
  canonical="${REPO_ROOT}/${name}"
  if [ ! -f "$canonical" ]; then
    bad "Missing canonical '${name}' at livehub/"
    continue
  fi
  norm_file "$canonical" "${tmp_dir}/canonical-${name}"
  info "Canonical: livehub/${name}"

  for entry in "${LOCATIONS[@]}"; do
    dir="${entry%%|*}"
    label="${entry#*|}"
    candidate="${dir}/${name}"
    if [ ! -f "$candidate" ]; then
      bad "'${name}' missing in ${label} (${candidate})"
      continue
    fi
    norm_file "$candidate" "${tmp_dir}/copy-${name}"
    if ! cmp -s "${tmp_dir}/canonical-${name}" "${tmp_dir}/copy-${name}"; then
      bad "'${name}' differs between livehub/ and ${label}"
      diff -u "${tmp_dir}/canonical-${name}" "${tmp_dir}/copy-${name}" | head -n 20 | sed 's/^/       /' || true
    fi
  done
done

echo "-- host absolute path scan --"
for entry in "${LOCATIONS[@]}"; do
  dir="${entry%%|*}"
  label="${entry#*|}"
  for name in "${DOCS[@]}"; do
    file="${dir}/${name}"
    if [ ! -f "$file" ]; then continue; fi
    hits="$(grep -nE "$ABS_PATH_RE" "$file" || true)"
    if [ -n "$hits" ]; then
      bad "Host absolute path(s) in ${label}${name}:"
      printf '%s\n' "$hits" | head -n 20 | sed 's/^/       /'
    fi
  done
done

echo
if [ "$issues" -ne 0 ]; then
  echo "[FAIL] Step failed: check-doc-sync (${issues} issue(s))"
  exit 1
fi
echo "[ OK ] Three-location doc copies are identical and free of host absolute paths."
exit 0
