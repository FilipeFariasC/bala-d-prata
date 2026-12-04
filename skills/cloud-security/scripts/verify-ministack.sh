#!/bin/sh
# Verify hardened MiniStack runtime properties.
# Usage: ./verify-ministack.sh [container-name]
set -eu

CONTAINER_NAME="${1:-${MINISTACK_CONTAINER_NAME:-ministack}}"
PORT="${MINISTACK_PORT:-4566}"
RUNTIME=""

if command -v podman >/dev/null 2>&1; then RUNTIME=podman
elif command -v docker >/dev/null 2>&1; then RUNTIME=docker
else echo "podman or docker required" >&2; exit 1
fi

fail=0
check() {
  desc="$1"; shift
  if "$@"; then echo "OK: $desc"
  else echo "FAIL: $desc" >&2; fail=1
  fi
}

uid="$($RUNTIME inspect --format '{{.Config.User}}' "$CONTAINER_NAME" 2>/dev/null || true)"
[ -n "$uid" ] || uid="$($RUNTIME exec "$CONTAINER_NAME" id -u 2>/dev/null || true)"
check "container configured as non-root" test "$uid" != "0" -a "$uid" != "root" -a -n "$uid"

port_bind="$($RUNTIME inspect --format '{{range $p,$c := .HostConfig.PortBindings}}{{range $c}}{{.HostIp}}{{end}}{{end}}' "$CONTAINER_NAME" 2>/dev/null || true)"
check "port bound to loopback" test "$port_bind" = "127.0.0.1"

priv="$($RUNTIME inspect --format '{{.HostConfig.Privileged}}' "$CONTAINER_NAME" 2>/dev/null || true)"
check "not privileged" test "$priv" = "false"

caps="$($RUNTIME inspect --format '{{.HostConfig.CapDrop}}' "$CONTAINER_NAME" 2>/dev/null || true)"
check "capabilities dropped" echo "$caps" | grep -q "ALL"

ro="$($RUNTIME inspect --format '{{.HostConfig.ReadonlyRootfs}}' "$CONTAINER_NAME" 2>/dev/null || true)"
check "read-only root filesystem" test "$ro" = "true"

sock="$($RUNTIME inspect --format '{{range .Mounts}}{{.Source}} {{end}}' "$CONTAINER_NAME" 2>/dev/null || true)"
if echo "$sock" | grep -q "docker.sock"; then
  echo "WARN: docker socket mounted - ensure this is an explicit, approved exception" >&2
else
  echo "OK: no docker socket mount"
fi

check "health endpoint responds" curl -fsS "http://127.0.0.1:${PORT}/_ministack/health"

echo "Image: $($RUNTIME inspect --format '{{.Config.Image}}' "$CONTAINER_NAME" 2>/dev/null || true)"
echo "Image ID: $($RUNTIME inspect --format '{{.Image}}' "$CONTAINER_NAME" 2>/dev/null || true)"

exit "$fail"
