#!/bin/sh
# Run MiniStack with hardened defaults for local/CI use.
# Usage: ./run-ministack.sh [--with-docker-socket /path/to/socket]
set -eu

IMAGE="${MINISTACK_IMAGE:-ministackorg/ministack:1.5.46}"
CONTAINER_NAME="${MINISTACK_CONTAINER_NAME:-ministack}"
PORT="${MINISTACK_PORT:-4566}"
SERVICES="${MINISTACK_SERVICES:-s3,sqs,sns,dynamodb,iam,sts,secretsmanager,ssm,cloudwatch,logs}"
STATE_DIR="${MINISTACK_STATE_DIR:-}"
DOCKER_SOCKET=""
RUNTIME=""

while [ "$#" -gt 0 ]; do
  case "$1" in
    --with-docker-socket)
      DOCKER_SOCKET="${2:-}"
      [ -n "$DOCKER_SOCKET" ] || { echo "missing socket path" >&2; exit 1; }
      shift 2
      ;;
    *) echo "unknown arg: $1" >&2; exit 1 ;;
  esac
done

if command -v podman >/dev/null 2>&1; then RUNTIME=podman
elif command -v docker >/dev/null 2>&1; then RUNTIME=docker
else echo "podman or docker required" >&2; exit 1
fi

if [ -n "$DOCKER_SOCKET" ]; then
  echo "WARNING: Docker socket mount requested ($DOCKER_SOCKET). Socket access is root-equivalent." >&2
  [ -S "$DOCKER_SOCKET" ] || { echo "socket not found: $DOCKER_SOCKET" >&2; exit 1; }
fi

$RUNTIME rm -f "$CONTAINER_NAME" >/dev/null 2>&1 || true

set -- run -d --name "$CONTAINER_NAME" \
  --user "$(id -u):$(id -g)" \
  --read-only \
  --tmpfs /tmp:rw,noexec,nosuid,size=256m \
  --cap-drop ALL \
  --security-opt no-new-privileges:true \
  --pids-limit 256 \
  --memory 512m --cpus 1.0 \
  -p "127.0.0.1:${PORT}:4566" \
  -e BIND_HOST=0.0.0.0 \
  -e MINISTACK_HOST=localhost \
  -e "SERVICES=$SERVICES" \
  -e AUTH=true \
  -e PERSIST_STATE=0 \
  -e S3_PERSIST=0 \
  -e LAMBDA_EXECUTOR=local \
  -e LOG_LEVEL=INFO

if [ -n "$STATE_DIR" ]; then
  mkdir -p "$STATE_DIR"
  chmod 700 "$STATE_DIR"
  set -- "$@" -v "$STATE_DIR:/tmp/ministack-state:rw"
  set -- "$@" -e PERSIST_STATE=1 -e STATE_DIR=/tmp/ministack-state
fi

if [ -n "$DOCKER_SOCKET" ]; then
  set -- "$@" -v "$DOCKER_SOCKET:/var/run/docker.sock"
fi

set -- "$@" "$IMAGE"
$RUNTIME "$@"

echo "Waiting for MiniStack health..."
i=0
while [ "$i" -lt 60 ]; do
  if curl -fsS "http://127.0.0.1:${PORT}/_ministack/health" >/dev/null 2>&1; then
    echo "MiniStack ready: http://127.0.0.1:${PORT}"
    exit 0
  fi
  i=$((i+1))
  sleep 1
done

echo "MiniStack failed health check" >&2
$RUNTIME logs "$CONTAINER_NAME" >&2 || true
exit 1
