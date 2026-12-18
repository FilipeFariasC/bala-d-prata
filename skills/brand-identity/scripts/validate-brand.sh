#!/bin/sh
# Offline validation for a brand specification package.
set -eu

usage() {
  echo "Usage: $0 [brand-dir] [--require-approved]" >&2
  exit 2
}

BRAND_DIR='brand'
REQUIRE=0
while [ $# -gt 0 ]; do
  case "$1" in
    --require-approved)
      REQUIRE=1
      shift
      ;;
    -h|--help)
      usage
      ;;
    -*)
      echo "Unknown argument: $1" >&2
      usage
      ;;
    *)
      if [ "$BRAND_DIR" != 'brand' ]; then
        echo "Unexpected argument: $1" >&2
        usage
      fi
      BRAND_DIR=$1
      shift
      ;;
  esac
done

[ -d "$BRAND_DIR" ] || { echo "Error: brand directory not found: $BRAND_DIR" >&2; exit 1; }
command -v python3 >/dev/null 2>&1 || { echo "Error: python3 is required for validation" >&2; exit 1; }

python3 - "$BRAND_DIR" "$REQUIRE" <<'PY'
import hashlib
import json
import os
import re
import sys

root = sys.argv[1]
require_approved = sys.argv[2] == "1"
errors = []
notes = []

required_files = [
    "README.md", "AGENTS.md", "manifest.json",
    "style-tiles/README.md", "style-tiles/index.json",
    "style-tiles/evaluation-matrix.json", "style-tiles/decision-record.md",
    "style-tiles/assets/README.md",
    "style-tiles/tiles/01-clarity-first.md",
    "style-tiles/tiles/02-editorial-warmth.md",
    "style-tiles/tiles/03-technical-precision.md",
    "design/visual-intent.md", "design/dos-and-donts.md",
    "identity/brand.json", "identity/organization.json", "identity/schema-org.jsonld",
    "tokens/primitives.json", "tokens/typography.json", "tokens/themes.json",
    "semantics/roles.json", "semantics/states.json", "semantics/components.json",
    "assets/manifest.json", "assets/logos/README.md", "assets/icons/README.md",
    "assets/social/README.md", "assets/favicons/README.md", "assets/fonts/README.md",
    "voice-and-tone/voice.md", "voice-and-tone/tone-matrix.md",
    "voice-and-tone/terminology.md", "voice-and-tone/microcopy.md",
    "examples/index.json", "examples/components/button.md",
    "examples/pages/landing-page.md", "examples/emails/welcome.md",
    "examples/social/open-graph.md",
    "seo/README.md", "seo/metadata-template.json", "seo/examples.json",
    "schemas/manifest.schema.json", "schemas/identity.schema.json",
    "schemas/tokens.schema.json", "schemas/semantics.schema.json",
    "schemas/assets.schema.json", "schemas/seo.schema.json",
    "schemas/examples.schema.json", "schemas/style-tiles.schema.json",
]

for rel in required_files:
    if not os.path.isfile(os.path.join(root, rel)):
        errors.append(f"missing required file: {rel}")

json_data = {}
for dirpath, dirnames, filenames in os.walk(root):
    dirnames[:] = [d for d in dirnames if d not in {".git", "node_modules"}]
    for name in filenames:
        if not name.endswith(".json") and not name.endswith(".jsonld"):
            continue
        path = os.path.join(dirpath, name)
        rel = os.path.relpath(path, root)
        try:
            with open(path, "r", encoding="utf-8") as handle:
                json_data[rel] = json.load(handle)
        except (OSError, json.JSONDecodeError) as exc:
            errors.append(f"invalid JSON in {rel}: {exc}")

statuses = {"provisional", "approved", "deprecated"}
for rel, data in json_data.items():
    if rel.startswith("schemas/"):
        continue
    if "status" in data and data["status"] not in statuses:
        errors.append(f"invalid status in {rel}: {data['status']}")
    if rel not in {"identity/schema-org.jsonld"} and "schemaVersion" not in data:
        errors.append(f"missing schemaVersion in {rel}")

manifest = json_data.get("manifest.json", {})
for topic, paths in manifest.get("topics", {}).items():
    if not isinstance(paths, list):
        errors.append(f"manifest topic is not a list: {topic}")
        continue
    for rel in paths:
        if not os.path.isfile(os.path.join(root, rel)):
            errors.append(f"manifest topic references missing file: {rel}")

for item in manifest.get("sourceOfTruth", []):
    rel = item.get("path", "")
    if rel and not os.path.isfile(os.path.join(root, rel)):
        errors.append(f"source of truth references missing file: {rel}")

for item in manifest.get("generated", []):
    rel = item.get("path", "")
    if rel and not os.path.isfile(os.path.join(root, rel)):
        errors.append(f"generated file is missing: {rel}")
    for source in item.get("source", []):
        if not os.path.isfile(os.path.join(root, source)):
            errors.append(f"generated source is missing: {source}")

schema_org = json_data.get("identity/schema-org.jsonld", {})
if schema_org and not schema_org.get("generated"):
    errors.append("identity/schema-org.jsonld must be marked generated")


def flatten_tokens(node, prefix=""):
    found = {}
    if isinstance(node, dict):
        if "$value" in node:
            found[prefix] = node["$value"]
            return found
        for key, value in node.items():
            if key.startswith("$"):
                continue
            child = prefix + "." + key if prefix else key
            found.update(flatten_tokens(value, child))
    return found


def aliases(node):
    found = []
    if isinstance(node, dict):
        for key, value in node.items():
            if key == "$value" and isinstance(value, str):
                match = re.fullmatch(r"\{([^}]+)\}", value)
                if match:
                    found.append(match.group(1))
            else:
                found.extend(aliases(value))
    elif isinstance(node, list):
        for value in node:
            found.extend(aliases(value))
    return found


primitive_tokens = {}
for rel in ("tokens/primitives.json", "tokens/typography.json"):
    primitive_tokens.update(flatten_tokens(json_data.get(rel, {})))

semantic_tokens = flatten_tokens(json_data.get("semantics/roles.json", {}))
allowed_tokens = set(primitive_tokens) | set(semantic_tokens)

for rel in ("semantics/roles.json", "semantics/components.json", "tokens/themes.json"):
    for alias in aliases(json_data.get(rel, {})):
        if alias not in allowed_tokens:
            errors.append(f"unresolved token alias in {rel}: {alias}")

asset_manifest = json_data.get("assets/manifest.json", {})
asset_paths = set()
for asset in asset_manifest.get("assets", []):
    rel = asset.get("path", "")
    if not rel:
        errors.append("asset manifest entry has no path")
        continue
    asset_paths.add(rel)
    if not os.path.isfile(os.path.join(root, rel)):
        errors.append(f"asset file is missing: {rel}")
    dark = asset.get("darkVariant", "")
    if dark and not os.path.isfile(os.path.join(root, dark)):
        errors.append(f"dark asset variant is missing: {dark}")
    checksum = asset.get("checksum", "")
    if require_approved and (not checksum or "<" in checksum):
        errors.append(f"approved asset needs a real checksum: {rel}")
    elif checksum and "<" not in checksum and os.path.isfile(os.path.join(root, rel)):
        with open(os.path.join(root, rel), "rb") as handle:
            actual = hashlib.sha256(handle.read()).hexdigest()
        if actual != checksum.lower():
            errors.append(f"checksum mismatch: {rel}")

index = json_data.get("examples/index.json", {})
for example in index.get("examples", []):
    rel = example.get("path", "")
    if rel and not os.path.isfile(os.path.join(root, rel)):
        errors.append(f"example file is missing: {rel}")
    for asset in example.get("assets", []):
        if asset not in asset_paths:
            errors.append(f"example references unknown asset: {asset}")
        elif not os.path.isfile(os.path.join(root, asset)):
            errors.append(f"example asset file is missing: {asset}")
    for token in example.get("tokens", []):
        if token not in allowed_tokens:
            errors.append(f"example references unknown token: {token}")
    for voice_ref in example.get("voice", []):
        voice_path = os.path.join(root, "voice-and-tone", voice_ref)
        if not os.path.isfile(voice_path):
            errors.append(f"example voice reference is missing: {voice_ref}")

style_index = json_data.get("style-tiles/index.json", {})
if style_index.get("stage") not in {"exploration", "decided"}:
    errors.append("style-tiles/index.json has invalid stage")

tile_ids = set()
for tile in style_index.get("tiles", []):
    tile_id = tile.get("id", "")
    if not tile_id:
        errors.append("style tile has no id")
        continue
    if tile_id in tile_ids:
        errors.append(f"duplicate style tile id: {tile_id}")
    tile_ids.add(tile_id)

    rel = tile.get("path", "")
    if not rel or not os.path.isfile(os.path.join(root, rel)):
        errors.append(f"style tile file is missing: {rel or tile_id}")
    hypothesis = str(tile.get("hypothesis", "")).strip()
    if len(hypothesis) < 10:
        errors.append(f"style tile hypothesis is too short: {tile_id}")
    if tile.get("reviewOutcome") not in {"pending", "selected", "rejected", "needs-iteration"}:
        errors.append(f"style tile has invalid reviewOutcome: {tile_id}")
    if not tile.get("requiredReviews"):
        errors.append(f"style tile has no required reviews: {tile_id}")
    for asset in tile.get("assets", []):
        if asset not in asset_paths:
            errors.append(f"style tile references unknown asset: {tile_id}: {asset}")
        elif not os.path.isfile(os.path.join(root, asset)):
            errors.append(f"style tile asset file is missing: {asset}")
    for token in tile.get("tokens", []):
        if token not in allowed_tokens:
            errors.append(f"style tile references unknown token: {tile_id}: {token}")

evaluation_matrix = json_data.get("style-tiles/evaluation-matrix.json", {})
criteria = set(evaluation_matrix.get("criteria", []))
rating_values = set(evaluation_matrix.get("ratings", []))
for evaluation in evaluation_matrix.get("evaluations", []):
    tile_id = evaluation.get("tileId", "")
    if tile_id not in tile_ids:
        errors.append(f"evaluation references unknown tile: {tile_id}")
    for criterion, rating in evaluation.get("ratings", {}).items():
        if criterion not in criteria:
            errors.append(f"evaluation uses unknown criterion: {criterion}")
        if rating not in rating_values:
            errors.append(f"evaluation uses invalid rating: {rating}")

seo_examples = json_data.get("seo/examples.json", {})
for example in seo_examples.get("examples", []):
    for rel in example.get("jsonLd", []):
        if not os.path.isfile(os.path.join(root, rel)):
            errors.append(f"SEO example references missing JSON-LD: {rel}")

placeholder_re = re.compile(r"<[^>\n]+>")
text_ext = {".md", ".json", ".jsonld"}
placeholder_files = []
secret_patterns = [
    re.compile(r"BEGIN (RSA |EC |OPENSSH )?PRIVATE KEY"),
    re.compile(r"AKIA[0-9A-Z]{16}"),
    re.compile(r"ghp_[A-Za-z0-9]{20,}"),
]
for dirpath, dirnames, filenames in os.walk(root):
    dirnames[:] = [d for d in dirnames if d not in {".git", "node_modules"}]
    for name in filenames:
        if os.path.splitext(name)[1] not in text_ext:
            continue
        path = os.path.join(dirpath, name)
        rel = os.path.relpath(path, root)
        if rel.startswith("schemas/"):
            continue
        with open(path, "r", encoding="utf-8", errors="replace") as handle:
            text = handle.read()
        if placeholder_re.search(text):
            placeholder_files.append(rel)
        for pattern in secret_patterns:
            if pattern.search(text):
                errors.append(f"possible secret pattern in {rel}")

if require_approved:
    if manifest.get("status") != "approved":
        errors.append("manifest status must be approved")
    owner = str(manifest.get("owner", ""))
    if not owner or "Unassigned" in owner:
        errors.append("manifest owner must be assigned")
    reviewed = str(manifest.get("lastReviewed", ""))
    if not re.fullmatch(r"\d{4}-\d{2}-\d{2}", reviewed):
        errors.append("manifest lastReviewed must be an ISO date")
    for rel, data in json_data.items():
        if rel.startswith("schemas/") or rel == "identity/schema-org.jsonld":
            continue
        if data.get("status") != "approved":
            errors.append(f"file is not approved: {rel}")
    for asset in asset_manifest.get("assets", []):
        if asset.get("status") != "approved":
            errors.append(f"asset is not approved: {asset.get('id', asset.get('path', 'unknown'))}")
    if style_index.get("stage") != "decided":
        errors.append("approved package requires a decided style-tile stage")
    if evaluation_matrix.get("decision") == "pending":
        errors.append("approved package requires a completed style-tile decision")
    for tile in style_index.get("tiles", []):
        if tile.get("reviewOutcome") == "pending":
            errors.append(f"style tile review is pending: {tile.get('id', 'unknown')}")
    decision_path = os.path.join(root, "style-tiles/decision-record.md")
    if os.path.isfile(decision_path):
        with open(decision_path, "r", encoding="utf-8", errors="replace") as handle:
            decision_text = handle.read()
        for heading in ("## Context", "## Evidence", "## Decision", "## Risks and follow-up"):
            if heading not in decision_text:
                errors.append(f"decision record missing heading: {heading}")
    if placeholder_files:
        errors.append("unresolved placeholders in approved package: " + ", ".join(sorted(placeholder_files)[:5]))
else:
    if placeholder_files:
        notes.append(f"provisional placeholders present in {len(placeholder_files)} file(s)")

if errors:
    print("Brand validation failed:", file=sys.stderr)
    for error in errors:
        print(f"- {error}", file=sys.stderr)
    sys.exit(1)

for note in notes:
    print(f"note: {note}")
print(f"OK: brand specification verified ({len(required_files)} required files)")
PY
