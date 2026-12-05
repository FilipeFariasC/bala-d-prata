# Troubleshooting

## Method

1. Capture the symptom: route, method, status, user/tenant, time window, region, frequency, and blast radius.
2. Get the Ray ID from the response or log; it is the fastest correlation key across edge and origin.
3. Reproduce with the smallest request (`curl -I`, browser, test account) and compare with a known-good request.
4. Separate layers: DNS/TLS -> edge policy -> cache -> Worker -> binding -> origin.
5. Form one hypothesis, check one variable, and record evidence before changing configuration.
6. If two attempts fail, change the approach or escalate; do not retry the same change blindly.

## Evidence to collect

- Ray ID, timestamp (UTC), colo, host, path, query, method, status, response headers.
- `cf-cache-status`, `age`, `cache-control`, `vary`, `set-cookie`, `server-timing`.
- Worker logs/tail, exception, CPU/duration, subrequest errors, version ID.
- Origin logs: status, latency, TLS handshake, upstream connection, request ID.
- DNS: `dig`, TTL, proxied status, DNSSEC, CNAME target.
- TLS: `openssl s_client`, certificate chain, SNI, expiry, origin mode.
- WAF/rate-limit rule ID, action, score, and matched expression.
- Access/Gateway decision, IdP error, connector status.
- Data store: D1 error/latency, DO overload, R2 error, Queue backlog/DLQ.

Never paste secrets, tokens, cookies, or full PII into tickets/chat.

## Error classes

| Signal | Likely area | First checks |
|---|---|---|
| 52x (520/521/522/523/524) | Origin connectivity/TLS/timeout | Origin health, firewall, TLS mode, timeout, DNS |
| 525/526 | TLS handshake/certificate | Origin cert chain, hostname, Full (strict), SNI |
| 530 | Origin DNS | DNS record, CNAME target, zone, Tunnel route |
| 1101 | Worker exception | Tail logs, stack, unhandled promise, binding error |
| 1102 | Worker resource limit | CPU, memory, subrequests, body size, loops |
| 1015 | Rate limited | Rate rule, threshold, client retry storm |
| 1020 | Access denied | Access policy, IdP group, session, service token |
| 1033 | Tunnel error | Connector status, route, DNS, origin service |
| 5xx HTML from origin | Origin app | Origin logs, deploy, database, saturation |

Verify current Cloudflare error documentation before asserting a cause; codes and behavior evolve.

## Cache triage

- `BYPASS`/`DYNAMIC`: rule did not match or response is not cacheable. Check Cache Rules, method, cookies, auth,
  `Cache-Control`, `Set-Cookie`, and content type.
- `MISS` every time: key changes per request (query/cookie/header), TTL too short, purge loop, or origin says no-store.
- `HIT` but wrong content: key too coarse (missing tenant/language/version), origin served wrong variant, or purge failed.
- `STALE`: SWR/stale-if-error behavior; confirm staleness is acceptable.
- Purge not working: exact URL/tag mismatch, propagation delay, browser cache, or plan limitation.
- Cache poisoning/deception suspicion: preserve evidence, bypass the route, validate origin headers, and engage security.

## Worker triage

- Reproduce with `wrangler dev` if the path does not depend on edge policy/cache. Use a staging deploy for the rest.
- Check `wrangler tail` for exceptions, CPU, subrequests, and binding errors.
- Look for unhandled promise rejections, missing `await`, single-use body reuse, and large JSON parsing.
- Confirm compatibility date/flags and binding names match the deployed config.
- Check service-binding cycles, downstream timeouts, and recursion.
- If only one colo/version fails, compare deployment/version and roll back if needed.

## Origin and DNS/TLS

- 52x: verify origin is listening, firewall allows Cloudflare/Tunnel, DNS resolves, and TLS mode matches the origin.
- 525/526: fix the origin certificate chain/hostname; do not switch to Flexible as a workaround.
- 530: check the origin DNS record/CNAME and Tunnel public hostname.
- DNS: confirm proxied vs DNS-only, TTL, stale resolver cache, and DNSSEC.
- Test from multiple resolvers/regions; a local resolver cache can mislead.
- After DNS/TLS changes, verify with `curl -I`, `dig`, and browser; purge only if content changed.

## Access and Tunnel

- Access: check app hostname, policy, IdP group/claim, session expiry, service token, and bypass rules.
- `1020`: usually policy/identity, not origin. Test with a known-good user and compare claims.
- Tunnel: `cloudflared` connector status, tunnel ID, public hostname, ingress rules, origin service, and DNS route.
- Connector down: check host, egress/firewall, credentials, systemd logs, and HA peer.
- Never expose the origin directly to "test" Access; use a controlled break-glass path.

## WAF and rate limiting

- Get the rule ID/action from logs; reproduce with a test request and compare the expression.
- False positive: tighten the expression, add a scoped exception with owner/expiry, or use log mode.
- False negative: check rule order, skips, body inspection limits, and encoded payloads.
- Rate limit collateral: verify key (IP vs token vs tenant), threshold, burst, and challenge compatibility.
- Do not disable WAF globally to fix one route; scope the exception.

## Data stores

- D1: read the error, query plan, and latency; check indexes, locks, size, and read-replica lag. Use `batch()` only for
  atomic groups.
- DO: identify the object ID/hot key, request duration, storage latency, alarms, and overload. Shard if hot.
- R2: check key, permissions, multipart state, presigned URL expiry, and lifecycle rules.
- Queues: backlog, retries, consumer errors, DLQ, and downstream saturation. Replay only after fixing the cause.
- KV: eventual consistency is expected; do not debug propagation as an outage unless it exceeds the documented bound.

## Local vs production

- Miniflare/`wrangler dev` do not emulate WAF, bot management, Access, cache hierarchy, Argo, Tiered Cache, Cache
  Reserve, real DNS/TLS, or plan limits.
- A local pass is necessary but not sufficient. Record what needs sandbox/staging validation.
- Never use production credentials or data to reproduce locally.

## Escalation

- Escalate with: impact, timeline, Ray IDs, evidence, hypotheses ruled out, changes attempted, and rollback status.
- For suspected security incidents (poisoning, token leak, Access bypass, origin exposure), engage security/incident
  response and preserve evidence before remediation.
- Open a support case with Ray IDs and exact timestamps when Cloudflare-side behavior is suspected.

## Review checklist

- [ ] Ray ID/timestamp/route/tenant captured.
- [ ] Layer isolated (DNS/TLS/edge/cache/Worker/binding/origin).
- [ ] Evidence preserved before changes.
- [ ] One hypothesis tested at a time.
- [ ] Security controls not disabled as a shortcut.
- [ ] Rollback path known and verified.
- [ ] Local vs production limitations stated.
- [ ] Follow-up test/alert added after fix.

## Anti-patterns

- "Try restarting/changing TLS" without evidence.
- Disabling WAF/Access or using Flexible TLS to make an error disappear.
- Purging everything as the first cache action.
- Editing production in the dashboard without recording the change.
- Retrying the same failed fix a third time.
- Sharing raw request bodies/tokens in incident channels.
