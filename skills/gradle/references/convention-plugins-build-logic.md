# Convention plugins and build-logic

## Prefer included `build-logic`

```text
settings.gradle.kts
build-logic/
  settings.gradle.kts
  build.gradle.kts
  convention/
    src/main/kotlin/
      java-conventions.gradle.kts
      spring-conventions.gradle.kts
```

`build-logic` is an included build that produces convention plugins. It keeps
shared build logic out of root build scripts and improves configuration-cache
behavior.

## Convention plugins

- Precompiled script plugins (`.gradle.kts`) for declarative conventions.
- Binary plugins for complex logic, reusable tasks, or published plugins.
- One convention per concern: Java toolchain, testing, Spring, publishing, quality.
- Compose conventions on modules; avoid a giant "all-the-things" plugin.

## buildSrc tradeoffs

- `buildSrc` is simple and automatic, but changes rebuild all scripts and can
  hurt configuration performance.
- Prefer `build-logic` for multi-project builds and configuration-cache targets.
- Do not put application code in build logic directories.

## Governance

- Version/logic changes are build changes: review and test with canonical tasks.
- Keep plugin IDs stable and documented.
- Avoid hidden global configuration that modules cannot override intentionally.
- Test conventions against representative modules before broad rollout.
