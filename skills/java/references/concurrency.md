# Java concurrency primitives

Correctness first. Make invalid interleavings unrepresentable; bound resources.

## Memory model

- Understand visibility, happens-before, `volatile`, `synchronized`, and atomics.
- No shared mutable state without synchronization or immutable publication.
- Avoid check-then-act races; prefer atomic operations (`AtomicInteger`, `compareAndSet`).

## Executors and tasks

- Use `ExecutorService` with bounded queues and explicit rejection policy.
- Name threads; define shutdown/await termination; no thread leaks.
- `CompletableFuture` composition with explicit executors; handle exceptions explicitly.
- Timeouts on blocking operations; cancellation propagated; no unbounded waits.

## Locks and coordination

- `ReentrantLock`, `ReadWriteLock`, `StampedLock` only where simpler concurrency tools are insufficient.
- `CountDownLatch`, `CyclicBarrier`, `Semaphore`, `Phaser` for coordination with clear ownership.
- `BlockingQueue` / `TransferQueue` for producer-consumer boundaries; backpressure by bounded capacity.
- Minimize lock scope; no external I/O inside locks; avoid nested lock ordering deadlocks.

## Virtual threads (21+)

- Virtual threads are for blocking I/O with simple imperative code; do not pool them.
- Limit concurrency with semaphores or bounded queues; they are not free.
- Java 21 pinning with `synchronized`/monitors: check hot paths; JEP 491 fixed in 24+.
- Prefer `Thread.ofVirtual()` / executors with virtual-thread factory where appropriate.
- **25+:** scoped values over `ThreadLocal` where supported; avoid inheritable thread locals leaking context.

## Structured concurrency (25+)

- Use structured concurrency for related fan-out tasks with a clear lifecycle and cancellation.
- Verify JEP finalization and project JDK before adoption; no preview features without approval.
- Propagate failures and cancellation deterministically; no orphan tasks.

## Diagnostics

- Deadlocks: thread dumps, lock owners, wait chains.
- Liveness: timeouts, bounded retries with backoff/jitter, circuit breakers.
- Contention: JFR lock profiles, reduce shared state, reduce lock scope.
- Never rely on `Thread.sleep` for correctness or tests; use coordination primitives/clocks.
