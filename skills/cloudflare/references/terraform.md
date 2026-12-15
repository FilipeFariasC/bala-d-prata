# Terraform and OpenTofu

## Provider

- Use the official `cloudflare/cloudflare` provider; pin `required_providers` and commit `.terraform.lock.hcl`.
- Provider majors change resource names/schemas (for example Access resources moved under Zero Trust naming). Read the
  upgrade guide and test in a sandbox before applying.
- Prefer OpenTofu when the team standardizes on it; verify provider compatibility.
- Configure credentials via environment/secret manager, never in provider blocks committed to Git.

```hcl
terraform {
  required_providers {
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "~> 5.0"
    }
  }
}

provider "cloudflare" {
  api_token = var.cloudflare_api_token # sensitive, supplied by CI/secret manager
}
```

Verify the current major/version; the constraint above is illustrative, not a recommendation.

## State

- Remote, encrypted, locked, access-controlled state. Cloudflare state can contain script content, account IDs, zone
  IDs, and sensitive configuration.
- Separate state by environment and blast radius (DNS/zone, Workers, data stores, Access).
- Never commit `terraform.tfstate`, plans, or `.terraform/`; never print state in CI.
- Back up state and test restore. Use state encryption where supported.
- Restrict who can read state: it is sensitive even without literal secrets.
- Avoid manual state surgery; use `import`, `moved`, and `removed` blocks.

## Resources

Common resource families (names vary by provider major; confirm in docs):

| Area | Examples |
|---|---|
| Zone/DNS | `cloudflare_zone`, `cloudflare_record`, `cloudflare_zone_dnssec` |
| Rules/security | `cloudflare_ruleset`, `cloudflare_zone_setting`/settings override, `cloudflare_rate_limit` (legacy) |
| Workers | `cloudflare_workers_script`, `cloudflare_workers_kv_namespace`, `cloudflare_workers_domain` |
| Data | `cloudflare_r2_bucket`, `cloudflare_d1_database`, `cloudflare_queue` |
| Pages | `cloudflare_pages_project`, `cloudflare_pages_domain` |
| Zero Trust | `cloudflare_zero_trust_access_application`, `cloudflare_zero_trust_access_policy`, tunnel/device resources |
| Observability | `cloudflare_logpush_job`, `cloudflare_logpull_retention` where applicable |
| Traffic | `cloudflare_load_balancer`, pool/monitor resources |

- Keep modules small and composable; expose purpose-level variables, not raw provider structs.
- Use `for_each` for stable identity; avoid `count` when ordering may change.
- `prevent_destroy` for zones, R2 buckets, D1 databases, and other stateful resources.
- Mark sensitive variables/outputs; avoid outputting secrets.

## Workers in Terraform

- Decide ownership: Terraform creates the Worker, bindings, routes, and domains; `cf` deploys code by default
  (Wrangler only for existing Wrangler projects), or Terraform deploys a built artifact. Do not let both manage the
  same fields.
- Package the Worker artifact in CI, scan it, and reference it through the provider's supported content/asset mechanism
  for your provider version. Do not inline large bundles in HCL.
- Keep `compatibility_date`/flags in code/config and review changes like runtime upgrades.
- For gradual deployments/versions, verify provider support; otherwise use `cf` for releases (Wrangler only for an
  approved exception) and Terraform for durable infrastructure.
- Bindings must reference Terraform-managed IDs, not hardcoded account IDs. Avoid cycles between Worker and bindings.

## Pages in Terraform

- `cloudflare_pages_project` can define build config and source; secrets/build variables need careful handling.
- Prefer CI-built direct uploads when the provider cannot express the full build/release flow.
- Manage custom domains and DNS in Terraform, but verify certificate/redirect state after apply.
- Preview deployments and their bindings may be outside Terraform; document the boundary.
- Rollback is deployment-based; Terraform state does not store previous build artifacts.

## DNS, rulesets, and security

- DNS changes are high blast radius. Review proxied vs DNS-only, TTL, and record replacement.
- Rulesets (WAF/cache/transform) are ordered; review the full ruleset, not only the diff line.
- A Terraform apply can reorder or replace rules; test in staging and keep a rollback ruleset.
- Zone settings (TLS mode, min TLS, security level) are security-critical; block insecure values in policy checks.
- Access policies and applications: review `everyone`/`bypass`, session duration, and IdP references.
- Logpush jobs: verify destination, fields, sampling, and retention; avoid exporting secrets/PII.

## Secrets

- Do not put API tokens, origin credentials, or Worker secrets in `.tf`, `.tfvars`, plans, or outputs.
- Supply provider credentials via environment/CI OIDC or a secret manager.
- If a provider resource manages a secret, assume it is in state; restrict state access and rotation.
- Prefer a separate deployment step (`cf` secrets/Secrets Store, or `wrangler secret put` for Wrangler exceptions)
  for runtime secrets.
- Scan plans and state access; redact CI logs.

## Plan and apply

- `tofu fmt`/`terraform fmt`, `validate`, `plan`; store the plan as a CI artifact only if it contains no secrets.
- Review creates/updates/replaces/destroys, IAM/token changes, DNS, rulesets, Access, and stateful resources.
- Apply from CI or an approved operator; protected environments for production; no auto-approve.
- `-target` only for emergency recovery, followed by a full plan/apply.
- Policy checks: Checkov/Trivy/Conftest/OPA for public buckets, insecure TLS, wildcard Access, missing logs, unpinned
  providers.
- After apply, verify DNS/TLS, Worker routes, Access login, cache/WAF behavior, and logs.

## Drift and imports

- Detect drift regularly; reconcile through code, not console edits.
- Import existing zones/records/resources carefully; review the generated plan before the first apply.
- Use `moved` blocks for refactors; avoid destroy/recreate of stateful resources.
- Document resources intentionally managed outside Terraform (for example Pages previews or `cf`/Wrangler releases).
- Keep a break-glass procedure for state/API outages; audit its use.

## CI identity

- Prefer short-lived credentials/workload identity where the provider/CI supports it; otherwise scoped API tokens.
- Separate plan and apply identities; apply requires approval.
- Restrict token permissions by zone/account and resource type; rotate.
- Pin Terraform/OpenTofu and provider versions; cache plugins safely.
- Run `plan` on pull requests, `apply` on protected branches only.

## Review checklist

- [ ] Provider/version pinned; lock file committed; upgrade tested.
- [ ] State remote/encrypted/locked; access least privilege; backups tested.
- [ ] Resources use stable identity; stateful resources protected.
- [ ] Worker/Pages ownership boundary documented (Terraform vs `cf`, Wrangler exception).
- [ ] DNS/rulesets/Access plans reviewed for blast radius.
- [ ] No secrets in code/tfvars/plans/outputs/state exposure.
- [ ] Policy checks block insecure TLS, public data, wildcard Access.
- [ ] CI uses scoped/short-lived identity; production approval.
- [ ] Drift detection and rollback documented.
- [ ] Post-apply verification performed.

## Anti-patterns

- Terraform and `cf`/Wrangler both managing Worker code/bindings.
- Account-wide API token in a provider block or CI variable.
- Committing state/plans or printing them in logs.
- `apply -auto-approve` to production without review.
- Hardcoded zone/account IDs across environments.
- Ruleset/DNS replacement without rollback.
- Importing resources and applying without reviewing the plan.
