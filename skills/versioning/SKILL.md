---
name: versioning
description: "Senior-level software and API versioning specialist. Use when defining or reviewing versioning strategy, SemVer/CalVer, API versioning, schema evolution, compatibility, deprecation, migration, release lifecycle, package/library/service versioning, or breaking-change policy."
---

# Versioning

Senior guidance for software and API versioning. This skill complements repository rules; it does not replace them. Apply `core-design-values`, `engineering-practices`, `project-discipline`, `quality-assurance`, and `docs`.

## Operating contract

1. **Identify what is being versioned.** Library/package, HTTP/gRPC/GraphQL API, event/schema, CLI, database, infrastructure module, config, or product release. Each has different compatibility expectations.
2. **Identify consumers and contract.** Who depends on it? What is the public contract? Internal-only components can move faster, but still need clarity.
3. **Choose the scheme deliberately.** SemVer for APIs/libraries with compatibility semantics; CalVer for time-based releases; hybrid where appropriate. Document the scheme.
4. **Classify changes by compatibility.** Breaking, additive/backward-compatible, patch/fix, or internal. Be conservative when consumer impact is unclear.
5. **Make breaking changes survivable.** Deprecate, document migration, provide overlap period, and verify with contract tests.
6. **Automate where practical.** Version bumps, changelog/release notes, tag creation, and compatibility checks should be reproducible and reviewable.
7. **Record evidence.** State scheme, impacted contract, compatibility classification, migration/rollback, and what was not verified.

## Versioning scheme selection

| Scheme | Use when | Watch for |
|---|---|---|
| SemVer | Libraries, APIs, schemas, modules with compatibility meaning | Pre-1.0 instability, unclear public API |
| CalVer | Time-based releases, apps, environments, continuously delivered products | No compatibility signal by itself |
| Build/revision metadata | CI artifacts, images, internal deploys | Not a compatibility contract |
| Hybrid | Product uses CalVer, API/library uses SemVer | Document which applies to what |

Details: `references/semver.md`, `references/calver.md`.

## SemVer quick rules

- **MAJOR:** incompatible/breaking public contract change.
- **MINOR:** backward-compatible feature/addition.
- **PATCH:** backward-compatible bug fix.
- **Pre-release:** `-alpha`, `-beta`, `-rc.N`; not stable.
- **Build metadata:** `+build`; ignored in precedence.
- **0.y.z:** initial development; minor may break; define policy explicitly.
- **1.0.0:** when public contract is stable and consumed.

## API versioning

- Prefer backward-compatible evolution first; version only when necessary.
- Choose strategy: path (`/v1`), header/media type, query (avoid for long-term public APIs), or separate package/module.
- For internal APIs, coordinate producers/consumers; for public APIs, provide deprecation window and migration guide.
- Never silently change meaning of existing fields/endpoints/status codes.
- Keep OpenAPI/contract tests in sync. Cross-reference `web-backend/references/http-api-design.md` and `testing/references/api-contracts.md`.

Details: `references/api-versioning.md`.

## Schema and data evolution

- Additive changes are usually safe: new optional fields, new enum values only if consumers tolerate unknowns.
- Breaking changes: remove/rename field, change type/meaning, tighten validation, change nullability/default semantics incompatibly.
- Use expand/contract for data migrations. Keep readers compatible before writers.
- Version events/schemas explicitly; include schema version or compatible evolution rules.
- Test old and new payloads. Details: `references/schema-evolution.md`.

## Deprecation and migration

- Mark deprecated clearly in docs, code, changelog, and runtime signals where appropriate.
- Provide replacement, timeline, migration steps, and observability for deprecated usage.
- Keep overlap period proportional to consumer impact.
- Remove only after migration window and evidence of low/no usage.
- Details: `references/deprecation-migration.md`.

## Release strategy

- Define release cadence, branch/tag strategy, and who can release.
- Tag releases immutably; never retag published versions.
- Generate release notes/changelog from curated changes; not raw commit dump. Cross-reference `git` and `documentation/references/changelog.md`.
- Pre-release and hotfix flows should be explicit.
- For packages, publish immutable artifacts; for services, version deploys/images and API contracts separately as needed.
- Details: `references/release-strategy.md`.

## Compatibility checklist

- [ ] Public contract identified.
- [ ] Version scheme documented.
- [ ] Change classified: breaking/additive/patch/internal.
- [ ] Changelog/release notes updated.
- [ ] Deprecation/migration documented for breaking changes.
- [ ] Contract/schema tests cover compatibility.
- [ ] Consumers notified or migration path provided.
- [ ] Rollback/dual-support plan exists for risky changes.

## Anti-patterns

- Bumping major for every release "to be safe".
- Hiding breaking changes in minor/patch.
- Changing API behavior without version/deprecation.
- Using version numbers with no documented meaning.
- Removing deprecated surface without migration window.
- Coupling unrelated components to one version without reason.
- Retagging or mutating published artifacts.

## References

- `references/semver.md` - Semantic Versioning rules and edge cases.
- `references/calver.md` - Calendar Versioning patterns.
- `references/api-versioning.md` - HTTP/API versioning strategies.
- `references/schema-evolution.md` - Schema/data/event compatibility.
- `references/deprecation-migration.md` - Deprecation lifecycle and migration.
- `references/release-strategy.md` - Release lifecycle, tags, changelog, artifacts.