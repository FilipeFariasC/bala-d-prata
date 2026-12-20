# Secrets Management

## Rules

- Never commit secrets: API keys, passwords, tokens, private keys, certs,
  `.env`, kubeconfigs with credentials, cloud credentials, or session dumps.
- Never put secrets in container layers, image args, Terraform variables in
  Git, CI logs, artifact bundles, or URLs.
- Prefer secret managers: AWS Secrets Manager/SSM, Vault, GitLab CI secrets,
  Kubernetes External Secrets/CSI, Cloudflare Workers secrets.
- Use short-lived credentials and OIDC/workload identity before static
  secrets; static long-lived keys require an owner, rotation, and expiry.
- Rotate on schedule and immediately on suspected exposure.

## Lifecycle

1. **Create:** generated randomly, least scope, owner, purpose,
   expiry/rotation.
2. **Store:** secret manager/vault; encrypted at rest; access audited.
3. **Deliver:** runtime injection, mounted file, or short-lived token
   exchange; never baked into an image.
4. **Use:** least privilege identity; no logging; redact in errors.
5. **Rotate:** automated where possible; dual-read window if needed.
6. **Revoke/delete:** on incident, decommission, or unused.

## Detection and response

- Pre-commit and CI secret scanning (Gitleaks/TruffleHog/GitLab); findings
  have owners and are triaged like vulnerabilities.
- Scan git history for incident response, not as a normal control.
- On exposure: revoke/rotate first, assess blast radius, invalidate
  sessions, audit usage, remove from history only as follow-up, document
  the incident.
- Treat "it was only in a test fixture" as an exposure if the value was
  real; test fixtures use placeholders or synthetic secrets.

## CI/CD

- Bind OIDC trust to project, branch/tag, environment, and audience.
- Protected/masked variables only for non-OIDC exceptions.
- Separate prod/non-prod secrets; no shared credentials.
- Prevent secrets in job logs with masking and careful script output; job
  logs are treated as public.

## Kubernetes/IaC

- No secrets in manifests, Helm values committed as plaintext, or
  ConfigMaps; use External Secrets/Sealed Secrets/CSI.
- Encrypt etcd; restrict RBAC on secret objects.
- Terraform/OpenTofu state may contain secrets: encrypt remote state,
  limit access, and mark variables/outputs sensitive.

## Environment separation

- Production secrets exist only in production systems and the vault.
- Developer machines receive no production credentials; access flows
  through short-lived elevation with audit.
- Every secret has a documented owner and revocation path; an unownable
  secret is a finding.
