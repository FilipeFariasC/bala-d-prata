# Java upgrade playbooks

Upgrade incrementally; keep the build green after each step. Record risks and rollback.

## 8 -> 11

- Update toolchain, CI images, runtime base image.
- Replace removed/deprecated APIs; check JAXB/JAX-WS removal.
- Enable `-Xlint`; fix warnings that matter.
- Verify dependencies support Java 11.

## 11 -> 17

- Move to Java 17 LTS; update toolchain and CI.
- Address strong encapsulation; use `--add-opens` only as temporary workaround.
- Adopt records, text blocks, switch expressions where clarity improves.
- Check reflection/module access and removed JDK internals.

## 17 -> 21

- Update toolchain; run full suite and concurrency tests.
- Consider virtual threads for blocking I/O; measure before broad adoption.
- Check synchronized pinning on 21; upgrade to 24+ or refactor hot paths if needed.
- Adopt finalized pattern matching features.

## 21 -> 25

- Verify JDK 25 availability in build/CI/prod.
- Adopt scoped values/structured concurrency only where JEPs are final and supported.
- Re-run performance, concurrency, and GC tests.

## Checklist

- [ ] Target versions identified and compatible.
- [ ] Build/CI/runtime toolchain updated.
- [ ] Dependencies/compiler release aligned.
- [ ] Removed/encapsulated APIs addressed.
- [ ] Tests updated and passing.
- [ ] Performance/concurrency baselines compared.
- [ ] Rollback plan and risk notes documented.
