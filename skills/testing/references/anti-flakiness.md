# Anti-Flakiness

## Root causes

| Symptom | Common cause | Fix |
|---|---|---|
| Passes locally, fails CI | timing, resources, timezone, missing dep | reproduce in CI-like env, fix determinism/resources |
| Fails randomly | race, shared state, async | wait for condition, isolate data, control concurrency |
| Fails in order only | shared fixture/global state | make tests independent, reset state |
| Timeout | slow dependency, missing wait, deadlock | explicit wait, mock external, increase only with evidence |
| Snapshot/visual noise | animation, font, time, random data | freeze time/data, disable animation, stable viewport |

## Policy

- **No blind retries.** Fix root cause first.
- **Quarantine only with metadata:** owner, issue, reason, expiry/review date. Keep visible in reports.
- **Retry allowed only** for known external infrastructure flake, with tracking and limit.
- **Never weaken assertion** to make flaky test pass.

## Diagnosis

1. Reproduce: run test repeatedly, in isolation, shuffled, parallel.
2. Capture evidence: trace/video/screenshot/logs, timestamps, seed, CI artifact.
3. Classify: product bug, test bug, environment flake, data race.
4. Fix: make deterministic; add guard/assertion for readiness.
5. Verify: rerun N times locally and in CI.

## Controls

- Auto-wait/web-first assertions.
- Fake clock/randomness.
- Hermetic test data.
- Local mocks for external APIs.
- Limit parallelism for resource-heavy suites; shard safely.
- Treat flaky test as quality debt with owner.