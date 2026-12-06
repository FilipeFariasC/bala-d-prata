# Spring version matrix

Detect Boot, Framework, Security, Data, and Cloud versions from the build BOM/parent.

| Boot | Java | Framework | Security | Namespace | Key changes / notes |
|---|---|---|---|---|---|
| 2.7.x | 8-21 (commonly 8/11/17) | 5.3.x | 5.7.x | `javax.*` | Last 2.x line; `WebSecurityConfigurerAdapter` common; `@MockBean`; RestTemplate/WebClient era; EOL risk |
| 3.0-3.1 | 17+ | 6.0.x | 6.0.x | `jakarta.*` | Jakarta migration; Security 6 lambda DSL; AOT/native; observation; `ProblemDetail` |
| 3.2+ | 17+ | 6.1.x | 6.2.x+ | `jakarta.*` | `RestClient`, `JdbcClient`, virtual threads opt-in, `@ServiceConnection`, SSL bundles |
| 3.4+ | 17+ | 6.2.x | 6.4.x+ | `jakarta.*` | `@MockitoBean` replaces `@MockBean`; `MockMvcTester`; structured logging improvements |
| 4.x | 17+ (verify current baseline) | 7.x | 7.x | `jakarta.*` | JSpecify null-safety, API versioning, modular starters, HTTP service clients, Boot 4 migration rules |

## Compatibility rules

- **Namespace:** Boot 2.7 uses `javax.*`; Boot 3/4 use `jakarta.*`. Never mix.
- **Security:** Boot 3+ uses `SecurityFilterChain` bean and lambda DSL; do not use `WebSecurityConfigurerAdapter`.
- **Tests:** Boot 3.4+ prefers `@MockitoBean`/`@MockitoSpyBean`; older code may use `@MockBean`.
- **HTTP clients:** prefer `RestClient` on Boot 3.2+ for synchronous calls; `WebClient` for reactive; avoid adding `RestTemplate` in new code unless the project already standardizes on it.
- **Observability:** Boot 3 uses Micrometer Observation/Tracing; configure exporters explicitly.
- **Configuration:** prefer `@ConfigurationProperties` records/classes with validation over scattered `@Value`.
- **Native:** use Boot 3/4 AOT/native support; verify reflection/resource hints and test with native build when relevant.