#!/usr/bin/env bash
# Third-party dependency governance audit.
# Scans the canonical manifest (default: docs/reference/third-party-licenses.md)
# and any optional lock manifests listed below, plus DEPS_AUDIT_LOCK_FILE.
#
# Structural check: only markdown tables whose header declares a component
# column (组件 / component / package / dependency / library / 模块) are treated as
# inventory rows. Policy tables such as "许可证 | 是否允许 | 条件" and prose like
# "禁用 GPL" are ignored, so policy text never causes false positives.
# Each cell is checked as a WHOLE value for banned licences (GPL / AGPL;
# LGPL is allowed), and for deprecated / departed / unknown-licence markers.
# Set DEPS_AUDIT_FILE to override the manifest (useful for testing).
# Set DEPS_AUDIT_STRICT=1 to treat "待核实" status as a failure (gate --release).
# Exit code: 0 = clean, 1 = violation, 2 = usage error.
# Contract: docs/reference/scripts.md
set -euo pipefail

if [ "$#" -ne 0 ]; then
  echo "[FAIL] Step failed: deps-audit usage (no arguments expected; got: $*)" >&2
  exit 2
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
MANIFEST="${DEPS_AUDIT_FILE:-${REPO_ROOT}/docs/reference/third-party-licenses.md}"
STRICT="${DEPS_AUDIT_STRICT:-0}"

OPTIONAL_LOCKS=(
  "${REPO_ROOT}/docs/reference/dependencies.lock"
  "${REPO_ROOT}/docs/reference/dependencies.lock.md"
  "${REPO_ROOT}/docs/reference/dependencies.lock.json"
  "${REPO_ROOT}/livehub-core/dependency-lock.json"
  "${REPO_ROOT}/livehub-harmonyos/oh-package-lock.json5"
)
if [ -n "${DEPS_AUDIT_LOCK_FILE:-}" ]; then
  OPTIONAL_LOCKS+=("${DEPS_AUDIT_LOCK_FILE}")
fi

# Normalize TMPDIR to a POSIX path so cleanup works on Git Bash/Windows hosts.
tmp_base="$(printf '%s' "${TMPDIR:-/tmp}" | tr '\\' '/')"
if printf '%s' "$tmp_base" | grep -qE '^[A-Za-z]:/'; then
  tmp_drive="$(printf '%s' "$tmp_base" | cut -c1 | tr 'A-Z' 'a-z')"
  tmp_base="/${tmp_drive}$(printf '%s' "$tmp_base" | cut -c3-)"
fi
tmp_dir="$(mktemp -d "${tmp_base%/}/livehub-deps-audit.XXXXXX")"
trap 'rm -rf "$tmp_dir"' EXIT

info() { printf '[INFO] %s\n' "$1"; }
warn() { printf '[WARN] %s\n' "$1"; }
bad()  { printf '[FAIL] %s\n' "$1"; }

echo "== LiveHub dependency audit =="

if [ ! -f "$MANIFEST" ]; then
  if [ -n "${DEPS_AUDIT_FILE:-}" ]; then
    bad "Manifest specified by DEPS_AUDIT_FILE not found: ${MANIFEST}"
    exit 1
  fi
  info "No dependency manifest found at '${MANIFEST}' (nothing to audit)."
  echo "Result: OK (skipped)"
  exit 0
fi
info "Auditing '${MANIFEST}'"

# Output format per finding: <label>\t<CATEGORY>\t<line>\t<row>
md_scan() { # $1=file, $2=label
  awk -v label="$2" -F'|' '
    function trim(s) {
      gsub(/^[ \t\r*_`]+/, "", s)
      gsub(/[ \t\r*_`]+$/, "", s)
      return s
    }
    function is_sep(line, t) {
      t = line
      gsub(/[|: \t\r-]/, "", t)
      return (t == "")
    }
    /^[[:space:]]*\|/ {
      if (is_sep($0)) next
      n = NF - 2
      if (n < 0) n = 0
      for (i = 2; i <= NF - 1; i++) cells[i - 1] = trim($i)
      if (!inTable) {
        inTable = 1; inInv = 0; licCol = 0
        for (i = 1; i <= n; i++) {
          low = tolower(cells[i])
          if (low ~ /(组件|component|package|dependency|library|模块)/) inInv = 1
          if (licCol == 0 && low ~ /(licen[cs]e|许可证)/) licCol = i
        }
        next
      }
      if (!inInv) next
      entryCount++
      for (i = 1; i <= n; i++) {
        cell = cells[i]
        low = tolower(cell)
        if (low == "") continue
        if (low ~ /^(a)?gpl([- ]?v?[0-9]+(\.[0-9]+)*)?(\+|-only|-or-later| or later)?$/) {
          printf "%s\tBAN\t%d\t%s\n", label, NR, $0
        }
        if (low ~ /deprecated|departed/) {
          printf "%s\tDEPRECATED\t%d\t%s\n", label, NR, $0
        }
        if (i == licCol && low ~ /^(unknown|none|no licen[cs]e|noassertion|n\/a|tbd|未知|无许可证|待核实|待定)$/) {
          printf "%s\tUNKNOWN\t%d\t%s\n", label, NR, $0
        }
        if (low ~ /待核实/ && i != licCol) {
          printf "%s\tUNVERIFIED\t%d\t%s\n", label, NR, $0
        }
      }
      next
    }
    { inTable = 0; inInv = 0; licCol = 0 }
    END { printf "%s\tCOUNT\t%d\t\n", label, entryCount + 0 }
  ' "$1" >> "${tmp_dir}/findings"
}

json_scan() { # $1=file, $2=label
  awk -v label="$2" '
    function trim(s) {
      gsub(/^[ \t\r*_`]+/, "", s)
      gsub(/[ \t\r*_`]+$/, "", s)
      return s
    }
    /"[^"]+"[[:space:]]*:[[:space:]]*"[^"]*"/ {
      if ($0 ~ /"(licen[cs]e(Type)?)"[[:space:]]*:/) {
        val = $0
        sub(/^.*"(licen[cs]e(Type)?)"[[:space:]]*:[[:space:]]*"/, "", val)
        sub(/".*$/, "", val)
        low = tolower(trim(val))
        if (low ~ /^(a)?gpl([- ]?v?[0-9]+(\.[0-9]+)*)?(\+|-only|-or-later| or later)?$/) {
          printf "%s\tBAN\t%d\t%s\n", label, NR, $0
        } else if (low ~ /^(unknown|none|no licen[cs]e|noassertion|n\/a|tbd|未知|无许可证|待核实|待定)$/) {
          printf "%s\tUNKNOWN\t%d\t%s\n", label, NR, $0
        }
      }
      if ($0 ~ /^[[:space:]]*"[^"]+"[[:space:]]*:[[:space:]]*"(\^|~|\*|latest)/) {
        printf "%s\tFLOATING\t%d\t%s\n", label, NR, $0
      }
      next
    }
    /"(deprecated|departed)"[[:space:]]*:/ {
      if ($0 ~ /:[[:space:]]*true/ || $0 ~ /:[[:space:]]*"[^"]+"/) {
        printf "%s\tDEPRECATED\t%d\t%s\n", label, NR, $0
      }
    }
  ' "$1" >> "${tmp_dir}/findings"
}

: > "${tmp_dir}/findings"

manifest_label="docs/reference/third-party-licenses.md"
if [ -n "${DEPS_AUDIT_FILE:-}" ]; then manifest_label="DEPS_AUDIT_FILE"; fi
case "$MANIFEST" in
  *.md|*.lock) md_scan "$MANIFEST" "$manifest_label" ;;
  *)           json_scan "$MANIFEST" "$manifest_label" ;;
esac

lock_count=0
for lock in "${OPTIONAL_LOCKS[@]}"; do
  [ -f "$lock" ] || continue
  lock_count=$((lock_count + 1))
  rel="${lock#${REPO_ROOT}/}"
  if [ "$lock" = "${DEPS_AUDIT_LOCK_FILE:-}" ]; then rel="DEPS_AUDIT_LOCK_FILE"; fi
  case "$lock" in
    *.md|*.lock) md_scan "$lock" "$rel" ;;
    *)           json_scan "$lock" "$rel" ;;
  esac
done
info "Optional lock manifest(s) scanned: ${lock_count}"

entries="$(awk -F'\t' '$2 == "COUNT" { s += $3 } END { print s + 0 }' "${tmp_dir}/findings")"
info "Parsed ${entries} non-separator component row(s) from inventory table(s)."

problems=0
print_findings() { # $1=category, $2=message
  local cat="$1" msg="$2" rows
  rows="$(awk -F'\t' -v c="$cat" '$2 == c { printf "  %s:%s: %s\n", $1, $3, $4 }' "${tmp_dir}/findings")"
  if [ -n "$rows" ]; then
    bad "$msg"
    printf '%s\n' "$rows"
    problems=1
  fi
}

print_findings BAN        "Forbidden GPL/AGPL licence(s) in component rows (LGPL is allowed):"
print_findings DEPRECATED "Deprecated/departed component marker(s):"
print_findings UNKNOWN    "Unknown or missing licence(s) in component rows:"
print_findings FLOATING   "Floating (unpinned) version specifier(s) in lockfile(s):"

unverified="$(awk -F'\t' '$2 == "UNVERIFIED" { printf "  %s:%s: %s\n", $1, $3, $4 }' "${tmp_dir}/findings")"
if [ -n "$unverified" ]; then
  if [ "$STRICT" = "1" ]; then
    bad "Unverified licence status(es) (DEPS_AUDIT_STRICT=1):"
    printf '%s\n' "$unverified"
    problems=1
  else
    warn "Unverified licence status(es) in component rows (must be resolved before release):"
    printf '%s\n' "$unverified"
  fi
fi

echo
if [ "$problems" -ne 0 ]; then
  echo "Result: FAILED"
  exit 1
fi
printf '[ OK ] No banned licences, deprecated/departed components or unknown licences in component rows.\n'
echo "Result: OK"
exit 0
