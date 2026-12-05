# Observability

Guidance for monitoring DigitalOcean workloads and services: metrics, logs,
traces, alerts, and dashboards. Define signals before launch, not after the first
incident.

## Principles

- Monitor the user path, not just hosts: DNS -> load balancer -> app -> database
  -> storage/queue.
- Use SLIs that reflect user experience: availability, latency, error rate, and
  freshness. Derive SLOs from them.
- Alert on symptoms that require action, not on every metric crossing a
  threshold. Every alert needs an owner and a runbook.
- Keep dashboards small and decision-oriented; a wall of graphs is not
  observability.
- Instrument with correlation IDs so logs, metrics, and traces can be joined.
- Redact secrets and personal data at the source; telemetry is not exempt from
  privacy rules.

## Service signals

| Service | Signals |
|---|---|
| Droplets | CPU, memory, disk, inodes, network, load, process health, reboot |
| App Platform | request rate, errors, latency, instance count, restarts, deploys |
| DOKS | node pressure, pod pending/evictions, restarts, API latency, ingress |
| Managed DB | CPU, memory, disk, IOPS, connections, pool queue, replication lag |
| Load balancer | 4xx/5xx, latency, active connections, unhealthy backends |
| Spaces/CDN | request/error rate, cache hit ratio, bandwidth, origin latency |
| NAT Gateway | throughput, connections, errors, port exhaustion symptoms |
| DNS | query failures, resolution latency, record drift |
| Registry | pull failures, auth errors, storage growth |
| Certificates | expiry, validation failures, chain errors |

## Metrics and dashboards

- Use the platform metrics available for Droplets, databases, load balancers,
  DOKS, and other services; add an agent or exporter only where needed.
- Standardize on a naming scheme and units. Avoid duplicate metrics with
  different meanings.
- Dashboard the golden signals per service: latency, traffic, errors,
  saturation.
- Add dependency dashboards: database connections/pool, NAT, DNS, registry.
- Track capacity trends (disk growth, connection growth, node count) and
  forecast exhaustion, not just current values.
- Separate production and non-production dashboards; do not page on dev.
- Record dashboard links in runbooks and service docs.

## Logs

- Emit structured JSON logs with timestamp, level, service, environment,
  request/trace ID, and outcome. Do not log full request bodies by default.
- Ship logs to a durable destination with retention and access control. Local
  logs disappear with the instance.
- Use platform logs where available for App Platform, DOKS, databases, and load
  balancers; application logs remain your responsibility.
- Set log levels deliberately; debug logging in production is a cost and privacy
  risk.
- Never log credentials, tokens, session IDs, or sensitive personal data. Scrub
  connection strings and headers.
- Alert on error-rate spikes and on log pipeline failures; missing logs are an
  outage.

## Traces

- Instrument services with OpenTelemetry or an equivalent and export to a
  backend you operate or trust.
- Propagate context across HTTP, queues, and background jobs.
- Sample deliberately: head sampling for volume control, tail sampling for
  errors/slow requests where supported.
- Trace database calls, external APIs, and cache operations; record status and
  duration, not parameters containing sensitive data.
- Use traces to find the slow hop before optimizing.

## Alerts

- Page only for user-impacting or imminent-risk conditions; ticket the rest.
- Include a runbook link, severity, ownership, and a clear first action.
- Use multi-window burn-rate alerts for SLOs where possible to reduce noise.
- Alert on: SLO burn, health check failures, 5xx spikes, latency, database
  saturation/connection exhaustion, disk/inode exhaustion, node pressure,
  certificate expiry, backup failure, NAT saturation, and DNS failures.
- Test alerts by injecting a failure in a controlled environment. An alert that
  has never fired is unverified.
- Review noisy alerts and fix the cause or the threshold; do not silence
  indefinitely.

## Backup and restore observability

- Monitor backup job success, age, size, and retention.
- Alert when a backup is missing or older than the RPO.
- Record restore test results and time to recover.
- Monitor replication lag and failover events for databases.
- A green backup dashboard with no restore test is false confidence.

## Cost and telemetry hygiene

- Metrics and logs have a cost. Set retention by data class and debug value.
- Avoid high-cardinality labels (user IDs, request IDs) in metrics; keep them in
  logs/traces.
- Sample or aggregate high-volume logs; retain security-relevant events longer.
- Review unused dashboards, alerts, and agents periodically.
- Keep telemetry in the same region as consumers where latency/cost matters, and
  respect data residency.

## Incident use

- During an incident: confirm the symptom, check recent changes, inspect the
  user path, and compare healthy vs unhealthy instances.
- Preserve logs and metrics before restarting or deleting resources.
- Record timestamps, hypotheses, and actions in the incident channel.
- After resolution: add a regression test or alert, update the runbook, and
  document residual risk.
- See `incident` for the full RCA and postmortem format.

## Anti-patterns

- Monitoring only CPU and calling it observability.
- Alerts with no owner, runbook, or action.
- Paging on a single threshold spike with no user impact.
- Logs with secrets, tokens, or personal data.
- No logs because "the platform shows them".
- Dashboards nobody uses; metrics nobody understands.
- No backup/restore or certificate-expiry monitoring.
- High-cardinality metrics causing cost and query problems.
- No tracing across async/queue boundaries.
- Alert fatigue that trains the team to ignore pages.

## Review checklist

- [ ] SLIs/SLOs exist for each user-facing service.
- [ ] Metrics cover the full path, including dependencies and saturation.
- [ ] Logs are structured, shipped, retained, and redacted.
- [ ] Traces propagate across services and async work.
- [ ] Alerts are actionable, owned, and linked to runbooks.
- [ ] Database pool, replication, backup, and disk signals are monitored.
- [ ] NAT, DNS, registry, and certificate failures are observable.
- [ ] Dashboards separate environments and show capacity trends.
- [ ] Alerts and restores have been tested.
- [ ] Telemetry cost, retention, and privacy are reviewed.

## Related guidance

- `references/troubleshooting.md` for diagnosis workflow.
- `references/reliability-cost.md` for RTO/RPO and capacity.
- `incident` for RCA and postmortems.
- `devsecops` for logging privacy and security events.
