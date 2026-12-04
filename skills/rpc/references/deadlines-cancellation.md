# Deadlines and Cancellation

## Rules

- Every client call sets a deadline/timeout.
- Server enforces and propagates remaining budget to downstream calls.
- No default infinite deadline.

## Budgeting

- Entry deadline = user/SLO budget.
- Split budget across downstream hops; reserve local work margin.
- If remaining budget too small, fail fast.

## Cancellation

- Client cancellation means "don't need result"; server should stop expensive work.
- Check context/call cancellation before/inside loops and before side effects.
- Cancellation is not always safe to treat as success.

## Retries and deadlines

- Retries consume budget.
- Never retry when deadline exhausted.
- Use per-attempt timeout smaller than total deadline when appropriate.

## Common bugs

- Missing timeout causes thread/connection pileup.
- Retrying after deadline causes cascading failures.
- Ignoring cancellation wastes resources.
- Converting deadline exceeded to generic internal error hides root cause.
