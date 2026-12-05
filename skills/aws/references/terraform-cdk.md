# Terraform, CDK, and CloudFormation

IaC is the source of truth. The tool matters less than reviewable plans, secure
state, pinned dependencies, and a deploy path that can be rolled back.

## Terraform / OpenTofu layout

```text
infra/
├── modules/                 # small, versioned building blocks
├── envs/
│   ├── prod/                # backend + provider + module calls
│   └── staging/
└── shared/                  # DNS, org, network hub
```

- Pin `required_version` and provider/module versions; commit the lock file.
- One state per account/environment/blast radius; avoid a mega-state shared by
  unrelated teams.
- Keep root modules thin: provider/backend config, inputs, module composition.
- Use `for_each` over `count` when resource identity matters; avoid unnecessary
  destroy/recreate.
- Prefer `aws_iam_policy_document` data sources over JSON heredocs; review the
  rendered policy in plan.
- Use `default_tags` and tag policies consistently; do not let tags drift.

## State and backend

- Remote backend with encryption at rest/in transit and locking:
  S3 + DynamoDB lock table, or S3 native lockfile where supported; OpenTofu state
  encryption when available.
- Restrict state access: state contains resource IDs, topology, and sometimes
  secrets. No state in Git, no world-readable buckets.
- Enable versioning/backup; test restore; separate state for prod/non-prod.
- Use `prevent_destroy` for critical resources; document any lifecycle
  `ignore_changes` and revisit it.
- Never edit state manually when `import`/`moved`/declarative options exist.

## Provider authentication

- Humans: SSO/Identity Center, short-lived credentials.
- CI: OIDC to a deploy role; no static keys. Scope trust by repo/branch/
  environment and account.
- Cross-account: `assume_role` with external ID and least privilege; separate
  plan and apply roles where possible.
- Do not commit `.tfvars` with secrets; use secret manager/CI variables and mark
  sensitive values.

## Modules

- Pin registry/Git modules by version or immutable ref; review third-party
  modules and their transitive resources.
- Keep interfaces narrow and documented; expose purpose, not raw provider
  internals.
- Avoid modules that create IAM admin roles, public buckets, or implicit network
  exposure by default.
- Test modules with examples and `terraform test`/`tofu test` where practical.
- Use `moved` blocks for refactors and `import` for existing resources; avoid
  address churn that replaces stateful resources.

## Plan review

Review the plan, not just the diff of `.tf`:

- creates/updates/destroys and replacements, especially stateful resources;
- IAM policy changes, `PassRole`, trust policies, wildcards;
- public exposure: S3, security groups, RDS, load balancers, API endpoints;
- encryption, logging, backup, retention, deletion protection;
- network routes, CIDRs, endpoints, DNS;
- cost-impacting changes: instance families, NAT, storage, log retention,
  replicas, commitments.
- `-target` only for emergency recovery, followed by a full plan/apply.

## CDK

- App -> stacks -> constructs; keep stacks small and environment-specific.
- Use L2/L3 constructs but inspect synthesized CloudFormation for security
  defaults; `cdk-nag` for policy checks.
- Set `RemovalPolicy`/`deletionProtection` deliberately for stateful resources;
  do not retain everything by default.
- Bootstrap each account/region (`CDKToolkit`); pin CLI/library versions.
- `cdk diff` before deploy; `cdk synth` in CI; review cross-stack references and
  exports, which can create coupling.
- Context lookups can make synthesis environment-dependent; pass explicit values
  for production and record context.
- Assets/images go to ECR/S3 with lifecycle and scanning; avoid mutable tags.

## CloudFormation and SAM

- Use change sets for review; StackSets for multi-account/region rollout;
  termination protection on stateful stacks.
- Detect drift and reconcile through code; do not "fix" drift only in console.
- SAM: `sam validate`, `sam build`, `sam deploy`; `sam local` is useful for
  wiring but not a substitute for real IAM/network testing.
- Nested stacks/modules need clear ownership and parameter contracts.
- Rollback triggers and alarms should be configured for production stacks.

## Policy and scanning

| Check | Examples | Purpose |
|---|---|---|
| format/lint | `tofu fmt`, `tflint` | style, deprecated patterns |
| validate | `tofu validate`, `cdk synth`, `sam validate` | schema/config correctness |
| security | Checkov, Trivy, KICS | misconfigurations |
| policy | Conftest/OPA, cdk-nag, cfn-nag | org rules, tags, exposure |
| plan policy | Conftest on plan JSON | block risky destroys/IAM/public access |

Fail on new critical/high findings; document exceptions with owner and expiry;
never suppress a finding just to pass CI.

## Local and CI testing

- MiniStack validates provider/endpoint wiring and basic CRUD locally; it does
  not prove IAM/SCP/KMS/network/WAF behavior. See
  `cloud-security/references/ministack.md`.
- CI: pinned tool versions, ephemeral runners, OIDC, plan artifact, approval,
  apply, post-apply smoke checks. Production applies from CI, not laptops.
- Run drift detection on a schedule and after incidents.

## Anti-patterns

- Local `terraform.tfstate` committed or shared via chat.
- Unpinned providers/modules and unreviewed lock-file changes.
- One root module for the whole organization.
- Applying from a workstation with admin credentials.
- `ignore_changes` used to hide drift.
- Secrets in `.tfvars`, user data, outputs, or plan artifacts.
- CDK/CloudFormation stacks that retain every resource and leak cost.

## Checklist

- [ ] Versions pinned; lock file committed; modules immutable.
- [ ] State remote, encrypted, locked, access-controlled, backed up.
- [ ] CI uses OIDC; plan reviewed; production approval required.
- [ ] IAM/public exposure/encryption/deletion/cost reviewed in plan.
- [ ] Policy scanners pass or exceptions are owned.
- [ ] Imports/moves used instead of state surgery.
- [ ] Drift detection and rollback path defined.
- [ ] Local emulation claims do not overstate security coverage.
