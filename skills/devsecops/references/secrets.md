# Secrets Management

## Rules

- Never commit secrets: API keys, passwords, tokens, private keys, certs,
  `.env`, kubeconfigs with credentials, cloud credentials, or session dumps.
- Never put secrets in container layers, image args, Terraform variables in Git,
  CI logs, artifact bundles, or URLs.
- Prefer secret managers: AWS Secrets Manager/SSM, Vault, GitLab CI secrets,
  Kubernetes External Secrets/CSI, Cloudflare Workers secrets.
- Use short-lived credentials and OIDC/workload identity before static secrets.
- Rotate on schedule and immediately on suspected exposure.

## Lifecycle

1. **Create:** generated randomly, least scope, owner, purpose, expiry/rotation.
2. **Store:** secret manager/vault; encrypted at rest; access audited.
3. **Deliver:** runtime injection, mounted file, or short-lived token exchange;
   never bake into image.
4. **Use:** least privilege identity; no logging; redact in errors.
5. **Rotate:** automated where possible; dual-read window if needed.
6. **Revoke/delete:** on incident, decommission, or unused.

## Detection and response

- Pre-commit and CI secret scanning (Gitleaks/TruffleHog/GitLab).
- Scan git history for incident response, not as normal control.
- On exposure: revoke/rotate first, assess blast radius, invalidate sessions,
  audit usage, remove from history only as follow-up, document incident.

## CI/CD

- Use protected/masked variables only for non-OIDC exceptions.
- Bind OIDC trust to project, branch/tag, environment, audience.
- Separate prod/non-prod secrets; no shared credentials.
- Prevent secrets in job logs with masking and careful script output.

## Kubernetes/IaC

- No secrets in manifests, Helm values committed as plaintext, or ConfigMaps.
- Use External Secrets/Sealed Secrets/CSI; encrypt etcd; restrict RBAC.
- Terraform/OpenTofu state may contain secrets; encrypt remote state and limit
  access. Mark variables/outputs sensitive.
