# Testing recipes

Apply `quality-assurance` and `local-first`. Use the project's test stack and
versions.

## Test pyramid

| Level | Purpose | Tools | Notes |
|---|---|---|---|
| Unit | Fast logic, pure domain | JUnit 5, AssertJ, Mockito | No Spring context unless necessary |
| Slice | Web, JPA, JSON, etc. | `@WebMvcTest`, `@DataJpaTest`, `@JsonTest` | Load only relevant slice |
| Integration | Real wiring and dependencies | `@SpringBootTest`, Testcontainers | Use sparingly; targeted |
| Contract | API/message compatibility | Pact, Spring Cloud Contract | For service boundaries |
| E2E | Critical flows | Minimal, stable environment | Few, high value |

## Recipes

### Controller slice
- `@WebMvcTest(MyController.class)`
- Mock service dependencies (`@MockitoBean` on Boot 3.4+, `@MockBean` on older).
- Assert status, body, validation errors, `ProblemDetail`.
- Include negative authz tests with `spring-security-test`.

### JPA slice
- `@DataJpaTest` with Testcontainers for real DB parity.
- Test queries, mappings, constraints, pagination, N+1-sensitive paths.
- Avoid `ddl-auto=update`; use migrations.

### External API
- WireMock or MockWebServer for HTTP dependencies.
- Test timeouts, retries, error mapping, idempotency.
- No live third-party calls in default test run.

### Messaging/async
- Testcontainers Kafka/RabbitMQ when needed.
- Use Awaitility with timeout; no `Thread.sleep`.
- Verify idempotency, DLQ, ordering assumptions.

### Security
- `@WithMockUser` / JWT request post-processors.
- Test 401/403, missing scope, object-level access, CSRF/CORS as applicable.

### Determinism
- Inject `Clock`; avoid `Instant.now()` in business logic.
- Seed randomness; isolate DB state; clean up resources.
- Quarantine flaky tests only with issue and owner; fix root cause.