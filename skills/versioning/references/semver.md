# SemVer

## Format

`MAJOR.MINOR.PATCH[-PRERELEASE][+BUILD]`

Examples: `1.4.2`, `2.0.0-rc.1`, `1.4.2+build.7`

## Rules

| Change | Bump | Examples |
|---|---|---|
| Breaking/incompatible | MAJOR | remove endpoint/field, change type, incompatible behavior |
| Backward-compatible addition | MINOR | add optional field, new endpoint, new feature flag default-off |
| Backward-compatible fix | PATCH | bug fix, docs fix in package, security patch without contract break |

## Precedence

- `1.0.0-alpha < 1.0.0-alpha.1 < 1.0.0-beta < 1.0.0-rc.1 < 1.0.0`.
- Build metadata has no precedence: `1.0.0+a == 1.0.0+b` for ordering.
- Numeric identifiers compare numerically; alphanumeric lexically.

## Pre-1.0.0

- `0.y.z` is initial development; anything may change.
- If consumers depend on it, document policy: e.g., treat minor as breaking or move to `1.0.0`.
- Avoid indefinite `0.x`; publish `1.0.0` when contract is stable.

## What counts as public API

Define explicitly: exported functions/classes, HTTP endpoints, event schemas, config keys, CLI flags, file formats, Terraform module inputs/outputs. Internal/private symbols are not covered unless consumers rely on them.

## Edge cases

- **Security fix may be breaking:** prefer compatible fix; if unavoidable, bump MAJOR and document.
- **Dependency bump:** breaking only if it breaks your public contract.
- **Bug fix that changes observable behavior:** patch if fixing incorrect behavior; major/minor if consumers relied on broken behavior (document clearly).
- **Deprecation:** usually MINOR; removal is MAJOR.

## Checklist

- [ ] Public contract defined.
- [ ] Change classified against contract.
- [ ] Version bump matches impact.
- [ ] Changelog entry written.
- [ ] Pre-release/build metadata used correctly.
