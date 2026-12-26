#!/usr/bin/env bash
# Validate commit titles against docs/reference/commit-conventions.md and
# (optionally) validate tags against docs/reference/versioning-and-release.md.
# Read-only: never creates, moves or deletes commits or tags.
#
# Usage:
#   bash scripts/check-commits.sh [--count N | --base REF | --range A..B] [--check-tags]
#   bash scripts/check-commits.sh --subject "feat(core): add ..." [--check-tags]
#
# Default range: most recent 1 commit (--count 1). With --base REF or
# COMMITS_BASE env var: `git log <base>..HEAD`.
# --check-tags permits only annotated vX.Y.Z / vX.Y.Z-rc.N release tags;
# process tags (merged/*, build/*, ...) and lightweight tags are rejected.
# Exit code: 0 = clean, 1 = violation, 2 = usage error.
# Contract: docs/reference/scripts.md
set -euo pipefail

usage() { sed -n '2,15p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; }

COUNT=1
BASE="${COMMITS_BASE:-}"
RANGE=""
SUBJECT=""
CHECK_TAGS=0

while [ "$#" -gt 0 ]; do
  case "$1" in
    --count)      COUNT="${2:-}"; shift 2 ;;
    --base)       BASE="${2:-}"; shift 2 ;;
    --range)      RANGE="${2:-}"; shift 2 ;;
    --subject)    SUBJECT="${2:-}"; shift 2 ;;
    --check-tags) CHECK_TAGS=1; shift ;;
    -h|--help)    usage; exit 0 ;;
    *) echo "[FAIL] Step failed: check-commits usage (unknown argument: $1)" >&2; exit 2 ;;
  esac
done

if ! printf '%s' "$COUNT" | grep -qE '^[0-9]+$' || [ "$COUNT" -lt 1 ]; then
  echo "[FAIL] Step failed: check-commits usage (--count must be a positive integer)" >&2
  exit 2
fi
if [ -n "$SUBJECT" ] && { [ -n "$BASE" ] || [ -n "$RANGE" ] || [ "$COUNT" -ne 1 ]; }; then
  echo "[FAIL] Step failed: check-commits usage (--subject cannot be combined with --count/--base/--range)" >&2
  exit 2
fi

FORMAT_RE='^(feat|fix|docs|test|refactor|perf|build|ci|chore|revert)(\([a-z0-9]+(-[a-z0-9]+)*\))?!?: [a-z]'
CJK_RE='[\x{3400}-\x{4DBF}\x{4E00}-\x{9FFF}\x{F900}-\x{FAFF}\x{3000}-\x{303F}\x{FF00}-\x{FFEF}]'
ID_RE='\b(T[0-9]{2,}|PHASE[0-9]+|R[0-9]{2})\b'
SEVERITY_RE='\b(P[0-9]|S[0-9])\b'
DATE_RE='(19|20)[0-9]{2}-[0-9]{2}-[0-9]{2}'
TAG_RE='^v(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)(-rc\.[1-9][0-9]*)?$'

issues=0
info() { printf '[INFO] %s\n' "$1"; }
bad()  { printf '[FAIL] %s\n' "$1"; issues=$((issues + 1)); }

validate_subject() { # $1=label, $2=title
  local label="$1" s="$2" reasons="" subj
  # commit-conventions.md limits the <subject> part to 72 characters.
  subj="$(printf '%s' "$s" | sed -E 's/^[a-z]+(\([a-z0-9-]+\))?!?: //')"
  if [ "${#subj}" -gt 72 ]; then
    reasons="${reasons} subject length=${#subj} (>72);"
  fi
  if ! printf '%s' "$s" | grep -qE "$FORMAT_RE"; then
    reasons="${reasons} not Conventional Commits (type/scope/lowercase subject);"
  fi
  if printf '%s' "$s" | grep -qP "$CJK_RE"; then
    reasons="${reasons} Chinese/CJK or full-width characters;"
  fi
  if printf '%s' "$s" | grep -qiE "$ID_RE"; then
    reasons="${reasons} requirement/plan ID (T014/PHASE1/R02);"
  fi
  if printf '%s' "$s" | grep -qiE "$SEVERITY_RE"; then
    reasons="${reasons} review severity (P0/S1);"
  fi
  if printf '%s' "$s" | grep -qE "$DATE_RE"; then
    reasons="${reasons} date/timestamp;"
  fi
  if printf '%s' "$s" | grep -qE '\.$'; then
    reasons="${reasons} trailing period;"
  fi
  if [ -n "$reasons" ]; then
    bad "Invalid commit title [${label}]: ${s}"
    printf '       reasons:%s\n' "$reasons"
  fi
}

echo "== LiveHub commit & tag check =="
if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  echo "[FAIL] Step failed: check-commits (current directory is not a git repository)" >&2
  exit 1
fi

if [ -n "$SUBJECT" ]; then
  info "Checking provided subject (no git history read)."
  validate_subject "provided-subject" "$SUBJECT"
elif [ -n "$BASE" ]; then
  if ! git rev-parse --verify "${BASE}^{commit}" >/dev/null 2>&1; then
    echo "[FAIL] Step failed: check-commits (invalid base ref '${BASE}')" >&2
    exit 1
  fi
  info "Checking commit titles in range '${BASE}..HEAD'."
  while IFS=$'\t' read -r hash title; do
    [ -n "$hash" ] && validate_subject "$hash" "$title"
  done < <(git log "${BASE}..HEAD" --format='%h%x09%s')
elif [ -n "$RANGE" ]; then
  info "Checking commit titles in range '${RANGE}'."
  while IFS=$'\t' read -r hash title; do
    [ -n "$hash" ] && validate_subject "$hash" "$title"
  done < <(git log "$RANGE" --format='%h%x09%s')
else
  info "Checking the most recent ${COUNT} commit title(s)."
  while IFS=$'\t' read -r hash title; do
    [ -n "$hash" ] && validate_subject "$hash" "$title"
  done < <(git log -n "$COUNT" --format='%h%x09%s')
fi

if [ "$CHECK_TAGS" -eq 1 ]; then
  echo "-- tag check (annotated vX.Y.Z / vX.Y.Z-rc.N only) --"
  tag_count=0
  while IFS=$'\t' read -r tag objtype tagsubj; do
    [ -n "$tag" ] || continue
    tag_count=$((tag_count + 1))
    if [ "$objtype" != "tag" ]; then
      bad "Lightweight tag '${tag}' is forbidden; use 'git tag -a ${tag} -m \"Release ${tag}\"'."
    elif ! printf '%s' "$tag" | grep -qE "$TAG_RE"; then
      bad "Process/invalid tag '${tag}' is forbidden; only vX.Y.Z or vX.Y.Z-rc.N release tags are allowed."
    fi
  done < <(git for-each-ref --format='%(refname:short)%09%(objecttype)%09%(subject)' refs/tags)
  info "Inspected ${tag_count} tag(s)."
fi

echo
if [ "$issues" -ne 0 ]; then
  echo "[FAIL] Step failed: check-commits (${issues} issue(s))"
  exit 1
fi
echo "[ OK ] Commit titles (and tags, if checked) comply with the SSOT conventions."
exit 0
