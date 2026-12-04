#!/bin/sh
set -eu

usage() {
  cat <<'USAGE'
Usage: ./scripts/context-usage.sh [--top N] [--max-baseline N] [--help]

Report estimated context-window usage for repository agents, commands, skills,
and instructions. Token counts are estimates: ceil(bytes / 4).

Options:
  --top N           Number of largest files to show (default: 10)
  --max-baseline N  Exit 2 if always-loaded instruction estimate exceeds N
  --help            Show this help
USAGE
}

top=10
max_baseline=''
while [ $# -gt 0 ]; do
  case "$1" in
    --top)
      [ $# -ge 2 ] || { echo "Error: --top requires a value." >&2; exit 1; }
      top=$2; shift 2 ;;
    --max-baseline)
      [ $# -ge 2 ] || { echo "Error: --max-baseline requires a value." >&2; exit 1; }
      max_baseline=$2; shift 2 ;;
    --help|-h)
      usage; exit 0 ;;
    *)
      echo "Error: unknown argument: $1" >&2; usage >&2; exit 1 ;;
  esac
done

case "$top" in ''|*[!0-9]*) echo "Error: --top must be a non-negative integer." >&2; exit 1 ;; esac
case "$max_baseline" in ''|*[!0-9]*) [ -z "$max_baseline" ] || { echo "Error: --max-baseline must be a non-negative integer." >&2; exit 1; } ;; esac

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
repo_dir=$(CDPATH= cd -- "$script_dir/.." && pwd)
cd "$repo_dir"

bytes_of() {
  wc -c < "$1" | tr -d '[:space:]'
}

est_tokens_of() {
  b=$(bytes_of "$1")
  echo $(((b + 3) / 4))
}

print_file_row() {
  f=$1
  b=$(bytes_of "$f")
  t=$(((b + 3) / 4))
  printf '%7s tok  %8s B  %s\n' "$t" "$b" "$f"
}

section_total() {
  label=$1
  shift
  count=0
  total_b=0
  total_t=0
  for f in "$@"; do
    [ -f "$f" ] || continue
    count=$((count + 1))
    b=$(bytes_of "$f")
    t=$(((b + 3) / 4))
    total_b=$((total_b + b))
    total_t=$((total_t + t))
  done
  printf '\n## %s (%s files)\n' "$label" "$count"
  printf 'bytes=%s est_tokens=%s\n' "$total_b" "$total_t"
  last_section_count=$count
  last_section_bytes=$total_b
  last_section_tokens=$total_t
}

list_files() {
  find "$1" -type f "$@" 2>/dev/null | sort
}

# Collect file sets
instruction_files=''
if [ -f config/opencode.jsonc ]; then
  instruction_files=$(sed -n 's/^[[:space:]]*"\(instructions\/[^"]*\.md\)"[[:space:]]*,*[[:space:]]*$/\1/p' config/opencode.jsonc)
fi

agent_files=$(find agents -type f -name '*.md' 2>/dev/null | sort)
command_files=$(find commands -type f -name '*.md' 2>/dev/null | sort)
skill_files=$(find skills -type f -name 'SKILL.md' 2>/dev/null | sort)
ref_files=$(find skills -type f -path '*/references/*' 2>/dev/null | sort)
script_files=$(find skills -type f -path '*/scripts/*' 2>/dev/null | sort)

echo '# Context usage report'
echo
echo 'Token estimate: ceil(bytes / 4). This is a rough approximation; real tokenizers vary.'

# Always-loaded instructions
echo
echo '## Always-loaded instructions (config/opencode.jsonc)'
inst_count=0
inst_bytes=0
inst_tokens=0
missing=0
old_ifs=$IFS
IFS='
'
for f in $instruction_files; do
  [ -z "$f" ] && continue
  if [ ! -f "$f" ]; then
    echo "MISSING  $f" >&2
    missing=1
    continue
  fi
  inst_count=$((inst_count + 1))
  b=$(bytes_of "$f")
  t=$(((b + 3) / 4))
  inst_bytes=$((inst_bytes + b))
  inst_tokens=$((inst_tokens + t))
  printf '%7s tok  %8s B  %s\n' "$t" "$b" "$f"
done
IFS=$old_ifs
printf 'TOTAL    tok=%s bytes=%s files=%s\n' "$inst_tokens" "$inst_bytes" "$inst_count"
if [ "$missing" -ne 0 ]; then
  echo 'Error: missing configured instruction file(s).' >&2
  exit 1
fi

# On-demand sections
report_section() {
  name=$1
  files=$2
  echo
  count=0; tb=0; tt=0
  old_ifs=$IFS
  IFS='
'
  for f in $files; do
    [ -z "$f" ] && continue
    [ -f "$f" ] || continue
    count=$((count + 1))
    b=$(bytes_of "$f")
    t=$(((b + 3) / 4))
    tb=$((tb + b))
    tt=$((tt + t))
  done
  IFS=$old_ifs
  printf '## %s (%s files)\nbytes=%s est_tokens=%s\n' "$name" "$count" "$tb" "$tt"
  old_ifs=$IFS
  IFS='
'
  for f in $files; do
    [ -z "$f" ] && continue
    [ -f "$f" ] || continue
    print_file_row "$f"
  done | sort -rn | head -n "$top"
  IFS=$old_ifs
}

report_section 'Agents (on-demand)' "$agent_files"
report_section 'Commands (on-demand)' "$command_files"
report_section 'Skills - SKILL.md (on-demand)' "$skill_files"
report_section 'Skill references (on-demand, read as needed)' "$ref_files"
report_section 'Skill scripts (on-demand, read as needed)' "$script_files"

# Largest files overall
echo
echo "## Largest files (top $top)"
tmp=$(mktemp)
trap 'rm -f "$tmp"' EXIT INT TERM
old_ifs=$IFS
IFS='
'
for f in $instruction_files $agent_files $command_files $skill_files $ref_files $script_files; do
  [ -z "$f" ] && continue
  [ -f "$f" ] || continue
  b=$(bytes_of "$f")
  t=$(((b + 3) / 4))
  printf '%07d\t%7s tok  %8s B  %s\n' "$t" "$t" "$b" "$f" >> "$tmp"
done
IFS=$old_ifs
sort -r "$tmp" | head -n "$top" | cut -f2-

if [ -n "$max_baseline" ]; then
  if [ "$inst_tokens" -gt "$max_baseline" ]; then
    echo
    echo "FAIL: always-loaded baseline ${inst_tokens} exceeds max ${max_baseline}" >&2
    exit 2
  fi
  echo
  echo "OK: always-loaded baseline ${inst_tokens} <= ${max_baseline}"
fi
