# Isolation and Residency

## Tenant isolation

- Tenant context comes from trusted sources: verified token/session claims
  or server-side bindings; never from client-supplied IDs alone.
- Enforce tenant scoping in queries and storage (row-level security,
  partition keys, per-tenant schemas/buckets), not only in application
  code; defense in depth via `dba` mechanics.
- Cross-tenant access requires explicit, audited authorization with
  purpose and actor recorded; "admin access" is not a blanket bypass.
- Indexes and caches are tenant-aware; shared caches must key on tenant or
  store only non-tenant data. Coordinate with `multitenant`.

## Environment isolation

- Production personal data never flows to non-production systems, tools,
  model providers, or agent contexts; dataset refresh follows
  de-identification rules.
- Access to production personal data is least-privilege, time-bound,
  audited, and reason-coded (ticket reference), like privileged access
  everywhere else.

## Residency and transfers

- Record where data is stored, replicated, backed up, served (CDN/edge),
  and processed; include failover regions.
- Confirm legal and contractual constraints (localization, approved
  regions, sector rules) before region selection; encoding them in IaC
  policy beats remembering them in review.
- International transfers: document the mechanism (adequacy, SCCs, BCRs,
  as applicable), perform transfer impact assessments where required, and
  record supplementary measures; legal review owns the conclusion.
- Data locality applies to derived data too: embeddings, indexes, backups,
  and support-tool copies inherit the constraints of their sources.

## Verification

- [ ] Tenant scoping enforced at data layer; tested cross-tenant denial.
- [ ] Production-to-non-production data flows blocked or transformed.
- [ ] Region/residency constraints encoded and reviewed on infra changes.
- [ ] Transfer mechanisms documented with the inventory.
