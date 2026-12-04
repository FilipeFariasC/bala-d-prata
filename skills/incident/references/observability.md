# Observability

## Signals

- **Golden signals:** latency, traffic, errors, saturation.
- **RED:** rate, errors, duration (services).
- **USE:** utilization, saturation, errors (resources).
- **Logs/metrics/traces:** correlate by time, service, host, request/correlation ID.

## Investigation flow

1. Identify symptom metric and start time.
2. Narrow by service/region/node/tenant/version.
3. Correlate with deploys/config/infra events.
4. Pivot to logs/traces for failing requests.
5. Check dependencies and downstream/upstream impact.

## Logs

- Filter by time window, severity, service, correlation ID.
- Look for error bursts, timeouts, retries, OOM, connection refused, DNS failures.
- Beware clock skew; normalize timestamps.
- Redact sensitive payloads.

## Metrics

- Compare against baseline and SLO.
- Check saturation: CPU, memory, disk IO, network, fd, connection pools, queue depth.
- Watch for retry storms and cascading failures.

## Traces

- Identify slow/error spans; find common dependency or resource.
- Compare healthy vs failing traces.
- Check propagation of correlation/trace IDs.

## Alert quality

- Missing alert? noisy alert? wrong threshold?
- Capture detection gap as corrective action.