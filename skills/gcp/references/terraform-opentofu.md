# GCP with OpenTofu/Terraform

OpenTofu and Terraform share the Google provider model. Use OpenTofu where
compatible, or Terraform where required; pin versions and verify provider/module
compatibility before migration. IaC is the source of truth for managed resources;
console changes are drift, not configuration.

## Providers and versions

- Declare `required_version` and `required_providers` for `hashicorp/google` and,
  only when needed, `hashicorp/google-beta`.
- Pin provider versions and commit `.terraform.lock.hcl`; review lock changes.
- `google-beta` is for fields/resources not yet in the stable provider; note
  preview/beta support and avoid spreading beta usage without need.
- Enable APIs explicitly (`google_project_service`) with `disable_on_destroy =
  false` to avoid breaking dependents; order resources with dependencies.
- Keep provider configuration per root module; avoid hidden global overrides.

## Authentication

- Local development: Application Default Credentials from a dedicated sandbox
  account; never use production owner credentials.
- CI/CD: Workload Identity Federation (OIDC from GitHub/GitLab/etc.) and
  short-lived impersonation; no service account JSON keys in secrets, repos, or
  state.
- If `GOOGLE_APPLICATION_CREDENTIALS` is used, it should point to a federated
  external-account config or short-lived credential, not a long-lived key file.
- Use separate identities for plan and apply, with least privilege; production
  apply runs from a protected pipeline, not a laptop.
- Set quota/billing project expectations and monitor provider API quota errors.

## State backend

- Use the GCS backend with a dedicated bucket per environment and blast radius
  (network, data, platform, apps); do not share one state for everything.
- Enable object versioning, uniform bucket-level access, soft delete/retention,
  and CMEK where supported; restrict IAM to the pipeline and break-glass admins.
- Use a unique prefix per root module; GCS backend provides native state locking
  via object generation. Never commit `terraform.tfstate`, backups, or plan files
  containing secrets.
- Separate state for IAM/org policies from application state to reduce blast
  radius; use data sources/remote state sparingly and validate outputs.
- Test state restore and document recovery from a corrupt/locked state.

## Resource modeling

- Model organization/folders/projects, billing links, labels, org policies,
  service accounts, APIs, networks, and workloads as code; use a project factory
  for repeatability.
- **IAM:** prefer additive `google_project_iam_member` (and equivalent `_member`
  resources). `*_iam_binding` is authoritative for a role and `*_iam_policy` is
  authoritative for the whole resource; either can delete grants you did not
  intend. Never mix them carelessly.
- Grant at the narrowest resource; avoid `roles/owner`/`roles/editor`; use
  conditions where supported.
- Org policies (`google_org_policy_policy`) belong in a controlled state with
  review; test policy changes before enforcing.
- Network: custom VPC, subnets with secondary ranges, firewall policies, NAT,
  PSC, DNS, and Shared VPC attachments; no default network.
- Data: buckets/datasets/instances with UBLA/PAP, CMEK, backups, deletion
  protection, and lifecycle. Beware `force_destroy = true` on buckets/datasets.
- GKE/serverless: private clusters, Workload Identity, Binary Authorization,
  ingress/IAM, min/max instances, and maintenance windows.

## Modules and lifecycle

- Keep modules small, composable, and purpose-named; avoid mega-modules that hide
  security-relevant defaults.
- Type variables, add descriptions/validation, and avoid unsafe defaults; mark
  sensitive inputs/outputs.
- Use `for_each` with stable keys over `count` when identity matters; use `moved`
  blocks for refactors and `import` for existing resources.
- Protect stateful/critical resources with `prevent_destroy` and provider
  deletion protection; document any lifecycle exception.
- Avoid `depends_on` unless ordering is real; avoid dynamic blocks that obscure
  IAM/firewall/encryption settings.
- Keep module sources pinned to versions/immutable refs; review third-party
  modules and their transitive providers.

## Plan, apply, and policy

- Generate a plan in CI, review human-readable and JSON output; check creates,
  updates, destroys, replacements, IAM, network exposure, encryption, logging,
  quotas, and cost.
- Run `fmt`, `validate`, TFLint, Checkov/Trivy/tfsec, and Conftest/OPA as
  applicable. `gcloud beta terraform vet` can validate against CAI/org policy
  where available; treat beta tooling accordingly.
- Require approval for production applies; serialize applies to avoid state
  races; never `-auto-approve` production.
- Use `-target` only for emergency recovery, then run a full plan/apply to
  reconcile. Use `-refresh-only` plans to inspect drift, not to silently accept
  it.
- Detect drift on a schedule; reconcile through code or an approved import, not
  console edits. Record plan/apply evidence and rollback.

## Testing and local-first

- Use `tofu test`/`terraform test` with mocks for module contracts and validation;
  unit tests must not require GCP credentials or network.
- Provider/plan integration may need a sandbox project; that is outside the
  default local/offline suite. Document the sandbox, cost, and cleanup.
- Validate examples and module interfaces in CI; scan generated plans before
  apply. Never treat a local fake as proof of IAM/org policy/VPC-SC behavior.

## CI/CD identity and pipeline

- OIDC -> Workload Identity Federation -> short-lived token -> plan; separate
  apply identity with approval and environment protection.
- Restrict the pipeline to the repository/branch/environment via provider
  attribute conditions; do not allow any OIDC token from the internet to
  impersonate production.
- Store plans as short-lived artifacts; avoid artifacts containing secrets.
- Log provider versions, plan summary, policy results, and apply outcome; alert
  on failed applies/drift.

## Anti-patterns

- Local or committed state; one state for all environments; no locking/versioning.
- Unpinned providers/modules or ignored lockfile changes.
- Service account JSON keys in CI variables or repos.
- `*_iam_policy`/`*_iam_binding` wiping grants; broad Owner/Editor.
- Default network, public buckets, public databases, `0.0.0.0/0` rules.
- `force_destroy = true`, `deletion_protection = false`, or `prevent_destroy`
  removed to "clean up" without data review.
- Console hotfixes and drift accepted silently.
- Applying plans that were not generated from the reviewed commit.

## Review checklist

- [ ] OpenTofu/Terraform and provider versions pinned; lockfile committed.
- [ ] CI uses WIF/impersonation; no long-lived keys; plan/apply separated.
- [ ] State remote, versioned, encrypted, locked, and least-privilege.
- [ ] IAM additive and narrowly scoped; org policies/projects/APIs modeled.
- [ ] Network/data resources private, encrypted, backed up, deletion-protected.
- [ ] Plan reviewed for destroys/replacements, exposure, and cost.
- [ ] Policy/security scans pass; exceptions documented and expiring.
- [ ] Drift detection and rollback/recovery documented.
- [ ] Local tests are credential-free; sandbox integration is explicit.
