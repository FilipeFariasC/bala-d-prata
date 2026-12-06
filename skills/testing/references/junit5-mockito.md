# JUnit 5 + Mockito

## When to use

- Java unit, slice, and integration tests.
- JUnit 5 for structure/assertions/extensions; Mockito for boundary mocks.

## Patterns

- JUnit 5: `@Test`, `@ParameterizedTest`, `@Nested`, `@ExtendWith`, clear names.
- AssertJ for readable assertions.
- Mockito: mock external collaborators/boundaries; do not mock value objects or internals unnecessarily.
- Verify behavior/contract, not every internal interaction.
- Use `@MockitoBean` (Boot 3.4+) or `@MockBean` on older Spring Boot as project dictates.

## Spring slices

- `@WebMvcTest` for controller/web behavior.
- `@DataJpaTest` for persistence; prefer Testcontainers for real DB.
- `@SpringBootTest` only when full context needed.
- Use `spring-security-test` for 401/403/role cases.

## Local commands

```sh
./mvnw test
./mvnw -Dtest=MyTest test
./gradlew test
./gradlew test --tests MyTest
```

## Cross-reference

For pure Java specifics, see `java/references/testing.md`; for Spring slices, see `spring/references/testing-recipes.md`. Keep tests deterministic: injected `Clock`, no sleeps, isolated DB.