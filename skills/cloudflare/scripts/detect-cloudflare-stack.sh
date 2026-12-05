#!/bin/sh
# Detect Cloudflare stack signals. Read-only; no network; no installs.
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
for f in wrangler.toml wrangler.json wrangler.jsonc package.json terraform.tf main.tf _routes.json _headers _redirects; do
  [ -f "$f" ] && echo "config: $f"
done
[ -d functions ] && echo "dir: functions"
[ -d .github/workflows ] && echo "dir: .github/workflows"

find . -maxdepth 4 \( -name 'wrangler.toml' -o -name 'wrangler.json' -o -name 'wrangler.jsonc' -o -name '_routes.json' -o -name '_headers' -o -name '_redirects' -o -name '*.tf' \) 2>/dev/null | head -n 60 | sed 's#^\./##' | while IFS= read -r f; do echo "found: $f"; done

echo "== deps/signals =="
if [ -f package.json ]; then
  node -e "const fs=require('fs');const p=JSON.parse(fs.readFileSync('package.json','utf8'));const d={...p.dependencies,...p.devDependencies};const pick=['wrangler','@cloudflare/workers-types','@cloudflare/vitest-pool-workers','miniflare','hono','itty-router','@cloudflare/next-on-pages','@sveltejs/adapter-cloudflare'];for(const k of Object.keys(d||{})){if(pick.includes(k)||k.startsWith('@cloudflare/')) console.log('dep: '+k+'@'+d[k]);}" 2>/dev/null | head -n 60 || true
fi

echo "== binding/product signals =="
for pat in 'kv_namespaces' 'd1_databases' 'r2_buckets' 'durable_objects' 'queues' 'hyperdrive' 'services' 'ai' 'vectorize' 'pages_build_output_dir' 'compatibility_date' 'cloudflare_workers' 'cloudflare_pages' 'cloudflare_record' 'cloudflare_ruleset' 'cloudflare_access' 'cloudflare_tunnel' 'cloudflare_turnstile' 'cloudflare_logpush' 'cloudflare_zone' 'cloudflare_load_balancer' 'Turnstile' 'Cache Reserve' 'Tiered Cache'; do
  count=$(grep -RIn --exclude-dir=node_modules --exclude-dir=.git --exclude-dir=dist --exclude-dir=build --exclude-dir=vendor --exclude-dir=.venv -- "$pat" . 2>/dev/null | wc -l | tr -d '[:space:]')
  [ "$count" != "0" ] && echo "signal: $pat=$count"
done

echo "== risk signals (review manually) =="
for pat in 'CLOUDFLARE_API_TOKEN' 'CF_API_KEY' 'Authorization: Bearer' 'BEGIN PRIVATE KEY' 'workers_dev *= *true' 'ssl *= *"flexible"' 'min_tls_version *= *"1\.0"' 'min_tls_version *= *"1\.1"' 'security_level *= *"essentially_off"' 'cache_everything' 'Access-Control-Allow-Origin: \*' 'everyone *= *true' 'bypass' 'TODO' 'FIXME'; do
  count=$(grep -RInE --exclude-dir=node_modules --exclude-dir=.git --exclude-dir=dist --exclude-dir=build --exclude-dir=vendor --exclude-dir=.venv -- "$pat" . 2>/dev/null | wc -l | tr -d '[:space:]')
  [ "$count" != "0" ] && echo "signal: $pat=$count"
done

echo "== tests/docs =="
grep -RIl --exclude-dir=node_modules --exclude-dir=.git --exclude-dir=dist --exclude-dir=build --exclude-dir=vendor --exclude-dir=.venv -E 'cloudflare|wrangler|workers|pages|d1|r2|kv|durable object|queues|zero trust' test tests spec e2e docs README.md 2>/dev/null | head -n 40 || echo "no cloudflare test/doc files found"

echo "== done =="
