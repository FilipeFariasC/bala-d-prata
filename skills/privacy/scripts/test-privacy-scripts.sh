#!/bin/sh
# Offline tests for the privacy skill scripts.
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
DETECT="$SCRIPT_DIR/detect-privacy-stack.sh"
CHECK="$SCRIPT_DIR/check-privacy-skill.sh"

fail() {
  printf 'FAIL: %s\n' "$1" >&2
  exit 1
}

pass() {
  printf 'ok - %s\n' "$1"
}

tmp=$(mktemp -d /tmp/opencode/privacy-tests.XXXXXX)
trap 'rm -rf "$tmp"' EXIT INT TERM

# --- syntax ---
for script in "$DETECT" "$CHECK" "$SCRIPT_DIR/test-privacy-scripts.sh"; do
  sh -n "$script" || fail "sh -n: $script"
  bash --posix -n "$script" || fail "bash --posix -n: $script"
  if command -v zsh >/dev/null 2>&1; then
    zsh -n "$script" || fail "zsh -n: $script"
  fi
done
pass "script syntax"

# --- skill structure ---
sh "$CHECK" >/dev/null || fail "skill structure check failed"
pass "skill structure"

# --- consent + analytics project ---
mkdir -p "$tmp/consent/src"
cat > "$tmp/consent/package.json" <<'EOF'
{
  "name": "example",
  "dependencies": {
    "vanilla-cookieconsent": "^3.0.0",
    "posthog-js": "^1.0.0"
  }
}
EOF
cat > "$tmp/consent/src/app.js" <<'EOF'
if (consent.granted('analytics')) {
  posthog.capture('page_view');
}
EOF
sh "$DETECT" "$tmp/consent" > "$tmp/consent.out"
grep -q 'ecosystem: node' "$tmp/consent.out" || fail "consent: ecosystem not detected"
grep -q 'dep: vanilla-cookieconsent' "$tmp/consent.out" || fail "consent: cookieconsent dep not detected"
grep -q 'dep: posthog-js' "$tmp/consent.out" || fail "consent: posthog dep not detected"
grep -q 'signal: consent=' "$tmp/consent.out" || fail "consent: consent signal not detected"
pass "consent and analytics detection"

# --- LLM project ---
mkdir -p "$tmp/llm"
cat > "$tmp/llm/pyproject.toml" <<'EOF'
[project]
name = "example"
dependencies = ["openai>=1.0"]
EOF
cat > "$tmp/llm/agent.py" <<'EOF'
def build_prompt(user):
    # zero-retention endpoint configured; no raw PII in prompts
    return redact(user.notes)
EOF
sh "$DETECT" "$tmp/llm" > "$tmp/llm.out"
grep -q 'ecosystem: python' "$tmp/llm.out" || fail "llm: ecosystem not detected"
grep -q 'python: .*openai' "$tmp/llm.out" || fail "llm: openai dep not detected"
grep -q 'signal: zero-retention' "$tmp/llm.out" || fail "llm: zero-retention signal not detected"
pass "LLM project detection"

# --- PII in logs flagged ---
mkdir -p "$tmp/pii"
cat > "$tmp/pii/service.js" <<'EOF'
console.log(req.body.email);
EOF
sh "$DETECT" "$tmp/pii" > "$tmp/pii.out"
grep -Fq 'signal: console\.log\(.*body=1' "$tmp/pii.out" || fail "pii: log leak not flagged"
pass "PII log leak detection"

# --- seed data file flagged ---
mkdir -p "$tmp/seed/db"
: > "$tmp/seed/db/seed.sql"
sh "$DETECT" "$tmp/seed" > "$tmp/seed.out"
grep -q 'risk: seed data file' "$tmp/seed.out" || fail "seed: seed file not flagged"
pass "seed data detection"

# --- secret values are never printed ---
mkdir -p "$tmp/secrets"
printf 'API_TOKEN=do-not-print\n' > "$tmp/secrets/.env"
sh "$DETECT" "$tmp/secrets" > "$tmp/secrets.out"
grep -q 'risk: real .env file present' "$tmp/secrets.out" || fail "secrets: .env not flagged"
if grep -q 'do-not-print' "$tmp/secrets.out"; then
  fail "secrets: detector printed a .env value"
fi
pass "secret-safe detection"

# --- empty directory ---
mkdir -p "$tmp/empty"
sh "$DETECT" "$tmp/empty" >/dev/null || fail "detector failed on an empty directory"
pass "empty directory"

printf '\nAll privacy skill tests passed.\n'
