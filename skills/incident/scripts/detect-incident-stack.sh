#!/bin/sh
# Detect incident-relevant stack. Read-only; no network; no mutations; no installs.
set -eu

root="${1:-.}"
cd "$root"

echo "== incident stack =="

# Kubernetes / containers / cloud
[ -f Dockerfile ] || [ -f docker-compose.yml ] || [ -f compose.yml ] || [ -f compose.yaml ] && echo "signal: containers"
[ -d k8s ] || [ -d kubernetes ] || [ -d helm ] || [ -f Chart.yaml ] || [ -f kustomization.yaml ] && echo "signal: kubernetes"
[ -d terraform ] || [ -d infra ] || [ -f main.tf ] || [ -f serverless.yml ] && echo "signal: infra"
[ -d .github/workflows ] && echo "signal: github-actions"
[ -f .gitlab-ci.yml ] && echo "signal: gitlab-ci"

# Observability / incident docs
[ -d runbooks ] || [ -d docs/runbooks ] && echo "signal: runbooks"
find . -path './.git' -prune -o -path './node_modules' -prune -o -type f \( -name '*postmortem*' -o -name '*incident*' -o -name '*runbook*' -o -name '*prometheus*' -o -name '*alert*' -o -name '*grafana*' -o -name '*otel*' -o -name '*datadog*' \) -print 2>/dev/null | head -60 | sed 's#^\./##' | while IFS= read -r f; do echo "found: $f"; done

# Config clues
for f in docker-compose.yml compose.yml compose.yaml Chart.yaml kustomization.yaml; do
  [ -f "$f" ] && echo "config: $f"
done

echo "== tools (no installs) =="
for cmd in kubectl helm kustomize docker podman aws gcloud az jq yq stern k9s tcpdump ss dig curl mtr openssl journalctl top iostat vmstat; do
  if command -v "$cmd" >/dev/null 2>&1; then echo "tool: $cmd=present"; else echo "tool: $cmd=missing"; fi
done

echo "== safe read-only suggestions (not executed) =="
echo "suggest: kubectl get events --sort-by=.lastTimestamp -A"
echo "suggest: kubectl get pods -A -o wide"
echo "suggest: docker ps -a && docker events --since 1h"
echo "suggest: aws cloudwatch describe-alarms --state-value ALARM"
echo "suggest: journalctl -p err --since '1 hour ago'"
echo "suggest: ss -s && ip a"
echo "== end =="
