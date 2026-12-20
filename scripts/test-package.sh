#!/bin/sh
# Offline package checks for @filipefariasc/silver-bullet.
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
ROOT_DIR=$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)
cd "$ROOT_DIR"

fail() {
  printf 'FAIL: %s\n' "$1" >&2
  exit 1
}

command -v node >/dev/null 2>&1 || fail "node is required"

node - <<'NODE'
const fs = require("fs");
const pkg = JSON.parse(fs.readFileSync("package.json", "utf8"));
const expected = "@filipefariasc/silver-bullet";
if (pkg.name !== expected) {
  console.error(`FAIL: package name is ${pkg.name}, expected ${expected}`);
  process.exit(1);
}
if (!pkg.bin || pkg.bin["silver-bullet"] !== "bin/silver-bullet.mjs") {
  console.error("FAIL: missing silver-bullet bin entry");
  process.exit(1);
}
if (pkg.dependencies && pkg.dependencies["@fission-ai/openspec"]) {
  console.error("FAIL: OpenSpec must not be bundled as a dependency");
  process.exit(1);
}
for (const required of ["agents", "commands", "instructions", "skills", "setup", "scripts", "config", "bin", "install.sh", "CHANGELOG.md", "config/diagram-icons.json"]) {
  if (!fs.existsSync(required)) {
    console.error(`FAIL: package files entry missing: ${required}`);
    process.exit(1);
  }
}
NODE

node bin/silver-bullet.mjs --help >/dev/null || fail "CLI help failed"
sh install.sh --help >/dev/null || fail "installer help failed"
sh scripts/check-skills.sh >/dev/null || fail "skill structure check failed"
sh scripts/check-agent-workspace-rule.sh >/dev/null || fail "agent workspace rule check failed"
node scripts/validate-icon-catalog.mjs || fail "icon catalog validation failed"

if command -v npm >/dev/null 2>&1; then
  npm pack --dry-run >/dev/null || fail "npm pack dry-run failed"
fi

printf 'OK: package checks passed\n'
