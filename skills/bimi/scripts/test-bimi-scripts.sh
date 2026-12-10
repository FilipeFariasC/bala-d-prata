#!/bin/sh
# Offline tests for the BIMI SVG validator and converter.
# Usage: test-bimi-scripts.sh

set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
PYTHONDONTWRITEBYTECODE=1
export PYTHONDONTWRITEBYTECODE
PYTHON=${PYTHON:-python3}
VALIDATOR="$SCRIPT_DIR/validate-bimi-svg.py"
CONVERTER="$SCRIPT_DIR/convert-bimi-svg.py"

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

assert_file() { [ -f "$1" ] || fail "expected file: $1"; }
assert_no_file() { [ ! -e "$1" ] || fail "expected absent: $1"; }
assert_text() { grep -q -- "$1" "$2" || fail "expected text '$1' in $2"; }
assert_no_text() { if grep -q -- "$1" "$2"; then fail "unexpected text '$1' in $2"; fi; }

if ! command -v "$PYTHON" >/dev/null 2>&1; then
  fail "python3 is required"
fi

# --- syntax ---
for script in "$SCRIPT_DIR/_bimi_svg.py" "$VALIDATOR" "$CONVERTER"; do
  "$PYTHON" -c 'import ast, sys; ast.parse(open(sys.argv[1], "r", encoding="utf-8").read())' "$script" || fail "python syntax: $script"
done
pass "python syntax"

tmp=$(mktemp -d "${TMPDIR:-/tmp}/bimi-test.XXXXXX")
trap 'rm -rf -- "$tmp"' EXIT INT TERM

cat > "$tmp/valid.svg" <<'SVG'
<svg xmlns="http://www.w3.org/2000/svg" version="1.2" baseProfile="tiny-ps" width="512" height="512" viewBox="0 0 512 512">
  <title>Example Inc.</title>
  <desc>Example Inc. brand mark</desc>
  <rect width="512" height="512" fill="#0b5fff"/>
  <circle cx="256" cy="256" r="128" fill="#ffffff"/>
</svg>
SVG
assert_status 0 'valid SVG' "$PYTHON" "$VALIDATOR" "$tmp/valid.svg"
assert_status 0 'valid SVG for Gmail' "$PYTHON" "$VALIDATOR" --profile gmail "$tmp/valid.svg"
pass "valid SVG"

python_status=0
"$PYTHON" "$VALIDATOR" --json "$tmp/valid.svg" > "$tmp/valid.json" 2>/dev/null || python_status=$?
[ "$python_status" -eq 0 ] || fail "valid JSON output failed"
"$PYTHON" - "$tmp/valid.json" <<'PY' || fail "validator JSON is not parseable"
import json, sys
data = json.load(open(sys.argv[1], encoding="utf-8"))
assert data["valid"] is True
assert data["errors"] == 0
PY
pass "validator JSON output"

cat > "$tmp/no-profile.svg" <<'SVG'
<svg xmlns="http://www.w3.org/2000/svg" width="512" height="512" viewBox="0 0 512 512">
  <title>Example</title>
  <rect width="512" height="512" fill="#000000"/>
  <circle cx="256" cy="256" r="100" fill="#ffffff"/>
</svg>
SVG
"$PYTHON" "$VALIDATOR" "$tmp/no-profile.svg" > "$tmp/no-profile.out" 2>&1 && fail "missing profile accepted"
assert_text 'E011' "$tmp/no-profile.out"
assert_text 'E012' "$tmp/no-profile.out"
pass "profile gate"

"$PYTHON" - "$tmp/valid.svg" "$tmp/crlf.svg" <<'PY' || fail "cannot create CRLF fixture"
import sys
raw = open(sys.argv[1], "rb").read().replace(b"\n", b"\r\n")
with open(sys.argv[2], "wb") as handle:
    handle.write(raw)
PY
"$PYTHON" "$VALIDATOR" "$tmp/crlf.svg" > "$tmp/crlf.out" 2>&1 && fail "CRLF line endings accepted"
assert_text 'E070' "$tmp/crlf.out"
pass "LF line endings required"

cat > "$tmp/single-quote.svg" <<'SVG'
<?xml version='1.0' encoding='UTF-8'?>
<svg xmlns="http://www.w3.org/2000/svg" version="1.2" baseProfile="tiny-ps" width="512" height="512" viewBox="0 0 512 512">
  <title>Example</title><desc>Example</desc>
  <rect width="512" height="512" fill="#000000"/><circle cx="256" cy="256" r="100" fill="#ffffff"/>
</svg>
SVG
"$PYTHON" "$VALIDATOR" "$tmp/single-quote.svg" > "$tmp/single-quote.out" 2>&1
assert_text 'W071' "$tmp/single-quote.out"
assert_status 0 'single-quoted declaration is a warning' "$PYTHON" "$VALIDATOR" "$tmp/single-quote.svg"
assert_status 1 'single-quoted declaration fails strictly' "$PYTHON" "$VALIDATOR" --warnings-as-errors "$tmp/single-quote.svg"
pass "XML declaration normalization"

cat > "$tmp/normalized.svg" <<'SVG'
<?xml version="1.0" encoding="UTF-8"?>
<svg xmlns="http://www.w3.org/2000/svg" version="1.2" baseProfile="tiny-ps" width="512" height="512" viewBox="0 0 512 512">
  <title>Example</title><desc>Example</desc>
  <rect width="512" height="512" fill="#000000"/><circle cx="256" cy="256" r="100" fill="#ffffff"/>
</svg>
SVG
"$PYTHON" "$VALIDATOR" "$tmp/normalized.svg" > "$tmp/normalized.out" 2>&1
assert_no_text 'W071' "$tmp/normalized.out"
assert_status 0 'normalized declaration' "$PYTHON" "$VALIDATOR" "$tmp/normalized.svg"
pass "normalized XML declaration"

cp "$tmp/valid.svg" "$tmp/wrong.txt"
"$PYTHON" "$VALIDATOR" "$tmp/wrong.txt" > "$tmp/wrong-ext.out" 2>&1 && fail "wrong extension accepted"
assert_text 'E072' "$tmp/wrong-ext.out"
pass "SVG extension required"

cp "$tmp/valid.svg" "$tmp/compressed.svgz"
"$PYTHON" "$VALIDATOR" "$tmp/compressed.svgz" > "$tmp/svgz.out" 2>&1
assert_text 'W072' "$tmp/svgz.out"
assert_status 0 'SVGZ warning only' "$PYTHON" "$VALIDATOR" "$tmp/compressed.svgz"
pass "SVGZ extension warning"

cat > "$tmp/root-xy.svg" <<'SVG'
<svg xmlns="http://www.w3.org/2000/svg" version="1.2" baseProfile="tiny-ps" x="0" y="0" width="512" height="512" viewBox="0 0 512 512">
  <title>Example</title><desc>Example</desc>
  <rect width="512" height="512" fill="#000000"/><circle cx="256" cy="256" r="100" fill="#fff"/>
</svg>
SVG
"$PYTHON" "$VALIDATOR" "$tmp/root-xy.svg" > "$tmp/root-xy.out" 2>&1 && fail "root x/y accepted"
assert_text 'E013' "$tmp/root-xy.out"
pass "root x/y rejected"

cat > "$tmp/image.svg" <<'SVG'
<svg xmlns="http://www.w3.org/2000/svg" version="1.2" baseProfile="tiny-ps" width="512" height="512" viewBox="0 0 512 512">
  <title>Example</title><desc>Example</desc>
  <image href="https://example.invalid/logo.png" width="512" height="512"/>
</svg>
SVG
"$PYTHON" "$VALIDATOR" "$tmp/image.svg" > "$tmp/image.out" 2>&1 && fail "image accepted"
assert_text 'E030' "$tmp/image.out"
pass "raster image rejected"

cat > "$tmp/script.svg" <<'SVG'
<svg xmlns="http://www.w3.org/2000/svg" version="1.2" baseProfile="tiny-ps" width="512" height="512" viewBox="0 0 512 512">
  <title>Example</title><desc>Example</desc>
  <script>alert(1)</script>
</svg>
SVG
"$PYTHON" "$VALIDATOR" "$tmp/script.svg" > "$tmp/script.out" 2>&1 && fail "script accepted"
assert_text 'E030' "$tmp/script.out"
pass "script rejected"

cat > "$tmp/style.svg" <<'SVG'
<svg xmlns="http://www.w3.org/2000/svg" version="1.2" baseProfile="tiny-ps" width="512" height="512" viewBox="0 0 512 512">
  <title>Example</title><desc>Example</desc>
  <style>.mark { fill: #fff; }</style>
  <rect class="mark" width="512" height="512"/>
</svg>
SVG
"$PYTHON" "$VALIDATOR" "$tmp/style.svg" > "$tmp/style.out" 2>&1 && fail "style element accepted"
assert_text 'E031' "$tmp/style.out"
pass "style element rejected"

cat > "$tmp/tspan.svg" <<'SVG'
<svg xmlns="http://www.w3.org/2000/svg" version="1.2" baseProfile="tiny-ps" width="512" height="512" viewBox="0 0 512 512">
  <title>Example</title><desc>Example</desc>
  <text x="10" y="20" fill="#fff"><tspan>Example</tspan></text>
</svg>
SVG
"$PYTHON" "$VALIDATOR" "$tmp/tspan.svg" > "$tmp/tspan.out" 2>&1 && fail "tspan accepted"
assert_text 'E031' "$tmp/tspan.out"
pass "tspan rejected"

cat > "$tmp/external-href.svg" <<'SVG'
<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" version="1.2" baseProfile="tiny-ps" width="512" height="512" viewBox="0 0 512 512">
  <title>Example</title><desc>Example</desc>
  <use xlink:href="https://example.invalid/logo.svg"/>
</svg>
SVG
"$PYTHON" "$VALIDATOR" "$tmp/external-href.svg" > "$tmp/external-href.out" 2>&1 && fail "external href accepted"
assert_text 'E042' "$tmp/external-href.out"
pass "external reference rejected"

cat > "$tmp/entity.svg" <<'SVG'
<!DOCTYPE svg [<!ENTITY x "y">]>
<svg xmlns="http://www.w3.org/2000/svg" version="1.2" baseProfile="tiny-ps" width="512" height="512">
  <title>Example</title><desc>Example</desc>
</svg>
SVG
assert_status 1 'XML entity declaration' "$PYTHON" "$VALIDATOR" "$tmp/entity.svg"
assert_status 2 'unreadable input' "$PYTHON" "$VALIDATOR" "$tmp/does-not-exist.svg"
pass "entity declaration and unreadable input"

cat > "$tmp/gmail-small.svg" <<'SVG'
<svg xmlns="http://www.w3.org/2000/svg" version="1.2" baseProfile="tiny-ps" width="64" height="64" viewBox="0 0 64 64">
  <title>Example</title><desc>Example</desc>
  <rect width="64" height="64" fill="#000000"/><circle cx="32" cy="32" r="20" fill="#ffffff"/>
</svg>
SVG
assert_status 0 'generic small SVG' "$PYTHON" "$VALIDATOR" "$tmp/gmail-small.svg"
"$PYTHON" "$VALIDATOR" --profile gmail "$tmp/gmail-small.svg" > "$tmp/gmail-small.out" 2>&1 && fail "Gmail small dimensions accepted"
assert_text 'E060' "$tmp/gmail-small.out"
pass "Gmail dimensions"

"$PYTHON" - "$tmp/oversized.svg" <<'PY'
import sys
payload = "x" * 40000
with open(sys.argv[1], "w", encoding="utf-8") as handle:
    handle.write('<svg xmlns="http://www.w3.org/2000/svg" version="1.2" baseProfile="tiny-ps" width="512" height="512" viewBox="0 0 512 512"><title>Example</title><desc>' + payload + '</desc><rect width="512" height="512" fill="#000"/><circle cx="256" cy="256" r="100" fill="#fff"/></svg>')
PY
"$PYTHON" "$VALIDATOR" "$tmp/oversized.svg" > "$tmp/oversized.out" 2>&1 && fail "oversized SVG accepted"
assert_text 'E050' "$tmp/oversized.out"
pass "size limit"

cat > "$tmp/no-desc.svg" <<'SVG'
<svg xmlns="http://www.w3.org/2000/svg" version="1.2" baseProfile="tiny-ps" width="512" height="512" viewBox="0 0 512 512">
  <title>Example</title>
  <rect width="512" height="512" fill="#000000"/><circle cx="256" cy="256" r="100" fill="#ffffff"/>
</svg>
SVG
assert_status 0 'warning-only SVG' "$PYTHON" "$VALIDATOR" "$tmp/no-desc.svg"
assert_status 1 'warnings as errors' "$PYTHON" "$VALIDATOR" --warnings-as-errors "$tmp/no-desc.svg"
pass "warnings-as-errors"

"$PYTHON" - "$tmp/deep.svg" <<'PY'
import sys
groups = "<g>" * 300 + "<rect width='10' height='10' fill='#000'/>" + "</g>" * 300
with open(sys.argv[1], "w", encoding="utf-8") as handle:
    handle.write('<svg xmlns="http://www.w3.org/2000/svg" version="1.2" baseProfile="tiny-ps" width="512" height="512" viewBox="0 0 512 512"><title>Deep</title><desc>Deep</desc>' + groups + '</svg>')
PY
"$PYTHON" "$VALIDATOR" "$tmp/deep.svg" > "$tmp/deep.out" 2>&1 && fail "deep nesting accepted"
assert_text 'E033' "$tmp/deep.out"
pass "nesting limit"

cat > "$tmp/common.svg" <<'SVG'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE svg PUBLIC "-//W3C//DTD SVG 1.1//EN" "http://www.w3.org/Graphics/SVG/1.1/DTD/svg11.dtd">
<svg xmlns="http://www.w3.org/2000/svg" xmlns:inkscape="http://www.inkscape.org/namespaces/inkscape" xmlns:sodipodi="http://sodipodi.sourceforge.net/DTD/sodipodi-0.dtd" version="1.1" width="100%" height="100%" viewBox="0 0 200 100" x="0" y="0">
  <sodipodi:namedview id="namedview1"/>
  <metadata><rdf:RDF xmlns:rdf="http://www.w3.org/1999/02/22-rdf-syntax-ns#"><rdf:Description/></rdf:RDF></metadata>
  <g inkscape:label="Layer 1" data-name="logo">
    <rect x="0" y="0" width="200" height="100" style="fill:#123456"/>
    <circle cx="100" cy="50" r="40" fill="#ffffff"/>
  </g>
</svg>
SVG
assert_status 0 'convert common SVG' "$PYTHON" "$CONVERTER" --title 'Example Inc.' --description 'Example mark' --square --size 512 --background '#000000' "$tmp/common.svg"
assert_file "$tmp/common.tiny-ps.svg"
assert_text 'baseProfile="tiny-ps"' "$tmp/common.tiny-ps.svg"
assert_text 'version="1.2"' "$tmp/common.tiny-ps.svg"
assert_text '<title>Example Inc.</title>' "$tmp/common.tiny-ps.svg"
assert_no_text '<!DOCTYPE' "$tmp/common.tiny-ps.svg"
assert_no_text 'sodipodi' "$tmp/common.tiny-ps.svg"
assert_no_text 'inkscape' "$tmp/common.tiny-ps.svg"
assert_no_text 'data-name' "$tmp/common.tiny-ps.svg"
assert_no_text '<metadata' "$tmp/common.tiny-ps.svg"
assert_no_text 'style=' "$tmp/common.tiny-ps.svg"
assert_text 'fill="#123456"' "$tmp/common.tiny-ps.svg"
"$PYTHON" - "$tmp/common.tiny-ps.svg" <<'PY' || fail "root x/y were not removed"
import sys
from xml.etree import ElementTree
root = ElementTree.parse(sys.argv[1]).getroot()
assert root.get("x") is None
assert root.get("y") is None
PY
assert_status 0 'converted output validates' "$PYTHON" "$VALIDATOR" --profile gmail "$tmp/common.tiny-ps.svg"
"$PYTHON" - "$tmp/common.tiny-ps.svg" <<'PY' || fail "square padding or background is wrong"
import sys
from xml.etree import ElementTree
root = ElementTree.parse(sys.argv[1]).getroot()
assert root.get("width") == "512"
assert root.get("height") == "512"
assert root.get("viewBox") == "0 -50 200 200"
rects = [element for element in root.iter() if element.tag.endswith("rect")]
assert any(rect.get("fill") == "#000000" and rect.get("width") == "200" and rect.get("height") == "200" for rect in rects)
PY
pass "common SVG conversion"

cat > "$tmp/no-title.svg" <<'SVG'
<svg xmlns="http://www.w3.org/2000/svg" version="1.1" width="200" height="200" viewBox="0 0 200 200">
  <rect width="200" height="200" fill="#000000"/><circle cx="100" cy="100" r="50" fill="#ffffff"/>
</svg>
SVG
assert_status 1 'converter requires a title' "$PYTHON" "$CONVERTER" "$tmp/no-title.svg"
assert_no_file "$tmp/no-title.tiny-ps.svg"
pass "converter title requirement"

cat > "$tmp/small.svg" <<'SVG'
<svg xmlns="http://www.w3.org/2000/svg" version="1.1" width="64" height="64" viewBox="0 0 64 64">
  <title>Example</title><desc>Example</desc>
  <rect width="64" height="64" fill="#000000"/><circle cx="32" cy="32" r="20" fill="#ffffff"/>
</svg>
SVG
assert_status 0 'converter raises small dimensions' "$PYTHON" "$CONVERTER" --output "$tmp/small-out.svg" "$tmp/small.svg"
"$PYTHON" - "$tmp/small-out.svg" <<'PY' || fail "small dimensions were not raised"
import sys
from xml.etree import ElementTree
root = ElementTree.parse(sys.argv[1]).getroot()
assert root.get("width") == "96"
assert root.get("height") == "96"
PY
assert_status 0 'raised dimensions validate for Gmail' "$PYTHON" "$VALIDATOR" --profile gmail "$tmp/small-out.svg"
pass "minimum dimensions"

assert_status 1 'converter refuses overwrite' "$PYTHON" "$CONVERTER" --title 'Example Inc.' --description 'Example mark' "$tmp/common.svg"
assert_status 0 'converter force overwrite' "$PYTHON" "$CONVERTER" --title 'Example Inc.' --description 'Example mark' --force "$tmp/common.svg"
pass "converter overwrite policy"

dry_output="$tmp/dry-run.svg"
assert_status 0 'converter dry run' "$PYTHON" "$CONVERTER" --title 'Example Inc.' --description 'Example mark' --dry-run --output "$dry_output" "$tmp/common.svg"
assert_no_file "$dry_output"
pass "converter dry run"

cat > "$tmp/refuse-image.svg" <<'SVG'
<svg xmlns="http://www.w3.org/2000/svg" version="1.1" width="200" height="200" viewBox="0 0 200 200">
  <title>Example</title>
  <image href="logo.png" width="200" height="200"/>
</svg>
SVG
assert_status 1 'converter refuses raster' "$PYTHON" "$CONVERTER" --title 'Example' "$tmp/refuse-image.svg"
assert_no_file "$tmp/refuse-image.tiny-ps.svg"
pass "converter refusal"

cat > "$tmp/refuse-style.svg" <<'SVG'
<svg xmlns="http://www.w3.org/2000/svg" version="1.1" width="200" height="200" viewBox="0 0 200 200">
  <title>Example</title><desc>Example</desc>
  <rect width="200" height="200" style="filter:url(#f);fill:#000"/>
</svg>
SVG
assert_status 1 'converter refuses unsupported style' "$PYTHON" "$CONVERTER" "$tmp/refuse-style.svg"
assert_no_file "$tmp/refuse-style.tiny-ps.svg"
pass "converter style refusal"

in_place="$tmp/in-place.svg"
cp "$tmp/common.svg" "$in_place"
assert_status 0 'converter in place' "$PYTHON" "$CONVERTER" --in-place --title 'Example Inc.' --description 'Example mark' "$in_place"
assert_status 0 'in-place output validates' "$PYTHON" "$VALIDATOR" "$in_place"
pass "converter in place"

json_status=0
"$PYTHON" "$CONVERTER" --json --title 'Example Inc.' --description 'Example mark' --output "$tmp/json.svg" "$tmp/common.svg" > "$tmp/json.out" 2>&1 || json_status=$?
[ "$json_status" -eq 0 ] || fail "converter JSON output failed"
"$PYTHON" - "$tmp/json.svg" "$tmp/json.out" <<'PY' || fail "converter JSON is not parseable"
import json, sys
from pathlib import Path
assert Path(sys.argv[1]).is_file()
data = json.load(open(sys.argv[2], encoding="utf-8"))
assert data["written"] is True
assert data["bytes"] > 0
PY
pass "converter output file"

printf '\nAll BIMI script tests passed.\n'
