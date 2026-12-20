# Retention and Deletion

## Retention policy

- Every personal-data category has a retention period and rationale tied to
  its purpose; "indefinite" is a defect, an accepted exception needs owner
  and expiry like any accepted risk.
- Shortest workable TTL by default; longer retention needs justification
  (legal obligation, established legitimate interest).
- Retention is configuration, not convention: expressed in schema, jobs,
  and infrastructure lifecycle policies.

## Automated erasure

- TTL/expiry jobs delete or anonymize on schedule; they are tested (unit
  for logic, integration for the job, and a scheduled verification).
- Erasure modes per category: hard delete, irreversible anonymize,
  crypto-shred (delete the key), or reduce-to-aggregate.
- Crypto-shredding: encrypt personal data with a per-subject/per-batch key
  and delete the key for erasure; store keys so deletion is possible
  without touching immutable stores.

## Cover every copy

Deletion must reach:

- primary stores, replicas, snapshots;
- caches (CDN, app, ORM), search indexes, vector stores;
- logs, traces, metrics, crash reports, session replays;
- analytics warehouses, exports, spreadsheets, ML training sets;
- queues and event streams (and their dead-letter queues);
- processors and subprocessors, per contract.

Where a copy cannot be deleted (immutable backup windows), document the
limitation, the expiry that eventually removes it, and the controls while
it exists.

## Backups

- Define backup retention and the restore story: restored data re-enters
  retention and deletion pipelines.
- Erasure requests on immutable backups: delete on next restore/expiry or
  crypto-shred; document which and verify.

## Processors

- Deletion/return obligations in DPAs; on vendor change, request
  deletion/transfer and record evidence.
- Verify processor deletion at least when offboarding or on contract
  renewal; keep the evidence with the inventory.

## Verification

- [ ] TTLs defined per category and enforced by automated jobs.
- [ ] Deletion tested end-to-end, including caches/backups/processors.
- [ ] Telemetry, analytics, and ML artifacts follow the same rules.
- [ ] Deletion evidence is queryable per subject/request.
