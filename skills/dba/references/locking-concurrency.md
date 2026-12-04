# Locking and Concurrency

## Concepts

- **Isolation levels:** Read Committed, Repeatable Read/Snapshot, Serializable. Know engine defaults and anomalies.
- **MVCC:** readers/writers behave differently by engine; long transactions hold snapshots/versions.
- **Lock modes:** row/table/metadata; shared vs exclusive; intent locks.

## Common risks

| Risk | Symptom | Mitigation |
|---|---|---|
| Long transaction | lock waits, bloat, replication lag | keep short; no external I/O in tx |
| Deadlock | transaction aborted | consistent lock order, smaller tx, retry |
| Hot row | contention, timeouts | queue, partition, optimistic concurrency, reduce writes |
| Lock escalation (SQL Server) | table locks | appropriate indexes, smaller batches |
| Metadata lock (MySQL/DDL) | blocked reads/writes | online DDL, off-peak, short tx |
| Missing index on FK | lock on parent/child operations | index FK columns |

## Patterns

- **Optimistic locking:** version column/ETag; retry on conflict.
- **Pessimistic locking:** `FOR UPDATE` only when necessary, short tx, deterministic order. (Audit: identify need; do not run locking reads.)
- **Idempotency:** idempotency keys for retries and async jobs.
- **Outbox pattern:** avoid external calls in DB tx; publish reliably.
- **Job queues:** `SKIP LOCKED` patterns require care; verify index and transaction behavior.

## Pool and capacity

- Size pool to DB capacity, not app instances * default pool blindly.
- Monitor active/idle/waiting connections, lock waits, deadlocks, tx age.
- Set timeouts: statement, lock wait, idle-in-transaction, pool checkout.

## Audit checklist

- [ ] Transaction boundaries clear and short.
- [ ] Isolation level appropriate.
- [ ] Concurrent updates have conflict strategy.
- [ ] Deadlock/lock-wait monitoring present.
- [ ] Connection pool sized and timed out.
- [ ] No external I/O inside DB transactions.