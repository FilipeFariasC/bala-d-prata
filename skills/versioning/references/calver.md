# CalVer

## Purpose

Calendar Versioning ties version to release time. Useful when compatibility semantics are weak or releases are time-based.

## Common formats

| Format | Example | Use |
|---|---|---|
| `YYYY.MM.MICRO` | `2026.12.0` | monthly/time-based product releases |
| `YYYY.MM.DD` | `2026.12.03` | daily/date releases |
| `YYYY.MINOR.MICRO` | `2026.1.0` | year + release number |
| `YY.MM.MICRO` | `26.12.0` | compact form |

## When to use

- End-user applications, platforms, or continuously delivered services.
- Environments or bundles where date matters more than API compatibility.
- Projects where SemVer major/minor boundaries are unclear.

## Caveats

- CalVer does not signal compatibility. If you have a public API/library contract, pair with SemVer or document compatibility policy.
- Sorting is easy, but "breaking change?" is not encoded.
- Avoid ambiguous formats; document the exact scheme.

## Guidelines

- State format and timezone/date basis.
- Define what MICRO increments mean (hotfix, patch, build).
- Still publish release notes/changelog.
- For APIs inside a CalVer product, version API contract separately if needed.
- Do not rewrite released versions; immutable tags/artifacts.