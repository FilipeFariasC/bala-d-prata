# Java version matrix (8 to current)

Use the project's configured Java target. Do not suggest APIs newer than it.

| Java | Status | Safe language/API additions | Avoid / caveats |
|---|---|---|---|
| 8 | LTS, legacy/EOL risk | lambdas, streams, `Optional`, `java.time`, `CompletableFuture`, default/static interface methods | No `var`, modules, records, text blocks, switch expressions, sealed classes, pattern matching, virtual threads |
| 11 | LTS | `var` (local), `HttpClient`, `String.isBlank/lines/strip`, `Files.readString/writeString`, `Optional.isEmpty`, collection `toArray` generator | No records, sealed classes, text blocks, pattern matching, virtual threads; still often `javax` in Spring 2.7 |
| 17 | LTS | records, sealed classes, text blocks, switch expressions, pattern matching `instanceof`, `RandomGenerator`, strong encapsulation | Requires Jakarta for Boot 3; reflection/module access may break; check removed/encapsulated JDK internals |
| 21 | LTS | virtual threads, switch pattern matching, record patterns, sequenced collections, string templates preview history (verify final status before use) | Virtual-thread pinning with synchronized/monitors (JEP 491 fixed in 24+); do not pool virtual threads |
| 25 | current LTS | scoped values (final), structured concurrency (final, JEP 505), compact source files, module imports, flexible constructor bodies, stable values, primitive pattern matching (check JEP status) | Verify exact JEP finalization against project JDK; Boot 4/Framework 7 baseline |
| 26+ | non-LTS/current | Project-specific | Treat as opt-in; verify release notes and JEP status; avoid previews unless approved |

## Version-gated guidance

- **Java 8/11:** use classes/POJOs instead of records; no text blocks; avoid `var` on Java 8.
- **Java 17+:** records for immutable DTOs/value objects, not JPA entities; sealed types for closed hierarchies.
- **Java 21+:** virtual threads for blocking I/O; keep concurrency limits explicit; check pinning on 21.
- **Java 25+:** scoped values over `ThreadLocal` where appropriate; structured concurrency for fan-out with clear lifecycle.
- **All versions:** `java.time` for time, `BigDecimal` for money, UTF-8 explicit, parameterized logging, no unsafe JDK internals.