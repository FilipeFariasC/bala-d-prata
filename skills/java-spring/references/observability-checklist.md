# Observability checklist

## Logs
- [ ] Structured logs with consistent fields.
- [ ] Correlation/request IDs propagated (MDC/trace context).
- [ ] Meaningful levels; no noisy info/debug in prod by default.
- [ ] No secrets, tokens, PII, or sensitive payloads.

## Metrics
- [ ] RED/USE/golden signals for services.
- [ ] Bounded tag values; no user IDs/request IDs as metric tags.
- [ ] Business metrics for critical flows.
- [ ] Dashboards and alerts for new failure modes.

## Traces
- [ ] Micrometer Tracing/OpenTelemetry configured.
- [ ] Spans around external calls, DB, messaging, key use cases.
- [ ] Sampling appropriate; sensitive attributes excluded.

## Health and operations
- [ ] Liveness/readiness/startup probes configured.
- [ ] Dependency health checks meaningful, not noisy.
- [ ] Graceful shutdown enabled; in-flight requests handled.
- [ ] Actuator exposure minimal and secured.
- [ ] Runbooks for alerts; rollback path known.