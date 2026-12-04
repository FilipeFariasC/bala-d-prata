# Go HTTP Services

## Server

```go
srv := &http.Server{
	Addr:              cfg.Addr,
	Handler:           handler,
	ReadHeaderTimeout: 5 * time.Second,
	ReadTimeout:       15 * time.Second,
	WriteTimeout:      30 * time.Second,
	IdleTimeout:       60 * time.Second,
}
```

Always set timeouts.

## Graceful shutdown

```go
ctx, stop := signal.NotifyContext(context.Background(), os.Interrupt, syscall.SIGTERM)
defer stop()

go func() { _ = srv.ListenAndServe() }()
<-ctx.Done()
shutdownCtx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
defer cancel()
_ = srv.Shutdown(shutdownCtx)
```

## Handlers

- Thin handlers: parse/validate -> call service -> map response/error.
- Use `context` from `r.Context()`.
- Limit body: `r.Body = http.MaxBytesReader(w, r.Body, maxBytes)`.
- Set content type explicitly.
- Return consistent JSON errors.

## Middleware

- Logging (request ID, method, path, status, latency).
- Recovery (convert panic to 500, log stack).
- Authn/authz.
- Timeouts (careful not to conflict with handler/body streaming).
- Metrics/tracing.

## Health

- `/healthz` liveness: process up.
- `/readyz` readiness: dependencies ready.
