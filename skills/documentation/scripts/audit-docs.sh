#!/bin/sh
# Audit documentation artifacts and tooling. Read-only; no network; no installs.
set -eu

root="${1:-.}"
cd "$root"

echo "== documentation artifacts =="

# Common docs
for f in README.md README.md.en CHANGELOG.md CONTRIBUTING.md CODE_OF_CONDUCT.md SECURITY.md SUPPORT.md; do
  [ -f "$f" ] && echo "doc: $f"
done

# Directories/patterns
[ -d docs ] && echo "dir: docs/"
[ -d doc ] && echo "dir: doc/"
[ -d adr ] || [ -d docs/adr ] || [ -d docs/adrs ] && echo "pattern: adr"
[ -d runbooks ] || [ -d docs/runbooks ] && echo "pattern: runbooks"
[ -d specs ] || [ -d docs/specs ] && echo "pattern: specs"

# Find common artifact files (limited depth, avoid huge trees)
find . \
  -path './.git' -prune -o \
  -path './node_modules' -prune -o \
  -path './vendor' -prune -o \
  -path './.opencode' -prune -o \
  -type f \( \
    -name 'CHANGELOG*' -o \
    -name '*postmortem*' -o \
    -name '*runbook*' -o \
    -name '*adr*' -o \
    -name 'openapi*.y*ml' -o -name 'openapi*.json' -o \
    -name 'swagger*.y*ml' -o -name 'swagger*.json' -o \
    -name '*.d2' -o -name '*.mmd' -o -name '*.mermaid' -o \
    -name 'mkdocs.y*ml' -o -name 'docusaurus.config.*' -o \
  \) -print 2>/dev/null | sort | head -200 | sed 's#^\./##' | while IFS= read -r f; do
  echo "found: $f"
done

echo "== diagrams =="
find . -path './.git' -prune -o -path './node_modules' -prune -o -type f \( -name '*.d2' -o -name '*.mmd' -o -name '*.mermaid' \) -print 2>/dev/null | wc -l | awk '{print "count: "$1}'

echo "== tooling =="
for cmd in markdownlint markdownlint-cli2 vale lychee markdown-link-check spectral redocly swagger-cli d2 mmdc terraform-docs git-cliff release-please changesets mkdocs; do
  if command -v "$cmd" >/dev/null 2>&1; then
    echo "tool: $cmd=present"
  else
    echo "tool: $cmd=missing"
  fi
done

echo "== config =="
for f in .markdownlint* .vale* .spectral* redocly.yaml redocly.yml .lychee* mkdocs.yml mkdocs.yaml docusaurus.config.js docusaurus.config.ts; do
  [ -f "$f" ] && echo "config: $f"
done

echo "== suggestions (not executed) =="
echo "suggest: markdownlint '**/*.md' (if configured)"
echo "suggest: vale docs/ README.md (if configured)"
echo "suggest: spectral lint openapi.yaml (if spec exists)"
echo "suggest: d2 <file>.d2 <file>.svg (if diagram exists)"
echo "suggest: mmdc -i <file>.mmd -o <file>.svg (if diagram exists)"

echo "== end =="
