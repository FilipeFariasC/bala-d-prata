# JVM diagnostics

Evidence-based troubleshooting for memory, GC, CPU, and threading.

## Built-in tools

- `jcmd <pid> VM.flags`, `VM.system_properties`, `GC.class_histogram`, `Thread.print`, `JFR.start/dump`.
- `jstack <pid>` for thread dumps; repeat with interval to spot changes/deadlocks.
- `jmap -dump` for heap dumps (use with care in production); `jmap -histo` for class histogram.
- `jstat -gc`, `-gccapacity`, `-gcutil` for GC trend; GC log analysis for pauses/cause.
- JFR + JDK Mission Control for profiles, allocations, locks, I/O, and GC events.
- `jinfo` for runtime flags; `jhsdb` for advanced/postmortem analysis when needed.

## Memory

- Distinguish heap, metaspace, direct buffers, code cache, thread stacks, and native memory.
- Leak workflow: reproduce -> heap histogram -> heap dump -> dominator tree -> GC roots -> retain path.
- Check unbounded caches, static collections, thread locals, listeners, classloaders, direct buffers.
- Container limits: cgroup memory, `MaxRAMPercentage`, `-Xmx`, `-Xms`, swap behavior.

## Garbage collection

- Interpret GC logs: young/old promotion, pause duration, allocation rate, full GC cause.
- Measure before tuning GC flags; prefer fixing allocation/leak patterns first.
- Avoid copying GC flags between workloads; validate with representative load and JFR evidence.

## CPU and latency

- Thread dumps + JFR execution profile; separate busy loops, GC, lock contention, and I/O waits.
- Look for unbounded concurrency, excessive context switching, reflection, regex/string churn.
- Correlate p95/p99 latency with GC pauses and lock/timing events.

## Threads and deadlocks

- `Thread.print`/`jstack`: RUNNABLE, BLOCKED, WAITING, TIMED_WAITING; identify lock owners and wait chains.
- Deadlock: cycle detection; fix lock ordering and lock scope.
- Livelock/starvation: retries without backoff, unfair queues, thread pool exhaustion.

## Production safety

- Diagnostics are read-only unless explicitly authorized; heap dumps may contain PII/secrets.
- Redact evidence; do not paste dumps/logs containing sensitive data into tickets.
- Record commands, timestamps, versions, and observed values; verify after mitigation.
