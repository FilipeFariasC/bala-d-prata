# Privacy Review Checklist

Full form; the SKILL.md checklist is the minimum. Evidence goes with the
change.

## Inventory and purpose

- [ ] New personal-data fields/events registered: class, purpose, owner,
      TTL.
- [ ] Purpose limitation respected; no incompatible reuse without a new
      basis.
- [ ] Data subjects and special-category/children's data identified.

## Minimization and consent

- [ ] Collection minimized; defaults privacy-protective; invasive options
      opt-in.
- [ ] Lawful basis/consent recorded before collection.
- [ ] Consent (if used) freely given, specific, informed, unambiguous,
      withdrawable; no dark patterns.
- [ ] Notices current, versioned, and reachable from collection points.

## Retention and deletion

- [ ] TTLs defined per category; automated deletion/anonymization
      implemented.
- [ ] Deletion tested end-to-end: replicas, caches, indexes, logs,
      analytics, queues, backups, processors.
- [ ] Backup limitations documented with expiry.

## Rights

- [ ] DSR flows supported: access/export, rectification, erasure,
      restriction, objection, withdrawal.
- [ ] Identity/authorization verified in DSR flows; no cross-subject
      leakage.
- [ ] Deadlines, owners, and evidence tracked.

## De-identification and isolation

- [ ] Technique chosen per purpose; re-identification risk assessed for
      any external dataset.
- [ ] Pseudonymization keys separated and access-controlled.
- [ ] Non-production data synthetic/sanitized; no production PII in
      dev/test.
- [ ] Tenant/environment/residency isolation enforced and tested.

## Observability and third parties

- [ ] No raw PII/secrets in logs, traces, errors, analytics, replays,
      URLs; redaction tests pass.
- [ ] Telemetry sinks inventoried with retention and deletion coverage.
- [ ] Processors assessed: DPA, security, breach notification, deletion
      rights.
- [ ] Consent-gated tracking loads after consent; opt-outs honored.
- [ ] AI/LLM boundaries: redaction before model calls; retention/training
      opt-outs verified; embeddings deletable.

## Governance

- [ ] High-risk processing flagged for privacy review/DPIA with owner.
- [ ] Residual risks recorded with owner and review date.
- [ ] Documentation (notices, ROPA, vendor list) updated with the change.
