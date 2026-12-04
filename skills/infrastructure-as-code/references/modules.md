# Modules

## Design

- Small, purpose-focused modules; explicit inputs/outputs.
- No hidden provider config or implicit side effects.
- Document required permissions, inputs, outputs, and examples.
- Version modules (SemVer/internal registry tags) and pin consumers.

## Security

- Pin source: registry version, Git tag, or immutable commit; avoid branch refs.
- Review third-party modules before adoption; scan with Checkov/Trivy.
- Do not expose secrets through outputs; mark `sensitive = true`.
- Secure defaults: encryption on, public access off, logging on, least privilege.

## Refactoring

- Use `moved` for renames/moves; `terraform state mv` only as last resort.
- Maintain backward compatibility or document breaking change and migration.
- Add `terraform test`/`tofu test` for module contracts where available.
