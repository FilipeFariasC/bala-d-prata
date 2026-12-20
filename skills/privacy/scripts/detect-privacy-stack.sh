#!/bin/sh
# Detect privacy-relevant signals. Read-only; no network; no installs.
# Usage: detect-privacy-stack.sh [directory]

set -eu

usage() {
  echo "Usage: $0 [directory]" >&2
  exit 2
}

[ $# -le 1 ] || usage
root=${1:-.}
[ -d "$root" ] || { echo "Error: not a directory: $root" >&2; exit 2; }
cd "$root"

echo "== privacy stack =="

[ -f package.json ] && echo "ecosystem: node"
[ -f pyproject.toml ] || [ -f requirements.txt ] && echo "ecosystem: python"
[ -f pom.xml ] && echo "ecosystem: maven"
[ -f build.gradle ] || [ -f build.gradle.kts ] && echo "ecosystem: gradle"
[ -f go.mod ] && echo "ecosystem: go"
[ -f Gemfile ] && echo "ecosystem: ruby"
find . -maxdepth 2 \( -name '*.csproj' -o -name '*.sln' \) 2>/dev/null | head -n 1 | grep -q . && echo "ecosystem: dotnet" || true

if [ -f package.json ]; then
  node -e "const fs=require('fs');const p=JSON.parse(fs.readFileSync('package.json','utf8'));const d={...p.dependencies,...p.devDependencies};const pick=['cookieconsent','vanilla-cookieconsent','react-cookie-consent','orejime','klaro','@segment/analytics-next','analytics','mixpanel','amplitude-js','@amplitude/analytics-browser','posthog-js','posthog-node','@sentry/browser','@sentry/node','sentry-expo','firebase','@firebase/analytics','fullstory','@fullstory/browser','hotjar','react-ga','react-gtm-module','gtag','react-pixel','facebook-pixel','@tiktok/pixel','openai','@anthropic-ai/sdk','@google/generative-ai','cohere-ai','@mistralai/mistralai','langchain','@langchain/core','llamaindex','@llamaindex/core','@faker-js/faker'];for(const k of pick){if(d[k]) console.log('dep: '+k+'@'+d[k]);}" 2>/dev/null || true
fi

if [ -f requirements.txt ] || [ -f pyproject.toml ]; then
  grep -Ehi 'sentry-sdk|mixpanel|amplitude|posthog|segment|openai|anthropic|google-generativeai|cohere|mistralai|langchain|llama-index|llamaindex|faker|presidio' requirements.txt pyproject.toml 2>/dev/null | sed 's/^/python: /' | head -n 40 || true
fi

if [ -f go.mod ]; then
  grep -E 'getsentry/sentry-go|segmentio/analytics|posthog/posthog|sashabaranov/go-openai|tmc/langchaingo|go-faker/faker' go.mod 2>/dev/null | sed 's/^/go: /' | head -n 40 || true
fi

if [ -f Gemfile ]; then
  grep -E 'sentry|segment|amplitude|faker' Gemfile 2>/dev/null | sed 's/^[[:space:]]*/gem: /' | head -n 40 || true
fi

echo "== consent and lifecycle signals =="
for pat in 'consent' 'cookie_banner' 'opt_in' 'optIn' 'optOut' 'tracking' 'gdpr' 'GDPR' 'lgpd' 'LGPD' 'ccpa' 'CCPA' 'privacy_policy' 'data_subject' 'erasure' 'right_to_be_forgotten' 'retention' 'anonymize' 'anonymise' 'pseudonym' 'tokenization' 'residency' 'data_retention'; do
  count=$(grep -RIn --exclude-dir=node_modules --exclude-dir=.git --exclude-dir=dist --exclude-dir=build --exclude-dir=vendor --exclude-dir=.venv --exclude-dir=coverage --exclude-dir=__pycache__ -- "$pat" . 2>/dev/null | wc -l | tr -d '[:space:]')
  if [ "$count" != "0" ]; then
    echo "signal: $pat=$count"
  fi
done

echo "== AI/LLM provider signals =="
for pat in 'openai' 'anthropic' 'generativelanguage' 'cohere' 'mistral' 'langchain' 'llamaindex' 'embedding' 'zero-retention' 'training' 'vector' 'prompt'; do
  count=$(grep -RIn --exclude-dir=node_modules --exclude-dir=.git --exclude-dir=dist --exclude-dir=build --exclude-dir=vendor --exclude-dir=.venv --exclude-dir=coverage --exclude-dir=__pycache__ -- "$pat" . 2>/dev/null | wc -l | tr -d '[:space:]')
  if [ "$count" != "0" ]; then
    echo "signal: $pat=$count"
  fi
done

echo "== risk signals (review manually) =="
for pat in 'console\.log\(.*body' 'logger\.(info|debug|error)\(.*email' 'print\(.*email' 'localStorage\.setItem\([^)]*(token|email|user)' 'sessionStorage\.setItem' 'INSERT INTO' 'COPY .* FROM'; do
  count=$(grep -RInE --exclude-dir=node_modules --exclude-dir=.git --exclude-dir=dist --exclude-dir=build --exclude-dir=vendor --exclude-dir=.venv --exclude-dir=coverage --exclude-dir=__pycache__ -- "$pat" . 2>/dev/null | wc -l | tr -d '[:space:]')
  if [ "$count" != "0" ]; then
    echo "signal: $pat=$count"
  fi
done

find . -maxdepth 2 -name '.env' -type f 2>/dev/null | head -n 1 | grep -q . && echo "risk: real .env file present" || true
find . -maxdepth 3 \( -name '*.csv' -o -name '*.sql' \) -path '*seed*' 2>/dev/null | head -n 5 | while IFS= read -r f; do echo "risk: seed data file $f"; done || true

echo "== tests/docs =="
grep -RIl --exclude-dir=node_modules --exclude-dir=.git --exclude-dir=dist --exclude-dir=build --exclude-dir=vendor --exclude-dir=.venv --exclude-dir=coverage --exclude-dir=__pycache__ -E 'consent|retention|erasure|privacy|gdpr|lgpd|anonymiz' test tests spec e2e docs 2>/dev/null | head -n 40 || echo "no privacy test/doc files found"

echo "== done =="
