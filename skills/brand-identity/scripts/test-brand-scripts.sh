#!/bin/sh
# Offline behavioural tests for brand init and validation scripts.
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
INIT="$SCRIPT_DIR/init-brand.sh"
VALIDATE="$SCRIPT_DIR/validate-brand.sh"

fail() {
  printf 'FAIL: %s\n' "$1" >&2
  exit 1
}

tmp=$(mktemp -d /tmp/opencode/brand-tests.XXXXXX)
trap 'rm -rf "$tmp"' EXIT INT TERM

sh "$INIT" --target "$tmp" >/dev/null || fail "init failed"
[ -f "$tmp/brand/manifest.json" ] || fail "init did not create manifest"
sh "$VALIDATE" "$tmp/brand" >/dev/null || fail "scaffolded package failed validation"

if sh "$INIT" --target "$tmp" >/dev/null 2>&1; then
  fail "init overwrote an existing brand directory"
fi

sh "$INIT" --target "$tmp" --force >/dev/null || fail "forced init failed"
[ -d "$tmp/brand" ] || fail "forced init did not recreate brand directory"
backup_count=$(find "$tmp" -maxdepth 1 -type d -name 'brand.backup.*' | wc -l | tr -d '[:space:]')
[ "$backup_count" -eq 1 ] || fail "forced init did not create exactly one backup"

if sh "$VALIDATE" "$tmp/brand" --require-approved >/dev/null 2>&1; then
  fail "approved validation accepted provisional placeholders"
fi

printf '{ invalid\n' > "$tmp/brand/identity/brand.json"
if sh "$VALIDATE" "$tmp/brand" >/dev/null 2>&1; then
  fail "validator accepted invalid JSON"
fi

sh "$INIT" --target "$tmp" --force >/dev/null || fail "reset init failed"
sed 's/"id": "02-editorial-warmth"/"id": "01-clarity-first"/' \
  "$tmp/brand/style-tiles/index.json" > "$tmp/brand/style-tiles/index.dup.json"
mv "$tmp/brand/style-tiles/index.dup.json" "$tmp/brand/style-tiles/index.json"
if sh "$VALIDATE" "$tmp/brand" >/dev/null 2>&1; then
  fail "validator accepted duplicate style tile ids"
fi

sh "$INIT" --target "$tmp" --force >/dev/null || fail "second reset init failed"
rm -f "$tmp/brand/assets/logos/primary.svg"
if sh "$VALIDATE" "$tmp/brand" >/dev/null 2>&1; then
  fail "validator accepted a missing asset"
fi

printf 'OK: brand init and validation scripts verified\n'
