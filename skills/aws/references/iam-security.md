# AWS IAM and Security

Identity is the primary control plane in AWS. Model principals, trust, and
permissions before network or application controls.

## Principals and policy types

| Principal | Typical mechanism |
|---|---|
| workforce human | IAM Identity Center / federation, permission sets |
| AWS service | service role, service principal trust policy |
| application/workload | IAM role via instance profile, ECS task role, EKS Pod Identity/IRSA, Lambda execution role |
| CI/CD | OIDC federation to an IAM role |
| external account | cross-account role trust or resource policy |
| anonymous | public resource policy (rare, intentional, monitored) |

Policy types:

- **Identity-based:** attached to users/roles; grants within the account.
- **Resource-based:** attached to S3, KMS, SQS, SNS, Lambda, etc.; can grant
  cross-account access and is evaluated with identity policies.
- **Trust policy:** who may assume a role and under which conditions.
- **Permissions boundary:** maximum identity-based permissions for a principal.
- **SCP:** organization guardrail that filters permissions in member accounts;
  does not grant and does not affect the management account.
- **RCP:** organization guardrail on resource access; verify current support.
- **Session policy:** further restricts a role session.
- **ACL:** legacy coarse access (S3, VPC); avoid where policy can express intent.

Evaluation order: explicit deny (SCP/RCP/boundary/session/resource) wins; then
an allow from identity or resource policy; otherwise implicit deny. Boundaries
cap identity-based permissions but do not grant them; test cross-account and
resource-policy combinations in a sandbox.

## Workforce access

- Use IAM Identity Center with the corporate IdP; no long-lived IAM users for
  humans.
- Require MFA for console and privileged CLI access; prefer phishing-resistant
  factors for administrators.
- Use permission sets per role (read-only, deploy, admin) and group assignments;
  avoid per-person policies.
- Separate production, non-production, and security accounts; no standing admin.
- Use time-bound elevation or access requests for break-glass.
- Root: enable MFA, remove access keys, never use daily; centralize root access
  management where available. Keep a documented, tested break-glass procedure.

## Workload identity

- EC2: instance profile; require IMDSv2; restrict hop limit; never bake keys.
- ECS: task role for application AWS calls; execution role only for image pull,
  logs, and secret injection.
- EKS: EKS Pod Identity (preferred for new clusters) or IRSA; scope trust to
  namespace/service account; avoid node-role permissions for pods.
- Lambda: execution role per function; least privilege; avoid shared roles.
- On-prem/other cloud: IAM Roles Anywhere or OIDC federation; avoid static keys.

## CI/CD OIDC

- Trust an OIDC provider, not a shared user; scope `sub` to repository, branch,
  tag, or environment, and `aud` to `sts.amazonaws.com`.
- Separate roles per account/environment; production role requires protected
  environment approval.
- Avoid wildcards such as `repo:org/*` or `ref:*`; verify the exact claim format
  for GitHub, GitLab, Bitbucket, or your IdP.
- Keep session duration short; use `sts:AssumeRole` chaining only when needed.

## Cross-account and service trust

- Use `sts:ExternalId` for third-party access; scope trust to the vendor
  principal and external ID.
- Restrict `aws:PrincipalOrgID`, `aws:SourceAccount`, `aws:SourceArn`,
  `aws:PrincipalArn`, and `aws:ResourceAccount` where applicable.
- For service roles, constrain `iam:PassRole` with `iam:PassedToService` and
  source conditions to prevent confused-deputy escalation.
- Audit who can create roles, attach policies, and pass roles—these are
  privilege-escalation paths.

## Guardrails and authorization at scale

- SCPs: deny risky regions, services, root use, public S3, disabling logging,
  and leaving the organization. Test in sandbox; SCP changes can break workloads.
- Permissions boundaries for delegated role creation; pair with naming/tag
  conventions and review.
- ABAC: use session tags and resource tags for scale, but verify service support
  and tag integrity; do not rely on user-editable tags for sensitive access.
- Prefer managed policies for broad job functions and customer-managed policies
  for tight scopes; version and review changes.
- Use IAM Access Analyzer for external access, unused permissions, policy
  validation, and findings; remediate or accept with expiry.

## KMS and secrets

- Prefer customer-managed KMS keys for sensitive data; key policies are the
  primary control—IAM alone may not grant access.
- Separate keys by data class/tenant where blast radius matters; use grants for
  temporary/service access and `kms:ViaService` conditions.
- Enable rotation where supported; plan multi-region keys for multi-region data.
- TLS in transit; require `aws:SecureTransport` on S3 and other endpoints.
- Secrets Manager for rotation-capable secrets; SSM Parameter Store SecureString
  for configuration secrets where rotation is external. Never log secret values.

## Detection and response

- Org CloudTrail to a central log archive; protect with S3 Object Lock and
  restricted write access.
- GuardDuty, Security Hub, Config, Access Analyzer, Macie, and IAM credential
  report; route high-signal findings to an owned queue.
- Alert on root use, IAM changes, key deletion/disable, public bucket/policy
  changes, security-group opens, and anomalous role assumption.
- Have a containment runbook: revoke sessions, disable keys/roles, rotate
  secrets, preserve evidence, notify.

## Anti-patterns

- Long-lived access keys for humans, CI, or workloads.
- `Action: "*"` or `Resource: "*"` without a narrow, documented reason.
- Trust policies with `Principal: "*"` or missing `sub`/`aud`/external ID.
- Shared admin roles across environments; no break-glass audit.
- Using root for automation or daily operations.
- Granting `iam:PassRole` broadly or to untrusted principals.
- Relying on SCPs as the only access control or as a grant mechanism.
- Secrets in environment variables, user data, images, or Terraform state
  without encryption/rotation.

## Checklist

- [ ] Humans federated; MFA; no long-lived IAM users/keys.
- [ ] Root secured and break-glass tested.
- [ ] Workloads use roles; no static keys in code/images.
- [ ] CI uses OIDC with narrow trust conditions.
- [ ] SCPs/RCPs/boundaries cover risky actions and regions.
- [ ] Cross-account trust has external ID/source conditions.
- [ ] KMS key policies and rotation reviewed.
- [ ] Secrets managed and rotated; not logged.
- [ ] CloudTrail/GuardDuty/Security Hub/Config enabled and monitored.
- [ ] Privilege-escalation paths (`PassRole`, policy attach, role creation) reviewed.
