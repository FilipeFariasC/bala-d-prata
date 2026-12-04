#!/bin/sh
# Heuristic POSIX shell audit (read-only). Not a full parser.
# Usage: posix-audit.sh [--help] <file-or-dir> [...]
set -eu

usage() {
  cat <<'USAGE'
Usage: posix-audit.sh [--help] <file-or-dir> [...]

Heuristically scans shell scripts for common Bashisms and unsafe patterns.
Read-only. Exit 0 when no findings, 1 when findings exist, 2 on usage errors.

Notes:
  - Heuristics can produce false positives/negatives.
  - Prefer: shellcheck --shell=sh <file> when available.
USAGE
}

[ $# -gt 0 ] || { usage >&2; exit 2; }
case "${1:-}" in
  --help|-h) usage; exit 0 ;;
esac

tmp=$(mktemp "${TMPDIR:-/tmp}/posix-audit.XXXXXX") || exit 2
trap 'rm -f -- "$tmp"' EXIT INT TERM

# Collect files
list_files() {
  p=$1
  if [ -f "$p" ]; then
    printf '%s\n' "$p"
    return
  fi
  if [ -d "$p" ]; then
    find "$p" -type f \( -name '*.sh' -o -name '*.bash' -o -name 'install.sh' -o -path '*/scripts/*' \) 2>/dev/null | sort
    return
  fi
  printf 'Error: not found: %s\n' "$p" >&2
  exit 2
}

# awk-based scanner: prints file:line: [rule] message
scan_file() {
  f=$1
  awk '
  function emit(rule, msg) {
    printf "%s:%d: [%s] %s\n", FILENAME, NR, rule, msg
    found=1
  }
  /^[[:space:]]*#/ { next }
  /posix-audit:ignore/ { next }
  /emit[(]/ { next }
  /(^|[[:space:];&|(!])\[\[([[:space:]]|$)/ { emit("bashism", "use [ ... ] or case instead of [[ ... ]]") }
  /(^|[[:space:]])function[[:space:]]+[A-Za-z_][A-Za-z0-9_]*[[:space:]]*(\(\))?[[:space:]]*\{/ { emit("bashism", "use name() { ...; } instead of function keyword") }
  /^[[:space:]]*source[[:space:]]+[A-Za-z0-9_.$~\/]/ { emit("bashism", "use . file instead of source") }
  /(^|[[:space:]])local[[:space:]]+/ { emit("bashism", "local is not POSIX sh") }
  /(^|[[:space:]])declare([[:space:]]+|$)/ { emit("bashism", "declare is not POSIX sh") }
  /(^|[[:space:]])typeset([[:space:]]+|$)/ { emit("bashism", "typeset is not POSIX sh") }
  /<<<|<\(/ { emit("bashism", "here-string/process substitution is not POSIX sh") }
  /&>|[^&]\|&/ { emit("bashism", "&> or |& is not POSIX sh") }
  /(^|[[:space:]])select[[:space:]]+/ { emit("bashism", "select is not POSIX sh") }
  /\$\(\(/ { }
  /(^|[[:space:]])\(\(/ { emit("bashism", "(( )) arithmetic command is not POSIX sh") }
  /echo[[:space:]]+-[neE]/ { emit("portability", "use printf instead of echo -n/-e") }
  /read[[:space:]]+-[pant][[:space:]]*/ { emit("bashism", "read -p/-a/-n/-t is not POSIX; use printf + read -r") }
  /\$\{[^}]*\/\/[^}]*\}/ { emit("bashism", "parameter substitution ${var//} is not POSIX sh") }
  /\$RANDOM/ { emit("bashism", "$RANDOM is not POSIX sh") }
  /set[[:space:]]+-[a-zA-Z]*o[[:space:]]+pipefail/ { emit("bashism", "pipefail is not POSIX sh") }
  /sed[[:space:]]+-i([[:space:]]|$)/ { emit("portability", "sed -i differs across GNU/BSD; use temp file + mv") }
  /grep[[:space:]]+-P([[:space:]]|$)/ { emit("portability", "grep -P is GNU-only; use grep -E/awk") }
  /readlink[[:space:]]+-f/ { emit("portability", "readlink -f is not portable") }
  /date[[:space:]].*-d/ { emit("portability", "date -d is GNU-only") }
  /(^|[[:space:]])eval[[:space:]]+/ { emit("safety", "eval on variable input is dangerous; avoid or justify") }
  /curl[^|]*\|[[:space:]]*(sh|bash|zsh)/ { emit("safety", "piped shell execution is unsafe; download/review first") }
  /wget[^|]*\|[[:space:]]*(sh|bash|zsh)/ { emit("safety", "piped shell execution is unsafe; download/review first") }
  /rm[[:space:]]+-rf[[:space:]]+\/([[:space:]]|$)/ { emit("safety", "destructive rm -rf on root path") }
  END { exit(found ? 1 : 0) }
  ' "$f" >> "$tmp" || true
}

for arg in "$@"; do
  list_files "$arg"
done | sort -u | while IFS= read -r f; do
  [ -n "$f" ] || continue
  case "$f" in *.png|*.jpg|*.gif|*.bin) continue ;; esac
  scan_file "$f"
done

if [ -s "$tmp" ]; then
  cat "$tmp"
  count=$(wc -l < "$tmp" | tr -d '[:space:]')
  printf 'Found %s potential issue(s).\n' "$count" >&2
  exit 1
fi

echo "No findings."
exit 0
