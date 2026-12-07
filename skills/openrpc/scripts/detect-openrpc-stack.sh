#!/bin/sh
# Read-only RPC/OpenRPC stack inventory. No network, installs, or generators.
# Usage: detect-openrpc-stack.sh [directory]

set -eu

usage() {
  echo "Usage: $0 [directory]" >&2
  exit 2
}

[ $# -le 1 ] || usage
root=${1:-.}
[ -d "$root" ] || { echo "Error: not a directory: $root" >&2; exit 2; }
cd "$root"

echo "== rpc contracts =="
openrpc_count=0
for f in openrpc.json openrpc.*.json openrpc.jsonc docs/openrpc.json; do
  [ -f "$f" ] || continue
  openrpc_count=$((openrpc_count + 1))
  echo "openrpc: $f"
done
if [ "$openrpc_count" -eq 0 ]; then
  find . -type f \( -name '*.openrpc.json' -o -name 'openrpc.json' \) \
    -not -path './node_modules/*' -not -path './.git/*' -not -path './dist/*' \
    -not -path './build/*' -not -path './target/*' -not -path './.venv/*' 2>/dev/null | \
    while IFS= read -r file; do
      echo "openrpc: ${file#./}"
    done
fi

echo "== protocol files =="
proto_count=$(find . -type f -name '*.proto' \
  -not -path './node_modules/*' -not -path './.git/*' -not -path './vendor/*' \
  -not -path './dist/*' -not -path './build/*' -not -path './target/*' \
  -not -path './.venv/*' 2>/dev/null | wc -l | tr -d '[:space:]')
capnp_count=$(find . -type f -name '*.capnp' \
  -not -path './node_modules/*' -not -path './.git/*' -not -path './vendor/*' \
  -not -path './dist/*' -not -path './build/*' -not -path './target/*' \
  -not -path './.venv/*' 2>/dev/null | wc -l | tr -d '[:space:]')
echo "proto_files: $proto_count"
echo "capnp_files: $capnp_count"
for f in buf.yaml buf.gen.yaml buf.work.yaml; do
  [ -f "$f" ] && echo "buf: $f"
done

echo "== package and platform signals =="
if [ -f package.json ]; then
  for signal in '@grpc/grpc-js' '@bufbuild/protobuf' '@connectrpc/connect' '@trpc/server' '@trpc/client' '@trpc/react-query' 'protobufjs'; do
    if grep -q "$signal" package.json 2>/dev/null; then
      echo "npm: $signal"
    fi
  done
fi
for f in go.mod go.sum; do
  [ -f "$f" ] || continue
  grep -E 'google.golang.org/grpc|google.golang.org/protobuf|connectrpc.com/connect|github.com/bufbuild' "$f" 2>/dev/null | \
    sed 's/^/go: /' | head -n 40 || true
done
for f in pom.xml build.gradle build.gradle.kts; do
  [ -f "$f" ] || continue
  grep -E 'grpc-|protobuf|io.grpc|com.google.protobuf|connectrpc' "$f" 2>/dev/null | \
    sed 's/^[[:space:]]*/jvm: /' | head -n 60 || true
done
for f in pyproject.toml requirements.txt requirements-dev.txt; do
  [ -f "$f" ] || continue
  grep -Ehi 'grpcio|protobuf|connectrpc|grpclib' "$f" 2>/dev/null | \
    sed 's/^/python: /' | head -n 40 || true
done
for f in wrangler.json wrangler.jsonc wrangler.toml; do
  [ -f "$f" ] || continue
  echo "cloudflare: $f"
done

echo "== source signals =="
for signal in 'WorkerEntrypoint' 'RpcTarget' 'services.*binding' 'router\s*=\s*router' '@trpc' 'rpc.discover' 'JSON-RPC'; do
  count=$(find . -type f \
    \( -name '*.ts' -o -name '*.tsx' -o -name '*.js' -o -name '*.mjs' -o -name '*.py' -o -name '*.go' -o -name '*.java' -o -name '*.kt' -o -name '*.rs' -o -name '*.rb' \) \
    -not -path './node_modules/*' -not -path './.git/*' -not -path './dist/*' \
    -not -path './build/*' -not -path './target/*' -not -path './.venv/*' \
    -exec grep -Iq -- "$signal" {} + 2>/dev/null; echo $?)
  if [ "$signal" = 'services.*binding' ]; then
    # Wrangler configs are JSON/TOML and are not covered by source-language find.
    found=0
    for f in wrangler.json wrangler.jsonc wrangler.toml; do
      if [ -f "$f" ] && grep -Eq 'services.*binding|"services"|services =' "$f" 2>/dev/null; then
        found=1
      fi
    done
    if [ "$found" -eq 1 ]; then
      echo "signal: cloudflare-service-binding=1"
    fi
    continue
  fi
  if [ "$count" = '0' ]; then
    echo "signal: $signal=1"
  fi
done

echo "== generated artifacts =="
for d in generated generated-clients src/generated src/api/generated; do
  [ -d "$d" ] && echo "dir: $d"
done

echo "== done =="
