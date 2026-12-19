# Concurrency

## Choosing a model

| Workload | Model |
|---|---|
| Many I/O-bound operations | `asyncio` |
| Blocking I/O with sync libraries | Threads (`concurrent.futures.ThreadPoolExecutor`) |
| CPU-bound work | Processes (`ProcessPoolExecutor`) or native extensions |
| Mixed | Async boundary calling `asyncio.to_thread` for blocking calls |

The GIL makes threads unsuitable for CPU-bound pure-Python work. Free-threaded
CPython (3.13+) removes the GIL, but shared mutable state still needs locks:
verify the runtime and library support before relying on it.

## asyncio

- Use structured concurrency: `asyncio.TaskGroup` (3.11+) instead of
  `gather` for groups that must all succeed or be cancelled together.
- Use `asyncio.timeout()` (3.11+) or `asyncio.timeout_at()` around every
  external call. No unbounded awaits.
- Keep a reference to every task. Fire-and-forget tasks can be garbage
  collected mid-run; hold them in a set or use a `TaskGroup`.
- Never swallow `CancelledError`. `except Exception` does not catch it in
  3.8+, but `except BaseException` and bare `except` do. Re-raise it after
  cleanup.
- Do not call blocking code in a coroutine: `time.sleep`, `requests`, file and
  database drivers that block. Use `asyncio.to_thread`, an async driver, or a
  queue.
- Prefer `async with`/`async for` for resources and streaming.
- Bound fan-out with `asyncio.Semaphore` or a bounded queue; unbounded task
  creation is a denial-of-service risk.
- Use `contextvars` for request-scoped context (trace id, tenant); it propagates
  into tasks created inside the context.
- Shut down gracefully: install signal handlers with `loop.add_signal_handler`,
  stop accepting work, drain with a timeout, then cancel.
- `asyncio.run(main())` owns the loop at the program edge. Libraries never
  call `run` or `get_event_loop`.

## Threads

- Use `ThreadPoolExecutor` as a context manager; collect futures with a
  timeout.
- Protect shared mutable state with `threading.Lock`. Prefer immutable data
  and message passing.
- Never hold a lock across I/O or `await`.
- Use `queue.Queue` for producer/consumer with bounded size.
- Daemon threads only for last-resort cleanup; join owned threads.

## Processes

- Workers and their arguments must be picklable; keep payloads small.
- `ProcessPoolExecutor` with `max_workers` bounded by CPU count and memory.
- Guard the entry point with `if __name__ == "__main__":` for `spawn`.
- Do not share file handles or connections across processes.

## Backpressure and resources

- Every queue is bounded. Reject, block, or drop with a policy, never grow
  without limit.
- Every connection pool has a size and a timeout.
- Every external call has a timeout, and retries are bounded with backoff and
  jitter.
- Use context managers so locks, sessions, and tasks are always released.

## Testing concurrency

- Test cancellation: a cancelled task must stop and release resources.
- Test timeouts with a short injected timeout, not sleeps.
- Use deterministic synchronization (events) instead of `time.sleep`.
- Inject the clock; never assert wall-clock timing.
- Use `pytest-asyncio` or `anyio` (see the testing reference).

## Anti-patterns

- `asyncio.gather` without `return_exceptions` handling and without timeouts.
- Bare `except` inside a task.
- Blocking `requests` calls in async code.
- Unbounded `create_task` loops.
- `await` inside a lock.
- Global loop or global executor state.
- Sleep-based synchronization.
