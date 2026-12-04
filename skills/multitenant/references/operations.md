# Operations

## Observability

- Include `tenant_id`, request/correlation ID, and plane (control/app) in logs/metrics/traces where safe.
- Control metric cardinality: do not use unbounded tenant IDs as Prometheus labels without aggregation/limits.
- Per-tenant dashboards: RPS, latency, errors, quota usage, saturation, queue lag.
- Global dashboards: cell health, provisioning failures, noisy-neighbor signals.

## SLOs

- Define service SLOs and tier-specific SLOs.
- Track error budgets per service/cell; per-tenant SLI for premium tiers when contractually needed.
- Alert on symptom first (user impact), then cause.

## Incidents

- Triage blast radius: one tenant, one cell, one tier, or global.
- For cross-tenant leak suspicion: contain, revoke/disable affected paths, preserve evidence, notify per policy.
- For noisy neighbor: throttle/isolate/move tenant.
- Runbooks include tenant-scoped diagnostics and rollback.

## Backup and DR

- Test restores regularly.
- Pool: document tenant-level restore procedure (logical restore/export) and limits.
- Silo: snapshot/restore per tenant.
- DR plan includes control plane (routing/registry) and application plane.
- Verify backup encryption and access controls.

## Deployments and change

- Canary/rolling deploy per cell.
- Schema migrations follow expand/contract.
- Feature flags scoped by tenant/tier/cell.
- Maintenance windows for dedicated tiers when needed.

## Offboarding

- Disable auth and routing.
- Export data if required.
- Delete/anonymize across DB/storage/search/cache/log sinks per policy.
- Revoke keys/secrets/domains.
- Record audit evidence.

## FinOps

- Attribute compute/storage/support cost to tier/cell/tenant.
- Set budgets and max autoscale limits.
- Detect idle dedicated resources.
- Review tier packaging against actual resource usage.
