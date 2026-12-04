# Query Analysis

## Inputs

- Slow query logs, APM traces, ORM logs, `EXPLAIN`/plan output, table/index stats, schema.
- Capture representative parameters; avoid sensitive literals.

## EXPLAIN / plan reading

- **Actual vs estimated:** large row estimate mismatch indicates stale/missing stats, skew, or bad predicates.
- **Scans:** sequential/full scan may be fine on tiny tables; bad on large selective queries.
- **Joins:** nested loop good for small/selective; hash/merge for larger sets; watch row explosions.
- **Sort/hash spill:** indicates memory pressure; check work_mem/sort buffers and index/order.
- **Buffers/I/O:** high read blocks, temp files, disk sorts.
- **Time:** total, startup, per-node; identify dominant node.

Use `EXPLAIN (ANALYZE, BUFFERS)` only for safe read-only queries in safe environments. For writes, use `EXPLAIN` without ANALYZE.

## Common fixes

| Symptom | Likely cause | Action |
|---|---|---|
| Seq scan on large table | missing index, non-sargable predicate | add/adjust index, rewrite predicate |
| N+1 queries | ORM lazy loading in loop | eager load/batch/projection |
| High rows removed by filter | index not matching predicate | composite/partial index, predicate rewrite |
| Sort spill | no supporting index, low work mem | index for order, paginate, tune carefully |
| Bad join order | stats/estimates | refresh stats, rewrite query, constraints/indexes |
| Large OFFSET | deep pagination | keyset/cursor pagination |

## Query hygiene

- Parameterize always; never string-interpolate values.
- Select needed columns; avoid `SELECT *` in hot paths.
- Paginate with limits; prefer keyset pagination for deep pages.
- Avoid functions/casts on indexed columns in predicates when prevent index use.
- Keep transactions short; no external calls inside DB transaction.

## Regression prevention

- Capture baseline plan for critical queries.
- Test with representative data volume.
- Monitor p95/p99 latency, rows examined, temp disk, lock waits.