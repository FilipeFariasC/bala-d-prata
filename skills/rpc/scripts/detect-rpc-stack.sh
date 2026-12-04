#!/bin/sh
# Detect RPC/gRPC/protobuf stack signals. Read-only; no network; no installs.
# Usage: detect-rpc-stack.sh [directory]

set -eu

usage() {
  echo "Usage: $0 [directory]" >&2
  exit 2
}

[ $# -le 1 ] || usage
root=${1:-.}
[ -d "$root" ] || { echo "Error: not a directory: $root" >&2; exit 2; }
cd "$root"

echo "== rpc stack =="

# Ecosystems
[ -f package.json ] && echo "ecosystem: node"
[ -f pom.xml ] && echo "ecosystem: maven"
[ -f build.gradle ] || [ -f build.gradle.kts ] && echo "ecosystem: gradle"
[ -f go.mod ] && echo "ecosystem: go"
[ -f pyproject.toml ] || [ -f requirements.txt ] && echo "ecosystem: python"
[ -f Cargo.toml ] && echo "ecosystem: rust"
find . -maxdepth 2 \( -name '*.csproj' -o -name '*.sln' \) 2>/dev/null | head -n 1 | grep -q . && echo "ecosystem: dotnet" || true

# Proto / buf
proto_count=$(find . -type f -name '*.proto' -not -path '*/node_modules/*' -not -path '*/.git/*' -not -path '*/vendor/*' 2>/dev/null | wc -l | tr -d '[:space:]')
echo "proto_files: $proto_count"
[ -f buf.yaml ] && echo "config: buf.yaml"
[ -f buf.gen.yaml ] && echo "config: buf.gen.yaml"
[ -f buf.work.yaml ] && echo "config: buf.work.yaml"

if [ -f package.json ]; then
  node -e "const fs=require('fs');const p=JSON.parse(fs.readFileSync('package.json','utf8'));const d={...p.dependencies,...p.devDependencies};const pick=['@grpc/grpc-js','@grpc/proto-loader','@bufbuild/protobuf','@connectrpc/connect','@connectrpc/connect-node','grpc','nice-grpc','protobufjs','ts-proto'];for(const k of pick){if(d[k]) console.log('dep: '+k+'@'+d[k]);}" 2>/dev/null || true
fi

if [ -f go.mod ]; then
  grep -E "google.golang.org/grpc|google.golang.org/protobuf|connectrpc.com/connect|github.com/bufbuild" go.mod 2>/dev/null | sed 's/^/go: /' | head -n 40 || true
fi

if [ -f pom.xml ]; then
  grep -E "grpc-|protobuf|spring-grpc|io.grpc|com.google.protobuf" pom.xml 2>/dev/null | sed 's/^[[:space:]]*/maven: /' | head -n 60 || true
fi

if [ -f build.gradle ] || [ -f build.gradle.kts ]; then
  grep -E "grpc|protobuf|spring-grpc|io.grpc|com.google.protobuf" build.gradle build.gradle.kts 2>/dev/null | sed 's/^[[:space:]]*/gradle: /' | head -n 60 || true
fi

if [ -f requirements.txt ] || [ -f pyproject.toml ]; then
  grep -Ehi "grpcio|protobuf|connectrpc|grpclib" requirements.txt pyproject.toml 2>/dev/null | sed 's/^/python: /' | head -n 40 || true
fi

echo "== proto summary =="
if [ "$proto_count" != "0" ]; then
  services=$(grep -RIn --include='*.proto' --exclude-dir=node_modules --exclude-dir=.git --exclude-dir=vendor '^[[:space:]]*service ' . 2>/dev/null | wc -l | tr -d '[:space:]')
  rpcs=$(grep -RIn --include='*.proto' --exclude-dir=node_modules --exclude-dir=.git --exclude-dir=vendor '^[[:space:]]*rpc ' . 2>/dev/null | wc -l | tr -d '[:space:]')
  messages=$(grep -RIn --include='*.proto' --exclude-dir=node_modules --exclude-dir=.git --exclude-dir=vendor '^[[:space:]]*message ' . 2>/dev/null | wc -l | tr -d '[:space:]')
  enums=$(grep -RIn --include='*.proto' --exclude-dir=node_modules --exclude-dir=.git --exclude-dir=vendor '^[[:space:]]*enum ' . 2>/dev/null | wc -l | tr -d '[:space:]')
  streams=$(grep -RIn --include='*.proto' --exclude-dir=node_modules --exclude-dir=.git --exclude-dir=vendor 'stream ' . 2>/dev/null | wc -l | tr -d '[:space:]')
  echo "services: $services"
  echo "rpcs: $rpcs"
  echo "messages: $messages"
  echo "enums: $enums"
  echo "stream_keywords: $streams"
fi

echo "== rpc signals =="
for pat in 'WithTimeout' 'deadline' 'context.WithTimeout' 'setDeadline' 'DEADLINE_EXCEEDED' 'retryPolicy' 'maxAttempts' 'backoff' 'reflection' 'enableReflection' 'grpc_health' 'HealthGrpc' 'Metadata' 'bearer' 'mTLS' 'keepalive' 'maxInboundMessageSize'; do
  count=$(grep -RInE --exclude-dir=node_modules --exclude-dir=.git --exclude-dir=dist --exclude-dir=build --exclude-dir=target --exclude-dir=vendor --exclude-dir=.venv "$pat" . 2>/dev/null | wc -l | tr -d '[:space:]')
  if [ "$count" != "0" ]; then
    echo "signal: $pat=$count"
  fi
done

echo "== files =="
grep -RIl --exclude-dir=node_modules --exclude-dir=.git --exclude-dir=dist --exclude-dir=build --exclude-dir=target --exclude-dir=vendor --exclude-dir=.venv -E "grpc|protobuf|proto3|rpc " . 2>/dev/null | head -n 60 || echo "no obvious rpc files found"

echo "== done =="
