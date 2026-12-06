# Java language idioms

Apply the configured Java target from `java-version-matrix.md`. Do not suggest
newer APIs.

## Immutability and values

- Prefer immutable objects; make fields `final`; defensive copy mutable inputs.
- **17+:** records for transparent data carriers. Never use records for JPA entities in Spring work.
- **17+:** sealed classes/interfaces for closed hierarchies; exhaustiveness in switch.
- **8/11:** final POJOs with explicit constructors and `equals`/`hashCode`/`toString`.
- Avoid Lombok-style magic by default; prefer explicit, readable code.

## Optional

- Use `Optional` as a return type to express absence; not fields, parameters, or collection elements.
- No `Optional.get()` without a guard; prefer `orElseThrow`, `map`, `flatMap`, `ifPresentOrElse` (9+).
- Prefer empty collections over `null`; `Optional.ofNullable` only at boundaries.

## Collections and streams

- Choose `List`/`Set`/`Map` by ordering, uniqueness, and access needs.
- Use immutable factories when target supports them (`List.of`, `Map.of`, Java 9+); on 8 use `Collections.unmodifiable*`.
- Streams for side-effect-free transformations; no mutation of external state in lambdas.
- Avoid `parallelStream` over I/O; measure before using parallelism.
- Bounded collections and queues for untrusted input; never accept unbounded growth.

## Time, money, text

- `BigDecimal` for money with explicit scale and rounding; no `double`/`float` for currency.
- `java.time` (`Instant`, `LocalDate`, `ZonedDateTime`) with UTC and explicit zones; avoid `Date`/`Calendar`.
- UTF-8 explicitly for file I/O and encoding; `Charset` not platform defaults.
- **11+:** `String.isBlank/lines/strip`, `Files.readString/writeString` where useful.

## Exceptions and errors

- Domain-specific exceptions; actionable messages; preserve causes.
- No broad `catch (Exception)` masking bugs; no exceptions for normal control flow.
- Fail fast on invalid inputs at boundaries; trust internal invariants.
- Return structured error results where recovery is expected, not hidden `null`.

## Logging and observability

- Parameterized logging (SLF4J where present); no `System.out` in production code.
- Meaningful levels; no secrets, tokens, PII, or raw payloads.
- Correlation IDs via MDC/logging context when available.
- Logging is a side effect: avoid expensive argument construction behind disabled levels.

## Resource lifecycle

- `AutoCloseable` + try-with-resources for files, streams, sockets, DB resources.
- Explicit ownership; close in reverse acquisition order; no resource leaks.
- Bounded size/timeouts for reads, pools, queues, caches.

## Version-gated reminders

- 8: no `var`, modules, records, text blocks, switch expressions, `List.of`, `Optional.isEmpty`.
- 11: local `var`, `HttpClient`, collection `toArray` generator.
- 17: records, sealed, text blocks, pattern `instanceof`, strong encapsulation.
- 21: virtual threads, pattern switch, record patterns, sequenced collections.
- 25: scoped values, structured concurrency, module imports, compact sources; verify JEP status.
