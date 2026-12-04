# Go Concurrency

## Goroutine lifecycle

Before starting a goroutine, answer:
- What triggers stop? (context cancel, channel close, done signal)
- How do errors surface?
- Who waits? (`sync.WaitGroup`, errgroup, owner)
- Can it leak on early return?

## errgroup

```go
g, ctx := errgroup.WithContext(ctx)
g.Go(func() error { return workA(ctx) })
g.Go(func() error { return workB(ctx) })
if err := g.Wait(); err != nil { return err }
```

Use `SetLimit` for bounded concurrency.

## Channels

- Channels transfer ownership or signal events.
- Sender closes channel; receivers never close.
- Avoid nil-channel surprises; document blocking behavior.
- Use buffered channels only with explicit size rationale.

## Mutexes

- Use `sync.Mutex`/`RWMutex` for shared state.
- Keep critical sections small; no I/O under lock when possible.
- Do not copy mutex-containing structs (`go vet` catches).

## Context

- First arg: `ctx context.Context`.
- Respect cancel: select on `ctx.Done()` in blocking loops.
- Timeout at boundaries.

## Race safety

- Run `go test -race`.
- Avoid concurrent map writes.
- Avoid capturing loop vars unsafely in old code patterns (Go 1.22 fixed loop var capture, but still be clear).

## Shutdown

- On signal/cancel: stop accepting work, cancel context, wait for workers, close resources.
