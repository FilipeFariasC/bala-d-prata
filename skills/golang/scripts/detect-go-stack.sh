#!/bin/sh
# Detect Go stack signals. Read-only; no network; no installs.
# Usage: detect-go-stack.sh [directory]

set -eu

usage() {
  echo "Usage: $0 [directory]" >&2
  exit 2
}

[ $# -le 1 ] || usage
root=${1:-.}
[ -d "$root" ] || { echo "Error: not a directory: $root" >&2; exit 2; }
cd "$root"

echo "== go stack =="

if [ -f go.mod ]; then
  echo "module: present"
  grep -E '^go [0-9]+\.[0-9]+' go.mod 2>/dev/null | head -n 1 | sed 's/^/go: /' || true
  grep -E '^toolchain ' go.mod 2>/dev/null | head -n 1 | sed 's/^/go: /' || true
  grep -E '^\s*(github.com|golang.org|google.golang.org|go.uber.org|gopkg.in)/' go.mod 2>/dev/null | sed 's/^[[:space:]]*/dep: /' | head -n 60 || true
else
  echo "module: no go.mod found"
fi

[ -f go.work ] && echo "workspace: go.work"
[ -f go.sum ] && echo "sum: go.sum"
[ -f .golangci.yml ] || [ -f .golangci.yaml ] || [ -f .golangci.toml ] && echo "lint: golangci-lint config"
[ -f Dockerfile ] && echo "infra: Dockerfile"
[ -f Makefile ] && echo "build: Makefile"

echo "== entrypoints =="
find . -type f -name 'main.go' -not -path '*/vendor/*' -not -path '*/.git/*' 2>/dev/null | head -n 40 || true

echo "== go signals =="
for pat in 'context.Context' 'context.WithTimeout' 'errgroup' 'go func' 'sync.Mutex' 'sync.RWMutex' 'http.Server' 'grpc.NewServer' 'cobra.Command' 'flag.NewFlagSet' 'slog.' 'zap.' 'logrus' 'sql.Open' 'pgx' 'gorm' 'testify' 'httptest' 't.Run' 't.Parallel' 'go:generate' 'proto.Unmarshal'; do
  count=$(grep -RIn --exclude-dir=vendor --exclude-dir=.git --exclude-dir=dist --exclude-dir=build -- "$pat" . 2>/dev/null | wc -l | tr -d '[:space:]')
  if [ "$count" != "0" ]; then
    echo "signal: $pat=$count"
  fi
done

echo "== tests =="
test_count=$(find . -type f -name '*_test.go' -not -path '*/vendor/*' -not -path '*/.git/*' 2>/dev/null | wc -l | tr -d '[:space:]')
echo "test_files: $test_count"

echo "== files =="
find . -type f -name '*.go' -not -path '*/vendor/*' -not -path '*/.git/*' 2>/dev/null | head -n 60 || echo "no go files found"

echo "== done =="
