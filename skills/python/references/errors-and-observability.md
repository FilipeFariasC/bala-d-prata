# Errors and observability

## Exception design

- Define a domain error hierarchy:

```python
class DomainError(Exception):
    """Base class for expected business failures."""


class NotFoundError(DomainError):
    def __init__(self, entity: str, key: str) -> None:
        super().__init__(f"{entity} not found: {key}")
        self.entity = entity
        self.key = key
```

- Raise specific errors, catch only what you can handle.
- Always chain: `raise PaymentDeclined(...) from exc`.
- Never `raise` inside a `finally`; it hides the original error.
- `except Exception` is allowed only at a process or request boundary, where it
  is logged and converted to a safe response.
- No bare `except:` and no `except BaseException` outside cleanup paths.
- Do not use exceptions for normal control flow.
- Use `ExceptionGroup`/`except*` for concurrent failures (3.11+).
- Use `add_note()` (3.11+) to attach context to an existing exception.

```python
try:
    receipt = gateway.charge(amount)
except GatewayTimeout as exc:
    raise CheckoutUnavailable("payment provider timed out") from exc
```

## Result types where it helps

For expected outcomes that callers must branch on, a small union or dataclass
is clearer than exceptions:

```python
type ParseResult = Parsed | ParseError
```

Do not mix paradigms in one module without a rule.

## `assert` is not validation

`assert` is removed under `python -O`. Use it only for internal invariants,
never for input validation or authorization.

## Logging

- Use the standard `logging` module: `logger = logging.getLogger(__name__)`.
- No `print` in libraries or services; CLI user output is the exception.
- Log at boundaries: incoming request, outgoing call, job start/end, error.
- Log once per error, at the layer that handles it. Avoid double logging.
- Lazy formatting: `logger.info("order %s failed", order_id)`.
- Structured context via `extra={...}` or a JSON formatter; never concatenate
  secrets or personal data.
- Levels: `DEBUG` diagnostics, `INFO` lifecycle, `WARNING` recoverable
  anomalies, `ERROR` failed operations, `CRITICAL` process-level failures.
- Never log: passwords, tokens, cookies, authorization headers, full request
  bodies with personal data, or raw exception contents that may embed them.
  Redact at the formatter and at call sites.

## Observability

- Correlation: propagate a request/trace id through `contextvars` and include
  it in every log record.
- Metrics for latency, errors, saturation, and queue depth; label with bounded
  cardinality only (no user ids or raw paths as labels).
- Traces via OpenTelemetry when the project already uses it; do not invent
  vendor choices here.
- Health endpoints: liveness (process up) and readiness (dependencies usable)
  return no configuration or secrets.
- Errors reported to a sink must carry the trace id and a sanitized message.

## Anti-patterns

- `except Exception: pass`.
- Logging an exception with `logger.error(str(exc))` and losing the traceback:
  use `logger.exception(...)` or `exc_info=True`.
- Printing secrets in debug output.
- Re-raising a new error without `from`.
- Catching an error only to re-raise it unchanged.
- Health checks that expose environment variables.
