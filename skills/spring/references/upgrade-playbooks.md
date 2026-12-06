# Spring upgrade playbooks

Upgrade incrementally; keep the build green after each step. Use the `java`
skill playbooks for language/JDK upgrades and cross-reference as needed.

## 2.7 -> 3.x

1. **Prep:** latest 2.7.x, Java 17, green tests, remove deprecated Security 5 config where possible.
2. **Jakarta:** migrate `javax.*` to `jakarta.*` (servlet, persistence, validation, annotations). Use OpenRewrite recipes where available.
3. **Security:** replace `WebSecurityConfigurerAdapter` with `SecurityFilterChain`; `authorizeRequests` -> `authorizeHttpRequests`; review CSRF/CORS/method security.
4. **Dependencies:** update Boot parent/BOM; fix removed APIs, property changes, Hibernate 6 changes, trailing slash matching.
5. **Tests:** update slice annotations/test utilities; replace deprecated test APIs.
6. **Data:** review Hibernate 6 dialects, naming, query parsing, JSON/JDBC changes.
7. **Observability:** migrate to Micrometer Observation/Tracing.
8. **Verify:** full tests, integration tests, smoke test, rollback plan.

## 3.x -> 4.x

1. **Prep:** latest 3.5.x, green tests, resolve deprecations.
2. **BOM/build:** update Boot 4 BOM/parent; Java baseline; modular starters.
3. **Framework/Security:** address Framework 7 / Security 7 API changes; JSpecify/null-safety annotations.
4. **Testing:** update to Boot 4 test conventions; Mockito/Testcontainers integration as needed.
5. **Config/properties:** review changed properties and actuator exposure.
6. **Verify:** full tests, integration, native image if used, performance smoke, rollback plan.

## Checklist

- [ ] Target Boot/Framework/Security versions identified and compatible.
- [ ] Java baseline from the `java` skill aligned.
- [ ] Build/BOM/dependencies updated and converged.
- [ ] Namespace/API/security changes applied.
- [ ] Database migrations and queries verified.
- [ ] Tests updated and passing.
- [ ] Observability/config/actuator verified.
- [ ] Rollback plan and risk notes documented.
