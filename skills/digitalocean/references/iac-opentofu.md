# Infrastructure as Code (OpenTofu/Terraform)

Guidance for managing DigitalOcean resources with the DigitalOcean provider.
Examples apply to OpenTofu and Terraform unless noted; pin versions and verify
resource arguments against the current provider documentation.

## Provider and authentication

- Use the `digitalocean/digitalocean` provider from the official registry and
  pin a compatible version range plus a lock file.
- Authenticate with `DIGITALOCEAN_TOKEN` (or the documented environment
  variable) supplied by CI or a local secret store. Do not put the token in a
  variable default, `.tfvars` committed to Git, or a backend config.
- Spaces operations need Spaces access ID and secret key in addition to the API
  token. Keep both sets of credentials separate and scoped.
- Use a dedicated automation team/token per environment. A production apply
  identity should not be usable from a developer laptop.
- Set `DIGITALOCEAN_API_URL` only when deliberately targeting an alternate
  endpoint; document why.

```hcl
terraform {
  required_version = ">= 1.6"
  required_providers {
    digitalocean = {
      source  = "digitalocean/digitalocean"
      version = "~> <verified-minor>"
    }
  }
}
```

Do not copy a version from an old example; confirm the current provider release
and test the upgrade.

## State

- State contains sensitive values: database passwords, app environment
  variables, registry credentials, and resource metadata. Treat it as a secret.
- Use a remote backend with encryption at rest, access control, versioning, and
  backups. A local state file on a laptop is not acceptable for shared
  infrastructure.
- Spaces can back an S3-compatible backend, but locking support is limited.
  Serialize applies, use a backend with real locking where available, and never
  run concurrent applies against the same state.
- Separate state by environment and by blast radius: network, cluster, database,
  app, and storage. Avoid one giant state that makes every change risky.
- Restrict who can read state; readers can see secrets even if the UI masks them.
- Back up state before risky migrations and test restore.

## Module boundaries

- Keep modules small and purpose-specific: VPC, firewall, DOKS, database, app,
  Spaces/CDN, DNS.
- Expose inputs and outputs as plain values; do not leak provider objects across
  module boundaries.
- Avoid environment conditionals inside deep modules. Pass environment-specific
  values from the root or an environment layer.
- Version internal modules and review changes like code.
- Keep resource naming/tagging consistent across modules.
- Do not create a module for a single resource unless it enforces an invariant.

## Plan review

Review every plan for:

- **Replacement:** databases, volumes, clusters, and load balancers may be
  recreated. Confirm data migration and downtime.
- **Deletion:** `destroy` of a VPC, database, or bucket can cascade or orphan
  dependent resources.
- **Public exposure:** new public IPs, firewall `0.0.0.0/0`, public database
  access, or bucket policies.
- **Secrets:** values that will land in state or outputs.
- **Drift:** changes you did not make in code.
- **Cost:** new nodes, load balancers, NAT gateways, volumes, and snapshots.

Use `prevent_destroy` for stateful resources where accidental deletion is
catastrophic. Use `create_before_destroy` only when the resource supports it and
downtime constraints require it.

## CI/CD

- Run `fmt -check`, `validate`, policy checks, and unit tests on every change.
- Generate a plan in CI with a read-only or plan-scoped identity, store it as an
  artifact, and apply the reviewed plan with a separate apply identity.
- Require approval for production; never auto-apply from an unreviewed pull
  request.
- Protect the apply environment with branch protection, short-lived credentials,
  and audit logging.
- Do not print plan/apply output containing secrets. Mark sensitive outputs and
  restrict log access.
- Serialize applies per state; use concurrency controls.
- Record the commit, plan hash, approver, and result for each production apply.

## Drift and imports

- Detect drift on a schedule and alert; do not silently accept console changes.
- Import existing resources before bringing them under management. Write the
  configuration first, then `import`, then plan until clean.
- Use `moved` blocks or state moves for refactors; do not destroy/recreate to
  rename.
- Keep a documented break-glass process for console changes, followed by IaC
  reconciliation.
- Tag resources so orphan detection and cost review are possible.

## Testing

- Offline: `fmt`, `validate`, lint, policy-as-code, and provider mocks where the
  toolchain supports them.
- Plan: requires credentials and usually network access; run in a dedicated
  non-production account with synthetic data.
- Integration: create a disposable environment, verify behavior, and destroy it.
  Record the teardown and cost.
- Do not claim full local-first integration coverage; DigitalOcean has no
  comprehensive emulator. State the exception in test documentation.
- Test destructive changes (resize, replacement, restore) in a sandbox before
  production.

## Resource-specific cautions

- **VPC:** CIDR changes and deletion can be disruptive; verify dependencies.
- **DOKS:** version and node pool changes can replace nodes; isolated workers
  require a NAT Gateway and supported Kubernetes version.
- **Databases:** plan/edition changes and major upgrades can be disruptive;
  passwords land in state.
- **Spaces:** bucket replacement can lose objects; `force_destroy` is dangerous.
- **DNS:** a mistyped record can take down production or email; review carefully.
- **Load balancers:** listener/certificate changes can cause downtime.
- **Volumes:** replacement means data loss; protect and snapshot first.

## Anti-patterns

- Local state, committed state, or shared state without locking.
- Provider version floating on `latest`; no lock file.
- One state for all environments and services.
- Applying from a laptop with a personal full-access token.
- Auto-apply on every merge with no approval.
- Secrets in `.tfvars`, variable defaults, outputs, or plan logs.
- `force_destroy` on production buckets.
- Renaming resources by destroy/recreate.
- No drift detection; console changes are invisible.
- Importing without reviewing the resulting plan.
- Assuming `validate` proves the infrastructure works.

## Review checklist

- [ ] Provider pinned, lock file committed, upgrade tested.
- [ ] Credentials come from a secret store; no secrets in code or state config.
- [ ] Remote state is encrypted, access-controlled, backed up, and serialized.
- [ ] State is split by environment and blast radius.
- [ ] Modules have clear inputs/outputs and no provider leakage.
- [ ] Plan reviewed for replacement, deletion, exposure, secrets, and cost.
- [ ] Stateful resources have `prevent_destroy` or equivalent protection.
- [ ] CI separates plan and apply identities; production requires approval.
- [ ] Drift detection and import/move procedures exist.
- [ ] Destructive changes were tested in a disposable environment.

## Related guidance

- `infrastructure-as-code` for provider-neutral module, state, and policy rules.
- `references/networking-vpc.md`, `references/kubernetes-doks.md`, and
  `references/managed-databases.md` for resource-specific behavior.
- `ci-cd-security` for pipeline identity and approval controls.
- `references/troubleshooting.md` for plan/apply failures.
