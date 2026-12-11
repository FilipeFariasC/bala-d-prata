#!/bin/sh
# Offline structural check for the realtime-streams skill.
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
SKILL_DIR=$(dirname -- "$SCRIPT_DIR")
SKILL="$SKILL_DIR/SKILL.md"

fail() {
  printf 'FAIL: %s\n' "$1" >&2
  exit 1
}

[ -f "$SKILL" ] || fail "SKILL.md is missing"

expected_description='description: "Implements and reviews production WebSocket, Server-Sent Events (SSE), and streaming HTTP endpoints: handshake and upgrade authentication, frame handling, heartbeats, backpressure and slow-consumer policies, SSE Last-Event-ID reconnection, client reconnect/resume patterns, and pub/sub scaling with bounded fanout. Use when designing, implementing, auditing, or troubleshooting realtime streams and event delivery."'
grep -Fqx "$expected_description" "$SKILL" || fail "description does not match"
grep -Fqx 'name: realtime-streams' "$SKILL" || fail "frontmatter name is wrong"

for section in \
  'Scope decision' \
  'Operating contract' \
  'Protocol selection' \
  'Standards and versions' \
  'Handshake and upgrade authentication' \
  'Frame and message handling' \
  'Heartbeats and timeouts' \
  'Backpressure and slow consumers' \
  'Reconnection and resume' \
  'Pub/sub and scaling' \
  'Client patterns' \
  'Security' \
  'Observability and testing' \
  'Patterns' \
  'Anti-patterns' \
  'Audit checklist' \
  'Audit output format' \
  'Scripts' \
  'References'
do
  grep -Fqx "## $section" "$SKILL" || fail "missing section: $section"
done

for reference in \
  references/websockets.md \
  references/sse.md \
  references/streaming-http.md \
  references/backpressure-and-scaling.md
do
  [ -f "$SKILL_DIR/$reference" ] || fail "missing reference: $reference"
done

for token in \
  'Sec-WebSocket-Protocol' \
  'Origin' \
  'Last-Event-ID' \
  'ping/pong' \
  'Backpressure' \
  'slow-consumer' \
  'pub/sub' \
  'text/event-stream' \
  '### [Blocking] Title' \
  '### [Warning] Title' \
  '### [Suggestion] Title' \
  '- File: `path/to/file:line`'
do
  grep -Fq -- "$token" "$SKILL" || fail "missing required content: $token"
done

lines=$(wc -l < "$SKILL" | tr -d '[:space:]')
[ "$lines" -lt 500 ] || fail "SKILL.md must stay under 500 lines (found $lines)"

printf 'OK: realtime-streams skill structure verified (%s lines)\n' "$lines"
