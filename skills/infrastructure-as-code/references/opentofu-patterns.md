# OpenTofu/Terraform Patterns

## Project layout

- Separate state by environment and blast radius (network, data, app, IAM).
- Use modules for reusable components; keep root modules thin.
- `versions.tf` with `required_version` and `required_providers`.
- `variables.tf` with types, descriptions, validation, defaults only when safe.
- `outputs.tf` with descriptions; mark sensitive outputs.

## Safe patterns

- `for_each` for stable resource identity; avoid index-based `count` when order changes.
- `moved` blocks for refactors; `import` for existing resources.
- `prevent_destroy` for stateful/critical resources.
- `lifecycle { create_before_destroy = true }` only when safe.
- Avoid dynamic blocks that hide security-relevant config.

## Anti-patterns

- Monolithic state for all environments.
- Unpinned providers/modules; no lockfile review.
- `terraform apply -auto-approve` in production without protected gate.
- Manual console changes causing drift.
- Secrets in `*.tfvars`, plaintext backend config, or outputs.
