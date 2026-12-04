---
name: infrastructure-as-code
description: "Secure Infrastructure as Code guidance for OpenTofu and Terraform. Use when writing, reviewing, planning, applying, or operating OpenTofu/Terraform modules, state, providers, workspaces, CI/CD pipelines, drift detection, or IaC policy checks."
---

# Infrastructure as Code

Senior guidance for secure, reviewable, and operable OpenTofu/Terraform. Apply
`devsecops` for cross-cutting policy, `cloud-security` for provider-specific
controls, and `ci-cd-security` for pipeline execution.

## Operating contract

1. **Detect the IaC stack.** Identify OpenTofu/Terraform version, providers,
   backend, modules, workspaces, CI runner, and target cloud accounts.
2. **Review plan before apply.** Never apply blind changes to shared or
   production environments. Inspect plan output, blast radius, and destroy
   actions.
3. **Secure state and secrets.** Remote encrypted state with locking, least
   privilege access, no local state in Git, no plaintext secrets in `.tf` or
   `*.tfvars` committed to repo.
4. **Pin and verify.** Pin provider/module versions; commit lock file; scan with
   TFLint/Checkov/Trivy/Conftest as applicable.
5. **Use least-privilege CI identity.** Prefer OIDC/workload identity; no
   long-lived cloud keys. Rootless CI runner when possible.

## OpenTofu/Terraform basics

- Prefer OpenTofu for open governance when compatible; Terraform remains common.
  Check provider/module compatibility before migration.
- Use `required_version` and `required_providers` with version constraints.
- Commit `.terraform.lock.hcl`; review lock changes.
- Format and validate: `tofu fmt`/`terraform fmt`, `validate`, `plan`.
- Keep modules small and composable; avoid mega-modules with hidden behavior.
- Use explicit inputs/outputs, descriptions, types, and validation blocks.
- Avoid `count`/`for_each` complexity that obscures blast radius; be careful with
  address changes. Details: `references/opentofu-patterns.md`.

## State security

- Remote backend with encryption at rest, encryption in transit, and locking.
- Least privilege IAM for state bucket/table/backend; separate state per
  environment/account/blast radius.
- Never commit `terraform.tfstate`, backups, plan files with secrets, or crash
  logs containing sensitive data.
- Enable versioning and backup for state storage; test restore.
- OpenTofu state encryption (1.7+): use client-side state encryption when
  supported; manage keys through KMS/secret manager; document key rotation.
- Treat state as sensitive: it may contain passwords, keys, resource IDs, and
  topology. Details: `references/state-security.md`.

## Modules and composition

- Pin module sources by version or immutable ref; avoid floating Git branches.
- Prefer trusted registries/internal module catalogs; review third-party modules.
- Keep module interfaces narrow; expose purpose, not provider internals.
- Use `for_each` over `count` when resource identity matters; avoid unnecessary
  recreation.
- Mark sensitive outputs; avoid outputting secrets.
- Use `moved` blocks for refactors; `import` for existing resources; avoid
  manual state surgery when declarative options exist.
- `prevent_destroy` for critical resources; use `lifecycle` sparingly and with
  comments. Details: `references/modules.md`.

## Plan/apply workflow

- **Plan:** generate in CI, store as artifact if safe, review human-readable and
  machine-readable plan.
- **Review:** check creates/updates/destroys, replacements, IAM changes, network
  exposure, encryption, logging, and cost/risk.
- **Apply:** only from trusted pipeline or approved operator; protected
  environments require approval; no auto-apply to production without policy.
- **Targeted apply:** `-target` only for emergency recovery; follow with full
  plan/apply to reconcile.
- **Drift:** detect regularly; reconcile through code, not manual console edits.
- **Destroy:** explicit confirmation, backups, dependency checks, and data
  retention review. Details: `references/drift.md`, `references/ci-oidc.md`.

## Policy and scanning

Run checks before apply:

| Check | Tool examples | Purpose |
|---|---|---|
| Format/lint | `tofu fmt`, `tflint` | Style, provider rules, deprecated patterns |
| Validate | `tofu validate` | Schema and config correctness |
| IaC security | Checkov, Trivy, KICS, tfsec legacy | Misconfigurations, insecure defaults |
| Policy as code | Conftest/OPA, Sentinel | Org rules, required tags, encryption, exposure |
| Plan policy | Conftest on plan JSON | Block risky destroys/public access/IAM wildcard |

Rules:
- Fail on new critical/high findings; track exceptions with owner and expiry.
- Do not suppress findings blindly; document rationale.
- Scan modules and generated plan; include lockfile/dependency scanning.
  Details: `references/policy-as-code.md`.

## Secrets and identity

- No cloud keys in `.tfvars`, CI variables, or developer shells when OIDC is
  possible.
- Use CI OIDC/workload identity to assume short-lived roles.
- Mark variables/outputs `sensitive`; avoid writing secrets to plan artifacts.
- Prefer secret manager data sources only when necessary; understand state
  implications.
- Separate duties: author, reviewer, applier; production applies from CI.

## Local and CI testing

- For AWS-backed modules, use MiniStack for local/offline integration and
  provider wiring tests; it validates endpoint/config wiring, not IAM/SCP/KMS
  effectiveness. See `cloud-security/references/ministack.md`.
- Use `terraform test`/`tofu test` where available; mock providers carefully.
- Validate examples and module contracts in CI.
- Keep CI runners non-root/ephemeral; pin tool versions; cache safely.

## FinOps guardrails

IaC creates real billable resources. Apply `project-discipline` FinOps.

- Estimate cost before apply: compute, managed K8s/control planes, NAT/LB, data
  transfer, storage, logs, WAF/security services, backups, and HA replicas.
- Require cost tags/ownership in modules; enforce with policy checks.
- Set budgets/alerts and quotas; avoid unbounded autoscaling and log retention.
- Use lifecycle/TTL for non-prod; destroy ephemeral environments after use.
- Review plan diffs for expensive resource classes and retention changes.

## Review checklist

- [ ] Versions pinned; lock file committed; modules immutable.
- [ ] State remote, encrypted, locked, and access-controlled.
- [ ] No secrets in code, tfvars, state artifacts, or logs.
- [ ] Plan reviewed; destroys/replacements/IAM/network changes understood.
- [ ] Policy/scanner checks pass; exceptions documented.
- [ ] CI uses OIDC/short-lived credentials; no long-lived keys.
- [ ] Drift detection and rollback/recovery path defined.
- [ ] Local emulation claims do not overstate security coverage.
- [ ] Cost impact estimated; budgets/tags/quotas/retention/cleanup covered.
