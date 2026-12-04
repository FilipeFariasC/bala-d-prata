# Upgrade playbooks

Upgrade incrementally. Keep the build green after each step. Record risks and rollback.

## Java upgrades

### 8 -> 11
- Update build toolchain, CI, Docker base image.
- Replace removed/deprecated JDK APIs; check JAXB/JAX-WS removal.
- Enable `-Xlint`; fix warnings that matter.
- Verify dependencies support Java 11.

### 11 -> 17
- Move to Java 17 LTS; update toolchain and CI.
- Address strong encapsulation (`--add-opens` as temporary workaround only).
- Adopt records/text blocks/switch expressions where they improve clarity.
- If on Boot 2.7, plan Boot 3 migration separately or together with care.

### 17 -> 21
- Update toolchain; run full test suite.
- Consider virtual threads for blocking I/O workloads; measure before enabling broadly (`spring.threads.virtual.enabled=true` on Boot 3.2+).
- Check synchronized pinning on Java 21; upgrade to 24+ or refactor hot synchronized paths if needed.
- Adopt pattern matching where finalized.

### 21 -> 25
- Verify JDK 25 availability in build/CI/prod.
- Adopt scoped values/structured concurrency only where JEPs are final and supported.
- Re-run performance and concurrency tests.

## Spring Boot upgrades

### 2.7 -> 3.x
1. **Prep:** get on latest 2.7.x, Java 17, green tests, no deprecated Security 5 config where possible.
2. **Jakarta:** migrate `javax.*` to `jakarta.*` (servlet, persistence, validation, annotation, etc.). Use OpenRewrite recipes if available.
3. **Security:** replace `WebSecurityConfigurerAdapter` with `SecurityFilterChain`; update `authorizeRequests` to `authorizeHttpRequests`; review CSRF/CORS/method security.
4. **Dependencies:** update Boot parent/BOM; fix removed APIs, property changes, Hibernate 6 changes, trailing slash matching, etc.
5. **Tests:** update slice annotations/test utilities; replace deprecated test APIs as needed.
6. **Data:** review Hibernate 6 dialects, naming, query parsing, JSON/JDBC changes.
7. **Observability:** migrate to Micrometer Observation/Tracing.
8. **Verify:** full test suite, integration tests, smoke test, rollback plan.

### 3.x -> 4.x
1. **Prep:** latest 3.5.x, green tests, resolve deprecations.
2. **BOM/build:** update Boot 4 BOM/parent; Java baseline; modular starters.
3. **Framework/Security:** address Framework 7 / Security 7 API changes; null-safety/JSpecify annotations.
4. **Testing:** update to Boot 4 test conventions; Mockito/Testcontainers integration as needed.
5. **Config/properties:** review changed properties and actuator exposure.
6. **Verify:** full tests, integration, native image if used, performance smoke, rollback plan.

## Migration checklist

- [ ] Target versions identified and compatible.
- [ ] Build/CI/Docker/toolchain updated.
- [ ] Dependencies/BOM updated; convergence checked.
- [ ] Namespace/API changes applied.
- [ ] Security config reviewed.
- [ ] Database migrations and queries verified.
- [ ] Tests updated and passing.
- [ ] Observability/config/actuator verified.
- [ ] Rollback plan and risk notes documented.