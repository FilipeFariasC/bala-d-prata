# Indexing

## Principles

- Indexes speed reads but cost writes, storage, and maintenance.
- Design from real query patterns, not guesses. Validate with `EXPLAIN` and stats.
- Avoid duplicate and unused indexes; review periodically.

## Index types and patterns

| Pattern | Use | Notes |
|---|---|---|
| B-tree | equality/range/order | default choice |
| Composite | multi-column filter/sort/join | order matters: equality -> range/sort |
| Covering/include | avoid heap/table lookup | include selected columns; watch width |
| Partial | subset of rows | great for `WHERE status='active'`, soft delete |
| Expression/functional | query uses function | must match query expression |
| Unique | business uniqueness | also enforces integrity |
| Full-text/GIN/GiST | search/json/geo | engine-specific; write/size cost |

## Design checklist

- [ ] Indexes support WHERE/JOIN/ORDER BY/GROUP BY hot paths.
- [ ] Composite column order matches predicates and sort.
- [ ] Tenant key leading for multi-tenant queries where appropriate.
- [ ] Partial index considered for hot subset.
- [ ] No redundant indexes (left-prefix duplicates, same columns).
- [ ] Write amplification acceptable.
- [ ] Index size/bloat monitored.

## Maintenance

- Check unused indexes via engine stats (careful in replicas/rolling windows).
- Detect bloat/fragmentation; rebuild/reindex concurrently when needed (authorized/ops window).
- Update statistics/analyze as part of normal ops (not in read-only audit).
- For large tables, create indexes concurrently/online to avoid write locks.

## Anti-patterns

- Indexing every column.
- Missing index on FK used by deletes/joins.
- Wide covering index for rarely used query.
- Function in WHERE preventing index use.
- Assuming index exists in prod because migration exists - verify.