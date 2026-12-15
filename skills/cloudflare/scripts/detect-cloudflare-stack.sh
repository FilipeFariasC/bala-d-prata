#!/bin/sh
# Detect Cloudflare stack signals and recommend the default CLI.
# Read-only; no network; no installs.
# Usage: detect-cloudflare-stack.sh [directory]

set -eu

usage() {
  echo "Usage: $0 [directory]" >&2
  exit 2
}

[ $# -le 1 ] || usage
root=${1:-.}
[ -d "$root" ] || { echo "Error: not a directory: $root" >&2; exit 2; }
cd "$root"

echo "== cloudflare stack =="
for f in cloudflare.config.ts wrangler.toml wrangler.json wrangler.jsonc package.json terraform.tf main.tf _routes.json _headers _redirects; do
  if [ -f "$f" ]; then
    echo "config: $f"
  fi
done
if [ -d functions ]; then
  echo "dir: functions"
fi
if [ -d .github/workflows ]; then
  echo "dir: .github/workflows"
fi

find . -maxdepth 4 \( -name 'cloudflare.config.ts' -o -name 'wrangler.toml' -o -name 'wrangler.json' -o -name 'wrangler.jsonc' -o -name '_routes.json' -o -name '_headers' -o -name '_redirects' -o -name '*.tf' \) 2>/dev/null | head -n 60 | sed 's#^\./##' | while IFS= read -r f; do echo "found: $f"; done

cf_config=0
wrangler_config=0
if [ -f cloudflare.config.ts ]; then
  cf_config=1
fi
for f in wrangler.toml wrangler.json wrangler.jsonc; do
  if [ -f "$f" ]; then
    wrangler_config=1
  fi
done

cf_dep=0
wrangler_dep=0
if [ -f package.json ]; then
  if grep -Eq '"cf"[[:space:]]*:' package.json; then
    cf_dep=1
  fi
  if grep -Eq '"wrangler"[[:space:]]*:' package.json; then
    wrangler_dep=1
  fi
  if command -v node >/dev/null 2>&1; then
    node -e "const fs=require('fs');const p=JSON.parse(fs.readFileSync('package.json','utf8'));const d={...p.dependencies,...p.devDependencies};const pick=['cf','wrangler','@cloudflare/workers-types','@cloudflare/vitest-pool-workers','miniflare','hono','itty-router','@cloudflare/next-on-pages','@sveltejs/adapter-cloudflare'];for(const k of Object.keys(d||{})){if(pick.includes(k)||k.startsWith('@cloudflare/')) console.log('dep: '+k+'@'+d[k]);}" 2>/dev/null | head -n 60 || true
  fi
fi

echo "== tool summary =="
printf 'cf_config=%s\n' "$cf_config"
printf 'wrangler_config=%s\n' "$wrangler_config"
printf 'cf_dependency=%s\n' "$cf_dep"
printf 'wrangler_dependency=%s\n' "$wrangler_dep"

echo "== recommendation =="
if [ "$cf_config" -eq 1 ] && [ "$wrangler_config" -eq 1 ]; then
  echo "recommendation: manual review (both cf and Wrangler config present)"
elif [ "$wrangler_config" -eq 1 ] && [ "$cf_dep" -eq 1 ]; then
  echo "recommendation: manual review (Wrangler config with cf dependency; confirm migration)"
elif [ "$wrangler_config" -eq 1 ] || [ "$wrangler_dep" -eq 1 ]; then
  echo "recommendation: wrangler for project commands; cf for resources"
elif [ "$cf_config" -eq 1 ] || [ "$cf_dep" -eq 1 ]; then
  echo "recommendation: cf"
else
  echo "recommendation: cf (new project default: cf init)"
fi

echo "== binding/product signals =="
for pat in 'kv_namespaces' 'd1_databases' 'r2_buckets' 'durable_objects' 'queues' 'hyperdrive' 'services' 'ai' 'vectorize' 'pages_build_output_dir' 'compatibility_date' 'cloudflare_workers' 'cloudflare_pages' 'cloudflare_record' 'cloudflare_ruleset' 'cloudflare_access' 'cloudflare_tunnel' 'cloudflare_turnstile' 'cloudflare_logpush' 'cloudflare_zone' 'cloudflare_load_balancer' 'Turnstile' 'Cache Reserve' 'Tiered Cache'; do
  count=$(grep -RIn --exclude-dir=node_modules --exclude-dir=.git --exclude-dir=dist --exclude-dir=build --exclude-dir=vendor --exclude-dir=.venv -- "$pat" . 2>/dev/null | wc -l | tr -d '[:space:]')
  if [ "$count" != "0" ]; then
    echo "signal: $pat=$count"
  fi
done

echo "== risk signals (review manually) =="
for pat in 'CLOUDFLARE_API_TOKEN' 'CF_API_KEY' 'Authorization: Bearer' 'BEGIN PRIVATE KEY' 'workers_dev *= *true' 'ssl *= *"flexible"' 'min_tls_version *= *"1\.0"' 'min_tls_version *= *"1\.1"' 'security_level *= *"essentially_off"' 'cache_everything' 'Access-Control-Allow-Origin: \*' 'everyone *= *true' 'bypass' 'TODO' 'FIXME'; do
  count=$(grep -RInE --exclude-dir=node_modules --exclude-dir=.git --exclude-dir=dist --exclude-dir=build --exclude-dir=vendor --exclude-dir=.venv -- "$pat" . 2>/dev/null | wc -l | tr -d '[:space:]')
  if [ "$count" != "0" ]; then
    echo "signal: $pat=$count"
  fi
done

echo "== tests/docs =="
grep -RIl --exclude-dir=node_modules --exclude-dir=.git --exclude-dir=dist --exclude-dir=build --exclude-dir=vendor --exclude-dir=.venv -E 'cloudflare|cf init|cf dev|wrangler|workers|pages|d1|r2|kv|durable object|queues|zero trust' test tests spec e2e docs README.md 2>/dev/null | head -n 40 || echo "no cloudflare test/doc files found"

echo "== done =="
