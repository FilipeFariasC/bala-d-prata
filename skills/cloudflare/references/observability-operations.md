# Observability and Operations

## Signals

| Layer | Signals |
|---|---|
| Edge | Requests, cache hit ratio, WAF blocks, rate-limit events, 5xx, origin latency, bandwidth |
| Workers | Invocations, errors, exceptions, CPU p50/p95/p99, subrequests, duration, cold starts |
| Bindings | KV/R2/D1/DO/Queue errors, latency, throughput, saturation, DLQ depth |
| Origin | Status codes, latency, connection errors, TLS handshake, saturation |
| Zero Trust | Access/Gateway decisions, auth failures, connector health, policy changes |
| Business | Signups, orders, conversion, queue age, data freshness |

Use SLOs for user-visible behavior, not only infrastructure metrics.

## Structured logs

- Emit JSON with `requestId`, `rayId`, `route`, `method`, `status`, `durationMs`, `cacheStatus`, `colo`, `tenant`,
  `workerVersion`, and `outcome`.
- Never log secrets, tokens, cookies, authorization headers, full request bodies, or PII.
- Log decisions (allow/deny, cache hit/bypass, retry count), not just errors.
- Use stable event names and fields; avoid high-cardinality values in metrics.
- Redact at the logging boundary; do not rely on downstream scrubbing.

## Workers observability

- Enable Workers Logs/observability in Wrangler where appropriate; use `wrangler tail` for live debugging.
- Tail Workers can process/export logs; ensure they do not create recursive logging or drop errors.
- Workers traces help find slow bindings/subrequests; correlate with Ray ID.
- Use `console.error` for actionable failures and structured logs for normal events.
- Keep log volume bounded; sample debug logs and never log per-asset noise in production.

## Logpush and analytics

- Logpush for durable export of HTTP requests, firewall events, Workers trace events, Access/Gateway, audit, DNS, and
  NEL where available.
- Configure destination, fields, sampling, compression, and retention deliberately; log volume is a cost and privacy
  risk.
- Analytics Engine for custom time series (counts, latency buckets, tenant metrics); avoid unbounded cardinality.
- GraphQL Analytics API for dashboards and ad-hoc queries; cache results and respect rate limits.
- Web Analytics/RUM for Core Web Vitals and route performance.

## Alerts

Alert on symptoms users feel, with runbooks:

- 5xx/1101/1102 rate above baseline; origin 52x.
- Cache hit ratio drop or origin latency spike.
- WAF block/rate-limit spike or unexpected allow.
- Access/Gateway denial spike, connector down, IdP errors.
- Queue backlog age, retry rate, DLQ depth.
- D1 errors/latency, DO overload/hot objects, R2 errors.
- Billing anomaly, quota approaching, certificate expiry, DNS change.
- Data freshness/outbox lag.

Tune thresholds to avoid fatigue; every page should be actionable.

## Dashboards and runbooks

- One overview dashboard: traffic, errors, latency, cache, origin, Workers, data stores, Zero Trust.
- Per-service dashboards with deploy markers and version IDs.
- Runbooks for each alert: verify, contain, rollback, communicate, escalate.
- Include known failure modes, dashboards, commands, owner, and last-reviewed date.
- Link the runbook in the alert payload; do not rely on tribal knowledge.

## Deployment operations

- Record deploy version, config diff, migrations, approver, and timestamp.
- Watch error/latency/cache signals during rollout; use gradual deployments where available.
- Keep previous version and bindings deployable; test rollback in non-production.
- Run smoke tests after deploy: auth, critical route, cache, data read/write, Access login.
- Annotate dashboards with deploys to correlate regressions.

## Incident response

- Declare severity, assign incident commander, and open a timeline.
- Stabilize first: rollback, disable a rule, fail over, or shed load. Preserve evidence.
- Communicate status and impact; avoid speculation.
- After recovery, write a blameless RCA with root cause, contributing factors, detection, response, and follow-ups.
- Add regression tests/alerts for the failure mode. See `incident` for the full workflow.

## Privacy and cost

- Minimize telemetry: collect what you operate, not everything possible.
- Redact/omit PII; define retention and access; honor deletion requests across logs/backups.
- Sample high-volume logs; aggregate metrics; avoid cardinality explosions.
- Monitor Logpush/Analytics/Workers/R2/D1/DO/Zero Trust seats and retention costs.
- Set budgets/alerts and clean up unused dashboards, log jobs, tunnels, and projects.

## Review checklist

- [ ] SLOs and user-facing signals defined.
- [ ] Structured logs with request/Ray IDs; no secrets/PII.
- [ ] Workers errors/CPU/subrequests/cold starts visible.
- [ ] Cache/origin/WAF/rate-limit signals dashboarded.
- [ ] Data-store errors/latency/saturation/DLQ visible.
- [ ] Access/Gateway/connector health and policy changes logged.
- [ ] Alerts actionable, tuned, linked to runbooks.
- [ ] Deploy markers and rollback verification.
- [ ] Retention/privacy/cost reviewed.
- [ ] RCA/follow-up process used.

## Anti-patterns

- Logging tokens, cookies, request bodies, or PII.
- Alerts on every 4xx or every WAF block; alert fatigue.
- Dashboards without deploy markers or ownership.
- Metrics with user IDs/URLs as labels (cardinality explosion).
- Logpush everything to "be safe", then ignoring cost/retention.
- No runbook or rollback path.
- Monitoring infrastructure but not user journeys.
