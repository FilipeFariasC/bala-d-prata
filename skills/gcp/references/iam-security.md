# GCP IAM and Security

Security is identity-first: model principals, roles, resources, and trust
boundaries before controls. GCP IAM allow and deny policies inherit down the
organization -> folder -> project -> resource hierarchy; network location is not
authentication. Verify role names, org policy constraints, and feature coverage
in current documentation.

## Principals and roles

| Principal | Use | Avoid |
|---|---|---|
| Google group | humans, team-based access | individual long-lived grants |
| Service account | workload identity | shared accounts, exported keys |
| Federated identity | external workforce/CI/workloads | duplicating users or static keys |
| Domain/Workspace | organization-wide policy | broad domain-wide grants without review |

- **Basic roles** (`roles/owner`, `roles/editor`, `roles/viewer`) are too broad
  for production; use predefined or narrowly custom roles.
- Grant at the lowest useful resource (bucket, dataset, subscription, service),
  not automatically at project level.
- Use IAM conditions for time-bound access, resource names, tags, or request
  attributes; keep conditions simple and testable.
- Use IAM deny policies for hard guardrails (for example, deny key creation or
  destructive KMS operations) alongside org policies.
- Review inherited access, groups, service accounts, and domain-wide delegation;
  remove unused grants. Use IAM Recommender/Policy Simulator as evidence.

## Service accounts and workload identity

- One service account per workload/environment; descriptive name and owner.
- No exported JSON keys. Enforce `constraints/iam.disableServiceAccountKeyCreation`
  where possible; exception process with expiry and rotation.
- Prefer short-lived impersonation (`roles/iam.serviceAccountTokenCreator`) with
  tight scope over key files.
- **Workload Identity Federation** connects external OIDC/SAML/AWS/Azure
  identities to GCP without keys: define a workload identity pool/provider,
  attribute mapping and condition, then grant the federated principal access or
  allow impersonation. Restrict which attributes can map to highly privileged
  roles.
- **Workload Identity Federation for GKE** (formerly Workload Identity): the
  Kubernetes service account is annotated with the IAM service account; grant
  `roles/iam.workloadIdentityUser` to
  `serviceAccount:<PROJECT_ID>.svc.id.goog[<NAMESPACE>/<KSA>]`.
- Do not mount long-lived credentials into pods; disable automatic service
  account token mounting where not needed.

## Organization policies (baseline examples)

| Constraint | Intent |
|---|---|
| `constraints/iam.disableServiceAccountKeyCreation` | block new SA keys |
| `constraints/iam.allowedPolicyMemberDomains` | restrict external principals |
| `constraints/compute.vmExternalIpAccess` | deny/limit external VM IPs |
| `constraints/compute.skipDefaultNetworkCreation` | no default VPC |
| `constraints/storage.uniformBucketLevelAccess` | enforce UBLA |
| `constraints/storage.publicAccessPrevention` | block public buckets |
| `constraints/gcp.resourceLocations` | data residency |
| `constraints/gcp.restrictNonCmekServices` | require CMEK where supported |
| `constraints/compute.requireShieldedVm` | VM integrity baseline |
| `constraints/compute.disableSerialPortAccess` | reduce host access |

Org policies are guardrails, not complete controls. Test in dry-run where
available, document exceptions, and monitor policy changes.

## VPC Service Controls

- VPC-SC defines a **service perimeter** around projects and protected Google
  APIs; access requires both IAM permission and passing the perimeter.
- Components: access policy (organization), access levels (context-aware),
  protected services, ingress/egress rules, and dry-run mode.
- Start in **dry-run**, review violations, then enforce. Expect breakage in
  cross-project, hybrid, and third-party integrations.
- VPC-SC does not encrypt data or replace IAM; it reduces data-exfiltration
  paths for supported services. Not all services/regions are supported.
- Keep break-glass and automation identities outside the perimeter only with
  explicit, audited design; avoid permanent broad egress rules.
- Test with representative workloads; monitor `VPC Service Controls` audit logs.

## IAP and context-aware access

- Use Identity-Aware Proxy for internal web apps and TCP forwarding instead of
  exposing admin ports or public backends.
- Grant `roles/iap.httpsResourceAccessor` or `roles/iap.tunnelResourceAccessor`
  to groups, with Access Context Manager access levels for device/location/
  identity posture where required.
- IAP sits in front of supported load balancers/App Engine; the backend must not
  be publicly reachable around IAP.
- IAP authenticates and applies access policy; the app still enforces
  authorization and tenant isolation.

## Encryption and secrets

- Default: Google-managed encryption at rest and TLS in transit.
- **CMEK:** Cloud KMS keys in the required location; grant least-privilege
  encrypter/decrypter; plan rotation and disable-before-destroy; separate key
  admins from data users.
- **Cloud HSM/EKM:** use when key custody/compliance requires it; verify service
  support and latency/cost implications.
- **Secret Manager:** versioned secrets, IAM per secret, rotation, audit; inject
  at runtime or via CSI driver; never commit secrets, bake them into images, or
  print them in logs.
- Protect keys and secrets from CI logs and Terraform state; mark sensitive
  variables/outputs and restrict state access.

## Audit, detection, and compliance

- Enable **Admin Activity**, **Data Access** (selective, high-volume), **System
  Event**, and **Policy Denied** audit logs; aggregate org-level sinks to a
  protected log bucket and optionally BigQuery/Pub/Sub.
- Restrict log-bucket deletion/retention changes; use retention locks where
  required; separate security/audit from application logs.
- Alert on: IAM policy changes, SA key creation, public bucket/IAM changes,
  firewall/route changes, KMS disable/destroy, audit config changes, VPC-SC
  changes, and anomalous admin activity.
- **Security Command Center** aggregates misconfigurations, vulnerabilities, and
  threat findings; edition capabilities vary, so verify what is enabled.
- Use Assured Workloads, Access Transparency/Approval, and residency controls
  where the compliance regime requires them.

## Failure modes and anti-patterns

- `PERMISSION_DENIED` from missing role, org policy, VPC-SC, or API enablement;
  do not "fix" by granting Owner.
- Service account keys in repos/CI, shared accounts, or keys without rotation.
- Broad domain-wide delegation or `allUsers`/`allAuthenticatedUsers` grants.
- Public buckets/datasets used to bypass a broken app or load balancer.
- VPC-SC enforced before dry-run; production integrations break at cutover.
- IAP enabled but backend still publicly reachable.
- CMEK key destroyed/disabled without understanding dependent data.
- Audit logs enabled but no retention, centralization, or alerting.
- Security findings triaged without owner, SLA, or exception expiry.

## Review checklist

- [ ] Human access via groups/SSO; MFA for privileged actions; no shared accounts.
- [ ] No basic roles in production; least privilege at the right resource.
- [ ] Service accounts dedicated, keyless, and scoped; WIF configured.
- [ ] Org policy baseline applied; exceptions owned and expiring.
- [ ] VPC-SC dry-run reviewed; protected services and access levels intentional.
- [ ] Public access paths (buckets, datasets, LBs, IAP bypass) reviewed.
- [ ] CMEK keys, locations, rotation, and separation of duties defined.
- [ ] Secrets in Secret Manager; no secrets in images, repos, logs, or state.
- [ ] Audit logs centralized, retained, and alerted; SCC findings owned.
- [ ] Offboarding/revocation and break-glass procedures tested.
