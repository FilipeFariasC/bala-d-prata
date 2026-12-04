# RPC Audit Checklist

## Report template

```markdown
## Scope
- Services/protos reviewed:
- Protocol/runtime:

## Findings
- [severity] file:line — issue — impact — recommendation

## Gaps
- ...
```

## Checklist

- [ ] Contracts versioned; field numbers reserved; compatibility safe.
- [ ] Status codes correct and consistent.
- [ ] Deadlines set and propagated; no unbounded calls.
- [ ] Cancellation handled; resources cleaned up.
- [ ] Retries bounded and idempotent-only.
- [ ] Streaming bounded (size, in-flight, heartbeats).
- [ ] TLS/authn/authz/validation/rate limits present.
- [ ] Reflection/admin not exposed unsafely.
- [ ] Metrics/traces/logs present; no secrets/PII.
- [ ] Tests cover contracts, deadlines, cancellation, failures.
