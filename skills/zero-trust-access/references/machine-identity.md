# Machine Identity

## Teleport Machine ID

Use `tbot` for workloads/CI that need access to Teleport-protected resources.

## Rules

- No long-lived human credentials in CI.
- One bot identity per workload/environment/trust boundary.
- Least privilege bot roles; short-lived certificates/tokens.
- Prefer attested join methods (cloud IAM, Kubernetes, TPM) over static tokens.
- Store bot state securely; restrict filesystem permissions; rotate on compromise.

## GitLab CI

- Use protected environment and runner for bot jobs.
- Bind bot role to specific resources/labels.
- Audit bot actions separately from humans.
- Do not export bot credentials as artifacts.
