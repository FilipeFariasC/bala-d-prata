#!/bin/sh
# Offline tests for OpenRPC skill scripts.
# Usage: test-openrpc-scripts.sh

set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
ROOT_DIR=$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)
DETECT="$ROOT_DIR/scripts/detect-openrpc-stack.sh"
VALIDATOR="$ROOT_DIR/scripts/validate-openrpc.py"

fail() {
  printf 'FAIL: %s\n' "$*" >&2
  exit 1
}

pass() {
  printf 'ok - %s\n' "$*"
}

assert_status() {
  expected=$1
  label=$2
  shift 2
  actual=0
  "$@" >/dev/null 2>&1 || actual=$?
  if [ "$actual" != "$expected" ]; then
    fail "$label: expected exit $expected, got $actual"
  fi
}

assert_output() {
  pattern=$1
  label=$2
  file=$3
  grep -q -- "$pattern" "$file" || fail "$label"
}

if ! command -v python3 >/dev/null 2>&1; then
  fail "python3 is required for the offline validator"
fi

# --- syntax ---
sh -n "$DETECT" || fail "sh -n detect-openrpc-stack.sh"
bash --posix -n "$DETECT" || fail "bash --posix -n detect-openrpc-stack.sh"
if command -v zsh >/dev/null 2>&1; then
  zsh -n "$DETECT" || fail "zsh -n detect-openrpc-stack.sh"
fi
python3 -c 'import ast, sys; ast.parse(open(sys.argv[1], "r", encoding="utf-8").read())' "$VALIDATOR" || fail "python syntax validator"
pass "syntax"

tmp=$(mktemp -d "${TMPDIR:-/tmp}/openrpc-test.XXXXXX")
trap 'rm -rf -- "$tmp"' EXIT INT TERM

# --- valid document with local refs and discovery ---
cat > "$tmp/valid.json" <<'JSON'
{
  "openrpc": "1.4.0",
  "info": {"title": "Example", "version": "1.0.0"},
  "servers": [{"url": "https://example.invalid/rpc"}],
  "methods": [
    {
      "name": "rpc.discover",
      "params": [],
      "result": {"name": "schema", "schema": {"type": "object"}}
    },
    {
      "name": "GetInvoice",
      "params": [
        {"name": "id", "schema": {"type": "string"}, "required": true},
        {"name": "expand", "schema": {"type": "boolean"}, "required": false}
      ],
      "result": {"name": "invoice", "schema": {"$ref": "#/components/schemas/Invoice"}},
      "errors": [
        {"code": -32001, "message": "not found"},
        {"code": -32002, "message": "conflict"}
      ]
    }
  ],
  "components": {
    "schemas": {"Invoice": {"type": "object"}},
    "contentDescriptors": {"InvoiceResult": {"name": "invoice", "schema": {"type": "object"}}}
  }
}
JSON
"$VALIDATOR" "$tmp/valid.json" > "$tmp/valid.out" || fail "valid document rejected"
assert_output 'Valid OpenRPC document' 'valid accepted' "$tmp/valid.out"
"$VALIDATOR" --require-discovery "$tmp/valid.json" >/dev/null || fail "discovery missing"
pass "valid openrpc document"

# --- JSON syntax and duplicate keys ---
printf '{\n' > "$tmp/broken.json"
assert_status 1 'invalid JSON syntax' "$VALIDATOR" "$tmp/broken.json"
cat > "$tmp/duplicate.json" <<'JSON'
{
  "openrpc": "1.4.0",
  "openrpc": "1.4.0",
  "info": {"title": "Example", "version": "1.0.0"},
  "methods": []
}
JSON
out="$tmp/duplicate.out"
if "$VALIDATOR" "$tmp/duplicate.json" > "$out" 2>&1; then
  fail "duplicate JSON keys accepted"
fi
assert_output 'duplicate JSON object keys' 'duplicate keys detected' "$out"
pass "JSON and duplicate keys"

# --- missing required root fields ---
cat > "$tmp/missing.json" <<'JSON'
{"info": {"title": "Example", "version": "1.0.0"}, "methods": []}
JSON
out="$tmp/missing.out"
if "$VALIDATOR" "$tmp/missing.json" > "$out" 2>&1; then
  fail "missing openrpc field accepted"
fi
assert_output 'missing required openrpc version' 'missing openrpc version' "$out"
pass "missing root fields"

# --- unsupported version ---
cat > "$tmp/version.json" <<'JSON'
{"openrpc": "2.0.0", "info": {"title": "Example", "version": "1.0.0"}, "methods": []}
JSON
out="$tmp/version.out"
if "$VALIDATOR" "$tmp/version.json" > "$out" 2>&1; then
  fail "OpenRPC 2 document accepted"
fi
assert_output 'unsupported OpenRPC version' 'unsupported version' "$out"
pass "version gate"

# --- method/reference and params ---
cat > "$tmp/methods.json" <<'JSON'
{
  "openrpc": "1.4.0",
  "info": {"title": "Example", "version": "1.0.0"},
  "methods": [
    {"name": "A", "params": [{"schema": {"type": "string"}}]},
    {"name": "A", "params": []},
    {"name": "B", "params": []},
    {"name": "C", "params": []}
  ],
  "components": {"contentDescriptors": {"P": {"name": "p", "schema": {"type": "string"}}}}
}
JSON
out="$tmp/methods.out"
if "$VALIDATOR" "$tmp/methods.json" > "$out" 2>&1; then
  fail "invalid methods accepted"
fi
assert_output 'missing required name' 'missing parameter name' "$out"
assert_output 'duplicate method name: A' 'duplicate method' "$out"
pass "method validation"

cat > "$tmp/order.json" <<'JSON'
{
  "openrpc": "1.4.0",
  "info": {"title": "Example", "version": "1.0.0"},
  "methods": [{
    "name": "Order",
    "params": [
      {"name": "optional", "schema": {"type": "string"}, "required": false},
      {"name": "required", "schema": {"type": "string"}, "required": true}
    ]
  }]
}
JSON
out="$tmp/order.out"
if "$VALIDATOR" "$tmp/order.json" > "$out" 2>&1; then
  fail "required-after-optional accepted"
fi
assert_output 'required parameter follows an optional parameter' 'bad order' "$out"
pass "parameter ordering"

# --- result and notification ---
cat > "$tmp/result.json" <<'JSON'
{
  "openrpc": "1.4.0",
  "info": {"title": "Example", "version": "1.0.0"},
  "methods": [{"name": "Notify", "params": []}]
}
JSON
"$VALIDATOR" "$tmp/result.json" >/dev/null || fail "notification rejected"

cat > "$tmp/bad-result.json" <<'JSON'
{
  "openrpc": "1.4.0",
  "info": {"title": "Example", "version": "1.0.0"},
  "methods": [{"name": "Get", "params": [], "result": {"name": "r"}}]
}
JSON
out="$tmp/bad-result.out"
if "$VALIDATOR" "$tmp/bad-result.json" > "$out" 2>&1; then
  fail "result without schema accepted"
fi
assert_output 'missing required schema' 'missing result schema' "$out"
pass "result/notification semantics"

# --- errors ---
cat > "$tmp/errors.json" <<'JSON'
{
  "openrpc": "1.4.0",
  "info": {"title": "Example", "version": "1.0.0"},
  "methods": [{
    "name": "Get",
    "params": [],
    "result": {"name": "r", "schema": {"type": "object"}},
    "errors": [{"code": 100, "message": "bad"}, {"code": 100, "message": "bad"}]
  }]
}
JSON
out="$tmp/errors.out"
if "$VALIDATOR" "$tmp/errors.json" > "$out" 2>&1; then
  fail "duplicate error code accepted"
fi
assert_output 'duplicate error code: 100' 'duplicate error code' "$out"

cat > "$tmp/error-type.json" <<'JSON'
{
  "openrpc": "1.4.0",
  "info": {"title": "Example", "version": "1.0.0"},
  "methods": [{
    "name": "Get",
    "params": [],
    "result": {"name": "r", "schema": {"type": "object"}},
    "errors": [{"code": "bad", "message": "bad"}]
  }]
}
JSON
out="$tmp/error-type.out"
if "$VALIDATOR" "$tmp/error-type.json" > "$out" 2>&1; then
  fail "non-integer error code accepted"
fi
assert_output 'code must be an integer' 'non-integer error code' "$out"
pass "error validation"

# --- refs ---
cat > "$tmp/refs.json" <<'JSON'
{
  "openrpc": "1.4.0",
  "info": {"title": "Example", "version": "1.0.0"},
  "methods": [{
    "name": "Get",
    "params": [],
    "result": {"name": "r", "schema": {"$ref": "#/components/schemas/Missing"}}
  }],
  "components": {"schemas": {}}
}
JSON
out="$tmp/refs.out"
if "$VALIDATOR" "$tmp/refs.json" > "$out" 2>&1; then
  fail "unresolved within-document reference accepted"
fi
assert_output 'unresolved within-document reference' 'unresolved ref' "$out"
pass "reference resolution"

# --- strict unknown fields ---
cat > "$tmp/unknown.json" <<'JSON'
{
  "openrpc": "1.4.0",
  "info": {"title": "Example", "version": "1.0.0"},
  "methods": [],
  "notAField": true
}
JSON
"$VALIDATOR" "$tmp/unknown.json" > "$tmp/unknown-warn.out" || fail "unknown field warning path failed"
assert_output 'unsupported root field: notAField' 'unknown field warning' "$tmp/unknown-warn.out"
out="$tmp/unknown-strict.out"
if "$VALIDATOR" --strict "$tmp/unknown.json" > "$out" 2>&1; then
  fail "strict validator accepted unknown field"
fi
assert_output 'unsupported root field: notAField' 'unknown field error' "$out"
pass "unknown field handling"

# --- empty methods and require-discovery ---
cat > "$tmp/empty.json" <<'JSON'
{"openrpc": "1.4.0", "info": {"title": "Example", "version": "1.0.0"}, "methods": []}
JSON
"$VALIDATOR" "$tmp/empty.json" >/dev/null || fail "empty methods rejected"
out="$tmp/discovery.out"
if "$VALIDATOR" --require-discovery "$tmp/empty.json" > "$out" 2>&1; then
  fail "--require-discovery did not fail"
fi
assert_output 'required rpc.discover method is absent' 'missing discovery' "$out"
pass "empty methods and discovery"

# --- detector ---
mkdir -p "$tmp/proto"
cat > "$tmp/proto/example.proto" <<'EOF'
syntax = "proto3";
service ExampleService {}
EOF
cat > "$tmp/wrangler.jsonc" <<'EOF'
{"services": [{"binding": "API", "service": "api-worker"}]}
EOF
sh "$DETECT" "$tmp" > "$tmp/detect.out"
assert_output 'proto_files: 1' 'detector proto count' "$tmp/detect.out"
assert_output 'cloudflare: wrangler.jsonc' 'detector cloudflare' "$tmp/detect.out"
assert_output 'cloudflare-service-binding=1' 'detector service binding' "$tmp/detect.out"

mkdir -p "$tmp/rpc-contract"
cp "$tmp/valid.json" "$tmp/rpc-contract/openrpc.json"
sh "$DETECT" "$tmp/rpc-contract" > "$tmp/rpc-detect.out"
assert_output 'openrpc: openrpc.json' 'detector openrpc' "$tmp/rpc-detect.out"
pass "protocol detector"

printf '\nAll OpenRPC script tests passed.\n'
