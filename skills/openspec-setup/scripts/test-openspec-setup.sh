#!/bin/sh
# Offline behavioural tests for OpenSpec detection and coexistence checks.
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
DETECT="$SCRIPT_DIR/detect-openspec.sh"
CHECK="$SCRIPT_DIR/check-openspec-setup.sh"

fail() {
  printf 'FAIL: %s\n' "$1" >&2
  exit 1
}

tmp=$(mktemp -d /tmp/opencode/openspec-tests.XXXXXX)
trap 'rm -rf "$tmp"' EXIT INT TERM

if sh "$CHECK" "$tmp/empty" >/dev/null 2>&1; then
  fail "check unexpectedly passed on a missing directory"
fi

mkdir -p "$tmp/empty"
if ! sh "$CHECK" "$tmp/empty" >/dev/null 2>&1; then
  fail "check should report not-initialized without error"
fi
sh "$DETECT" "$tmp/empty" >/dev/null || fail "detect failed on empty project"

mkdir -p "$tmp/good/openspec/specs" "$tmp/good/openspec/changes" \
  "$tmp/good/.agents/skills/openspec" \
  "$tmp/good/.agents/skills/openspec-propose" \
  "$tmp/good/.opencode/skills/openspec-setup"
: > "$tmp/good/openspec/config.yaml"
: > "$tmp/good/.agents/skills/.openspec-target"
sh "$CHECK" "$tmp/good" >/dev/null || fail "check failed on a valid project"
sh "$DETECT" "$tmp/good" >/dev/null || fail "detect failed on a valid project"

mkdir -p "$tmp/bad/openspec" "$tmp/bad/.agents/skills/openspec" \
  "$tmp/bad/.opencode/skills/openspec-propose" \
  "$tmp/bad/.opencode/agents"
: > "$tmp/bad/openspec/config.yaml"
: > "$tmp/bad/.opencode/agents/openspec.md"
if sh "$CHECK" "$tmp/bad" >/dev/null 2>&1; then
  fail "check accepted duplicate official skills in .opencode"
fi

printf 'OK: OpenSpec setup checks verified\n'
