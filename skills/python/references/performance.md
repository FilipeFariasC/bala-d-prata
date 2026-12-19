# Performance

## Measure first

- Profile before changing anything: `cProfile`/`profile` for call counts,
  `py-spy` for production sampling, `timeit` for micro-benchmarks.
- Benchmark realistic data and record the environment and inputs.
- Optimize the measured hot path only.

## Complexity

- Choose the right data structure: `set`/`dict` membership is O(1), list
  search is O(n).
- Avoid accidental quadratic loops (`x in list` inside a loop, repeated
  string concatenation, repeated `list.remove`).
- Batch database and network calls; no N+1 queries.
- Sort once; avoid re-sorting in loops.

## Memory

- Stream with generators/iterators instead of building full lists.
- Use `slots=True` dataclasses for many small objects.
- Bound caches (`lru_cache(maxsize=...)`); never cache unbounded input.
- Process large files line by line or in chunks.
- Watch for reference cycles; `weakref` for back-references.

## I/O

- Reuse HTTP clients and connection pools (`httpx.Client` per process or per
  scope).
- Batch writes; use transactions.
- Async I/O for concurrent waits, threads for blocking libraries.
- Add timeouts, retries with backoff and jitter, and circuit breakers for
  dependency failures.

## String and collection work

- Use `str.join` for repeated concatenation.
- Comprehensions over `append` loops when readable.
- `functools.cached_property` for expensive derived values.
- `collections.Counter`/`defaultdict`/`deque` instead of hand-rolled logic.

## When to leave Python

For CPU-bound hot paths, prefer: a compiled dependency (numpy, polars,
orjson), C/Rust extension, or moving the work into a worker process/service.
Justify with measurements and keep the Python API stable.

## Anti-patterns

- "Optimizing" without a profile.
- Premature caching with unbounded keys.
- Rebuilding clients, regexes, or compiled patterns in loops.
- Loading entire datasets into memory when a stream works.
- Micro-optimizations that hurt readability for no measured gain.
- Ignoring database query plans while tuning Python.
